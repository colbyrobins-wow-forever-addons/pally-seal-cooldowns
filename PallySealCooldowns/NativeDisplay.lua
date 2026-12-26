local _, addon = ...
local margin = 64
local methods = {}
-- The small bar's Cooldown Manager art, as on the settings preview.
local barAtlas, barBackAtlas = "UI-HUD-CoolDownManager-Bar", "UI-HUD-CoolDownManager-Bar-BG"

local function HasAtlas(name)
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name)
end

local function CreateWidgets(parent)
    local view = {frame = parent}
    -- The Large icon's dark backing, as on the settings preview.
    view.backing = parent:CreateTexture(nil, "BACKGROUND")
    view.backing:SetAllPoints(parent)
    view.backing:SetColorTexture(0.03, 0.03, 0.04, 0.95)
    view.icon = parent:CreateTexture(nil, "ARTWORK")
    view.cooldown = CreateFrame("Cooldown", nil, parent, "CooldownFrameTemplate")
    view.cooldown:SetDrawEdge(false)
    view.cooldown:SetDrawBling(false)
    view.cooldown:SetHideCountdownNumbers(true)
    view.cooldown:SetReverse(true)
    view.bar = CreateFrame("StatusBar", nil, parent)
    view.back = view.bar:CreateTexture(nil, "BACKGROUND")
    view.overlay = CreateFrame("Frame", nil, parent)
    view.overlay:SetAllPoints(parent)
    view.overlay:SetFrameLevel(view.cooldown:GetFrameLevel() + 1)
    -- Seal colors draw each seal's fill at the bar's level and raise the bar
    -- (its pip and text shadow) and the text above it; see StyleSealFills.
    view.barLevel, view.overlayLevel = view.bar:GetFrameLevel(), view.overlay:GetFrameLevel()
    -- BackdropTemplate reads inherited geometry in Lua, which is secret for
    -- native aura descendants. Draw borders from fixed configuration instead.
    view.edges = {}
    for index = 1, 8 do
        view.edges[index] = view.overlay:CreateTexture(nil, "OVERLAY")
    end
    view.border = view.overlay:CreateTexture(nil, "OVERLAY")
    if C_Texture and C_Texture.GetAtlasInfo
        and C_Texture.GetAtlasInfo("UI-HUD-CoolDownManager-IconOverlay") then
        view.border:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
    else
        view.border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    end
    -- Every layout crops the icon with Blizzard's own mask, as the preview does.
    if parent.CreateMaskTexture and C_Texture and C_Texture.GetAtlasInfo
        and C_Texture.GetAtlasInfo("UI-HUD-CoolDownManager-Mask") then
        view.mask = parent:CreateMaskTexture()
        view.mask:SetAllPoints(view.icon)
        view.mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
        view.icon:AddMaskTexture(view.mask)
    end
    view.swing = addon.CreateSwingArt(parent, view.bar)
    view.echoBase = addon.CreateEchoBase(parent)
    view.name = view.overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    -- The swing bar's fixed label. Never bound natively, so its text stays put.
    view.label = view.overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    view.label:SetJustifyH("LEFT")
    view.timer = view.overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightHugeOutline")
    view.status = view.overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    return view
end

-- Icon edge length, fixed for each Apply so every region agrees.
local function IconSize(db)
    return db.displayStyle == "bar" and 30 or addon.IconLayoutSize(db)
end

local function Dimensions(db, iconSize)
    if db.displayStyle == "bar" then return db.barWidth + 32, 30 end
    if db.displayStyle == "swing" then return addon.SwingSize(db) end
    -- The matched style has no padding, so snapped icons sit flush.
    local size = db.displayStyle == "essential" and iconSize or 56
    return size, size
end

local function StyleBorder(view, db, missing, iconSize)
    -- The swing timer bar draws its own frame instead of an icon border.
    local path = db.displayStyle ~= "swing" and addon.MediaPath("border", db.border) or nil
    local size = db.borderSize
    local span = math.max(1, iconSize + 4 - 2 * size)
    local definitions = {
        {"TOPLEFT", 0, -size, size, span},
        {"TOPRIGHT", 0, -size, size, span},
        {"TOPLEFT", size, 0, span, size},
        {"BOTTOMLEFT", size, 0, span, size},
        {"TOPLEFT", 0, 0, size, size},
        {"TOPRIGHT", 0, 0, size, size},
        {"BOTTOMLEFT", 0, 0, size, size},
        {"BOTTOMRIGHT", 0, 0, size, size},
    }
    for index, definition in ipairs(definitions) do
        local texture = view.edges[index]
        texture:ClearAllPoints()
        texture:SetShown(path ~= nil)
        if path then
            local point, x, y, width, height = unpack(definition)
            texture:SetSize(width, height)
            -- The surrounding box is iconSize+4; anchors use configured offsets.
            if point:find("LEFT", 1, true) then x = x - 2 else x = x + 2 end
            if point:find("TOP", 1, true) then y = y + 2 else y = y - 2 end
            texture:SetPoint(point, view.icon, point, x, y)
            if db.border == "solid" then
                texture:SetColorTexture(addon.BorderRGB(db, missing))
            else
                texture:SetTexture(path)
                local left, right = (index - 1 + 0.0625) / 8, (index - 0.0625) / 8
                if index == 3 or index == 4 then
                    texture:SetTexCoord(left, 0.9375, right, 0.9375,
                        left, 0.0625, right, 0.0625)
                else
                    texture:SetTexCoord(left, right, 0.0625, 0.9375)
                end
                texture:SetVertexColor(addon.BorderRGB(db, missing))
            end
        end
    end
end

local function FillTexture(db)
    return (db.displayStyle == "swing" and addon.SwingFill(db))
        or addon.MediaPath("statusbar", db.statusbar)
        or (db.displayStyle == "bar" and HasAtlas(barAtlas) and barAtlas)
        or "Interface\\TargetingFrame\\UI-StatusBar"
end

-- The bar's background: on the small bar, Blizzard's art with its metal outline,
-- which reaches past the bar; elsewhere a plain dark fill.
local function StyleBarBack(view, db, missing)
    local back = view.back
    back:ClearAllPoints()
    if db.displayStyle == "bar" and HasAtlas(barBackAtlas) then
        back:SetAtlas(barBackAtlas)
        back:SetPoint("TOPLEFT", view.bar, "TOPLEFT", -2, 2)
        back:SetPoint("BOTTOMRIGHT", view.bar, "BOTTOMRIGHT", 4, -7)
        back:SetVertexColor(1, missing and 0.45 or 1, missing and 0.35 or 1)
    else
        back:SetAllPoints(view.bar)
        back:SetColorTexture(0.06, 0.07, 0.09, 0.95)
        back:SetVertexColor(1, 1, 1)
    end
end

-- colored: each seal's own fill shows in place of this bar's; see StyleSealFills.
local function Style(view, db, missing, iconSize, colored)
    local width, height = Dimensions(db, iconSize)
    view.frame:SetSize(width, height)
    for _, region in ipairs({view.icon, view.cooldown, view.bar, view.name, view.timer, view.status}) do
        region:ClearAllPoints()
    end
    local swing = db.displayStyle == "swing"
    -- Alpha, not Hide: the native button still drives the bound icon and swipe.
    view.icon:SetAlpha(swing and not addon.SwingIconShown(db) and 0 or 1)
    -- The swing bar's icon is trimmed of its edge, like the seal box's.
    if swing then view.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else view.icon:SetTexCoord(0, 1, 0, 1) end
    view.cooldown:SetAlpha(swing and 0 or 1)
    view.back:SetAlpha(swing and 0 or 1)
    view.backing:SetShown(db.displayStyle == "icon")
    view.name:SetFontObject((swing or db.displayStyle == "bar") and "GameFontHighlightSmall"
        or "GameFontNormalSmall")
    if swing then addon.MatchSwingFont(view.name, "label") end
    if swing or db.displayStyle == "bar" then view.name:SetTextColor(1, 1, 1)
    else view.name:SetTextColor(1, 0.82, 0.5) end
    view.name:SetWordWrap(not swing)
    -- ApplyFont treats the current font as the game default, so reset every
    -- styled text first; otherwise a previous font, outline, or size sticks.
    view.label:SetFontObject("GameFontHighlightSmall")
    addon.MatchSwingFont(view.label, "label")
    view.status:SetFontObject("GameFontNormalSmall")
    if swing then
        -- Blizzard_SwingTimer geometry: bar inset 5/4, labels 10 px inside it.
        local insetX, insetY = addon.SwingInsetX, addon.SwingInsetY
        local barLeft, barWidth, barHeight = addon.SwingBarArea(db)
        view.icon:SetSize(barHeight, barHeight)
        view.icon:SetPoint("LEFT", view.frame, "LEFT", insetX, 0)
        view.bar:SetSize(barWidth, barHeight)
        view.bar:SetPoint("TOPLEFT", view.frame, "TOPLEFT", barLeft, -insetY)
        view.name:SetPoint("LEFT", view.bar, "LEFT", 10, 0)
        view.name:SetWidth(addon.SwingLabelWidth(db))
        view.name:SetJustifyH("LEFT")
        view.timer:SetFontObject("GameFontHighlightSmall")
        addon.MatchSwingFont(view.timer, "timer")
        view.timer:SetPoint("RIGHT", view.bar, "RIGHT", -10, 0)
        view.status:SetPoint("TOPLEFT", view.frame, "BOTTOMLEFT", 6, -5)
        view.status:SetJustifyH("LEFT")
    elseif db.displayStyle == "bar" then
        view.icon:SetSize(30, 30)
        view.icon:SetPoint("LEFT", view.frame, "LEFT")
        view.bar:SetSize(db.barWidth, 19)
        view.bar:SetPoint("LEFT", view.icon, "RIGHT", 2, 0)
        view.name:SetPoint("LEFT", view.bar, "LEFT", 5, 0)
        view.name:SetWidth(db.barWidth - 50)
        view.name:SetJustifyH("LEFT")
        view.timer:SetFontObject("GameFontHighlightOutline")
        view.timer:SetPoint("RIGHT", view.bar, "RIGHT", -5, 0)
        view.status:SetPoint("TOPLEFT", view.bar, "BOTTOMLEFT", 5, -7)
        view.status:SetJustifyH("LEFT")
    else
        view.icon:SetSize(iconSize, iconSize)
        view.icon:SetPoint("CENTER", view.frame, "CENTER")
        view.bar:SetSize(width, 2)
        view.bar:SetPoint("TOPLEFT", view.frame, "BOTTOMLEFT", 0, addon.IconBarOffset(db))
        view.name:SetPoint("TOP", view.frame, "BOTTOM", 0, -8)
        view.name:SetWidth(180)
        view.name:SetJustifyH("CENTER")
        view.timer:SetFontObject("GameFontHighlightHugeOutline")
        view.timer:SetPoint("CENTER", view.frame, "CENTER")
        view.status:SetPoint("TOP", view.name, "BOTTOM", 0, -3)
        view.status:SetJustifyH("CENTER")
    end
    view.cooldown:SetAllPoints(view.icon)
    -- Alpha, not Hide: the native button drives the bound bar's updates.
    view.bar:SetAlpha((db.displayStyle == "bar" or swing or addon.ShowsPart(db, "showIconBar")) and 1 or 0)
    addon.StyleCooldownSwipe(view.cooldown, db)
    local essential = db.displayStyle == "essential"
    StyleBarBack(view, db, missing)
    view.bar:SetStatusBarTexture(FillTexture(db))
    local red, green, blue = addon.ActiveBarRGB(db)
    view.bar:SetStatusBarColor(red, green, blue, colored and not missing and 0 or 1)
    view.bar:SetFrameLevel(view.barLevel + (colored and 1 or 0))
    view.overlay:SetFrameLevel(colored and view.barLevel + 2 or view.overlayLevel)
    -- Missing-seal text also needs its own toggle; active text ignores it.
    local missingText = not missing or db.showMissingText ~= false
    local named = addon.SwingNamesSeal(db, missing)
    view.name:SetShown(named or addon.ShowsPart(db, "showSealName") and missingText and not swing
        and (missing or not addon.EchoReplacesName(db)))
    view.label:ClearAllPoints()
    view.label:SetPoint("LEFT", view.bar, "LEFT", 10, 0)
    view.label:SetText(addon.SwingLabel)
    -- A fixed title like Blizzard's "Main Hand": seal-name and missing-text
    -- options do not hide it. The seal's name can replace it.
    view.label:SetShown(swing and not named)
    addon.ApplyFont(view.label, db, db.nameSize)
    view.status:SetShown(addon.ShowsPart(db, "showStatusText") and missingText)
    addon.ApplyFont(view.name, db, db.nameSize)
    addon.ApplyFont(view.timer, db, db.timerSize)
    addon.ApplyFont(view.status, db, 0)
    view.border:ClearAllPoints()
    -- Blizzard's Essential icon draws its swipe over the overlay art.
    view.border:SetParent(essential and view.frame or view.overlay)
    local outsetX, outsetY = addon.IconOverlayOutsets(db, iconSize)
    view.border:SetPoint("TOPLEFT", view.icon, "TOPLEFT", -outsetX, outsetY)
    view.border:SetPoint("BOTTOMRIGHT", view.icon, "BOTTOMRIGHT", outsetX, -outsetY)
    view.border:SetShown(db.border == "default" and not swing)
    view.border:SetVertexColor(addon.BorderRGB(db, missing))
    StyleBorder(view, db, missing, iconSize)
    addon.StyleSwingArt(view.swing, view.frame, view.bar, db, missing)
    addon.StyleEchoBase(view.echoBase, view.frame, db,
        missing and addon.ShowsPart(db, "showSealName") and missingText)
    if missing then
        view.icon:SetTexture(addon.MissingIconPath(db))
        view.icon:SetDesaturated(true)
        view.name:SetText("No active seal")
        view.timer:SetText(addon.MissingSymbol(db))
        view.status:SetText("CAST A SEAL")
        view.timer:SetTextColor(addon.MissingSymbolRGB(db))
        view.status:SetTextColor(addon.WarningRGB(db))
        view.bar:SetMinMaxValues(0, 1)
        view.bar:SetValue(0)
        view.cooldown:Hide()
    end
end

-- Plain countdown numbers: the native default appends a unit ("12s").
-- Whole seconds round up like the game's countdown; a minute or more is M:SS.
-- The swing timer bar shows tenths ("12.3"), like the swing timer. The Echo
-- timer rounds down, like the time under the game's buff icons.
-- key: "whole", "tenths", or "down".
local countdownFormatters = {}
local function CountdownFormatter(key)
    if countdownFormatters[key] ~= nil then return countdownFormatters[key] or nil end
    countdownFormatters[key] = false
    if not (C_StringUtil and C_StringUtil.CreateNumericRuleFormatter
        and Enum and Enum.NumericRuleFormatRounding) then return nil end
    local rounding = Enum.NumericRuleFormatRounding[key == "down" and "Down" or "Up"]
    local ok, formatter = pcall(function()
        local created = C_StringUtil.CreateNumericRuleFormatter()
        created:SetBreakpoints({
            key == "tenths" and {threshold = 0, format = "%.1f"}
                or {threshold = 0, format = "%d", step = 1, rounding = rounding},
            {threshold = 60, format = "%d:%02d", step = 1, rounding = rounding,
                components = {{div = 60}, {mod = 60}}},
        })
        return created
    end)
    if ok and formatter then countdownFormatters[key] = formatter end
    return countdownFormatters[key] or nil
end

-- Binds a plain countdown; keeps the native one if a client rejects the formatter.
function addon.BindCountdown(button, text, options, key)
    options.textFormatter = CountdownFormatter(key)
    if not (options.textFormatter and pcall(button.SetDurationText, button, text, options)) then
        options.textFormatter = nil
        button:SetDurationText(text, options)
    end
end

local function BindDurationText(button, view, db)
    local options = {}
    local statusOptions
    if C_CurveUtil and CreateColor and Enum and Enum.LuaCurveType
        and Enum.DurationTextBindingProperty then
        local remaining = Enum.DurationTextBindingProperty.RemainingDuration
        local red, green, blue = addon.WarningRGB(db)
        local countdown = C_CurveUtil.CreateColorCurve()
        countdown:SetType(Enum.LuaCurveType.Step)
        countdown:AddPoint(0, CreateColor(red, green, blue, 1))
        countdown:AddPoint(db.threshold + 0.001,
            CreateColor(1, 1, 1, db.counterMode == "refresh" and 0 or 1))
        options.textColor = {curve = countdown, property = remaining}
        local warning = C_CurveUtil.CreateColorCurve()
        warning:SetType(Enum.LuaCurveType.Step)
        warning:AddPoint(0, CreateColor(red, green, blue, 1))
        warning:AddPoint(db.threshold + 0.001, CreateColor(red, green, blue, 0))
        statusOptions = {textFormat = {formatString = "REFRESH SEAL", components = {}},
            textColor = {curve = warning, property = remaining}}
    end
    addon.BindCountdown(button, view.timer, options, db.displayStyle == "swing" and "tenths" or "whole")
    -- A separate slot supplies status text because a button has one duration binding.
    return statusOptions
end

-- One slot per seal, each with a fill in that seal's color. Blizzard shows
-- only the active seal's, so the color is right in combat, when the seal's
-- name is secret. A container of its own, built the first time it is needed.
local function CreateSealFills(stage, root)
    local fills = {container = CreateFrame("AuraContainer", nil, stage, "CustomAuraContainerTemplate")}
    local container = fills.container
    container:SetEnabled(false)
    container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
    container:SetPoint("TOPLEFT", root, "TOPLEFT")
    container:SetUnit("player")
    for _, seal in ipairs(addon.SealGroups) do
        container:AddAuraSlot("SealFill" .. seal.key, "HELPFUL", {
            candidateFilters = addon.NativeSealFilters(seal),
            initializeFrame = function(button)
                button:EnableMouse(false)
                button:SetAllPoints(root)
                local bar = CreateFrame("StatusBar", nil, button)
                bar:EnableMouse(false)
                fills[#fills + 1] = {seal = seal, button = button, bar = bar}
            end,
        })
    end
    return fills
end

function addon.CreateNativeDisplay(root, db, message)
    if not CustomAuraContainerAuraProcessingPolicy or not AuraContainerSortMethod
        or not AuraContainerSortDirection then return nil end
    if InCombatLockdown and InCombatLockdown() then return nil end
    local native = setmetatable({root = root, message = message}, {__index = methods})
    local ok, problem = pcall(function()
        native.stage = CreateFrame("Frame", nil, root)
        native.stage:SetAllPoints(root)
        native.container = CreateFrame("AuraContainer", nil, native.stage, "CustomAuraContainerTemplate")
        native.container:SetEnabled(false)
        native.container:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
        native.container:SetPoint("TOPLEFT", root, "TOPLEFT")
        native.container:SetUnit("player")
        native.container:AddAuraSlot("Seal", "HELPFUL", {
            candidateFilters = addon.NativeSealFilters(),
            initializeFrame = function(button)
                native.button, native.present = button, CreateWidgets(button)
                button:EnableMouse(false)
                button:SetPoint("TOPLEFT", root, "TOPLEFT")
            end,
        })
        -- The active seal's icon in its box beside a seal icon emblem; Blizzard
        -- binds the icon, so it stays right in combat.
        native.container:AddAuraSlot("SealBox", "HELPFUL", {
            candidateFilters = addon.NativeSealFilters(),
            initializeFrame = function(button)
                button:EnableMouse(false)
                button:SetAllPoints(root)
                native.sealBox = addon.CreateSealBoxIcon(button)
                button:SetIcon(native.sealBox.icon)
                native:StyleSealBox()
            end,
        })
        native.container:AddAuraSlot("Warning", "HELPFUL", {
            candidateFilters = addon.NativeSealFilters(),
            initializeFrame = function(button)
                native.warningButton = button
                button:EnableMouse(false)
                button:SetAllPoints(root)
                native.warningText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            end,
        })
        native.presence = CreateFrame("AuraContainer", nil, native.stage, "CustomAuraContainerTemplate")
        native.presence:SetEnabled(false)
        native.presence:SetAuraProcessingPolicy(CustomAuraContainerAuraProcessingPolicy.None)
        native.presence:SetPoint("TOPLEFT", root, "TOPLEFT", -margin, 0)
        native.presence:SetUnit("player")
        native.presence:AddAuraGroup("Presence", "HELPFUL", {
            candidateFilters = addon.NativeSealFilters(), maxFrameCount = 1,
            layout = {elementWidth = 56 + 1 + 2 * margin, elementHeight = 56},
            initializeFrame = function(button)
                button:SetSize(56 + 1 + 2 * margin, 56)
                button:SetAlpha(0)
                button:EnableMouse(false)
            end,
        })
        native.clip = CreateFrame("Frame", nil, native.stage, "DisableUntrustedLayoutScriptsTemplate")
        native.clip:SetClipsChildren(true)
        -- Open above the tracker too: the icon border, alert glow, and an emblem
        -- above the bar all reach past its top. Only the width shuts the clip.
        native.clip:SetPoint("TOPLEFT", native.presence, "TOPRIGHT", -1, margin)
        native.clip:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", margin, -55)
        local missingFrame = CreateFrame("Frame", nil, native.clip, "DisableUntrustedLayoutScriptsTemplate")
        missingFrame:SetPoint("TOPLEFT", root, "TOPLEFT")
        native.missing = CreateWidgets(missingFrame)
        local glow = native.missing.overlay:CreateTexture(nil, "OVERLAY")
        glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        glow:SetBlendMode("ADD")
        glow:SetVertexColor(1, 0.65, 0.1)
        glow:SetPoint("TOPLEFT", native.missing.icon, "TOPLEFT", -20, 20)
        glow:SetPoint("BOTTOMRIGHT", native.missing.icon, "BOTTOMRIGHT", 20, -20)
        glow:Hide()
        native.glow = glow
        native.pulse = glow:CreateAnimationGroup()
        native.pulse:SetLooping("BOUNCE")
        local alpha = native.pulse:CreateAnimation("Alpha")
        alpha:SetFromAlpha(0.35)
        alpha:SetToAlpha(1)
        alpha:SetDuration(0.45)
        native.bounce = missingFrame:CreateAnimationGroup()
        native.bounce:SetLooping("BOUNCE")
        local lift = native.bounce:CreateAnimation("Translation")
        lift:SetOffset(0, 8)
        lift:SetDuration(0.3)
        -- In combat nothing inside Blizzard's seal button may be changed, so the
        -- line is ours. This clip is open only while a seal is present.
        native.presentClip = CreateFrame("Frame", nil, native.stage, "DisableUntrustedLayoutScriptsTemplate")
        native.presentClip:SetClipsChildren(true)
        native.presentClip:SetPoint("TOPLEFT", native.presence, "TOPLEFT")
        native.presentClip:SetPoint("BOTTOMRIGHT", native.presence, "BOTTOMRIGHT", -1, 0)
        -- The unlit emblem while a seal is present, for hiding it out of combat:
        -- the one inside Blizzard's button could not be brought back in combat.
        -- Open around the tracker too, for an emblem above the bar.
        native.echoClip = CreateFrame("Frame", nil, native.stage, "DisableUntrustedLayoutScriptsTemplate")
        native.echoClip:SetClipsChildren(true)
        native.echoClip:SetPoint("TOPLEFT", native.presence, "TOPLEFT", 0, margin)
        native.echoClip:SetPoint("BOTTOMRIGHT", native.presence, "BOTTOMRIGHT", -1, -margin)
        native.echoClip:SetFrameLevel(native.button:GetFrameLevel())
        native.echoBase = addon.CreateEchoBase(native.echoClip)
        native.swingLine = addon.CreateSwingLine(native.stage, native.stage:GetFrameLevel() + 10)
        native.echo = addon.CreateNativeEcho(native.stage, root, message)
        native:Apply(db)
        native.container:SetEnabled(true)
        native.presence:SetEnabled(true)
    end)
    if not ok then
        if native.container then pcall(native.container.SetEnabled, native.container, false) end
        if native.presence then pcall(native.presence.SetEnabled, native.presence, false) end
        if native.stage then native.stage:Hide() end
        message("Native display unavailable; using estimated tracker. "
            .. (addon.IsReadable(problem) and type(problem) == "string" and problem or "Initialization failed."))
        return nil
    end
    return native
end

-- Define Apply on the native object before initialization invokes it.
-- Our frame inside Blizzard's button, so only its own geometry is set.
function methods:StyleSealBox()
    if not self.sealBox or not self.db then return end
    self.sealBox.frame:SetShown(addon.StyleSealBoxIcon(self.sealBox, self.root, self.db))
end

-- Whether each seal's colored fill shows, building them the first time.
-- Without them the bar keeps its own color, so a failure only drops them.
function methods:SealFillsShown(db)
    if not addon.SealColorsShown(db) then return false end
    if not self.fills and not self.fillsFailed then
        local ok, fills = pcall(CreateSealFills, self.stage, self.root)
        if ok then self.fills = fills
        else
            self.fillsFailed = true
            self.message("Seal colors unavailable; the swing bar keeps its own color.")
        end
    end
    return self.fills ~= nil
end

-- Each seal's colored fill over the swing bar, bound like the bar.
function methods:StyleSealFills(db, barOptions, shown)
    local fills = self.fills
    if not fills then return end
    fills.container:SetEnabled(false)
    if shown then
        local left, width, height = addon.SwingBarArea(db)
        for _, fill in ipairs(fills) do
            local bar = fill.bar
            bar:SetFrameLevel(self.present.barLevel)
            bar:SetSize(width, height)
            bar:ClearAllPoints()
            bar:SetPoint("TOPLEFT", self.root, "TOPLEFT", left, -addon.SwingInsetY)
            bar:SetStatusBarTexture(FillTexture(db))
            addon.ColorSealFill(bar, db, fill.seal)
            fill.button:SetDurationBar(bar, barOptions)
        end
    end
    -- Disabling alone leaves a fill already on screen, frozen; like the Echo
    -- sets, the container is hidden too.
    fills.container:SetShown(shown)
    fills.container:SetEnabled(shown)
end

-- With the option on, our own unlit emblem replaces the one in Blizzard's
-- button. The active seal's ring stays in the button, so it shows with a seal.
function methods:StyleEchoBases(db)
    addon.StyleEchoBase(self.echoBase, self.root, db)
    self.echoBase.sealRing:Hide()
    if db.echoHideEmpty then self.present.echoBase:Hide()
    else self.echoBase:Hide() end
end

-- Hides or shows the empty emblem. Both holders are ours, so this works in combat.
function methods:UpdateEchoIdle(idle)
    if self.echoIdle == idle then return end
    self.echoIdle = idle
    self.echoBase.holder:SetShown(not idle)
    self.missing.echoBase.holder:SetShown(not idle)
end

function methods:Apply(db)
    if InCombatLockdown and InCombatLockdown() then return false end
    self.db = db
    self.container:SetEnabled(false)
    self.presence:SetEnabled(false)
    local iconSize = IconSize(db)
    local width, height = Dimensions(db, iconSize)
    local colored = self:SealFillsShown(db)
    Style(self.present, db, false, iconSize, colored)
    Style(self.missing, db, true, iconSize, colored)
    self:StyleEchoBases(db)
    self.button:SetIcon(self.present.icon)
    self.button:SetDurationCooldown(self.present.cooldown)
    local barOptions = {}
    if db.barCountdown and Enum and Enum.StatusBarTimerDirection then
        barOptions.direction = Enum.StatusBarTimerDirection.RemainingTime
    end
    self.button:SetDurationBar(self.present.bar, barOptions)
    self:StyleSealFills(db, barOptions, colored)
    -- The swing timer bar shows its own fixed label unless the seal's name replaces it.
    if addon.SwingNamesSeal(db) or addon.ShowsPart(db, "showSealName") and db.displayStyle ~= "swing"
        and not addon.EchoReplacesName(db) then self.button:SetSpellName(self.present.name)
    else self.button:ClearSpellName() end
    local warningOptions = BindDurationText(self.button, self.present, db)
    self.present.status:Hide()
    self.warningText:ClearAllPoints()
    if db.displayStyle == "bar" then
        self.warningText:SetPoint("TOPLEFT", self.root, "BOTTOMLEFT", 37, -7)
    elseif db.displayStyle == "swing" then
        self.warningText:SetPoint("TOPLEFT", self.root, "BOTTOMLEFT", 6, -5)
    else
        self.warningText:SetPoint("TOP", self.root, "BOTTOM", 0, -25)
    end
    self.warningText:SetFontObject("GameFontNormalSmall")
    addon.ApplyFont(self.warningText, db, 0)
    self.warningButton:ClearDurationText()
    if warningOptions and addon.ShowsPart(db, "showStatusText") then
        self.warningButton:SetDurationText(self.warningText, warningOptions)
        self.warningText:Show()
    else self.warningText:Hide() end
    self.presence:SetAuraGroupLayout("Presence", {
        elementWidth = width + 1 + 2 * margin, elementHeight = height,
    })
    -- Hiding the missing clip's contents leaves nothing on screen without a
    -- seal; the native presence gate still decides when they would appear.
    self.missing.frame:SetAlpha(db.hideWhenMissing and 0 or 1)
    -- The clip disables untrusted layout scripts, and the client may refuse to
    -- parent the line into it again ("would inherit forbidden aspects"), so it
    -- moves only on a change, and a refusal leaves it where it was.
    local lineParent = db.hideWhenMissing and self.presentClip or self.stage
    if self.swingLine:GetParent() ~= lineParent then
        pcall(self.swingLine.SetParent, self.swingLine, lineParent)
    end
    self.swingLine:SetFrameLevel(self.stage:GetFrameLevel() + 10)
    addon.StyleSwingLine(self.swingLine, self.root, db)
    -- The glow surrounds the whole swing bar. A shown seal icon sits inside
    -- the bar's frame, so the bar's glow covers it; it gets none of its own.
    local swing = db.displayStyle == "swing"
    local glowTarget, glowOut = swing and self.missing.frame or self.missing.icon, swing and 12 or 20
    self.glow:ClearAllPoints()
    self.glow:SetPoint("TOPLEFT", glowTarget, "TOPLEFT", -glowOut, glowOut)
    self.glow:SetPoint("BOTTOMRIGHT", glowTarget, "BOTTOMRIGHT", glowOut, -glowOut)
    -- Restart the combat alert with the chosen parts on the next update.
    self.alertGlow, self.alertBounce = addon.MissingAlertParts(db)
    self.glow:Hide()
    self.pulse:Stop()
    self.bounce:Stop()
    self.combat = nil
    self.container:SetEnabled(true)
    self.presence:SetEnabled(true)
    if self.echo then addon.ApplyNativeEcho(self.echo, db) end
    self:StyleSealBox()
    return true
end

-- Hides the native widgets while the settings sample is drawn in their place.
function methods:SetPreview(previewing)
    self.stage:SetAlpha(previewing and 0 or 1)
end

function methods:UpdateCombat(combat)
    if self.combat == combat then return end
    self.combat = combat
    if combat then
        -- Animation lives in the native missing clip. Its pixels remain clipped
        -- while a seal exists; Lua never reads whether the missing clip is visible.
        if self.alertGlow then
            self.glow:Show()
            self.pulse:Play()
        end
        if self.alertBounce then self.bounce:Play() end
    else
        self.glow:Hide()
        self.pulse:Stop()
        self.bounce:Stop()
    end
end
