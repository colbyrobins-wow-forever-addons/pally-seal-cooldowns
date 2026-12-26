local _, addon = ...

-- Saved styles: named copies of every tracker setting, so a player can switch
-- between whole setups. They live in db.savedStyles, in the order saved.
addon.MaxStyles = 20
local maxNameLength = 24

-- Settings a style leaves alone. Everything else that is a plain value is part
-- of a style, so a new setting is included without listing it here; tables
-- (learned durations, window place, fonts, logs, the styles) never are.
local excluded = {
    locked = true, -- Loading a style must not unlock the tracker.
    minimapAngle = true,
    snapGapUpdated = true, -- Marks a one-time settings update as done.
}

local function InStyle(key, value)
    local kind = type(value)
    return type(key) == "string" and not excluded[key]
        and (kind == "string" or kind == "number" or kind == "boolean")
        -- The custom sound files are one list shared by every style; a style
        -- keeps only which of them each alert plays.
        and key:sub(1, #"customSound") ~= "customSound"
end

local function Capture(db)
    local settings = {}
    for key, value in pairs(db) do
        if InStyle(key, value) then settings[key] = value end
    end
    return settings
end

-- Settings the style lacks go back to their defaults: it was saved before
-- they existed, or with them unset.
local function Restore(db, settings)
    for key, value in pairs(db) do
        if InStyle(key, value) then db[key] = nil end
    end
    for key, value in pairs(settings) do
        if InStyle(key, value) then db[key] = value end
    end
    addon.NormalizeSettings(db)
end

function addon.SavedStyles(db)
    if type(db.savedStyles) ~= "table" then db.savedStyles = {} end
    return db.savedStyles
end

-- Drops damaged entries when the saved settings load.
function addon.NormalizeStyles(db)
    local kept = {}
    for _, style in ipairs(addon.SavedStyles(db)) do
        local name = type(style) == "table" and addon.CleanSoundName(style.name, maxNameLength)
        if name and type(style.settings) == "table" and #kept < addon.MaxStyles then
            kept[#kept + 1] = {name = name, settings = style.settings}
        end
    end
    db.savedStyles = kept
end

-- Puts back what the last save, load, delete, or layout reset replaced; nil when nothing can be.
local undo

function addon.CanUndoStyle() return undo ~= nil end
function addon.ForgetStyleUndo() undo = nil end
function addon.UndoStyle()
    local action = undo
    undo = nil
    if action then action() end
end

-- Saves the current settings under a name, replacing the style that has it
-- (ignoring case). Returns the name and whether it replaced one, or nil and
-- the reason.
function addon.SaveStyle(db, typed)
    local name = addon.CleanSoundName(typed, maxNameLength)
    if not name then return nil, "Type a name for the style first." end
    local styles = addon.SavedStyles(db)
    local style = {name = name, settings = Capture(db)}
    for index, old in ipairs(styles) do
        if old.name:lower() == name:lower() then
            styles[index] = style
            undo = function() styles[index] = old end
            return name, true
        end
    end
    if #styles >= addon.MaxStyles then
        return nil, "All " .. addon.MaxStyles .. " styles are used. Delete one first."
    end
    styles[#styles + 1] = style
    undo = function() table.remove(styles) end
    return name, false
end

-- Replaces the current settings with a style's. Returns its name.
function addon.LoadStyle(db, index)
    local style = addon.SavedStyles(db)[index]
    if not style then return nil end
    local before = Capture(db)
    Restore(db, style.settings)
    undo = function() Restore(db, before) end
    return style.name
end

-- The display options the current layout offers, by saved setting. Alerts,
-- sounds, and options only other layouts use are left out.
local function DisplayKeys(db)
    local layout = db.displayStyle
    local swing, icon = layout == "swing", layout == "icon" or layout == "essential"
    local keys = {"counterMode", "hideOutOfCombat", "echoPulse", "echoTimer", "barCountdown",
        "showMissingText", "missingSymbol", "missingIcon", "hideWhenMissing",
        addon.PartKey(db, "showStatusText")}
    local function Add(...)
        for _, key in ipairs({...}) do keys[#keys + 1] = key end
    end
    if not swing then Add(addon.PartKey(db, "showSealName")) end
    if icon then
        Add(addon.PartKey(db, "showIconBar"), "echoBorder")
    else
        Add("echoEmblem", "echoPosition", "echoSealBox")
    end
    if swing then
        Add("swingSealName", "swingIcon", "swingLine", "swingSealColors")
        for _, seal in ipairs(addon.SealGroups) do Add(seal.colorKey) end
    end
    return keys
end

-- Puts the current layout's position, size, look, and display options back to
-- their defaults. Undo brings back only what this changed, so alerts set up
-- since then stay. Returns whether anything changed; if not, an earlier undo is
-- kept.
function addon.ResetDisplay(db)
    if addon.AlertsOnly(db) then return false end
    local before = Capture(db)
    for _, key in ipairs(DisplayKeys(db)) do db[key] = nil end
    addon.NormalizeSettings(db)
    addon.ResetLayout(db)
    -- Last, since the swing bar's Default also sets its countdown and symbol.
    addon.ApplyPreset(db, "default")
    local changed = {}
    for key, value in pairs(before) do
        if db[key] ~= value then changed[key] = value end
    end
    if next(changed) == nil then return false end
    undo = function()
        for key, value in pairs(changed) do db[key] = value end
    end
    return true
end

function addon.DeleteStyle(db, index)
    local styles = addon.SavedStyles(db)
    if not styles[index] then return nil end
    local style = table.remove(styles, index)
    undo = function() table.insert(styles, index, style) end
    return style.name
end
