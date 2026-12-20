local addon = {}
assert(loadfile("PallySealCooldowns/SealLogic.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Appearance.lua"))("PallySealCooldowns", addon)
local db = {timerSize = math.huge, nameSize = -5, borderSize = 0 / 0,
    font = "media:Missing", border = "invalid", outline = "invalid", threshold = 7}
addon.NormalizeAppearance(db)
assert(db.timerSize == 0 and db.nameSize == 0 and db.borderSize == 2)
assert(db.font == "media:Missing" and db.border == "default" and db.outline == "default")
assert(addon.MediaPath("font", db.font) == nil, "Missing packs fall back without losing selection")
assert(#addon.MediaChoices("font") == 4)
local paths = {font = {Community = "community.ttf"}, border = {Community = "community.tga"},
    statusbar = {Community = "bar.tga"}}
local media = {
    List = function() return {"Community"} end,
    Fetch = function(_, kind, name, noDefault)
        assert(noDefault == true)
        return paths[kind][name]
    end,
}
LibStub = function(name, silent)
    assert(name == "LibSharedMedia-3.0" and silent)
    return media
end
assert(#addon.MediaChoices("font") == 5, "Media registered later appears on the next query")
assert(addon.MediaPath("font", "media:Community") == "community.ttf")
assert(addon.MediaPath("border", "media:Community") == "community.tga")
assert(addon.MediaPath("statusbar", "media:Community") == "bar.tga")
local applied, shadow
local region = {
    GetFont = function() return "default.ttf", 12, "OUTLINE" end,
    SetFont = function(_, path, size, flags)
        if path == "community.ttf" then return false end
        applied = {path, size, flags}
        return true
    end,
    SetShadowOffset = function(_, x, y) shadow = {x, y} end,
}
db.font, db.timerSize, db.outline, db.fontShadow = "media:Community", 20, "none", false
addon.ApplyFont(region, db, db.timerSize)
assert(applied[1] == "default.ttf" and applied[2] == 20 and applied[3] == "")
assert(shadow[1] == 0 and shadow[2] == 0, "Text shadow can be disabled")
addon.ApplyPreset(db, "contrast")
assert(db.borderSize == 3 and db.outline == "THICKOUTLINE" and db.threshold == 7)
db.borderColor = "black"
local r, g, b = addon.BorderRGB(db, true)
assert(r == 1 and g == 0.35 and b == 0.2, "Warnings override custom border colors")
db.warningColor = "yellow"
r, g, b = addon.BorderRGB(db, true)
assert(r == 1 and g == 0.9 and b == 0.2, "Border warnings follow the chosen warning color")
db.warningColor = "invalid"
addon.NormalizeAppearance(db)
assert(db.warningColor == "red", "Invalid warning colors repair to red")
db.warningColor = "orange"
addon.ApplyPreset(db, "contrast")
assert(db.warningColor == "orange", "Presets keep the refresh warning's color")
db.displayStyle = "swing"
addon.ApplyPreset(db, "default")
assert(db.warningColor == "orange", "Default on the swing bar keeps the warning color too")
db.displayStyle, db.warningColor = nil, "red"
addon.ApplyPreset(db, "default")
addon.ApplyFont(region, db, db.timerSize)
assert(applied[2] == 12 and applied[3] == "OUTLINE", "Default restores layout font settings")
LibStub = nil
assert(addon.MediaPath("font", "media:Community") == nil)
for _, choice in ipairs(addon.PresetChoices) do
    addon.ApplyPreset(db, "contrast")
    addon.ApplyPreset(db, choice.key)
    local snapshot = {}
    for key, value in pairs(db) do snapshot[key] = value end
    addon.NormalizeAppearance(db)
    addon.ApplyPreset(db, choice.key)
    for key, value in pairs(snapshot) do
        assert(db[key] == value, "Preset must be valid and repeatable: " .. choice.key)
    end
    for _, kind in ipairs({"font", "border", "statusbar"}) do
        local key = db[kind]
        assert(key == "default" or key == "none" or addon.MediaPath(kind, key),
            "Presets must work without SharedMedia: " .. choice.key)
    end
    assert(db.threshold == 7, "Presets must preserve warning settings")
end
addon.ApplyPreset(db, "clean")
addon.ApplyPreset(db, "unknown")
assert(db.font == "arial" and db.border == "none", "Unknown presets must not change settings")
-- Swing timer bar: presets change only text and keep Blizzard's bar art.
local swingDb = {displayStyle = "swing", statusbar = "default", border = "default",
    borderColor = "white", borderSize = 2}
addon.NormalizeAppearance(swingDb)
addon.ApplyPreset(swingDb, "minimal")
assert(swingDb.statusbar == "default" and swingDb.border == "default" and swingDb.borderSize == 2,
    "Swing presets keep the atlas fill and frame")
assert(swingDb.outline == "none" and swingDb.fontShadow == false, "Swing presets still style text")
swingDb.statusbar = "flat"
addon.ApplyPreset(swingDb, "clean")
assert(swingDb.statusbar == "flat", "A chosen bar texture is the user's, not the preset's")
local function Keys(list)
    local keys = {}
    for _, choice in ipairs(list) do keys[#keys + 1] = choice.key end
    return table.concat(keys, ",")
end
-- On the swing bar, Default restores Blizzard's swing timer look in full.
swingDb.border, swingDb.font, swingDb.outline, swingDb.timerSize = "none", "arial", "OUTLINE", 20
swingDb.swingWidth, swingDb.scale, swingDb.missingSymbol, swingDb.threshold = 600, 1.5, "bang", 9
swingDb.barCountdown = true
addon.ApplyPreset(swingDb, "default")
assert(swingDb.statusbar == "default" and swingDb.border == "default", "Default restores the swing bar art")
assert(swingDb.font == "default" and swingDb.outline == "default" and swingDb.timerSize == 0,
    "Default restores the default text")
assert(swingDb.missingSymbol == "zero" and swingDb.barCountdown == false,
    "Default on the swing bar fills like Blizzard's and shows its idle 0.0")
assert(swingDb.swingWidth == 600 and swingDb.scale == 1.5, "Like every preset, Default keeps the size")
assert(swingDb.threshold == 9, "Default keeps warning settings")
local iconDb = {displayStyle = "icon", missingSymbol = "bang", barCountdown = true}
addon.NormalizeAppearance(iconDb)
addon.ApplyPreset(iconDb, "default")
assert(iconDb.missingSymbol == "bang" and iconDb.barCountdown == true,
    "Default on other layouts leaves the missing symbol and fill direction")
assert(Keys(addon.PresetChoicesFor(swingDb)) == "default,minimal,contrast,clean",
    "Border-look presets are hidden for the swing bar")
assert(Keys(addon.PresetChoicesFor({displayStyle = "icon"})) == "default,minimal,contrast,gold,pink,clean")
-- Layout and missing-seal options normalize independently of presets.
local display = {displayStyle = "wide", missingAlert = "spin", missingSymbol = 3,
    missingIcon = "unknown", showIconBar = false, hideWhenMissing = "yes"}
addon.NormalizeDisplayOptions(display)
assert(display.displayStyle == "icon" and display.missingAlert == "both")
assert(display.missingSymbol == "bang" and display.missingIcon == "might")
assert(display.showIconBar == false and display.showMissingText == true)
assert(display.hideWhenMissing == false, "Only a true value hides the missing tracker")
local swing = {displayStyle = "swing"}
addon.NormalizeDisplayOptions(swing)
assert(swing.displayStyle == "swing", "The swing timer bar layout is kept")
local migrated = {displayStyle = "icon", cdmStyle = true}
addon.NormalizeDisplayOptions(migrated)
assert(migrated.displayStyle == "essential" and migrated.cdmStyle == nil,
    "The test-build Essential checkbox becomes the Essential layout")
for alert, parts in pairs({both = {true, true}, glow = {true, false},
    bounce = {false, true}, none = {false, false}}) do
    local glow, bounce = addon.MissingAlertParts({missingAlert = alert})
    assert(glow == parts[1] and bounce == parts[2], "Alert parts for " .. alert)
end
assert(addon.MissingSymbol({missingSymbol = "bang"}) == "!")
assert(addon.MissingSymbol({missingSymbol = "none"}) == "")
assert(addon.MissingSymbol({missingSymbol = "zero"}) == "0.0")
-- The swing bar defaults to Blizzard's Modern main-hand size, within its Edit Mode range.
local swingSize = {}
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingWidth == 426, "Default width is Blizzard's")
local swingWidth, swingHeight = addon.SwingSize(swingSize)
assert(swingWidth == 426 and swingHeight == 30)
swingSize.swingWidth = 9000
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingWidth == 852)
swingSize.swingWidth = 10
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingWidth == 213)
swingSize.swingWidth = 0 / 0
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingWidth == 426, "An invalid width repairs to the default")
assert(swingSize.swingHeight == 30, "Default height is Blizzard's")
swingSize.swingHeight = 100
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingHeight == 60 and select(2, addon.SwingSize(swingSize)) == 60, "Height is clamped")
swingSize.swingHeight = 0 / 0
addon.NormalizeDisplayOptions(swingSize)
assert(swingSize.swingHeight == 30, "An invalid height repairs to the default")
-- Match Blizzard's size copies the main-hand bar as sized in Edit Mode.
UIParent = {GetEffectiveScale = function() return 0.8 end}
SwingTimerMainHandFrame = {
    GetSize = function() return 500.4, 40 end,
    GetEffectiveScale = function() return 0.96 end,
}
local copied = {displayStyle = "swing", barCountdown = true, swingWidth = 300, swingHeight = 20, scale = 1}
addon.NormalizeAppearance(copied)
addon.ApplyPreset(copied, "default")
assert(copied.swingWidth == 300 and copied.swingHeight == 20 and copied.scale == 1,
    "Default does not resize the swing bar")
addon.MatchBlizzardSwingSize(copied)
assert(copied.swingWidth == 500 and copied.swingHeight == 40 and math.abs(copied.scale - 1.2) < 1e-9,
    "Match Blizzard's size matches the live main-hand bar")
SwingTimerMainHandFrame = {GetSize = function() error("unavailable") end}
addon.MatchBlizzardSwingSize(copied)
assert(copied.swingWidth == 426 and copied.swingHeight == 30 and copied.scale == 1,
    "Match Blizzard's size falls back to Blizzard's defaults")
SwingTimerMainHandFrame, UIParent = nil, nil
-- The swing bar's texts take Blizzard's main-hand bar's fonts as their default,
-- read only when the swing layout is chosen (or once for upgraders).
addon.SavedSwingFonts, addon.SwingFontsPending = nil, nil
local function FontString(path, size, flags, text, justify)
    local font = {path, size, flags}
    return {
        GetObjectType = function() return "FontString" end,
        GetFont = function() return font[1], font[2], font[3] end,
        SetFont = function(_, p, s, f) font = {p, s, f} return true end,
        GetText = function() return text end,
        GetJustifyH = function() return justify end,
    }
end
local texture = {GetObjectType = function() return "Texture" end}
local blizzardTimer = FontString("Fonts\\ARIALN.TTF", 13, "OUTLINE", "0.0", "CENTER")
local idleBlizzardBar = {
    -- A blank, larger text listed first must not be taken for the label.
    GetRegions = function()
        return texture, FontString("Fonts\\ARIALN.TTF", 18, "OUTLINE", "", "LEFT"),
            FontString("Fonts\\FRIZQT__.TTF", 11, "", "Main Hand", "LEFT")
    end,
    GetChildren = function()
        return {GetRegions = function() return blizzardTimer end, GetChildren = function() end}
    end,
}
SwingTimerMainHandFrame = idleBlizzardBar
local fonts = {displayStyle = "bar"}
addon.NormalizeDisplayOptions(fonts)
assert(not addon.SwingFontsPending, "Other layouts never read Blizzard's fonts by themselves")
local ours = FontString("Fonts\\FRIZQT__.TTF", 10, "", "", "LEFT")
addon.MatchSwingFont(ours, "timer")
assert(select(2, ours:GetFont()) == 10 and next(fonts.blizzardSwingFonts) == nil,
    "A redraw does not read Blizzard's fonts")
local inCombat = true
UnitAffectingCombat = function() return inCombat end
assert(addon.ReadSwingFonts() == false and next(fonts.blizzardSwingFonts) == nil,
    "Choosing the layout in combat reads nothing")
inCombat = false
assert(addon.ReadSwingFonts() == true, "Choosing the swing layout reads Blizzard's fonts")
addon.MatchSwingFont(ours, "timer")
assert(select(2, ours:GetFont()) == 13 and select(3, ours:GetFont()) == "OUTLINE",
    "The timer copies Blizzard's numeric timer text")
addon.MatchSwingFont(ours, "label")
assert(ours:GetFont() == "Fonts\\FRIZQT__.TTF" and select(2, ours:GetFont()) == 11,
    "The label copies Blizzard's weapon label")
-- Blizzard's texts change while it runs; redraws keep the fonts read before.
SwingTimerMainHandFrame = {GetRegions = function()
    return FontString("Fonts\\ARIALN.TTF", 16, "", "Off Hand", "LEFT")
end, GetChildren = function() end}
addon.MatchSwingFont(ours, "label")
assert(select(2, ours:GetFont()) == 11, "Later changes to Blizzard's texts do not change the bar")
SwingTimerMainHandFrame = {GetRegions = function() error("forbidden") end}
assert(addon.ReadSwingFonts() == false and fonts.blizzardSwingFonts.timer[2] == 13,
    "A failed read keeps the remembered fonts")
UIParent = {GetEffectiveScale = function() return 1 end}
addon.MatchBlizzardSwingSize(fonts)
assert(fonts.blizzardSwingFonts.timer[2] == 13, "Match Blizzard's size leaves the fonts alone")
UIParent = nil
-- Saved fonts are checked on load; the first test build's are dropped.
local remembered = {displayStyle = "swing", swingFonts = {timer = {"Fonts\\ARIALN.TTF", 18, "OUTLINE"}},
    blizzardSwingFonts = {label = {"", 0, ""}, timer = {"Fonts\\ARIALN.TTF", 14, "OUTLINE"}, junk = 1}}
addon.NormalizeDisplayOptions(remembered)
assert(remembered.swingFonts == nil, "Fonts saved by the test build are dropped")
assert(remembered.blizzardSwingFonts.label == nil and remembered.blizzardSwingFonts.junk == nil
    and remembered.blizzardSwingFonts.timer[2] == 14, "Only well-formed remembered fonts are kept")
assert(addon.SwingFontsPending, "A font still missing, here the label, is read at a later redraw")
remembered.blizzardSwingFonts.label = {"Fonts\\FRIZQT__.TTF", 11, ""}
addon.NormalizeDisplayOptions(remembered)
assert(not addon.SwingFontsPending, "Both fonts remembered mean no read")
-- Upgraders already on the swing layout get a read at a redraw, out of combat.
local upgraded = {displayStyle = "swing"}
addon.NormalizeDisplayOptions(upgraded)
assert(addon.SwingFontsPending, "An upgrader on the swing layout is due a read")
local labelOnlyBar = {GetRegions = function()
    return FontString("Fonts\\FRIZQT__.TTF", 11, "", "Main Hand", "LEFT"),
        FontString("Fonts\\ARIALN.TTF", 13, "OUTLINE", "", "CENTER")
end, GetChildren = function() end}
SwingTimerMainHandFrame = labelOnlyBar
addon.MatchSwingFont(ours, "label")
assert(addon.SwingFontsPending and upgraded.blizzardSwingFonts.label[2] == 11
    and upgraded.blizzardSwingFonts.timer == nil,
    "A blank Blizzard timer leaves the timer font pending, the label read")
SwingTimerMainHandFrame = {GetRegions = function()
    return FontString("Fonts\\ARIALN.TTF", 16, "", "Off Hand", "LEFT"), blizzardTimer
end, GetChildren = function() end}
inCombat = true
addon.MatchSwingFont(ours, "timer")
assert(addon.SwingFontsPending and upgraded.blizzardSwingFonts.timer == nil, "Pending reads wait for the end of combat")
inCombat = false
local upgradedTimer = FontString("Fonts\\FRIZQT__.TTF", 10, "", "", "LEFT")
addon.MatchSwingFont(upgradedTimer, "timer")
assert(not addon.SwingFontsPending and upgraded.blizzardSwingFonts.timer[2] == 13
    and select(2, upgradedTimer:GetFont()) == 13, "The missing font is filled in and used at once")
assert(upgraded.blizzardSwingFonts.label[2] == 11, "A pending read never replaces a remembered font")
-- Choosing the swing layout while Blizzard's timer is blank: the label is
-- read now and the timer at a later redraw, not given up on.
local chosen = {displayStyle = "bar"}
addon.NormalizeDisplayOptions(chosen)
SwingTimerMainHandFrame = labelOnlyBar
chosen.displayStyle = "swing"
addon.SwingFontsPending = true
assert(addon.ReadSwingFonts() == true and addon.SwingFontsPending and chosen.blizzardSwingFonts.timer == nil,
    "A label-only read keeps the timer pending")
SwingTimerMainHandFrame = idleBlizzardBar
addon.MatchSwingFont(upgradedTimer, "timer")
assert(not addon.SwingFontsPending and chosen.blizzardSwingFonts.timer[2] == 13,
    "The timer font is read once Blizzard shows it")
addon.SavedSwingFonts, addon.SwingFontsPending, UnitAffectingCombat = nil, nil, nil
SwingTimerMainHandFrame = nil
assert(addon.DescribeBlizzardSwing()[1] == "Blizzard swing timer: not found.")
-- /psc status lists the live bar's size and every text with its font.
local described = FontString("Fonts\\ARIALN.TTF", 13, "OUTLINE", "0.0", "RIGHT")
described.IsShown = function() return true end
UIParent = {GetEffectiveScale = function() return 0.8 end}
SwingTimerMainHandFrame = {
    GetSize = function() return 426, 30 end,
    GetEffectiveScale = function() return 0.8 end,
    IsShown = function() return true end,
    GetRegions = function() return texture, described end,
    GetChildren = function() end,
}
local lines = addon.DescribeBlizzardSwing()
assert(lines[1] == "Blizzard swing timer: 426 x 30, scale 1 vs UIParent, shown true.", lines[1])
assert(lines[2] and lines[2]:find('"0.0"', 1, true) and lines[2]:find("ARIALN.TTF 13 OUTLINE", 1, true),
    "Each Blizzard text is listed with its font")
SwingTimerMainHandFrame = {GetSize = function() error("forbidden") end}
assert(addon.DescribeBlizzardSwing()[1]:find("unreadable", 1, true), "Unreadable bars are reported, not raised")
SwingTimerMainHandFrame, UIParent = nil, nil
assert(addon.MissingIconPath({missingIcon = "might"}):find("Spell_Holy_SealOfMight", 1, true))
assert(addon.MissingIconPath({missingIcon = "command"}):find("Ability_Warrior_InnerRage", 1, true))
local furyIconDb = {missingIcon = "fury"}
addon.NormalizeDisplayOptions(furyIconDb)
assert(furyIconDb.missingIcon == "fury" and addon.MissingIconPath(furyIconDb) == 135957,
    "Seal of Fury is a placeholder choice and survives loading")
-- Swing bar seal icon: off by default; it takes a square of the inset and
-- the fill, label room, and swing line start after it.
local swingIconDb = {displayStyle = "swing", swingIcon = "yes", echoPosition = "above"}
addon.NormalizeDisplayOptions(swingIconDb)
assert(swingIconDb.swingIcon == false and swingIconDb.swingSealColors == false, "Both options start off")
local left, width, height = addon.SwingBarArea(swingIconDb)
assert(left == 5 and width == 416 and height == 22, "Without the icon the fill keeps Blizzard's insets")
local labelWithout = addon.SwingLabelWidth(swingIconDb)
swingIconDb.swingIcon = true
left, width, height = addon.SwingBarArea(swingIconDb)
assert(left == 28 and width == 393 and height == 22, "The fill starts 1 px after a 22 px icon")
assert(addon.SwingLabelWidth(swingIconDb) == labelWithout - 23, "The label loses the icon's room")
swingIconDb.displayStyle = "bar"
assert(not addon.SwingIconShown(swingIconDb), "Only the swing layout shows the icon")
-- Seal colors: every seal starts with its Echo's color; invalid ones repair.
local colorDb = {displayStyle = "swing", swingColorFury = "plaid", swingColorWisdom = "pink"}
addon.NormalizeDisplayOptions(colorDb)
local defaults = {command = "orange", fury = "red", justice = "purple", light = "white",
    righteousness = "yellow", wisdom = "pink", crusader = "green"}
local ranks = {}
for _, seal in ipairs(addon.SealGroups) do
    assert(colorDb[seal.colorKey] == defaults[seal.key], "Default color for " .. seal.key)
    for _, id in ipairs(seal.ids) do
        assert(not ranks[id], "Each rank belongs to one seal")
        ranks[id] = seal.key
    end
    assert(ranks[seal.base] == seal.key, "A seal's base spell is one of its ranks")
end
assert(ranks[20375] == "command" and ranks[20154] == "righteousness" and ranks[1311649] == "fury")
local fury = addon.SealGroups[2]
assert(fury.key == "fury" and addon.SealBarRGB(colorDb, fury) == nil, "Off: the bar keeps its own color")
colorDb.swingSealColors = true
local red, green, blue = addon.SealBarRGB(colorDb, fury)
assert(red == 1 and green == 0.35 and blue == 0.2)
colorDb.swingColorFury = "default"
assert(addon.SealBarRGB(colorDb, fury) == nil, "Bar's own color leaves the fill alone")
assert(addon.SealBarRGB(colorDb, nil) == nil, "An unknown seal keeps the bar's color")
colorDb.swingColorFury, colorDb.displayStyle = "red", "bar"
assert(addon.SealBarRGB(colorDb, fury) == nil, "Seal colors are for the swing bar only")
colorDb.displayStyle = "swing"
-- A colored fill is desaturated so the color reads true; the bar's own is not.
local fillTexture = {SetDesaturated = function(self, value) self.desaturated = value end}
local fillBar = {GetStatusBarTexture = function() return fillTexture end,
    SetStatusBarColor = function(self, ...) self.color = {...} end}
addon.ColorSealFill(fillBar, colorDb, fury)
assert(fillTexture.desaturated == true and fillBar.color[2] == 0.35 and fillBar.color[4] == 1)
colorDb.swingColorFury = "default"
addon.ColorSealFill(fillBar, colorDb, fury)
local _, ownGreen = addon.ActiveBarRGB(colorDb)
assert(fillTexture.desaturated == false and fillBar.color[2] == ownGreen and ownGreen == 0.72,
    "Bar's own color: a plain fill keeps its gold, untinted")
addon.ColorSealFill(fillBar, colorDb, fury, 0)
assert(fillBar.color[4] == 0, "Alpha passes through")
-- The fallback tracker finds a seal by the name of any of its ranks.
assert(addon.SealGroupForName("Seal of Fury") == nil, "No spell names, no seal")
local lookups, secretID, unloadedID, now = 0, 20154, nil, 100
GetTime = function() return now end
issecretvalue = function(value) return value == "secret" end
C_Spell = {GetSpellName = function(id)
    lookups = lookups + 1
    if id == secretID then return "secret" end
    if id == unloadedID then return nil end
    return id == 20163 and "Seal of Fury" or "Rank " .. id
end}
assert(addon.SealGroupForName("Seal of Fury") == fury)
now = now + 1
assert(addon.SealGroupForName("Rank 1311649") == fury, "A rank named unlike its base spell is matched")
assert(addon.SealGroupForName("Unknown") == nil and addon.SealGroupForName(nil) == nil)
local before = lookups
assert(addon.SealGroupForName("Unknown") == nil and lookups == before,
    "While a rank's name is unreadable, rebuilds wait a second")
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil and lookups > before,
    "While a rank's name is unreadable, a miss is looked up again")
-- Spell data not loaded yet: a nil name keeps the lookup incomplete.
secretID, unloadedID = nil, 20375
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil)
before = lookups
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil and lookups > before,
    "A rank whose name is not loaded keeps misses from being remembered")
unloadedID = nil
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil, "Once the rank loads, the lookup completes")
before = lookups
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil and lookups == before,
    "Once every name is read, a miss is remembered")
assert(addon.SealGroupForName("Rank 20154").key == "righteousness", "The rank read late is matched")
-- A rank the client says does not exist counts as read.
addon.ResetSealNames()
unloadedID = 20375
C_Spell.DoesSpellExist = function(id) return id ~= unloadedID end
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil)
before = lookups
now = now + 1
assert(addon.SealGroupForName("Unknown") == nil and lookups == before,
    "A rank missing from the client does not keep the lookup incomplete")
-- New spell data forgets remembered misses.
assert(addon.SealGroupForName("Seal of Late") == nil)
C_Spell.GetSpellName = function(id)
    return id == 20375 and "Seal of Late" or id == 20163 and "Seal of Fury" or "Rank " .. id
end
unloadedID = nil
addon.ResetSealNames()
assert(addon.SealGroupForName("Seal of Late") ~= nil, "After a reset, a former miss is looked up again")
assert(addon.SealGroupForName("Seal of Fury") == fury)
C_Spell, issecretvalue, GetTime = nil, nil, nil
assert(addon.SealGroupForName("Seal of Fury") == fury, "Found names are remembered")
io.write("Appearance tests passed.\n")
