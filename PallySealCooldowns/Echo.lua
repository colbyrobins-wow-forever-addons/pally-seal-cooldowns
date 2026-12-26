local _, addon = ...

-- Echo of <Seal> buffs from the Retribution talent Twist of Light (1310735).
-- IDs as Blizzard's Cooldown Manager links them, with each seal's color and
-- icon (file IDs from the Forever spell data; each Echo shares its seal's).
-- seal is the key of the seal in addon.SealGroups that stores it.
addon.EchoSeals = {
    {seal = "fury", id = 1311701, color = {1, 0.35, 0.2}, icon = 135957},
    {seal = "command", id = 1311703, color = {1, 0.6, 0.1}, icon = 132347},
    {seal = "righteousness", id = 1311704, color = {1, 0.9, 0.4}, icon = 132325},
    {seal = "justice", id = 1311705, color = {0.7, 0.45, 1}, icon = 135971},
    {seal = "light", id = 1328198, color = {1, 1, 0.75}, icon = 135917},
    {seal = "wisdom", id = 1328206, color = {0.35, 0.65, 1}, icon = 135960},
}
addon.EchoMaxStacks = 3
addon.EchoDuration = 15
local folder = "Interface\\AddOns\\PallySealCooldowns\\Emblems\\"
-- The art is 128 x 64 at scale 1, for a 30 px bar.
local artWidth, artHeight = 128, 64
local glowAlpha, burstAlpha = 0.7, 0.9
-- The seal icon emblems: the seal's icon inside each ring. Matches
-- scripts/make_echo_emblems.py: slot centers and the icon's half-size.
local iconSlots = {Circles = {round = true, box = "SquareBox"}, Squares = {round = false, box = "CircleBox"}}
local slotX, slotInner = {-30, 0, 30}, 9.5
-- The active seal's box beside them, in the other shape; its ring art is
-- centered in the same design space. Its outer edge, with outline, is 13.3.
local boxX, boxOuter = -62, 13.3

-- The border art: the large icon fills its inner edge; the Essential icon
-- reaches the end of its outline.
local borderInner, borderOuter = 25 * 26 / 30, 25 + 1.3

-- Bars show the chosen emblem; icons show the segmented border.
local function Art(db)
    if db.displayStyle == "icon" then return db.echoBorder and "Border" or nil
    elseif db.displayStyle == "essential" then return db.echoBorder and "BorderIn" or nil
    elseif db.displayStyle ~= "bar" and db.displayStyle ~= "swing" then return nil end
    for _, choice in ipairs(addon.EchoEmblems) do
        if choice.key == db.echoEmblem then return choice.art end
    end
end

-- The talent that stores Echoes. True only when the client says the player
-- lacks it (another spec or talent build); an unreadable answer keeps the emblem.
addon.EchoTalentID = 1310735
addon.EchoTalentMissing = false

-- Rereads the talent; returns true when the answer changed.
function addon.UpdateEchoTalent()
    local ok, known = false, nil
    if type(IsPlayerSpell) == "function" then ok, known = pcall(IsPlayerSpell, addon.EchoTalentID) end
    local missing = ok and addon.IsReadable(known) and known == false
    if missing == addon.EchoTalentMissing then return false end
    addon.EchoTalentMissing = missing
    return true
end

-- The talent's name for messages, from the client when it can be read.
function addon.EchoTalentName()
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(addon.EchoTalentID)
    if addon.IsReadable(name) and type(name) == "string" and name ~= "" then return name end
    return "Unsealed Wrath"
end

-- Emblem size and its center's offset from the tracker's TOPLEFT, or nil when
-- none shows. From settings only: native aura geometry is secret. Ignores the
-- talent, so settings can still offer the emblem's options.
function addon.EchoArtLayout(db)
    local art = Art(db)
    if not art then return nil end
    if db.displayStyle == "icon" or db.displayStyle == "essential" then
        local size = addon.IconLayoutSize(db)
        local essential = db.displayStyle == "essential"
        local center = (essential and size or 56) / 2
        local iconScale = size / 2 / (essential and borderOuter or borderInner)
        return {art = art, x = center, y = -center, scale = iconScale,
            width = artWidth * iconScale, height = artHeight * iconScale}
    end
    local x, y, barWidth, scale
    if db.displayStyle == "swing" then
        -- Centered on the fill, which starts after the seal icon when shown.
        local width, height = addon.SwingSize(db)
        local left, fillWidth = addon.SwingBarArea(db)
        x, y, barWidth, scale = left + fillWidth / 2, -height / 2, width, height / 30
    else
        x, y, barWidth, scale = 32 + db.barWidth / 2, -15, db.barWidth, 25 / 30
    end
    -- Keep room for the label and countdown.
    scale = math.max(0.2, math.min(scale, 1.6, barWidth * 0.55 / artWidth))
    -- The tallest art reaches 16 above and below its center. The small bar's top
    -- is at -5; the swing bar's border reaches the frame's top.
    if db.echoPosition == "above" then
        y = db.displayStyle == "bar" and -3 + 16 * scale or 2 + 16 * scale
    end
    return {art = art, x = x, y = y, scale = scale, width = artWidth * scale, height = artHeight * scale}
end

-- The emblem as drawn: none without the talent, so other specs see no empty Echoes.
function addon.EchoLayout(db)
    if addon.EchoTalentMissing then return nil end
    return addon.EchoArtLayout(db)
end

-- Top of the thin bar under an icon layout: clear of the border around the large icon.
function addon.IconBarOffset(db)
    return db.displayStyle == "icon" and addon.EchoLayout(db) and -5 or -2
end

-- Whether the emblem is one of the seal icon emblems, which can show the box.
function addon.SealBoxAvailable(db)
    local box = addon.EchoArtLayout(db)
    return box ~= nil and iconSlots[box.art] ~= nil
end

-- The active seal's box beside a seal icon emblem, or nil: the ring art, its
-- center from the tracker's TOPLEFT, its scale, and whether the icon is round.
function addon.SealBoxLayout(db)
    local box = db.echoSealBox == true and addon.EchoLayout(db)
    local slots = box and iconSlots[box.art]
    if not slots then return nil end
    return {art = slots.box, x = box.x + boxX * box.scale, y = box.y, scale = box.scale,
        round = not slots.round, left = box.x + (boxX - boxOuter) * box.scale}
end

-- In the middle of the short bar the emblem takes the place of the seal name.
function addon.EchoReplacesName(db)
    return db.displayStyle == "bar" and db.echoPosition ~= "above" and addon.EchoLayout(db) ~= nil
end

local depths = {Burst = 1, Glow = 2, Icon = 3, Lit = 4}

-- The unlit emblem, above the swing line and below the lit pieces.
local baseLevel = 14
function addon.CreateEchoBase(parent)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetAllPoints(parent)
    holder:SetFrameLevel(parent:GetFrameLevel() + baseLevel)
    local base = holder:CreateTexture(nil, "ARTWORK")
    base:Hide()
    -- The active seal's empty box, beside a seal icon emblem.
    base.sealRing = holder:CreateTexture(nil, "ARTWORK")
    base.sealRing:Hide()
    base.holder = holder
    return base
end

-- Whether the empty emblem hides: chosen, out of combat, and no Echo stored.
-- restricted: auras cannot be read, so an Echo may be stored unseen.
function addon.EchoIdle(db, combat, restricted, echo)
    return db.echoHideEmpty == true and not combat and not restricted and echo == nil
        and addon.EchoLayout(db) ~= nil
end

-- covered: text in the emblem's place, such as the missing-seal text, shows instead.
function addon.StyleEchoBase(base, frame, db, covered)
    local box = not (covered and addon.EchoReplacesName(db)) and addon.EchoLayout(db) or nil
    local sealBox = box and addon.SealBoxLayout(db)
    base:SetShown(box ~= nil)
    base.sealRing:SetShown(sealBox ~= nil)
    if sealBox then
        base.sealRing:SetTexture(folder .. sealBox.art .. "Base")
        base.sealRing:SetSize(artWidth * sealBox.scale, artHeight * sealBox.scale)
        base.sealRing:ClearAllPoints()
        base.sealRing:SetPoint("CENTER", frame, "TOPLEFT", sealBox.x, sealBox.y)
    end
    if not box then return end
    base:SetTexture(folder .. box.art .. "Base")
    base:SetSize(box.width, box.height)
    base:ClearAllPoints()
    base:SetPoint("CENTER", frame, "TOPLEFT", box.x, box.y)
end

-- The active seal's icon inside its box: a frame of ours with a mask for the
-- round box, drawn over the ring, which is baseLevel above parent's own level.
function addon.CreateSealBoxIcon(parent)
    local view = {frame = CreateFrame("Frame", nil, parent)}
    view.frame:SetFrameLevel(parent:GetFrameLevel() + baseLevel + depths.Icon)
    view.icon = view.frame:CreateTexture(nil, "ARTWORK")
    view.icon:SetAllPoints(view.frame)
    view.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    view.mask = view.frame:CreateMaskTexture()
    view.mask:SetTexture(folder .. "IconMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    view.mask:SetAllPoints(view.icon)
    view.frame:Hide()
    return view
end

-- Places the icon over the ring; returns whether it should show.
function addon.StyleSealBoxIcon(view, frame, db)
    local layout = addon.SealBoxLayout(db)
    if layout then
        view.frame:SetSize(2 * slotInner * layout.scale, 2 * slotInner * layout.scale)
        view.frame:ClearAllPoints()
        view.frame:SetPoint("CENTER", frame, "TOPLEFT", layout.x, layout.y)
        if layout.round and not view.masked then view.icon:AddMaskTexture(view.mask)
        elseif view.masked and not layout.round then view.icon:RemoveMaskTexture(view.mask) end
        view.masked = layout.round
    end
    return layout ~= nil
end


-- One texture over the whole art, in a frame placed on stage; an Icon part
-- covers only its slot.
local function CreateArt(parent, stage, level, kind, piece, color)
    local part = {kind = kind, piece = piece, frame = CreateFrame("Frame", nil, parent)}
    part.frame:SetFrameLevel(level + depths[kind])
    part.texture = part.frame:CreateTexture(nil, "ARTWORK")
    part.texture:SetAllPoints(part.frame)
    if kind == "Icon" then
        part.frame:SetSize(2 * slotInner, 2 * slotInner)
        part.frame:SetPoint("CENTER", stage, "CENTER", slotX[piece], 0)
        -- Trim the icon's own border, as Blizzard's buff icons do.
        part.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        part.mask = part.frame:CreateMaskTexture()
        part.mask:SetTexture(folder .. "IconMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        part.mask:SetAllPoints(part.texture)
        return part
    end
    part.frame:SetSize(artWidth, artHeight)
    part.frame:SetPoint("CENTER", stage, "CENTER")
    if kind ~= "Lit" then part.texture:SetBlendMode("ADD") end
    part.texture:SetVertexColor(color[1], color[2], color[3], kind == "Glow" and glowAlpha or 1)
    return part
end

local function DrawArt(part, art)
    if part.kind ~= "Icon" then
        part.texture:SetTexture(folder .. art .. part.kind .. (part.piece or ""))
        return
    end
    -- Circles show the icon through the round mask; squares show it whole.
    local round = iconSlots[art] ~= nil and iconSlots[art].round
    if round and not part.masked then part.texture:AddMaskTexture(part.mask)
    elseif part.masked and not round then part.texture:RemoveMaskTexture(part.mask) end
    part.masked = round
end

-- Places a frame of ours, the art's size at scale 1, over the bar.
local function PlaceStage(stage, root, box)
    stage:SetScale(box.scale)
    stage:ClearAllPoints()
    stage:SetPoint("CENTER", root, "TOPLEFT", box.x / box.scale, box.y / box.scale)
end

-- Pulses everything inside it. Hiding a frame stops its animations.
local function CreatePulser(parent, low, high)
    local pulser = CreateFrame("Frame", nil, parent)
    pulser:SetAllPoints(parent)
    local group = pulser:CreateAnimationGroup()
    group:SetLooping("BOUNCE")
    local fade = group:CreateAnimation("Alpha")
    fade:SetFromAlpha(low or 0.1)
    fade:SetToAlpha(high or burstAlpha)
    fade:SetDuration(0.45)
    return pulser, group
end

-- The Echo's remaining seconds: just right of the emblem and sized with it, or
-- just above an icon's border. The crest's wings reach further than other art.
local function StyleTimer(text, root, db, box)
    local border = box.art == "Border" or box.art == "BorderIn"
    text:ClearAllPoints()
    if border then text:SetPoint("BOTTOM", root, "TOPLEFT", box.x, box.y + borderOuter * box.scale + 2)
    else
        local reach = box.art == "Crest" and 60 or 44
        text:SetPoint("LEFT", root, "TOPLEFT", box.x + reach * box.scale + 3, box.y)
    end
    -- ApplyFont treats the current font as the default, so reset it first.
    text:SetFontObject("GameFontHighlightOutline")
    addon.ApplyFont(text, db, border and 0 or math.max(8, math.floor(12 * box.scale + 0.5)))
end

-- Blizzard shows a bound bar only from minApplications stacks up, with any
-- art on it. The bar's own fill stays invisible. A button has one bar.
local function AddFromStacks(button, anchor, stacks, build)
    local bar = CreateFrame("StatusBar", nil, button)
    bar:SetSize(artWidth, artHeight)
    bar:SetPoint("CENTER", anchor, "CENTER")
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(0, 0, 0, 0)
    bar:EnableMouse(false)
    build(bar)
    button:SetApplicationBar(bar, {minApplications = stacks, maxApplications = stacks + 1})
end

-- Blizzard shows each Echo's slots, with its stack count, so they stay right in
-- combat; Lua never reads them. Each seal's own slots carry its color.
-- Each emblem has its own set, built once at scale 1 inside a frame of ours.
-- Only that frame is ever moved, scaled, shown, or hidden.
local function CreateNativeSet(stage, art)
    local set = {frame = CreateFrame("Frame", nil, stage), parts = {}}
    set.frame:Hide()
    set.frame:SetSize(artWidth, artHeight)
    local function Container(parent)
        local container = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
        container:SetEnabled(false)
        container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
        container:SetPoint("TOPLEFT", set.frame, "TOPLEFT")
        container:SetUnit("player")
        return container
    end
    -- The pulse runs on our own frame, not on Blizzard's buttons.
    local pulser, pulse = CreatePulser(set.frame)
    pulser:SetScript("OnShow", function() pulse:Play() end)
    set.pulser, set.pulse = pulser, pulse
    set.container, set.burst = Container(set.frame), Container(pulser)
    local level = stage:GetFrameLevel() + 20
    local function Add(parent, kind, piece, color)
        local part = CreateArt(parent, set.frame, level, kind, piece, color)
        DrawArt(part, art)
        set.parts[#set.parts + 1] = part
        return part
    end
    local function Slot(container, name, seal, build)
        container:AddAuraSlot(name .. seal.id, "HELPFUL", {
            candidateFilters = {includeSpellIDs = {[seal.id] = true}},
            initializeFrame = function(button)
                button:EnableMouse(false)
                button:SetPoint("TOPLEFT", set.frame, "TOPLEFT")
                button:SetSize(artWidth, artHeight)
                build(button)
            end,
        })
    end
    for _, seal in ipairs(addon.EchoSeals) do
        local function Piece(parent, piece)
            Add(parent, "Glow", piece, seal.color)
            Add(parent, "Lit", piece, seal.color)
            if iconSlots[art] then Add(parent, "Icon", piece, seal.color).texture:SetTexture(seal.icon) end
        end
        Slot(set.container, "EchoTwo", seal, function(button)
            -- Piece one needs no count: it shows with the Echo itself.
            Piece(button, 1)
            AddFromStacks(button, set.frame, 2, function(bar) Piece(bar, 2) end)
        end)
        Slot(set.container, "EchoThree", seal, function(button)
            AddFromStacks(button, set.frame, 3, function(bar) Piece(bar, 3) end)
        end)
        Slot(set.burst, "EchoBurst", seal, function(button)
            AddFromStacks(button, set.frame, 3, function(bar) Add(bar, "Burst", nil, seal.color) end)
        end)
    end
    return set
end

-- One slot per Echo with Blizzard's own countdown, so it is right in combat.
-- In a frame of ours, apart from the emblem sets, so the text is not scaled.
local function CreateNativeTimer(stage, root)
    local timer = {frame = CreateFrame("Frame", nil, stage), texts = {}}
    timer.frame:Hide()
    timer.frame:SetAllPoints(root)
    timer.frame:SetFrameLevel(stage:GetFrameLevel() + 26)
    local container = CreateFrame("AuraContainer", nil, timer.frame, "CustomAuraContainerTemplate")
    timer.container = container
    container:SetEnabled(false)
    container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    container:SetPoint("TOPLEFT", root, "TOPLEFT")
    container:SetUnit("player")
    for _, seal in ipairs(addon.EchoSeals) do
        container:AddAuraSlot("EchoTimer" .. seal.id, "HELPFUL", {
            candidateFilters = {includeSpellIDs = {[seal.id] = true}},
            initializeFrame = function(button)
                button:EnableMouse(false)
                button:SetAllPoints(root)
                local text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightOutline")
                timer.texts[#timer.texts + 1] = text
                addon.BindCountdown(button, text, {}, "down")
            end,
        })
    end
    return timer
end

-- Built the first time it is turned on; a failure only drops the timer.
local function ApplyNativeTimer(echo, db, box)
    local shown = box ~= nil and db.echoTimer == true
    if shown and not echo.timer and not echo.timerFailed then
        local ok, timer = pcall(CreateNativeTimer, echo.stage, echo.root)
        if ok then echo.timer = timer
        else
            echo.timerFailed = true
            echo.message("Echo timer unavailable; the seal tracker is unaffected.")
        end
    end
    local timer = echo.timer
    if not timer then return end
    timer.container:SetEnabled(false)
    if shown then
        for _, text in ipairs(timer.texts) do StyleTimer(text, echo.root, db, box) end
    end
    timer.frame:SetShown(shown)
    timer.container:SetEnabled(shown)
end

function addon.CreateNativeEcho(stage, root, message)
    return {stage = stage, root = root, message = message, sets = {}}
end

function addon.ApplyNativeEcho(echo, db)
    local box = addon.EchoLayout(db)
    -- A set is built the first time its emblem is chosen. Without Echoes the
    -- seal tracker still works, so a failure only drops them.
    if box and not echo.sets[box.art] and not echo.failed then
        local ok, set = pcall(CreateNativeSet, echo.stage, box.art)
        if ok then echo.sets[box.art] = set
        else
            echo.failed = true
            echo.message("Echo emblem unavailable; the seal tracker is unaffected.")
        end
    end
    for art, set in pairs(echo.sets) do
        local shown = box ~= nil and box.art == art
        local pulsing = shown and db.echoPulse == true
        set.container:SetEnabled(false)
        set.burst:SetEnabled(false)
        if shown then PlaceStage(set.frame, echo.root, box) end
        set.frame:SetShown(shown)
        set.pulser:SetShown(pulsing)
        set.container:SetEnabled(shown)
        set.burst:SetEnabled(pulsing)
    end
    ApplyNativeTimer(echo, db, box)
end

-- The screen alert at 3 Echoes: large text on the screen, on any layout. Like
-- the emblem, Blizzard shows it from the stack count, so it is right in combat.
-- Echoes stay stored after a seal change until a hit unleashes them, so each
-- Echo's text sits in a frame of ours, shown only while its seal is active.
-- The message unless the player sets their own (db.echoAlertText).
addon.EchoAlertText = "<SWITCH SEALS!>"
local alertSampleSeconds = 3
local alert = {texts = {}, holders = {}}

local function CreateAlertFrame()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:Hide()
    frame:SetSize(artWidth, artHeight)
    return frame
end

local function CreateAlertPulser(parent)
    local pulser, pulse = CreatePulser(parent, 0.45, 1)
    pulser:SetScript("OnShow", function() pulse:Play() end)
    return pulser
end

local function CreateAlertText(parent, anchor, color)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightHugeOutline")
    text:SetPoint("CENTER", anchor, "CENTER")
    text:SetTextColor(color[1], color[2], color[3])
    return text
end

local alertFontObject = "GameFontHighlightHugeOutline"
local function StyleAlertText(text, db)
    -- ApplyFont treats the current font as the default, so reset it first.
    -- The font is also set outright: this text lives all session, and giving
    -- it the font object it already has may leave an earlier font in place.
    text:SetFontObject(alertFontObject)
    local object = _G[alertFontObject]
    if object and object.GetFont then
        local path, size, flags = object:GetFont()
        if path and size then text:SetFont(path, size, flags or "") end
    end
    addon.ApplyFont(text, db, db.echoAlertSize)
    text:SetText(db.echoAlertText or addon.EchoAlertText)
end

local function PlaceAlert(frame, db)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, db.echoAlertHeight)
end

local function CreateNativeAlert()
    local frame = CreateAlertFrame()
    frame:SetFrameStrata("HIGH")
    local texts, holders = {}, {}
    for _, seal in ipairs(addon.EchoSeals) do
        local holder = CreateFrame("Frame", nil, frame)
        holder:SetAllPoints(frame)
        local container = CreateFrame("AuraContainer", nil, CreateAlertPulser(holder), "CustomAuraContainerTemplate")
        container:SetEnabled(false)
        container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
        container:SetPoint("TOPLEFT", frame, "TOPLEFT")
        container:SetUnit("player")
        holders[#holders + 1] = {seal = seal.seal, frame = holder, container = container}
        container:AddAuraSlot("EchoAlert" .. seal.id, "HELPFUL", {
            candidateFilters = {includeSpellIDs = {[seal.id] = true}},
            initializeFrame = function(button)
                button:EnableMouse(false)
                button:SetAllPoints(frame)
                AddFromStacks(button, frame, addon.EchoMaxStacks, function(bar)
                    texts[#texts + 1] = CreateAlertText(bar, frame, seal.color)
                end)
            end,
        })
    end
    return frame, holders, texts
end

local function GateAlert()
    for _, holder in ipairs(alert.holders) do
        holder.frame:SetShown(alert.seal == nil or alert.seal == holder.seal)
    end
    if addon.DebugEnabled() and alert.db then
        addon.DebugRecord(alert.db, "echo", "alert seal=" .. tostring(alert.seal) .. " frames=" .. #alert.holders)
    end
end

-- Hides the alert for Echoes of any seal but the active one: the seal has
-- already been switched. Only our own frames are shown or hidden, as the tracker's
-- root is in combat. They sit outside the pulse: setting alpha inside it did not
-- hide the text in game. An unknown seal keeps the last known one, as only a seal cast,
-- which is always seen, changes it; until one is known, every Echo alerts.
function addon.UpdateEchoAlertSeal(sealName)
    local group = addon.SealGroupForName(sealName)
    if not group or group.key == alert.seal then return end
    alert.seal = group.key
    GateAlert()
end

-- A few seconds of the alert, above the settings window, after a change to it.
local function ShowAlertSample(db)
    if not alert.sample then
        alert.sample = CreateAlertFrame()
        alert.sample:SetFrameStrata("TOOLTIP")
        alert.sampleText = CreateAlertText(CreateAlertPulser(alert.sample), alert.sample, addon.EchoSeals[1].color)
    end
    StyleAlertText(alert.sampleText, db)
    PlaceAlert(alert.sample, db)
    alert.sample:Show()
    local token = (alert.token or 0) + 1
    alert.token = token
    C_Timer.After(alertSampleSeconds, function()
        if alert.token == token then alert.sample:Hide() end
    end)
end

-- Ends the sample early, when settings close. The real alert has its own frame.
function addon.HideEchoAlertSample()
    if alert.sample then alert.sample:Hide() end
end

-- The fonts the alert's texts and its settings sample really have, for /psc status.
function addon.DescribeEchoAlertFonts()
    local function Font(text)
        if not text then return "not built" end
        local path, size, flags = text:GetFont()
        return tostring(path) .. " " .. tostring(size) .. " " .. tostring(flags)
    end
    local fonts, seen = {}, {}
    for _, text in ipairs(alert.texts) do
        local font = Font(text)
        if not seen[font] then fonts[#fonts + 1], seen[font] = font, true end
    end
    return #fonts > 0 and table.concat(fonts, " / ") or "not built", Font(alert.sampleText)
end

-- settingsOpen: show a sample when the alert's settings change.
function addon.UpdateEchoAlert(db, settingsOpen, message)
    alert.db = db
    local shown = db.echoAlert == true
    local key = tostring(shown) .. ":" .. db.echoAlertSize .. ":" .. db.echoAlertHeight
        .. ":" .. (db.echoAlertText or "")
        -- The Text settings style the alert too.
        .. ":" .. tostring(db.font) .. ":" .. tostring(db.outline) .. ":" .. tostring(db.fontShadow)
    if settingsOpen and alert.key and alert.key ~= key then
        if shown then ShowAlertSample(db)
        else addon.HideEchoAlertSample() end
    end
    alert.key = key
    -- Blizzard's aura frames can only be built or changed out of combat.
    addon.EchoAlertPending = InCombatLockdown ~= nil and InCombatLockdown() == true
    if addon.EchoAlertPending then return end
    if shown and not alert.frame and not alert.failed then
        local ok, frame, holders, texts = pcall(CreateNativeAlert)
        if ok then
            alert.frame, alert.holders, alert.texts = frame, holders, texts
            GateAlert()
        else
            alert.failed = true
            message("Screen alert at 3 Echoes unavailable on this client.")
        end
    end
    if not alert.frame then return end
    for _, holder in ipairs(alert.holders) do holder.container:SetEnabled(false) end
    if shown then
        PlaceAlert(alert.frame, db)
        for _, text in ipairs(alert.texts) do StyleAlertText(text, db) end
    end
    alert.frame:SetShown(shown)
    for _, holder in ipairs(alert.holders) do holder.container:SetEnabled(shown) end
end

-- The fallback tracker and the settings sample: the same art, filled by Lua.
function addon.CreateLegacyEcho(frame, overlay)
    local echo = {frame = frame, base = addon.CreateEchoBase(overlay), parts = {}}
    echo.sealBox = addon.CreateSealBoxIcon(overlay)
    echo.stage = CreateFrame("Frame", nil, overlay)
    echo.stage:SetSize(artWidth, artHeight)
    local pulser
    pulser, echo.pulse = CreatePulser(echo.stage)
    local function Add(parent, kind, piece)
        local part = CreateArt(parent, echo.stage, overlay:GetFrameLevel() + baseLevel, kind, piece, addon.EchoSeals[1].color)
        part.frame:Hide()
        echo.parts[#echo.parts + 1] = part
    end
    for piece = 1, addon.EchoMaxStacks do
        Add(echo.stage, "Glow", piece)
        Add(echo.stage, "Lit", piece)
        Add(echo.stage, "Icon", piece)
    end
    Add(pulser, "Burst")
    local timerFrame = CreateFrame("Frame", nil, overlay)
    timerFrame:SetAllPoints(frame)
    timerFrame:SetFrameLevel(overlay:GetFrameLevel() + baseLevel + depths.Lit + 1)
    echo.timer = timerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightOutline")
    echo.timer:Hide()
    return echo
end

-- idle: the empty emblem hides; the box stays while it holds a seal.
function addon.CoverLegacyEcho(echo, db, covered, idle)
    local shown = addon.EchoLayout(db) ~= nil and not (covered and addon.EchoReplacesName(db))
    echo.idle = idle == true
    echo.base:SetShown(shown and not echo.idle)
    echo.boxShown = shown and addon.SealBoxLayout(db) ~= nil
    echo.base.sealRing:SetShown(echo.boxShown)
end

-- The active seal's icon in its box; sealIcon is nil without a seal.
function addon.ShowLegacySealBox(echo, sealIcon)
    local shown = echo.boxShown == true and echo.boxLaidOut == true and sealIcon ~= nil
    if shown then echo.sealBox.icon:SetTexture(sealIcon) end
    echo.base.sealRing:SetShown(echo.boxShown == true and (shown or not echo.idle))
    echo.sealBox.frame:SetShown(shown)
end

function addon.LayoutLegacyEcho(echo, db)
    addon.StyleEchoBase(echo.base, echo.frame, db)
    echo.boxLaidOut = addon.StyleSealBoxIcon(echo.sealBox, echo.frame, db)
    local box = addon.EchoLayout(db)
    echo.icons = box ~= nil and iconSlots[box.art] ~= nil
    if not box then return end
    PlaceStage(echo.stage, echo.frame, box)
    for _, part in ipairs(echo.parts) do DrawArt(part, box.art) end
    StyleTimer(echo.timer, echo.frame, db, box)
end

-- entry: {id, stacks, and expires or remaining when known} or nil.
function addon.ShowLegacyEcho(echo, entry, db)
    local shown = entry ~= nil and addon.EchoLayout(db) ~= nil
    local pulsing = shown and db.echoPulse and entry.stacks >= addon.EchoMaxStacks
    if pulsing and not echo.pulsing then echo.pulse:Play()
    elseif echo.pulsing and not pulsing then echo.pulse:Stop() end
    echo.pulsing = pulsing
    local remaining = shown and db.echoTimer
        and (entry.remaining or entry.expires and entry.expires - GetTime()) or 0
    echo.timer:SetShown(remaining > 0)
    -- Rounds down, like the time under the game's buff icons.
    if remaining > 0 then echo.timer:SetText(math.floor(remaining)) end
    for _, part in ipairs(echo.parts) do
        if part.kind == "Burst" then part.frame:SetShown(pulsing)
        elseif part.kind == "Icon" then part.frame:SetShown(shown and echo.icons and entry.stacks >= part.piece)
        else part.frame:SetShown(shown and entry.stacks >= part.piece) end
        if shown then
            for _, seal in ipairs(addon.EchoSeals) do
                if seal.id == entry.id then
                    if part.kind == "Icon" then
                        part.texture:SetTexture(seal.icon)
                    else
                        part.texture:SetVertexColor(seal.color[1], seal.color[2], seal.color[3],
                            part.kind == "Glow" and glowAlpha or 1)
                    end
                end
            end
        end
    end
end

-- The first Echo that can be read, or nil.
function addon.FindEcho(query)
    for _, seal in ipairs(addon.EchoSeals) do
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(seal.id)
        if addon.IsReadable(name) and type(name) == "string" then
            local ok, aura = pcall(query, "player", name, "HELPFUL")
            if ok and addon.IsReadable(aura) and type(aura) == "table" then
                local stacks = addon.IsFiniteNumber(aura.applications) and aura.applications or 1
                return {id = seal.id, icon = seal.icon, stacks = math.max(1, math.min(addon.EchoMaxStacks, stacks)),
                    expires = addon.IsFiniteNumber(aura.expirationTime) and aura.expirationTime or nil}
            end
        end
    end
end

-- The settings sample: 0 to 3 stacks, then the next seal's color. Each stack
-- restarts the timer, as a landed hit does.
function addon.SampleEcho(elapsed)
    local step = math.floor(elapsed / 2)
    local stacks = step % (addon.EchoMaxStacks + 1)
    if stacks == 0 then return nil end
    local seal = math.floor(step / (addon.EchoMaxStacks + 1)) % #addon.EchoSeals + 1
    return {id = addon.EchoSeals[seal].id, stacks = stacks, remaining = addon.EchoDuration - elapsed % 2}
end
