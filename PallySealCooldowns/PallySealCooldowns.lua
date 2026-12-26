local addonName, addon = ...
local frame = CreateFrame("Frame", "PallySealCooldownsFrame", UIParent)
frame:Hide()
local db, activeAura, warnedKey
local sealNames = {}
local sealSpellIDs = {}
-- Base spell IDs resolve localized names; all ranks share those names.
local sealIDs = {20154, 21084, 20375, 20164, 20165, 20166, 21082, 20163}
local elapsedTotal = 0
local pollElapsed = 0
local accessRestricted = false
local combatLookupUncertain = false
local inCombat = false
local missingAlertPlaying = false
local missingSoundPlayed = false
local ApplyLayout
local nativeDisplay
local pendingNativeSettings = false
local nativeAttempted = false
local HideLegacyDisplay
local snapped = false
local worldEntered = false
local snapWarned = false
local appliedIconSize
-- previewWanted: a settings view is open. previewing: the sample seal is shown.
local previewWanted, previewing, previewStart, previewSwipe = false, false, 0, nil
-- The sample plays the combat alert only after the alert setting changes,
-- since its glow covers the border being styled.
local previewAlertKey, previewAlertUntil = nil, 0

local function Message(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd36aPally Seals:|r " .. text)
end

local function BuildSealNames()
    wipe(sealNames)
    wipe(sealSpellIDs)
    for _, spellID in ipairs(sealIDs) do
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID)
        if addon.IsReadable(name) and type(name) == "string" then
            sealNames[name], sealSpellIDs[spellID] = true, true
        end
    end
end

local function ApplyPosition()
    -- Sounds only, so they follow the settings even while the layout waits for combat to end.
    addon.UpdateEchoSounds(db)
    addon.UpdateEchoAlert(db, previewWanted, Message)
    if nativeDisplay and InCombatLockdown and InCombatLockdown() then
        pendingNativeSettings = true
        return
    end
    frame:ClearAllPoints()
    frame:SetScale(db.scale)
    snapped = addon.SnapToCooldownViewer(frame, db)
    -- db.x and db.y are in UIParent units; SetPoint offsets are in the frame's
    -- own scaled units, so divide by the scale or the frame lands off its drop.
    if not snapped then frame:SetPoint("CENTER", UIParent, "CENTER", db.x / db.scale, db.y / db.scale) end
    -- Blizzard's viewer may load after this addon; only report once the world is up.
    -- Only the Essential Cooldowns icon snaps, so only it can miss the bar.
    if db.displayStyle == "essential" and not snapped and worldEntered and not snapWarned then
        snapWarned = true
        Message("Essential Cooldowns bar not found; using the saved position. "
            .. "Enable the Cooldown Manager in Options to snap.")
    end
    if snapped then snapWarned = false end
    -- Blizzard's Cooldown Manager layout draws nothing. Alpha, not Hide: the
    -- frame's OnUpdate keeps polling the auras that drive the sound alerts.
    local alertsOnly = addon.AlertsOnly(db)
    frame:SetAlpha(alertsOnly and 0 or 1)
    frame:EnableMouse(not db.locked and not snapped and not alertsOnly)
    appliedIconSize = db.displayStyle == "essential" and addon.IconLayoutSize(db) or nil
    if ApplyLayout then ApplyLayout() end
    if nativeDisplay then
        nativeDisplay:Apply(db)
        if not previewing then HideLegacyDisplay() end
        pendingNativeSettings = false
    end
end

frame:SetSize(56, 56)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:RegisterForDrag("LeftButton")
local background = frame:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetColorTexture(0.03, 0.03, 0.04, 0.95)
local icon = frame:CreateTexture(nil, "ARTWORK")
icon:SetPoint("TOPLEFT", 2, -2)
icon:SetPoint("BOTTOMRIGHT", -2, 2)

local function HasAtlas(name)
    return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name)
end

if HasAtlas("UI-HUD-CoolDownManager-Mask") and frame.CreateMaskTexture then
    local mask = frame:CreateMaskTexture()
    mask:SetAllPoints(icon)
    mask:SetAtlas("UI-HUD-CoolDownManager-Mask")
    icon:AddMaskTexture(mask)
end

-- Keep text and border above the child cooldown swipe.
local overlay = CreateFrame("Frame", nil, frame)
overlay:SetAllPoints()
overlay:SetFrameLevel(10)
local border = overlay:CreateTexture(nil, "OVERLAY")
local customBorder = CreateFrame("Frame", nil, overlay, "BackdropTemplate")
-- Around the icon, as on the native display.
customBorder:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
customBorder:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
customBorder:EnableMouse(false)
if HasAtlas("UI-HUD-CoolDownManager-IconOverlay") then
    border:SetAtlas("UI-HUD-CoolDownManager-IconOverlay")
    border:SetPoint("TOPLEFT", -9, 8)
    border:SetPoint("BOTTOMRIGHT", 9, -8)
else
    border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    border:SetPoint("TOPLEFT", -9, 9)
    border:SetPoint("BOTTOMRIGHT", 9, -9)
end
local title = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
title:SetPoint("TOP", frame, "BOTTOM", 0, -8)
title:SetWidth(180)
title:SetJustifyH("CENTER")
title:SetShadowOffset(1, -1)
local status = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOP", title, "BOTTOM", 0, -3)
status:SetWidth(180)
status:SetJustifyH("CENTER")
status:SetShadowOffset(1, -1)
local timer = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightHugeOutline")
timer:SetPoint("CENTER", frame, "CENTER", 0, 0)
local bar = CreateFrame("StatusBar", nil, frame)
bar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -2)
bar:SetSize(56, 2)
bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
local barBackground = bar:CreateTexture(nil, "BACKGROUND")
local nativeBar = HasAtlas("UI-HUD-CoolDownManager-Bar")
local nativeBarBackground = HasAtlas("UI-HUD-CoolDownManager-Bar-BG")
local cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
cooldown:SetAllPoints(icon)
cooldown:SetFrameLevel(5)
cooldown:SetDrawEdge(false)
cooldown:SetHideCountdownNumbers(true)

local swingArt = addon.CreateSwingArt(frame, bar)
local legacyEcho = addon.CreateLegacyEcho(frame, overlay)
local swingLine = addon.CreateSwingLine(overlay, overlay:GetFrameLevel() + 8)

local glow = overlay:CreateTexture(nil, "OVERLAY")
glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
glow:SetBlendMode("ADD")
glow:SetVertexColor(1, 0.65, 0.1)
glow:SetPoint("TOPLEFT", -22, 22)
glow:SetPoint("BOTTOMRIGHT", 22, -22)
glow:Hide()
local pulse = glow:CreateAnimationGroup()
pulse:SetLooping("BOUNCE")
local fade = pulse:CreateAnimation("Alpha")
fade:SetFromAlpha(0.35)
fade:SetToAlpha(1)
fade:SetDuration(0.45)
fade:SetSmoothing("IN_OUT")
-- Animation offsets do not change the frame's saved anchor or position.
local bounce = frame:CreateAnimationGroup()
bounce:SetLooping("BOUNCE")
local lift = bounce:CreateAnimation("Translation")
lift:SetOffset(0, 8)
lift:SetDuration(0.3)
lift:SetSmoothing("IN_OUT")

ApplyLayout = function()
    icon:ClearAllPoints()
    title:ClearAllPoints()
    timer:ClearAllPoints()
    status:ClearAllPoints()
    bar:ClearAllPoints()
    barBackground:ClearAllPoints()
    if db.displayStyle == "bar" and nativeBarBackground then
        barBackground:SetAtlas("UI-HUD-CoolDownManager-Bar-BG")
        barBackground:SetPoint("TOPLEFT", bar, "TOPLEFT", -2, 2)
        barBackground:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 4, -7)
    else
        barBackground:SetColorTexture(0.06, 0.07, 0.09, 0.95)
        barBackground:SetAllPoints(bar)
    end
    border:ClearAllPoints()
    glow:ClearAllPoints()
    -- Blizzard's Essential icon draws its swipe over the overlay art.
    border:SetParent(db.displayStyle == "essential" and frame or overlay)
    addon.StyleCooldownSwipe(cooldown, db)
    border:SetPoint("TOPLEFT", icon, "TOPLEFT", -8, 7)
    border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 8, -7)
    glow:SetPoint("TOPLEFT", icon, "TOPLEFT", -20, 20)
    glow:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 20, -20)
    local swing = db.displayStyle == "swing"
    title:SetWordWrap(not swing)
    icon:SetAlpha(swing and not addon.SwingIconShown(db) and 0 or 1)
    -- Trimmed on the swing bar, as on the native display.
    if swing then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else icon:SetTexCoord(0, 1, 0, 1) end
    cooldown:SetAlpha(swing and 0 or 1)
    if swing then
        -- Swing timer bar: Blizzard_SwingTimer geometry; the icon is optional.
        local width, height = addon.SwingSize(db)
        local insetX, insetY = addon.SwingInsetX, addon.SwingInsetY
        local barLeft, barWidth, barHeight = addon.SwingBarArea(db)
        frame:SetSize(width, height)
        background:Hide()
        barBackground:Hide()
        icon:SetSize(barHeight, barHeight)
        icon:SetPoint("LEFT", frame, "LEFT", insetX, 0)
        glow:ClearAllPoints()
        glow:SetPoint("TOPLEFT", frame, "TOPLEFT", -12, 12)
        glow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 12, -12)
        bar:SetSize(barWidth, barHeight)
        bar:SetPoint("TOPLEFT", frame, "TOPLEFT", barLeft, -insetY)
        bar:SetAlpha(1)
        bar:SetStatusBarTexture(addon.SwingFill(db) or "Interface\\TargetingFrame\\UI-StatusBar")
        title:SetPoint("LEFT", bar, "LEFT", 10, 0)
        title:SetWidth(addon.SwingLabelWidth(db))
        title:SetFontObject("GameFontHighlightSmall")
        addon.MatchSwingFont(title, "label")
        title:SetTextColor(1, 1, 1)
        title:SetJustifyH("LEFT")
        timer:SetFontObject("GameFontHighlightSmall")
        addon.MatchSwingFont(timer, "timer")
        timer:SetPoint("RIGHT", bar, "RIGHT", -10, 0)
        status:SetFontObject("GameFontNormalSmall")
        status:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 6, -5)
        status:SetJustifyH("LEFT")
    elseif db.displayStyle == "bar" then
        frame:SetSize(db.barWidth + 32, 30)
        background:Hide()
        icon:SetSize(30, 30)
        icon:SetPoint("LEFT", frame, "LEFT")
        border:ClearAllPoints()
        border:SetPoint("TOPLEFT", icon, "TOPLEFT", -6, 5)
        border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 6, -5)
        bar:SetSize(db.barWidth, 19)
        bar:SetPoint("LEFT", icon, "RIGHT", 2, 0)
        bar:SetAlpha(1)
        if nativeBar then
            bar:SetStatusBarTexture(nativeBar.file)
            bar:GetStatusBarTexture():SetAtlas("UI-HUD-CoolDownManager-Bar")
        else
            -- Otherwise a previous layout's or texture's fill would remain.
            bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        end
        barBackground:Show()
        title:SetPoint("LEFT", bar, "LEFT", 5, 0)
        title:SetWidth(db.barWidth - 50)
        title:SetFontObject("GameFontHighlightSmall")
        title:SetTextColor(1, 1, 1)
        title:SetJustifyH("LEFT")
        timer:SetFontObject("GameFontHighlightOutline")
        timer:SetPoint("RIGHT", bar, "RIGHT", -5, 0)
        status:SetFontObject("GameFontDisableSmall")
        status:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 5, -7)
        status:SetJustifyH("LEFT")
    else
        local iconSize = addon.IconLayoutSize(db)
        -- The matched style has no padding, so snapped icons sit flush.
        local essential = db.displayStyle == "essential"
        local frameSize = essential and iconSize or 56
        frame:SetSize(frameSize, frameSize)
        background:SetShown(not essential)
        barBackground:Show()
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        icon:SetSize(iconSize, iconSize)
        icon:SetPoint("CENTER", frame, "CENTER")
        local outsetX, outsetY = addon.IconOverlayOutsets(db, iconSize)
        border:ClearAllPoints()
        border:SetPoint("TOPLEFT", icon, "TOPLEFT", -outsetX, outsetY)
        border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", outsetX, -outsetY)
        bar:SetSize(frameSize, 2)
        bar:SetAlpha(addon.ShowsPart(db, "showIconBar") and 1 or 0)
        bar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, addon.IconBarOffset(db))
        title:SetPoint("TOP", frame, "BOTTOM", 0, -8)
        title:SetWidth(180)
        title:SetFontObject("GameFontNormalSmall")
        title:SetTextColor(1, 0.82, 0.5)
        title:SetJustifyH("CENTER")
        timer:SetFontObject("GameFontHighlightHugeOutline")
        timer:SetPoint("CENTER", frame, "CENTER")
        status:SetPoint("TOP", title, "BOTTOM", 0, -3)
        status:SetFontObject("GameFontNormalSmall")
        status:SetJustifyH("CENTER")
    end
    -- The sizes a font size of 0 uses in this layout, shown by the sliders.
    local _, nameDefault = title:GetFont()
    local _, timerDefault = timer:GetFont()
    addon.LayoutFontSizes = {name = nameDefault and math.floor(nameDefault + 0.5),
        timer = timerDefault and math.floor(timerDefault + 0.5)}
    addon.ApplyFont(title, db, db.nameSize)
    addon.ApplyFont(timer, db, db.timerSize)
    addon.ApplyFont(status, db, 0)
    local edge = addon.MediaPath("border", db.border)
    border:SetShown(db.border ~= "none" and not edge and not swing)
    customBorder:SetShown(edge ~= nil and not swing)
    customBorder:SetBackdrop(edge and {edgeFile = edge, edgeSize = db.borderSize} or nil)
    local texture = addon.MediaPath("statusbar", db.statusbar)
    if texture then bar:SetStatusBarTexture(texture) end
    -- After the fill is set: the swing pip anchors to the fill texture.
    addon.StyleSwingArt(swingArt, frame, bar, db)
    addon.LayoutLegacyEcho(legacyEcho, db)
    addon.StyleSwingLine(swingLine, frame, db)
    addon.UpdateSwingLine(db, previewing)
    -- Restart a running combat alert with the chosen parts on the next render.
    if missingAlertPlaying then
        pulse:Stop()
        bounce:Stop()
        glow:Hide()
        missingAlertPlaying = false
    end
end

local function UpdateMissingAlert(state)
    -- The sample seal shows the combat alert briefly after its setting changes.
    local shouldPlay = state == "missing" and (previewing and GetTime() < previewAlertUntil
        or not previewing and inCombat and not accessRestricted)
    if shouldPlay == missingAlertPlaying then return end
    missingAlertPlaying = shouldPlay
    if shouldPlay then
        local useGlow, useBounce = addon.MissingAlertParts(db)
        if useGlow then
            glow:Show()
            pulse:Play()
        end
        if useBounce then bounce:Play() end
    else
        pulse:Stop()
        bounce:Stop()
        glow:Hide()
    end
end

local function SetVisualState(state)
    UpdateMissingAlert(state)
    local warning = state == "refresh" or state == "missing"
    -- The swing pip marks a running timer, like Blizzard's.
    swingArt.pip:SetShown(db.displayStyle == "swing" and addon.HasSwingAtlas()
        and state ~= "missing" and state ~= "restricted")
    icon:SetDesaturated(state == "missing" or state == "restricted")
    -- The native display can color only its text at the refresh warning, so the
    -- sample does the same; the fallback tracker colors the border and bar too.
    local tinted = warning and not (state == "refresh" and previewing and nativeDisplay)
    border:SetVertexColor(addon.BorderRGB(db, tinted))
    customBorder:SetBackdropBorderColor(addon.BorderRGB(db, tinted))
    if warning then
        if state == "missing" then timer:SetTextColor(addon.MissingSymbolRGB(db))
        else timer:SetTextColor(addon.WarningRGB(db)) end
        status:SetTextColor(addon.WarningRGB(db))
    else
        timer:SetTextColor(1, 1, 1)
        status:SetTextColor(1, 0.82, 0.5)
    end
    -- Only the missing state hides its own text; other states keep the base toggles.
    local missingText = state ~= "missing" or db.showMissingText
    -- The swing bar's "Seal Timer" title is fixed, like Blizzard's "Main Hand".
    title:SetShown(db.displayStyle == "swing" or (addon.ShowsPart(db, "showSealName") and missingText
        and (state == "missing" or state == "restricted" or not addon.EchoReplacesName(db))))
    status:SetShown(addon.ShowsPart(db, "showStatusText") and missingText)
    -- Only the small bar's metal outline takes the warning tint.
    local barTinted = tinted and db.displayStyle == "bar"
    barBackground:SetVertexColor(1, barTinted and 0.45 or 1, barTinted and 0.35 or 1)
end
frame:SetScript("OnDragStart", function(self)
    if not db.locked and not snapped and not addon.AlertsOnly(db) then self:StartMoving() end
end)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local centerX, centerY = self:GetCenter()
    local parentX, parentY = UIParent:GetCenter()
    local scale = self:GetScale()
    db.x, db.y = centerX * scale - parentX, centerY * scale - parentY
    ApplyPosition()
end)

-- The seal Unsealed Wrath stores an Echo of on each swing.
function addon.ActiveSealName()
    return activeAura and activeAura.name
end

local function UpdateSoundAlerts(state)
    -- The native display can only confirm a missing seal outside combat, so its
    -- sound ignores the combat-only option, which would otherwise silence it.
    local missingCombatOnly = db.missingCombatOnly and not nativeDisplay
    if state == "active" or state == "refresh" or state == "permanent"
        or (missingCombatOnly and not inCombat) then
        missingSoundPlayed = false
    end
    if state == "missing" and db.missingSound and not missingSoundPlayed
        and (not missingCombatOnly or inCombat) then
        missingSoundPlayed = true
        addon.PlayWarning(db, "missing")
    end
    if state == "refresh" and db.sound and (not db.refreshCombatOnly or inCombat) then
        local key = activeAura.name .. ":" .. activeAura.expirationTime
        if warnedKey ~= key then
            warnedKey = key
            addon.PlayWarning(db)
        end
    end
end

HideLegacyDisplay = function()
    -- The Essential layout moves the border out of the overlay, so hide it too.
    for _, region in ipairs({background, icon, overlay, border, bar, cooldown, swingArt.back, swingArt.frame}) do
        region:Hide()
    end
    for _, group in ipairs({swingArt.edges, swingArt.corners}) do
        for _, texture in ipairs(group) do texture:Hide() end
    end
    pulse:Stop()
    bounce:Stop()
    missingAlertPlaying = false
end

local function OnNativeDisplayReady()
    HideLegacyDisplay()
    addon.NativeDisplayActive = true
    -- Logging in without a seal is not a lost seal: stay quiet until one was active.
    missingSoundPlayed = true
end

-- The swing timer bar keeps a fixed label, like Blizzard's "Main Hand".
local function SetTitle(text, missing)
    title:SetText(db.displayStyle == "swing" and not addon.SwingNamesSeal(db, missing)
        and addon.SwingLabel or text)
end

-- While settings are open out of combat, the tracker loops a sample seal so
-- changes can be seen without casting: a full seal, its refresh warning, then
-- a few seconds with no seal. Sounds still follow the real seal.
local previewMissingSeconds = 4
local function PreviewDuration()
    -- The warning starts partway through, whatever the warning time.
    return math.max(30, db.threshold + 10)
end
local function PreviewAura(now)
    local duration = PreviewDuration()
    -- A new combat alert choice jumps to the missing seal to show it once.
    if db.missingAlert ~= previewAlertKey then
        previewAlertKey = db.missingAlert
        previewStart = now - duration
        previewAlertUntil = now + previewMissingSeconds
    end
    local elapsed = (now - previewStart) % (duration + previewMissingSeconds)
    if elapsed >= duration then return nil end
    local sample = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(20154)
    return {
        name = addon.IsReadable(sample) and type(sample) == "string" and sample or "Seal of Righteousness",
        icon = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(20154)
            or "Interface\\Icons\\Ability_ThunderBolt",
        duration = duration,
        expirationTime = now - elapsed + duration,
    }
end

local function Render()
    addon.UpdateEchoAlertSeal(addon.ActiveSealName())
    if nativeDisplay then
        nativeDisplay:UpdateCombat(inCombat)
        -- Echoes are looked up only when the answer matters.
        local stored = db.echoHideEmpty and not inCombat and addon.EchoLayout(db)
            and addon.FindEcho(C_UnitAuras.GetAuraDataBySpellName) or nil
        nativeDisplay:UpdateEchoIdle(addon.EchoIdle(db, inCombat, accessRestricted, stored))
        -- An alerts-only frame is invisible but must keep polling. The sample
        -- stays shown: hiding it each update would stop its alert animations.
        frame:SetShown(addon.AlertsOnly(db) or previewing or not db.hideOutOfCombat or inCombat)
        -- Native widgets own presentation, but successful casts still provide
        -- a refresh deadline when combat aura timing is unavailable. Confirmed
        -- removals clear activeAura; an unobservable early removal can leave
        -- this reminder scheduled until reconciliation or the next cast.
        if activeAura then
            local state = addon.GetState(activeAura.duration, activeAura.expirationTime, GetTime(), db.threshold)
            if state == "active" or state == "refresh" or state == "permanent" then
                UpdateSoundAlerts(state)
            end
        elseif not inCombat and not accessRestricted and not activeAura then
            if UnitIsDeadOrGhost("player") then
                -- Death removes the seal, but none can be cast and the player knows.
                -- This also keeps it quiet after resurrection until a seal is active.
                missingSoundPlayed = true
            else
                UpdateSoundAlerts("missing")
            end
        end
        -- The sample seal is drawn with this addon's own widgets.
        if not previewing then return end
    else
        local state
        if activeAura then
            state = addon.GetState(activeAura.duration, activeAura.expirationTime, GetTime(), db.threshold)
            if state == "missing" and activeAura.estimated then state = "restricted" end
        else
            state = accessRestricted and "restricted" or "missing"
        end
        UpdateSoundAlerts(state)
    end
    if addon.AlertsOnly(db) then
        -- Blizzard's Cooldown Manager shows the seal; only the sounds above apply.
        -- Keep the invisible frame shown so its OnUpdate keeps polling.
        UpdateMissingAlert("active")
        frame:Show()
        return
    end
    local aura, restricted = activeAura, accessRestricted
    if previewing then aura, restricted = PreviewAura(GetTime()), false end
    local state, remaining
    if aura then
        state, remaining = addon.GetState(aura.duration, aura.expirationTime, GetTime(), db.threshold)
        if state == "missing" and aura.estimated then state = "restricted" end
    else
        state = restricted and "restricted" or "missing"
    end
    title:SetShown(addon.ShowsPart(db, "showSealName") or db.displayStyle == "swing")
    status:SetShown(addon.ShowsPart(db, "showStatusText"))
    -- The sample stays visible so hidden states can still be styled.
    if not previewing and ((db.hideOutOfCombat and not inCombat) or (state == "missing" and db.hideWhenMissing)) then
        UpdateMissingAlert("active")
        frame:Hide()
        return
    end
    frame:Show()
    local echo
    if previewing then echo = addon.SampleEcho(GetTime() - previewStart)
    else echo = addon.EchoLayout(db) and addon.FindEcho(C_UnitAuras.GetAuraDataBySpellName) end
    -- On the short bar, missing or restricted text takes the emblem's place.
    local covered = addon.EchoReplacesName(db) and addon.ShowsPart(db, "showSealName")
        and (state == "restricted" or state == "missing" and db.showMissingText)
    -- The sample keeps its empty emblem, so it can still be styled.
    addon.CoverLegacyEcho(legacyEcho, db, covered,
        not previewing and addon.EchoIdle(db, inCombat, accessRestricted, echo or nil))
    addon.ShowLegacyEcho(legacyEcho, not covered and echo or nil, db)
    addon.ShowLegacySealBox(legacyEcho, aura and state ~= "missing" and aura.icon or nil)
    if previewing then
        -- Restart the swipe only when a new sample cycle begins.
        local start = aura and (state == "active" or state == "refresh") and aura.expirationTime - aura.duration
        if start ~= previewSwipe then
            previewSwipe = start
            if start then
                cooldown:SetCooldown(start, aura.duration)
                cooldown:Show()
            else
                cooldown:Hide()
            end
        end
    end
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    status:SetText("")
    if not aura then
        if restricted then
            SetTitle("Seal status unavailable")
            timer:SetText("?")
            status:SetText("Beta API restricted")
            SetVisualState("restricted")
            icon:SetTexture("Interface\\Icons\\Spell_Holy_SealOfMight")
            return
        end
        SetTitle("No active seal", true)
        timer:SetText(addon.MissingSymbol(db))
        status:SetText("CAST A SEAL")
        SetVisualState("missing")
        icon:SetTexture(addon.MissingIconPath(db))
        return
    end
    SetTitle(aura.name)
    icon:SetTexture(aura.icon)
    if state == "restricted" and aura.estimated then
        cooldown:Hide()
    end
    SetVisualState(state)
    if state == "restricted" then
        timer:SetText("?")
        status:SetText("Timing unavailable")
    elseif state == "permanent" then
        timer:SetText("")
        status:SetText("ACTIVE")
        bar:SetValue(1)
        addon.ColorSealFill(bar, db, addon.SealGroupForName(aura.name))
    elseif state == "missing" then
        timer:SetText(addon.MissingSymbol(db))
        status:SetText("REFRESH SEAL")
    else
        if aura.estimated then status:SetText("ESTIMATED TIMER") end
        -- Marks the sample, in the status text's place.
        if previewing and state == "active" then status:SetText("SAMPLE") end
        local fraction = remaining / aura.duration
        bar:SetValue(db.barCountdown and fraction or 1 - fraction)
        -- A seal's own color stays through the warning, as on the native bar.
        local seal = addon.SealGroupForName(aura.name)
        addon.ColorSealFill(bar, db, seal)
        local sample = previewing and nativeDisplay
        if state == "refresh" and not sample and not addon.SealBarRGB(db, seal) then
            bar:SetStatusBarColor(addon.WarningRGB(db))
        end
        if db.counterMode == "refresh" and state == "active" then
            timer:SetText("")
        else
            -- The swing timer bar always shows tenths, like the swing timer. On
            -- other layouts only the fallback does; the native countdown does not.
            timer:SetText((remaining < 10 and not sample or db.displayStyle == "swing") and string.format("%.1f", remaining)
                or tostring(math.ceil(remaining)))
        end
        if state == "refresh" then
            status:SetText("REFRESH SEAL")
        end
    end
end

local function ScanAuras(addedSeal)
    local current, diagnostic
    current, accessRestricted, diagnostic = addon.FindSeal(sealNames,
        C_UnitAuras.GetAuraDataBySpellName, addon.DebugEnabled())
    if addedSeal then current = addedSeal end
    if addon.DebugEnabled() then
        addon.DebugProbe(db, inCombat, current or activeAura, sealSpellIDs)
    end
    -- Forever can return nil for an active seal throughout combat. Once a
    -- known seal disappears from queries, absence alone cannot confirm removal.
    if current then
        combatLookupUncertain = false
    elseif inCombat and (activeAura or combatLookupUncertain) then
        combatLookupUncertain = true
        accessRestricted = true
    end
    local previous = diagnostic and addon.DebugAura(activeAura)
    activeAura = addon.ResolveSeal(activeAura, current, accessRestricted, GetTime())
    if diagnostic then
        addon.DebugRecord(db, "scan", "combat=" .. tostring(inCombat)
            .. " queries=[" .. diagnostic .. "] previous=" .. previous
            .. " uncertain=" .. tostring(combatLookupUncertain)
            .. " resolved=" .. addon.DebugAura(activeAura))
    end
    -- The sample seal owns the swipe while settings are open.
    if not previewing then cooldown:Hide() end
    if activeAura then
        if not activeAura.estimated and addon.IsFiniteNumber(activeAura.duration)
            and activeAura.duration > 0 then
            db.sealDurations[activeAura.name] = activeAura.duration
        end
        local state = addon.GetState(activeAura.duration,
            activeAura.expirationTime, GetTime(), db.threshold)
        if (state == "active" or state == "refresh") and not previewing then
            cooldown:SetCooldown(activeAura.expirationTime - activeAura.duration,
                activeAura.duration)
            if not nativeDisplay then cooldown:Show() end
        end
    end
    Render()
end

frame:SetScript("OnUpdate", function(_, elapsed)
    if not db then return end
    pollElapsed = pollElapsed + elapsed
    if pollElapsed >= 0.5 then
        pollElapsed = 0
        ScanAuras()
    end
    elapsedTotal = elapsedTotal + elapsed
    if elapsedTotal < 0.1 then return end
    elapsedTotal = 0
    Render()
end)

-- The sample shows only out of combat, where nothing real needs the tracker,
-- and not when Blizzard's Cooldown Manager shows the seal instead.
local function UpdatePreview()
    local wanted = previewWanted and not inCombat and not addon.AlertsOnly(db)
    if wanted == previewing then return end
    previewing = wanted
    addon.UpdateSwingLine(db, previewing)
    previewStart, previewSwipe = GetTime(), nil
    previewAlertKey, previewAlertUntil = db.missingAlert, 0
    if nativeDisplay then
        -- Native widgets show only real auras, so draw the sample with ours.
        nativeDisplay:SetPreview(wanted)
        if wanted then
            for _, region in ipairs({icon, overlay, bar, cooldown}) do region:Show() end
            ApplyLayout()
        else
            HideLegacyDisplay()
        end
    end
    if not wanted then UpdateMissingAlert("active") end
    -- Restores the real seal's swipe and redraws.
    ScanAuras()
end

function addon.SetSettingsPreview(wanted)
    previewWanted = wanted
    if not wanted then addon.HideEchoAlertSample() end
    if db then UpdatePreview() end
end

-- Blizzard relayouts its bar often; re-apply only when the matched size changes.
-- Position needs no work here because the snap anchor follows the bar natively.
local function RefreshCooldownViewer()
    if not db or db.displayStyle ~= "essential" or db.cdmIconSize > 0 then return end
    if addon.IconLayoutSize(db) ~= appliedIconSize then ApplyPosition() end
end

-- The layout ApplySettings last saw, to notice a newly chosen one.
local appliedStyle

local function ApplySettings()
    if db.displayStyle ~= appliedStyle then
        appliedStyle = db.displayStyle
        -- Choosing the swing layout is when Blizzard's swing bar fonts are
        -- read; a font it misses (or all, in combat) is read at a later redraw.
        -- Fonts already remembered are kept: Blizzard's texts change while
        -- its timer runs, so a later read can be worse.
        addon.SwingFontsPending = appliedStyle == "swing" and not addon.SwingFontsComplete()
        if appliedStyle == "swing" and not addon.ReadSwingFonts(true) and not addon.SwingFontsComplete() then
            Message("Couldn't read Blizzard's swing timer fonts yet. They're read once its swing timer "
                .. "shows out of combat; turn it on in Edit Mode if it's hidden.")
        end
    end
    ApplyPosition()
    -- A layout change can start or end the sample.
    UpdatePreview()
    Render()
end

local function OpenSettings()
    if not db then return end
    addon.OpenSettings(db, ApplySettings)
end

SLASH_PALLYSEALCOOLDOWNS1 = "/psc"
SlashCmdList.PALLYSEALCOOLDOWNS = function(input)
    if not db then return end
    local command, argument = input:match("^(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "" or command == "settings" then
        OpenSettings()
    elseif command == "debug" then
        addon.DebugCommand(db, argument, Message, sealNames)
        if argument:lower() == "on" then ScanAuras() end
    elseif command == "native" then
        addon.NativePrototypeCommand(argument, db, Message)
    elseif command == "lock" or command == "unlock" then
        db.locked = command == "lock"
        ApplyPosition()
        addon.RefreshSettings()
    elseif command == "sound" then
        db.sound = not db.sound
        addon.RefreshSettings()
        Message("Refresh sound " .. (db.sound and "enabled." or "disabled."))
    elseif command == "style" then
        argument = argument:lower()
        if argument ~= "icon" and argument ~= "bar" and argument ~= "essential" and argument ~= "swing"
            and argument ~= "blizzard" and argument ~= "creator" then
            Message("Use /psc style icon, bar, essential, swing, blizzard, or creator.")
            return
        end
        addon.ChooseLayout(db, argument)
        -- Also starts or ends the settings sample for the new layout.
        ApplySettings()
        addon.RefreshSettings()
    elseif command == "counter" then
        argument = argument:lower()
        if argument ~= "always" and argument ~= "refresh" then
            Message("Use /psc counter refresh or /psc counter always.")
            return
        end
        db.counterMode = argument
        if nativeDisplay then ApplyPosition() end
        Render()
        addon.RefreshSettings()
        Message(argument == "refresh" and "Countdown appears at the refresh warning threshold."
            or "Countdown is always visible.")
    elseif command == "warn" or command == "scale" then
        local value = tonumber(argument)
        local minimum, maximum = 1, 30
        if command == "scale" then minimum, maximum = 0.5, 2 end
        if not value or value ~= value or value < minimum or value > maximum then
            Message(command .. " requires a number from " .. minimum .. " to " .. maximum .. ".")
            return
        end
        -- Whole seconds, like the Warning time slider.
        if command == "warn" then db.threshold = math.floor(value + 0.5) else db.scale = value end
        ApplyPosition()
        addon.RefreshSettings()
    elseif command == "reset" then
        addon.ResetLayout(db)
        ApplyPosition()
        addon.RefreshSettings()
    elseif command == "status" then
        local version, build, _, interface = GetBuildInfo()
        Message(string.format("Client %s / build %s / interface %s; aura API %s.",
            version, build, interface, C_UnitAuras and "available" or "missing"))
        Message("Essential Cooldowns bar " .. (addon.CooldownViewer() and "found" or "not found")
            .. (db.displayStyle == "essential" and ("; snap " .. (snapped and "active" or "inactive")
                .. "; icon size " .. addon.IconLayoutSize(db)) or "") .. ".")
        -- The chosen font beside what the game draws, to show a font it refused.
        local timerFile, _, timerOutline = timer:GetFont()
        local alertFonts, sampleFont = addon.DescribeEchoAlertFonts()
        Message(string.format("Font setting %s: file %s; tracker draws %s %s; screen alert draws %s; its sample draws %s.",
            tostring(db.font), tostring(addon.MediaPath("font", db.font) or "game default"), tostring(timerFile),
            tostring(timerOutline), alertFonts, sampleFont))
        if db.displayStyle == "swing" then
            -- Compares the swing bar with Blizzard's to show what differs.
            for _, line in ipairs(addon.DescribeBlizzardSwing()) do Message(line) end
            local width, height = frame:GetSize()
            local titlePath, titleSize, titleFlags = title:GetFont()
            local timerPath, timerSize, timerFlags = timer:GetFont()
            Message(string.format("This bar: %s x %s, scale %s; label %s %s %s; timer %s %s %s.",
                tostring(width), tostring(height), tostring(db.scale), tostring(titlePath), tostring(titleSize),
                tostring(titleFlags), tostring(timerPath), tostring(timerSize), tostring(timerFlags)))
            for _, part in ipairs({"label", "timer"}) do
                local font = (addon.SavedSwingFonts or {})[part]
                Message(string.format("Remembered %s font: %s.", part,
                    font and table.concat({font[1], font[2], font[3]}, " ") or "none"))
            end
        end
    else
        Message("/psc unlock | lock | style icon/bar/essential/swing/blizzard | warn 5 | counter refresh/always"
            .. " | sound | scale 1 | reset | status | debug | native")
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(_, event, unit, castGUID, spellID)
    if event == "ADDON_LOADED" then
        if unit == "Blizzard_CooldownViewer" and db then
            addon.WatchCooldownViewer(RefreshCooldownViewer)
            ApplyPosition()
            return
        end
        if unit ~= addonName then return end
        local _, class = UnitClass("player")
        if class ~= "PALADIN" then frame:UnregisterAllEvents(); return end
        PallySealCooldownsDB = type(PallySealCooldownsDB) == "table" and PallySealCooldownsDB or {}
        db = PallySealCooldownsDB
        addon.NormalizeSettings(db)
        addon.NormalizeStyles(db)
        appliedStyle = db.displayStyle
        db.sealDurations = type(db.sealDurations) == "table" and db.sealDurations or {}
        db.locked = db.locked ~= false
        if type(db.minimapAngle) ~= "number" or db.minimapAngle ~= db.minimapAngle
            or db.minimapAngle == math.huge or db.minimapAngle == -math.huge then
            db.minimapAngle = 225
        end
        if not C_UnitAuras or not C_UnitAuras.GetAuraDataBySpellName then
            Message("This client lacks the required aura API; tracker disabled.")
            frame:UnregisterAllEvents()
            return
        end
        BuildSealNames()
        ApplyPosition()
        if addon.CreateNativeDisplay then
            nativeDisplay = addon.CreateNativeDisplay(frame, db, Message)
            nativeAttempted = not (InCombatLockdown and InCombatLockdown())
            if nativeDisplay then OnNativeDisplayReady() end
        end
        addon.CreateMinimapButton(db, OpenSettings)
        addon.RegisterSettings(db, ApplySettings)
        frame:RegisterEvent("UNIT_AURA")
        if type(CombatLogGetCurrentEventInfo) == "function" and type(UnitGUID) == "function" then
            addon.CombatLogAvailable = pcall(frame.RegisterEvent, frame, "COMBAT_LOG_EVENT_UNFILTERED")
        end
        frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
        frame:RegisterEvent("PLAYER_ENTERING_WORLD")
        frame:RegisterEvent("SPELLS_CHANGED")
        frame:RegisterEvent("PLAYER_REGEN_ENABLED")
        frame:RegisterEvent("PLAYER_REGEN_DISABLED")
        for _, cooldownEvent in ipairs({"EDIT_MODE_LAYOUTS_UPDATED", "COOLDOWN_VIEWER_DATA_LOADED"}) do
            pcall(frame.RegisterEvent, frame, cooldownEvent)
        end
        addon.WatchCooldownViewer(RefreshCooldownViewer)
        inCombat = UnitAffectingCombat("player") == true
        frame:Show()
        ScanAuras()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if unit ~= "player" or not addon.IsReadable(spellID)
            or type(spellID) ~= "number" then return end
        local name = C_Spell.GetSpellName(spellID)
        -- 20424 is the Command damage effect, not application of its buff.
        local recognized = spellID ~= 20424 and addon.IsReadable(name)
            and type(name) == "string" and sealNames[name] == true
        if addon.DebugEnabled() and addon.IsReadable(name) and type(name) == "string" then
            addon.DebugRecord(db, "cast", "spell=" .. spellID .. " name=" .. name
                .. " recognized=" .. tostring(recognized))
        end
        if not recognized then return end
        sealSpellIDs[spellID] = true
        local duration = db.sealDurations[name]
        if not addon.IsFiniteNumber(duration) or duration <= 0 then
            duration = 30 -- Forever beta baseline; replaced by observed aura duration.
        end
        local now = GetTime()
        activeAura = {
            name = name,
            icon = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(spellID)
                or "Interface\\Icons\\Spell_Holy_SealOfMight",
            duration = duration,
            expirationTime = now + duration,
            castTime = now,
            estimated = true,
        }
        accessRestricted, warnedKey = false, nil
        cooldown:SetCooldown(now, duration)
        if not nativeDisplay then cooldown:Show() end
        Render()
    elseif event == "UNIT_AURA" then
        if unit == "player" then
            if addon.DebugEnabled() then
                addon.DebugRecord(db, "aura-event", addon.DebugAuraUpdate(castGUID))
            end
            local addedSeal = addon.FindAddedSeal(sealNames, castGUID)
            if addon.WasSealRemoved(activeAura, castGUID) then
                addon.DebugRecord(db, "removal", "source=UNIT_AURA")
                activeAura = nil
                combatLookupUncertain = false
                accessRestricted = false
                cooldown:Hide()
            end
            if addedSeal then addon.DebugRecord(db, "addition", addon.DebugAura(addedSeal)) end
            ScanAuras(addedSeal)
        end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        if not activeAura or not addon.CombatLogAvailable then return end
        local data = {pcall(CombatLogGetCurrentEventInfo)}
        local ok, playerGUID = pcall(UnitGUID, "player")
        if data[1] and ok and addon.IsSealCombatRemoval(activeAura,
            data[3], playerGUID, data[9], data[14], data[16]) then
            addon.DebugRecord(db, "removal", "source=combat-log")
            activeAura = nil
            combatLookupUncertain, accessRestricted = false, false
            cooldown:Hide()
            Render()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if addon.DebugEnabled() then
            addon.DebugRecord(db, "combat", "enter previous=" .. addon.DebugAura(activeAura))
        end
        inCombat = true
        UpdatePreview()
        ScanAuras()
        Render()
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD" then
        addon.DebugRecord(db, "event", event)
        combatLookupUncertain = false
        if not nativeAttempted and addon.CreateNativeDisplay
            and not (InCombatLockdown and InCombatLockdown()) then
            nativeAttempted = true
            nativeDisplay = addon.CreateNativeDisplay(frame, db, Message)
            if nativeDisplay then OnNativeDisplayReady() end
        end
        if nativeDisplay and pendingNativeSettings then ApplyPosition() end
        if addon.EchoAlertPending then addon.UpdateEchoAlert(db, false, Message) end
        addon.RegisterSettings(db, ApplySettings)
        if event == "PLAYER_ENTERING_WORLD" then
            worldEntered = true
            addon.UpdateEchoTalent()
            addon.WatchCooldownViewer(RefreshCooldownViewer)
            ApplyPosition()
        end
        inCombat = event == "PLAYER_ENTERING_WORLD" and UnitAffectingCombat("player") == true
        UpdatePreview()
        ScanAuras()
    elseif event == "EDIT_MODE_LAYOUTS_UPDATED" or event == "COOLDOWN_VIEWER_DATA_LOADED" then
        addon.WatchCooldownViewer(RefreshCooldownViewer)
        ApplyPosition()
    elseif event == "SPELLS_CHANGED" then
        BuildSealNames()
        addon.ResetSealNames()
        -- A spec or talent change adds or removes the Echo emblem and sounds.
        if addon.UpdateEchoTalent() then ApplySettings() end
        ScanAuras()
    elseif event ~= "UNIT_AURA" or unit == "player" then
        ScanAuras()
    end
end)
