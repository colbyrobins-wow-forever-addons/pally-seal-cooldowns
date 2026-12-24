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
io.write("Style tests passed.\n")
