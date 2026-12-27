local _, addon = ...

local builtins = {
    font = {
        {key = "default", label = "Game default"},
        {key = "arial", label = "Arial Narrow", path = "Fonts\\ARIALN.TTF"},
        {key = "skurri", label = "Skurri", path = "Fonts\\SKURRI.TTF"},
        {key = "morpheus", label = "Morpheus", path = "Fonts\\MORPHEUS.TTF"},
    },
    border = {
        {key = "default", label = "Default icon border"},
        {key = "none", label = "None"},
        {key = "solid", label = "Solid", path = "Interface\\Buttons\\WHITE8X8"},
        {key = "tooltip", label = "Tooltip", path = "Interface\\Tooltips\\UI-Tooltip-Border"},
    },
    statusbar = {
        {key = "default", label = "Game default"},
        {key = "flat", label = "Flat", path = "Interface\\Buttons\\WHITE8X8"},
    },
}
addon.BorderColors = {
    {key = "white", label = "White", rgb = {1, 1, 1}},
    {key = "gold", label = "Gold", rgb = {1, 0.72, 0.25}},
    {key = "black", label = "Black", rgb = {0.1, 0.1, 0.1}},
    {key = "pink", label = "Paladin pink", rgb = {0.96, 0.55, 0.73}},
}
-- Shared by refresh warnings and the missing-seal state.
addon.WarningColors = {
    {key = "red", label = "Red", rgb = {1, 0.35, 0.2}},
    {key = "orange", label = "Orange", rgb = {1, 0.6, 0.1}},
    {key = "yellow", label = "Yellow", rgb = {1, 0.9, 0.2}},
    {key = "pink", label = "Paladin pink", rgb = {0.96, 0.55, 0.73}},
    {key = "white", label = "White", rgb = {1, 1, 1}},
}
addon.LayoutChoices = {
    {key = "icon", label = "Large icon"},
    {key = "bar", label = "Small icon with timer bar"},
    {key = "essential", label = "Essential Cooldowns icon"},
    {key = "swing", label = "Swing timer bar"},
    -- Blizzard's Cooldown Manager shows the seal; this addon only plays alerts.
    {key = "blizzard", label = "Blizzard Cooldown Manager"},
}
-- The Layout menu also offers the creator's own setup of the swing timer bar.
-- It is saved as displayStyle "swing" plus creatorLayout, never as a layout.
-- A gold star and name set it apart from the regular layouts.
addon.CreatorLabel = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:14:14|t |cffffd100The Creator's layout|r"
addon.LayoutMenu = {}
for _, choice in ipairs(addon.LayoutChoices) do
    addon.LayoutMenu[#addon.LayoutMenu + 1] = choice
end
addon.LayoutMenu[#addon.LayoutMenu + 1] = {key = "creator", label = addon.CreatorLabel}
function addon.LayoutKey(db)
    return db.displayStyle == "swing" and db.creatorLayout == true and "creator" or db.displayStyle
end

-- Three-piece emblems in the middle of the bar; see scripts/make_echo_emblems.py.
addon.EchoEmblems = {
    {key = "none", label = "None"},
    {key = "crest", label = "Winged crest", art = "Crest"},
    {key = "wax", label = "Wax seals", art = "Wax"},
    {key = "gems", label = "Three gems", art = "Gems"},
    {key = "circles", label = "Seal icons (circles)", art = "Circles"},
    {key = "squares", label = "Seal icons (squares)", art = "Squares"},
}

-- The bar layouts: in the middle of the bar, or above it to keep its text clear.
addon.EchoPositions = {
    {key = "middle", label = "Middle of bar"},
    {key = "above", label = "Above bar"},
}

-- True when Blizzard's Cooldown Manager displays the seal and this addon draws
-- nothing, keeping only its sound alerts.
function addon.AlertsOnly(db)
    return db.displayStyle == "blizzard"
end
addon.MissingAlertChoices = {
    {key = "both", label = "Glow and bounce"},
    {key = "glow", label = "Glow only"},
    {key = "bounce", label = "Bounce only"},
    {key = "none", label = "None"},
}
addon.MissingSymbols = {
    {key = "bang", label = "Exclamation (!)", text = "!"},
    {key = "none", label = "None", text = ""},
    -- Reads like Blizzard's idle swing timer, including its white text.
    {key = "zero", label = "Zero time (0.0)", text = "0.0", rgb = {1, 1, 1}},
}
addon.MissingIcons = {
    {key = "might", label = "Default", path = "Interface\\Icons\\Spell_Holy_SealOfMight"},
    {key = "righteousness", label = "Seal of Righteousness", path = "Interface\\Icons\\Ability_ThunderBolt"},
    {key = "command", label = "Seal of Command", path = "Interface\\Icons\\Ability_Warrior_InnerRage"},
    {key = "crusader", label = "Seal of the Crusader", path = "Interface\\Icons\\Spell_Holy_HolySmite"},
    -- File ID from the Forever spell data, as in addon.EchoSeals.
    {key = "fury", label = "Seal of Fury", path = 135957},
    {key = "justice", label = "Seal of Justice", path = "Interface\\Icons\\Spell_Holy_SealOfWrath"},
    {key = "light", label = "Seal of Light", path = "Interface\\Icons\\Spell_Holy_HealingAura"},
    {key = "wisdom", label = "Seal of Wisdom", path = "Interface\\Icons\\Spell_Holy_RighteousnessAura"},
}
addon.OutlineChoices = {
    {key = "default", label = "Game default"},
    {key = "none", label = "None"},
    {key = "OUTLINE", label = "Outline"},
    {key = "THICKOUTLINE", label = "Thick outline"},
}
addon.PresetChoices = {
    {key = "default", label = "Default"},
    {key = "minimal", label = "Minimal"},
    {key = "contrast", label = "High Contrast"},
    -- These two are mostly an icon border look, which the swing bar lacks.
    {key = "gold", label = "Classic Gold", iconBorder = true},
    {key = "pink", label = "Paladin Pink", iconBorder = true},
    {key = "clean", label = "Clean Text"},
}
-- Bar artwork a preset other than Default leaves alone in the swing layout, so
-- Blizzard's swing timer art (fill and frame) survives; they change only text.
local swingKept = {"statusbar", "border", "borderColor", "borderSize"}

-- The presets that suit the chosen layout.
function addon.PresetChoicesFor(db)
    local choices = {}
    -- Nothing of this addon's is drawn, so there is nothing to style.
    if addon.AlertsOnly(db) then return choices end
    for _, choice in ipairs(addon.PresetChoices) do
        if not (choice.iconBorder and db.displayStyle == "swing") then
            choices[#choices + 1] = choice
        end
    end
    return choices
end
local defaults = {font = "default", border = "default", statusbar = "default",
    outline = "default", fontShadow = true, timerSize = 0, nameSize = 0,
    borderSize = 2, borderColor = "white", warningColor = "red"}

local function SharedMedia()
    return LibStub and LibStub("LibSharedMedia-3.0", true)
end

-- SharedMedia's "None" sound is silence, which would quietly disable an alert.
function addon.IsSilentMedia(kind, key)
    return kind == "sound" and key == "media:None"
end

-- Built-in choices (this file's, or the caller's) followed by SharedMedia ones.
function addon.MediaChoices(kind, base)
    local choices = {}
    for _, choice in ipairs(base or builtins[kind]) do choices[#choices + 1] = choice end
    local media = SharedMedia()
    if media then
        for _, name in ipairs(media:List(kind)) do
            if not addon.IsSilentMedia(kind, "media:" .. name) then
                choices[#choices + 1] = {key = "media:" .. name, label = name}
            end
        end
    end
    return choices
end

function addon.MediaPath(kind, key)
    for _, choice in ipairs(builtins[kind] or {}) do
        if choice.key == key then return choice.path end
    end
    if type(key) == "string" and key:sub(1, 6) == "media:" then
        local media = SharedMedia()
        return media and media:Fetch(kind, key:sub(7), true) or nil
    end
end

function addon.NormalizeAppearance(db)
    for key, value in pairs(defaults) do
        if type(db[key]) ~= type(value) then db[key] = value end
    end
    for _, key in ipairs({"font", "border", "statusbar"}) do
        local valid = db[key]:sub(1, 6) == "media:" and #db[key] > 6
        for _, choice in ipairs(builtins[key]) do valid = valid or db[key] == choice.key end
        if not valid then db[key] = defaults[key] end
    end
    for key, choices in pairs({outline = addon.OutlineChoices, borderColor = addon.BorderColors,
        warningColor = addon.WarningColors}) do
        local valid = false
        for _, choice in ipairs(choices) do valid = valid or db[key] == choice.key end
        if not valid then db[key] = defaults[key] end
    end
    for key, limits in pairs({timerSize = {0, 40}, nameSize = {0, 24}, borderSize = {1, 16}}) do
        local value = db[key]
        if not addon.IsFiniteNumber(value) then value = defaults[key] end
        db[key] = math.floor(math.max(limits[1], math.min(limits[2], value)))
        if key ~= "borderSize" and db[key] > 0 and db[key] < 8 then db[key] = 8 end
    end
end

function addon.ApplyPreset(db, preset)
    local valid = false
    for _, choice in ipairs(addon.PresetChoices) do
        if choice.key == preset then valid = true; break end
    end
    if not valid then return end
    -- Warning color belongs to the refresh warning, not the Style section.
    local kept = {warningColor = db.warningColor}
    local swing = db.displayStyle == "swing"
    if swing and preset ~= "default" then
        for _, key in ipairs(swingKept) do kept[key] = db[key] end
    end
    for key, value in pairs(defaults) do db[key] = value end
    if preset == "minimal" then
        db.border, db.statusbar, db.outline = "solid", "flat", "none"
        db.borderSize, db.borderColor, db.fontShadow = 1, "black", false
    elseif preset == "contrast" then
        db.border, db.statusbar, db.outline = "solid", "flat", "THICKOUTLINE"
        db.borderSize, db.timerSize, db.nameSize = 3, 18, 14
    elseif preset == "gold" then
        db.border, db.borderColor, db.borderSize = "tooltip", "gold", 12
        db.outline = "OUTLINE"
    elseif preset == "pink" then
        db.font, db.border, db.borderColor = "arial", "solid", "pink"
        db.statusbar, db.outline = "flat", "OUTLINE"
    elseif preset == "clean" then
        db.font, db.border, db.statusbar = "arial", "none", "flat"
        db.outline, db.fontShadow = "none", true
        db.timerSize, db.nameSize = 16, 12
    elseif preset == "default" and swing then
        -- On the swing bar, Default is Blizzard's main-hand swing timer: the
        -- atlas fill and frame, its fonts, a fill that grows, and the idle
        -- timer's white 0.0 with no seal. Like every preset it leaves the
        -- size alone; Match Blizzard's size under Position & size copies it.
        db.barCountdown, db.missingSymbol = false, "zero"
    end
    for key, value in pairs(kept) do db[key] = value end
end

-- Sizes the swing bar to draw exactly over Blizzard's main-hand swing timer.
function addon.MatchBlizzardSwingSize(db)
    db.swingWidth, db.swingHeight, db.scale = addon.BlizzardSwingSize()
end

local function Choice(choices, key)
    for _, choice in ipairs(choices) do
        if choice.key == key then return choice end
    end
end

-- Layout and missing-seal behavior; presets never change these.
function addon.NormalizeDisplayOptions(db)
    -- Test builds saved the Essential style as a separate checkbox.
    if db.cdmStyle == true then db.displayStyle = "essential" end
    db.cdmStyle = nil
    local defaults = {displayStyle = "icon", missingAlert = "both",
        missingSymbol = "bang", missingIcon = "might"}
    local sources = {displayStyle = addon.LayoutChoices, missingAlert = addon.MissingAlertChoices,
        missingSymbol = addon.MissingSymbols, missingIcon = addon.MissingIcons}
    for key, choices in pairs(sources) do
        if not Choice(choices, db[key]) then db[key] = defaults[key] end
    end
    db.creatorLayout = db.creatorLayout == true and db.displayStyle == "swing"
    db.showIconBar = db.showIconBar ~= false
    db.showMissingText = db.showMissingText ~= false
    db.hideWhenMissing = db.hideWhenMissing == true
    if not Choice(addon.EchoEmblems, db.echoEmblem) then db.echoEmblem = "none" end
    if not Choice(addon.EchoPositions, db.echoPosition) then db.echoPosition = "middle" end
    db.swingSealName = db.swingSealName == true
    db.swingLine = db.swingLine == true
    db.swingIcon = db.swingIcon == true
    db.swingSealColors = db.swingSealColors == true
    for _, seal in ipairs(addon.SealGroups) do
        if not Choice(addon.SealBarColors, db[seal.colorKey]) then db[seal.colorKey] = seal.color end
    end
    db.echoBorder = db.echoBorder == true
    db.echoSealBox = db.echoSealBox == true
    db.echoPulse = db.echoPulse ~= false
    db.echoTimer = db.echoTimer == true
    db.echoHideEmpty = db.echoHideEmpty ~= false
    db.echoAlert = db.echoAlert == true
    -- nil shows the default message.
    if type(db.echoAlertText) ~= "string" or not db.echoAlertText:find("%S") then db.echoAlertText = nil end
    local alertSize = addon.IsFiniteNumber(db.echoAlertSize) and db.echoAlertSize or 36
    db.echoAlertSize = math.floor(math.max(16, math.min(72, alertSize)) + 0.5)
    local alertHeight = addon.IsFiniteNumber(db.echoAlertHeight) and db.echoAlertHeight or 160
    db.echoAlertHeight = math.floor(math.max(-400, math.min(400, alertHeight)) + 0.5)
    addon.NormalizeSwingFonts(db)
    local width = addon.IsFiniteNumber(db.swingWidth) and db.swingWidth or addon.SwingDefaultWidth
    db.swingWidth = math.floor(math.max(213, math.min(852, width)) + 0.5)
    local height = addon.IsFiniteNumber(db.swingHeight) and db.swingHeight or addon.SwingDefaultHeight
    db.swingHeight = math.floor(math.max(15, math.min(60, height)) + 0.5)
end

function addon.WarningRGB(db)
    return unpack((Choice(addon.WarningColors, db.warningColor) or addon.WarningColors[1]).rgb)
end

function addon.MissingIconPath(db)
    return (Choice(addon.MissingIcons, db.missingIcon) or addon.MissingIcons[1]).path
end

function addon.MissingSymbol(db)
    return (Choice(addon.MissingSymbols, db.missingSymbol) or addon.MissingSymbols[1]).text
end

function addon.MissingSymbolRGB(db)
    local choice = Choice(addon.MissingSymbols, db.missingSymbol)
    if choice and choice.rgb then return unpack(choice.rgb) end
    return addon.WarningRGB(db)
end

-- Returns whether the in-combat missing alert glows and whether it bounces.
function addon.MissingAlertParts(db)
    local alert = db.missingAlert or "both"
    return alert == "both" or alert == "glow", alert == "both" or alert == "bounce"
end

function addon.BorderRGB(db, warning)
    if warning then return addon.WarningRGB(db) end
    for _, choice in ipairs(addon.BorderColors) do
        if choice.key == db.borderColor then return unpack(choice.rgb) end
    end
    return 1, 1, 1
end

-- Swing timer bar layout: Forever's main-hand swing timer (Blizzard_SwingTimer)
-- rebuilt from the same atlases, with no Blizzard template or Edit Mode hooks.
-- Sizes come from settings, never from frame geometry, so the art is safe on
-- native aura buttons. Clients without the atlases get a drawn bronze frame.
addon.SwingInsetX, addon.SwingInsetY = 5, 4
-- Edit Mode's Modern main-hand timer: stored 213 x 15, added to the sliders' 213
-- and 15 minimums (Blizzard_EditMode's ConvertValueDiffFromMin).
addon.SwingDefaultWidth, addon.SwingDefaultHeight = 426, 30
addon.SwingLabel = "Seal Timer"
addon.SwingAtlas = {
    background = "ui-swingtimerbar-background",
    frame = "ui-swingtimerbar-frame",
    fill = "ui-swingtimerbar-filling-mainhand",
    pip = "ui-swingtimerbar-pip",
    shadow = "ui-swingtimerbar-textshadow-left",
}
local swingRings = {
    -- inset, thickness, color
    {0, 1, {0.15, 0.1, 0.04}},
    {1, 2, {0.34, 0.26, 0.17}},
    {3, 1, {0.04, 0.01, 0}},
}
local swingCorners = {"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT"}

function addon.HasSwingAtlas()
    return C_Texture and C_Texture.GetAtlasInfo
        and C_Texture.GetAtlasInfo(addon.SwingAtlas.frame) and true or false
end

-- True when the swing bar's label is the seal's name, or the missing-seal text,
-- instead of the fixed title.
function addon.SwingNamesSeal(db, missing)
    return db.displayStyle == "swing" and db.swingSealName == true
        and (not missing or db.showMissingText ~= false)
end

function addon.SwingIconShown(db)
    return db.displayStyle == "swing" and db.swingIcon == true
end

-- The swing bar's fill: its left edge from the frame's left, width, and
-- height. The seal icon, when shown, sits in the inset before it.
function addon.SwingBarArea(db)
    local width, height = addon.SwingSize(db)
    local fillHeight = height - 2 * addon.SwingInsetY
    local left = addon.SwingInsetX + (addon.SwingIconShown(db) and fillHeight + 1 or 0)
    return left, width - left - addon.SwingInsetX, fillHeight
end

-- Room for the swing bar's label, clear of the timer or an emblem.
function addon.SwingLabelWidth(db)
    local width = addon.SwingSize(db)
    local shift = addon.SwingBarArea(db) - addon.SwingInsetX
    local box = db.echoPosition ~= "above" and addon.EchoLayout(db)
    if not box then return width - 65 - shift end
    local sealBox = addon.SealBoxLayout(db)
    local left = math.min(box.x - box.width / 2, sealBox and sealBox.left or math.huge)
    return math.max(40, left - addon.SwingInsetX - 12 - shift)
end

-- Fill colors a seal can give the swing bar. The bar's own leaves the fill
-- as the bar texture draws it; the others tint a desaturated fill.
addon.SealBarColors = {
    {key = "default", label = "Bar's own color"},
    {key = "red", label = "Red", rgb = {1, 0.35, 0.2}},
    {key = "orange", label = "Orange", rgb = {1, 0.6, 0.1}},
    {key = "yellow", label = "Yellow", rgb = {1, 0.9, 0.4}},
    {key = "green", label = "Green", rgb = {0.4, 0.9, 0.35}},
    {key = "blue", label = "Blue", rgb = {0.35, 0.65, 1}},
    {key = "purple", label = "Purple", rgb = {0.7, 0.45, 1}},
    {key = "pink", label = "Paladin pink", rgb = {0.96, 0.55, 0.73}},
    {key = "white", label = "White", rgb = {1, 1, 1}},
}

function addon.SealColorsShown(db)
    return db.displayStyle == "swing" and db.swingSealColors == true
end

-- The color the seal gives the swing bar's fill, or nil for the bar's own.
function addon.SealBarRGB(db, seal)
    if not seal or not addon.SealColorsShown(db) then return nil end
    local choice = Choice(addon.SealBarColors, db[seal.colorKey])
    if choice and choice.rgb then return unpack(choice.rgb) end
end

-- The seal group of a readable aura name, by the names of all its ranks (a
-- rank can be named unlike its base spell). The tracker's aura names are the
-- names it queried, built the same way, so they stay readable in combat.
-- Complete once every rank's name has been read (a rank the client says does
-- not exist counts as read); a name matching no seal is then remembered as a
-- miss, so renders do not look it up again. While incomplete (names secret in
-- combat, or spell data still loading), it is rebuilt at most once a second.
-- New spell data clears it all; see ResetSealNames.
local sealsByName, sealsByNameComplete, sealsByNameBuilt = {}, false, nil
local function BuildSealsByName()
    if not (C_Spell and C_Spell.GetSpellName) then return end
    local now = GetTime and GetTime() or 0
    if sealsByNameBuilt and now - sealsByNameBuilt < 1 then return end
    sealsByNameBuilt = now
    local complete = true
    for _, seal in ipairs(addon.SealGroups) do
        for _, spellID in ipairs(seal.ids) do
            local name = C_Spell.GetSpellName(spellID)
            if name == nil then
                if not (C_Spell.DoesSpellExist and C_Spell.DoesSpellExist(spellID) == false) then
                    complete = false
                end
            elseif not addon.IsReadable(name) then complete = false
            elseif type(name) == "string" and not sealsByName[name] then sealsByName[name] = seal end
        end
    end
    sealsByNameComplete = complete
end

-- Forgets every name and miss, for when the client's spell data changes.
function addon.ResetSealNames()
    sealsByName, sealsByNameComplete, sealsByNameBuilt = {}, false, nil
end

function addon.SealGroupForName(name)
    if not addon.IsReadable(name) or type(name) ~= "string" then return nil end
    if sealsByName[name] == nil and not sealsByNameComplete then BuildSealsByName() end
    local seal = sealsByName[name]
    if seal == nil and sealsByNameComplete then sealsByName[name] = false end
    return seal or nil
end

-- Colors a fill for its seal, or in the layout's active color; alpha 0
-- leaves the fill invisible. Call after the fill texture is set.
function addon.ColorSealFill(bar, db, seal, alpha)
    local red, green, blue = addon.SealBarRGB(db, seal)
    local fill = bar:GetStatusBarTexture()
    if fill and fill.SetDesaturated then fill:SetDesaturated(red ~= nil) end
    if not red then red, green, blue = addon.ActiveBarRGB(db) end
    bar:SetStatusBarColor(red, green, blue, alpha or 1)
end

function addon.SwingSize(db)
    return db.swingWidth, db.swingHeight or addon.SwingDefaultHeight
end

local function Readable(value)
    return addon.IsReadable(value) and addon.IsFiniteNumber(value) and value > 0 and value or nil
end

-- Width, height, and display size that draw this bar exactly over Blizzard's
-- main-hand swing timer as currently sized in Edit Mode, clamped to the
-- settings' ranges. Blizzard's defaults when its bar is unavailable.
function addon.BlizzardSwingSize()
    local width, height, scale = addon.SwingDefaultWidth, addon.SwingDefaultHeight, 1
    local main = SwingTimerMainHandFrame
    if type(main) == "table" and main.GetSize and not (main.IsForbidden and main:IsForbidden()) then
        local ok, liveWidth, liveHeight, liveScale, parentScale = pcall(function()
            local w, h = main:GetSize()
            return w, h, main:GetEffectiveScale(), UIParent:GetEffectiveScale()
        end)
        liveWidth, liveHeight = Readable(liveWidth), Readable(liveHeight)
        liveScale, parentScale = Readable(liveScale), Readable(parentScale)
        if ok and liveWidth and liveHeight and liveScale and parentScale then
            width, height, scale = liveWidth, liveHeight, liveScale / parentScale
        end
    end
    return math.floor(math.max(213, math.min(852, width)) + 0.5),
        math.floor(math.max(15, math.min(60, height)) + 0.5),
        math.max(0.5, math.min(2, scale))
end

-- Sorts a Blizzard swing bar text into the timer (a number, like its idle
-- 0.0) or the label (words, like "Main Hand"). Empty or unreadable texts are
-- skipped, so a blank timer is never taken for the label.
local function SwingPart(text)
    if not addon.IsReadable(text) or type(text) ~= "string" then return nil end
    if text:match("^%s*%d+%.?%d*%s*$") then return "timer" end
    if text:match("%a") then return "label" end
end

local function CollectSwingFonts(frame, fonts, depth)
    for _, region in ipairs({frame:GetRegions()}) do
        if region.GetObjectType and region:GetObjectType() == "FontString" then
            local path, size, flags = region:GetFont()
            local part = SwingPart(region:GetText())
            if part and addon.IsReadable(path) and type(path) == "string" and Readable(size) then
                fonts[part] = fonts[part] or {path, size, addon.IsReadable(flags) and flags or ""}
            end
        end
    end
    if depth > 0 then
        for _, child in ipairs({frame:GetChildren()}) do CollectSwingFonts(child, fonts, depth - 1) end
    end
end

-- Font file, size, and outline of the label and timer on Blizzard's main-hand
-- swing timer, read live like its size; nil for a part it does not show.
function addon.BlizzardSwingFonts()
    local main = SwingTimerMainHandFrame
    if type(main) ~= "table" or not main.GetRegions or (main.IsForbidden and main:IsForbidden()) then return {} end
    local fonts = {}
    if not pcall(CollectSwingFonts, main, fonts, 2) then return {} end
    return fonts
end

-- Status lines comparing Blizzard's main-hand swing timer with this bar: its
-- size, scale relative to UIParent, and every text with its font.
function addon.DescribeBlizzardSwing()
    local main = SwingTimerMainHandFrame
    if type(main) ~= "table" or not main.GetSize or (main.IsForbidden and main:IsForbidden()) then
        return {"Blizzard swing timer: not found."}
    end
    local lines = {}
    local function Scan(frame, depth)
        for _, region in ipairs({frame:GetRegions()}) do
            if region.GetObjectType and region:GetObjectType() == "FontString" then
                local path, size, flags = region:GetFont()
                lines[#lines + 1] = string.format("  text %q: %s %s %s, justify %s, shown %s",
                    tostring(region:GetText()), tostring(path), tostring(size), tostring(flags),
                    tostring(region:GetJustifyH()), tostring(region:IsShown()))
            end
        end
        if depth > 0 then
            for _, child in ipairs({frame:GetChildren()}) do Scan(child, depth - 1) end
        end
    end
    local ok, problem = pcall(function()
        local width, height = main:GetSize()
        lines[1] = string.format("Blizzard swing timer: %s x %s, scale %s vs UIParent, shown %s.",
            tostring(width), tostring(height),
            tostring(main:GetEffectiveScale() / UIParent:GetEffectiveScale()), tostring(main:IsShown()))
        Scan(main, 2)
    end)
    if not ok then lines[#lines + 1] = "  unreadable: " .. tostring(problem) end
    return lines
end

local function ValidSwingFont(font)
    return type(font) == "table" and type(font[1]) == "string" and font[1] ~= ""
        and addon.IsFiniteNumber(font[2]) and font[2] > 0 and type(font[3]) == "string"
end

-- Keeps only well-formed remembered fonts; see ReadSwingFonts.
function addon.NormalizeSwingFonts(db)
    -- A test build saved fonts read at any moment, in combat too; drop them.
    db.swingFonts = nil
    local saved = type(db.blizzardSwingFonts) == "table" and db.blizzardSwingFonts or {}
    for key in pairs(saved) do
        if (key ~= "label" and key ~= "timer") or not ValidSwingFont(saved[key]) then saved[key] = nil end
    end
    db.blizzardSwingFonts = saved
    addon.SavedSwingFonts = saved
    -- Players already on the swing layout from 0.1.30 never choose it again,
    -- and a read can miss a blank text, so a missing font is read at a
    -- later redraw; see MatchSwingFont.
    addon.SwingFontsPending = db.displayStyle == "swing" and not addon.SwingFontsComplete()
end

function addon.SwingFontsComplete()
    local saved = addon.SavedSwingFonts
    return saved ~= nil and ValidSwingFont(saved.label) and ValidSwingFont(saved.timer)
end

local function Idle()
    if InCombatLockdown and InCombatLockdown() then return false end
    return not (UnitAffectingCombat and UnitAffectingCombat("player"))
end

-- Reads the fonts of Blizzard's main-hand swing timer and remembers them for
-- every later layout, across sessions. Called when the swing layout is
-- chosen, and at redraws while a font is still missing: Blizzard's texts
-- change while it runs (blank right after login, others fill in during
-- combat), so a remembered font is never read again at a redraw. Out of
-- combat only; with missingOnly, fills in only fonts not yet remembered.
-- Stays pending until both the label and timer are remembered. Returns
-- whether it read any.
function addon.ReadSwingFonts(missingOnly)
    local saved = addon.SavedSwingFonts
    if not saved or not Idle() then return false end
    local fonts, read = addon.BlizzardSwingFonts(), false
    for _, part in ipairs({"label", "timer"}) do
        local font = fonts[part]
        if ValidSwingFont(font) and not (missingOnly and ValidSwingFont(saved[part])) then
            saved[part], read = {font[1], font[2], font[3]}, true
        end
    end
    addon.SwingFontsPending = not addon.SwingFontsComplete()
    return read
end

-- Gives a swing bar text Blizzard's remembered font as its game default, which
-- the Font, Outline, and size settings then change as usual. Call after
-- SetFontObject. Without a remembered font the font object's stays.
function addon.MatchSwingFont(region, part)
    if addon.SwingFontsPending then addon.ReadSwingFonts(true) end
    local saved = addon.SavedSwingFonts
    local font = saved and ValidSwingFont(saved[part]) and saved[part]
    if font then region:SetFont(font[1], font[2], font[3]) end
end

-- Fill texture for the bar: the main-hand fill unless a texture is chosen.
function addon.SwingFill(db)
    if db.statusbar == "default" and addon.HasSwingAtlas() then return addon.SwingAtlas.fill end
end

-- Active fill color: the atlas fill keeps its own color; plain fills are gold.
function addon.ActiveBarRGB(db)
    if db.displayStyle == "swing" and addon.SwingFill(db) then return 1, 1, 1 end
    return 1, 0.72, 0.25
end

function addon.CreateSwingArt(parent, bar)
    local art = {back = parent:CreateTexture(nil, "BACKGROUND"),
        frame = parent:CreateTexture(nil, "BACKGROUND", nil, 1), edges = {}, corners = {},
        shadow = bar:CreateTexture(nil, "OVERLAY"), pip = bar:CreateTexture(nil, "OVERLAY", nil, 1)}
    for index = 1, #swingRings * 4 do art.edges[index] = parent:CreateTexture(nil, "BORDER") end
    for index = 1, #swingCorners do art.corners[index] = parent:CreateTexture(nil, "BORDER", nil, 1) end
    return art
end

local function StyleDrawnFrame(art, parent, shown)
    for _, texture in ipairs(art.edges) do texture:SetShown(shown) end
    for _, texture in ipairs(art.corners) do texture:SetShown(shown) end
    if not shown then return end
    for ring, definition in ipairs(swingRings) do
        local inset, size, rgb = unpack(definition)
        local top, bottom, left, right = unpack(art.edges, ring * 4 - 3, ring * 4)
        for _, texture in ipairs({top, bottom, left, right}) do
            texture:ClearAllPoints()
            texture:SetColorTexture(rgb[1], rgb[2], rgb[3], 1)
        end
        top:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -inset)
        top:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -inset, -inset)
        top:SetHeight(size)
        bottom:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", inset, inset)
        bottom:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset)
        bottom:SetHeight(size)
        left:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -inset - size)
        left:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", inset, inset + size)
        left:SetWidth(size)
        right:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -inset, -inset - size)
        right:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset + size)
        right:SetWidth(size)
    end
    -- Bright gold glints sit on the bronze band at each corner.
    for index, point in ipairs(swingCorners) do
        local texture = art.corners[index]
        texture:ClearAllPoints()
        texture:SetSize(2, 2)
        texture:SetPoint(point, parent, point, point:find("LEFT", 1, true) and 1 or -1,
            point:find("TOP", 1, true) and -1 or 1)
        texture:SetColorTexture(0.95, 0.83, 0.66, 1)
    end
end

-- Call after the bar's fill texture is set; the pip follows the fill's edge.
function addon.StyleSwingArt(art, parent, bar, db, missing)
    local shown = db.displayStyle == "swing"
    local atlas = shown and addon.HasSwingAtlas()
    local framed = shown and db.border ~= "none"
    art.back:SetShown(shown)
    art.frame:SetShown(atlas and framed)
    art.shadow:SetShown(atlas)
    -- Like Blizzard's, the pip shows only while a timer runs.
    art.pip:SetShown(atlas and not missing)
    StyleDrawnFrame(art, parent, framed and not atlas)
    if not shown then return end
    art.back:ClearAllPoints()
    if atlas then
        art.back:SetAtlas(addon.SwingAtlas.background)
        art.back:SetAllPoints(parent)
        art.frame:SetAtlas(addon.SwingAtlas.frame)
        art.frame:ClearAllPoints()
        art.frame:SetAllPoints(parent)
        art.shadow:SetAtlas(addon.SwingAtlas.shadow)
        art.shadow:ClearAllPoints()
        art.shadow:SetPoint("TOPLEFT", bar, "TOPLEFT")
        art.shadow:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT")
        local _, barWidth = addon.SwingBarArea(db)
        art.shadow:SetWidth(math.min(171, barWidth))
        art.pip:SetAtlas(addon.SwingAtlas.pip, true)
        art.pip:ClearAllPoints()
        art.pip:SetPoint("RIGHT", bar:GetStatusBarTexture(), "RIGHT", 0, 0)
    else
        art.back:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
        art.back:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -1, 1)
        art.back:SetColorTexture(0.05, 0.04, 0.03, 0.85)
    end
end

-- The combat alert's glow. Icons use the game's square button glow; stretched
-- over a wide bar that is a gold smear, so the bar layouts have a halo of their
-- own: fixed-size corners joined by stretched straight edges, clear inside.
-- The sizes must match scripts/make_swing_glow.py.
local glowReach, glowCorner, glowCoord = 12, 16, 48 / 128
local glowSpans = {{0, glowCoord}, {glowCoord, 1 - glowCoord}, {1 - glowCoord, 1}}
local glowPieces = {
    -- column, row, and the two points that place the piece
    {1, 1, "TOPLEFT"}, {3, 1, "TOPRIGHT"}, {1, 3, "BOTTOMLEFT"}, {3, 3, "BOTTOMRIGHT"},
    {2, 1, "TOPLEFT", "TOPRIGHT", glowCorner, 0}, {2, 3, "BOTTOMLEFT", "BOTTOMRIGHT", glowCorner, 0},
    {1, 2, "TOPLEFT", "BOTTOMLEFT", 0, glowCorner}, {3, 2, "TOPRIGHT", "BOTTOMRIGHT", 0, glowCorner},
}

-- Returns the hidden glow and its pulse animation.
function addon.CreateAlertGlow(parent)
    local glow = CreateFrame("Frame", nil, parent)
    local function Piece(file)
        local texture = glow:CreateTexture(nil, "OVERLAY")
        texture:SetTexture(file)
        texture:SetBlendMode("ADD")
        texture:SetVertexColor(1, 0.65, 0.1)
        return texture
    end
    glow.square = Piece("Interface\\Buttons\\UI-ActionButton-Border")
    glow.square:SetAllPoints(glow)
    glow.halo = {}
    for index, definition in ipairs(glowPieces) do
        local column, row, first, second, x, y = unpack(definition)
        local texture = Piece("Interface\\AddOns\\PallySealCooldowns\\SwingGlow")
        texture:SetTexCoord(glowSpans[column][1], glowSpans[column][2], glowSpans[row][1], glowSpans[row][2])
        texture:SetSize(glowCorner, glowCorner)
        texture:SetPoint(first, glow, first, x or 0, -(y or 0))
        if second then texture:SetPoint(second, glow, second, -x, y) end
        glow.halo[index] = texture
    end
    glow:Hide()
    local pulse = glow:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local fade = pulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(0.35)
    fade:SetToAlpha(1)
    fade:SetDuration(0.45)
    fade:SetSmoothing("IN_OUT")
    return glow, pulse
end

-- The halo goes around the whole tracker on both bar layouts, icon included;
-- the square glow around the icon on the others.
function addon.StyleAlertGlow(glow, frame, icon, db)
    local small = db.displayStyle == "bar"
    local wide = small or db.displayStyle == "swing"
    local target, reach = wide and frame or icon, wide and glowReach or 20
    -- The small bar's icon border and metal outline reach past its frame.
    if small then reach = reach + 3 end
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", target, "TOPLEFT", -reach, reach)
    glow:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", reach, -reach)
    glow.square:SetShown(not wide)
    for _, texture in ipairs(glow.halo) do texture:SetShown(wide) end
end

function addon.ApplyFont(region, db, size)
    local originalPath, originalSize, originalFlags = region:GetFont()
    local path = addon.MediaPath("font", db.font) or originalPath
    local flags = db.outline
    if flags == "default" then flags = originalFlags or "" end
    if flags == "none" then flags = "" end
    local targetSize = size > 0 and size or originalSize
    if not region:SetFont(path, targetSize, flags) then
        region:SetFont(originalPath, targetSize, flags)
    end
    local offset = db.fontShadow and 1 or 0
    region:SetShadowOffset(offset, -offset)
end
