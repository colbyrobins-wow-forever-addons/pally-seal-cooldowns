local addon = {}
for _, file in ipairs({"SealLogic", "Appearance", "CooldownManager", "Echo", "SwingLine", "Settings", "Styles"}) do
    assert(loadfile("PallySealCooldowns/" .. file .. ".lua"))("PallySealCooldowns", addon)
end

local function Fresh(values)
    local db = values or {}
    addon.NormalizeSettings(db)
    addon.NormalizeStyles(db)
    return db
end

-- A style is the whole setup, but none of the player's shared or session data.
local db = Fresh({locked = false, minimapAngle = 90, settingsWindow = {x = 1}, sealDurations = {Seal = 30},
    debugLog = {"entry"}, customSoundPath = "Interface\\MySounds\\a.wav"})
db.displayStyle, db.x, db.y, db.scale, db.font = "swing", 120, 40, 1.5, "media:Some Font"
db.swingWidth, db.threshold, db.soundChoice, db.echoAlertText = 300, 12, "custom", "SWAP"
local name, replaced = addon.SaveStyle(db, "  Raid | night ")
assert(name == "Raid night" and replaced == false, "Names are cleaned")
local saved = db.savedStyles[1].settings
for key, value in pairs(db) do
    local skipped = type(value) == "table" or key == "locked" or key == "minimapAngle"
        or key == "snapGapUpdated" or key:find("^customSound")
    if skipped then assert(saved[key] == nil, key .. " is not part of a style")
    else assert(saved[key] == value, key .. " is part of a style") end
end

-- Loading restores every setting and leaves the rest alone.
local original = {}
for key, value in pairs(db) do original[key] = value end
addon.NormalizeSettings(db)
for key in pairs(saved) do db[key] = nil end
db.echoAlertText = "OTHER"
addon.NormalizeSettings(db)
db.locked, db.minimapAngle = true, 10
assert(db.displayStyle == "icon")
assert(addon.LoadStyle(db, 1) == "Raid night")
for key, value in pairs(original) do
    if key ~= "locked" and key ~= "minimapAngle" then assert(db[key] == value, key .. " is restored") end
end
assert(db.locked == true and db.minimapAngle == 10, "Loading keeps the lock and minimap button")
addon.UndoStyle()
assert(db.displayStyle == "icon" and db.echoAlertText == "OTHER" and not addon.CanUndoStyle(), "Undo restores the setup")

-- The style is a copy: later changes do not reach it.
addon.LoadStyle(db, 1)
db.threshold = 4
assert(db.savedStyles[1].settings.threshold == 12, "Changing settings leaves the saved style alone")

-- Unset settings stay unset: a style with the default message clears another.
db.echoAlertText = nil
addon.SaveStyle(db, "Plain")
db.echoAlertText = "TEXT"
addon.LoadStyle(db, 2)
assert(db.echoAlertText == nil, "A setting the style lacks returns to its default")

-- A style from an older version, or with bad values, loads with valid settings.
db.savedStyles[3] = {name = "Old", settings = {displayStyle = "bar", threshold = 99, font = 5, locked = false,
    snapGap = 2, customSoundPath = "Interface\\x.wav"}}
addon.LoadStyle(db, 3)
assert(db.displayStyle == "bar" and db.threshold == 30 and db.font == "default" and db.locked == true
    and db.barWidth == 188 and db.snapGap == 2, "Loaded values are validated")
assert(db.customSoundPath == "Interface\\MySounds\\a.wav", "A style never replaces the sound files")

-- The same name, in any case, updates the style in place; undo brings it back.
local count = #db.savedStyles
db.threshold = 7
name, replaced = addon.SaveStyle(db, "PLAIN")
assert(name == "PLAIN" and replaced == true and #db.savedStyles == count and db.savedStyles[2].settings.threshold == 7)
addon.UndoStyle()
assert(db.savedStyles[2].name == "Plain" and db.savedStyles[2].settings.threshold == 4)
assert(addon.DeleteStyle(db, 1) == "Raid night" and #db.savedStyles == count - 1)
addon.UndoStyle()
assert(db.savedStyles[1].name == "Raid night" and #db.savedStyles == count, "Undo returns it to its place")
assert(addon.DeleteStyle(db, 99) == nil and addon.LoadStyle(db, 99) == nil)
assert(addon.SaveStyle(db, " ") == nil, "A style needs a name")

-- Removing a custom sound renumbers the styles' alerts, as it does the settings'.
local sounds = Fresh({customSoundCount = 3, soundChoice = "custom3", missingSoundChoice = "custom2"})
addon.SaveStyle(sounds, "Sounds")
addon.RemoveCustomSound(sounds, 2)
local style = sounds.savedStyles[1].settings
assert(style.soundChoice == "custom2" and style.missingSoundChoice == "raid", "Styles follow a removed sound")
assert(not addon.CanUndoStyle(), "Undo cannot bring back old slot numbers")

-- The number of styles is limited; damaged saved entries are dropped.
local full = Fresh()
for index = 1, addon.MaxStyles do assert(addon.SaveStyle(full, "Style " .. index)) end
local result, reason = addon.SaveStyle(full, "One more")
assert(result == nil and reason:find("Delete one", 1, true) and #full.savedStyles == addon.MaxStyles)
assert(addon.SaveStyle(full, "style 3"), "A full list can still be updated")
local damaged = Fresh({savedStyles = {"bad", {name = "No settings"}, {settings = {}}, {name = "Good", settings = {}}}})
assert(#damaged.savedStyles == 1 and damaged.savedStyles[1].name == "Good")
assert(#Fresh({savedStyles = "bad"}).savedStyles == 0)

-- Resetting a layout restores everything it shows and nothing else.
local function Changed(layout)
    return Fresh({displayStyle = layout, x = 50, y = 60, scale = 1.5, font = "arial", border = "solid",
        borderColor = "pink", barCountdown = true, counterMode = "refresh", hideOutOfCombat = true,
        showSealName = false, showStatusText = false, showIconBar = false, cdmShowBar = true, cdmShowName = true,
        cdmShowStatus = true, showMissingText = false, missingIcon = addon.MissingIcons[2].key,
        hideWhenMissing = true, barWidth = 300, swingWidth = 300, swingHeight = 40, cdmIconSize = 40,
        snapSide = "left", snapGap = 5, snapGapUpdated = true, swingIcon = true, swingLine = true,
        swingSealName = true, swingSealColors = true, echoEmblem = "crest", echoBorder = true, echoTimer = true,
        echoPulse = false, echoHideEmpty = false, echoSealBox = true, warningColor = addon.WarningColors[2].key, threshold = 9,
        sound = false, missingAlert = "glow", echoAlert = true, echoAlertText = "SWAP", locked = false})
end
-- Each layout's own settings, which resetting another layout leaves alone.
local own = {
    icon = {"showSealName", "showIconBar", "echoBorder"},
    bar = {"showSealName", "barWidth", "echoEmblem", "echoSealBox"},
    essential = {"cdmShowBar", "cdmShowName", "cdmShowStatus", "cdmIconSize", "snapSide", "snapGap", "echoBorder"},
    swing = {"swingWidth", "swingHeight", "swingIcon", "swingLine", "swingSealName", "swingSealColors",
        "echoEmblem", "echoSealBox"},
}
local shared = {"x", "y", "scale", "font", "border", "borderColor", "barCountdown", "counterMode",
    "hideOutOfCombat", "showMissingText", "missingIcon", "hideWhenMissing", "echoTimer", "echoPulse", "echoHideEmpty"}
local alerts = {"warningColor", "threshold", "sound", "missingAlert", "echoAlert", "echoAlertText", "locked"}
local defaults = Fresh()
for layout, keys in pairs(own) do
    local reset, before = Changed(layout), Changed(layout)
    addon.ForgetStyleUndo()
    addon.ResetDisplay(reset)
    local covered = {}
    for _, list in ipairs({shared, keys}) do
        for _, key in ipairs(list) do
            covered[key] = true
            assert(before[key] ~= defaults[key], key .. " starts changed")
            assert(reset[key] == defaults[key], layout .. " resets " .. key)
        end
    end
    for _, others in pairs(own) do
        for _, key in ipairs(others) do
            assert(covered[key] or reset[key] == before[key], layout .. " leaves " .. key)
        end
    end
    for _, key in ipairs(alerts) do assert(reset[key] == before[key], layout .. " keeps " .. key) end
    assert(reset.displayStyle == layout and #reset.savedStyles == 0)
    assert(reset.missingSymbol == (layout == "swing" and "zero" or "bang"), "The swing bar keeps its 0.0 default")
    -- A second reset changes nothing and keeps the undo, which leaves later alert changes.
    addon.ResetDisplay(reset)
    reset.threshold = 3
    addon.UndoStyle()
    before.threshold = 3
    for key, value in pairs(before) do
        assert(type(value) == "table" or reset[key] == value, layout .. " undo restores " .. key)
    end
end
local alertsOnly = Changed("blizzard")
addon.ForgetStyleUndo()
addon.ResetDisplay(alertsOnly)
assert(alertsOnly.scale == 1.5 and not addon.CanUndoStyle(), "Blizzard's layout has nothing to reset")

-- The creator's layout sets the whole look from any layout, and nothing personal.
for _, layout in ipairs({"icon", "bar", "essential", "swing", "blizzard"}) do
    local built, before = Changed(layout), Changed(layout)
    assert(addon.ChooseLayout(built, "creator") and addon.LayoutKey(built) == "creator")
    assert(built.displayStyle == "swing" and built.scale == 1 and built.font == "default"
        and built.missingSymbol == "zero" and built.swingIcon == false and built.hideOutOfCombat == false)
    for key, value in pairs(addon.CreatorSettings) do assert(built[key] == value, key .. " is applied") end
    assert(built.x == 50 and built.y == 60, "The tracker stays in place")
    for _, key in ipairs(alerts) do assert(built[key] == before[key], "The creator's layout keeps " .. key) end
    local snapshot = {}
    for key, value in pairs(built) do snapshot[key] = value end
    addon.NormalizeSettings(built)
    for key, value in pairs(snapshot) do assert(built[key] == value, key .. " survives a reload") end
    addon.UndoStyle()
    for key, value in pairs(before) do
        assert(type(value) == "table" or built[key] == value, "Undo restores " .. key .. " on " .. layout)
    end
end
local creator = Fresh()
addon.ChooseLayout(creator, "creator")
creator.swingWidth, creator.echoEmblem = 600, "none"
assert(not addon.ChooseLayout(creator, "creator") and creator.swingWidth == 600, "Picking it again keeps changes")
addon.ResetDisplay(creator)
assert(creator.swingWidth == 413 and creator.echoEmblem == "circles" and addon.LayoutKey(creator) == "creator",
    "Resetting the creator's layout brings its look back")
creator.swingLine = false
addon.ChooseLayout(creator, "swing")
assert(addon.LayoutKey(creator) == "swing" and creator.swingWidth == 413 and not creator.swingLine,
    "Once changed, it is kept as your own swing bar")
-- Stepping past it in the menu leaves the player's look alone.
local passing, own2 = Changed("swing"), Changed("swing")
addon.ChooseLayout(passing, "creator")
addon.ChooseLayout(passing, "blizzard")
assert(passing.displayStyle == "blizzard" and not addon.CanUndoStyle())
addon.ChooseLayout(passing, "creator")
addon.ChooseLayout(passing, "swing")
for key, value in pairs(own2) do
    assert(type(value) == "table" or passing[key] == value, "Stepping past keeps " .. key)
end
io.write("Style tests passed.\n")
