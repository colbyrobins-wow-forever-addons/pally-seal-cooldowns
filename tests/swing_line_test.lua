local addon = {}
local secret = {}
local now, speed, driver = 100, 3, nil
issecretvalue = function(value) return value == secret end
GetTime = function() return now end
UnitAttackSpeed = function() return speed end
Enum = {PlayerSwingType = {MainHand = 0}}
local function Region()
    return setmetatable({scripts = {}, events = {}}, {__index = function(_, key)
        if key == "SetScript" then return function(self, name, handler) self.scripts[name] = handler end end
        if key == "RegisterEvent" then return function(self, event) self.events[event] = true end end
        if key == "UnregisterEvent" then return function(self, event) self.events[event] = nil end end
        if key == "SetValue" then return function(self, value) self.value = value end end
        if key == "SetShown" then return function(self, shown) self.shown = shown end end
        if key == "CreateTexture" then return Region end
        return function() end
    end})
end
CreateFrame = function()
    local frame = Region()
    driver = driver or frame
    return frame
end
for _, file in ipairs({"SealLogic", "Appearance", "SwingLine"}) do
    assert(loadfile("PallySealCooldowns/" .. file .. ".lua"))("PallySealCooldowns", addon)
end
local function Near(a, b) return math.abs(a - b) < 1e-9 end
local db = {displayStyle = "swing"}
addon.NormalizeDisplayOptions(db)
assert(db.swingLine == false, "Off by default")
local first, second = addon.CreateSwingLine(Region(), 8), addon.CreateSwingLine(Region(), 8)
addon.UpdateSwingLine(db, false)
assert(not driver.events.PLAYER_SWING, "Nothing listens while it is off")
db.swingLine = true
addon.StyleSwingLine(first, Region(), db)
addon.UpdateSwingLine(db, false)
assert(first.shown and driver.events.PLAYER_SWING)
local function Fire(...) driver.scripts.OnEvent(driver, ...) end
Fire("PLAYER_SWING", 2, 1)
Fire("PLAYER_SWING", 2, 2)
Fire("PLAYER_SWING", secret, 0)
Fire("PLAYER_SWING", 2, secret)
Fire("WEAPON_SLOT_CHANGED")
assert(not driver.scripts.OnUpdate, "Off-hand, ranged, and unreadable swings are ignored")
Fire("PLAYER_SWING", 2, 0)
now = 101
driver.scripts.OnUpdate()
assert(Near(first.value, 0.5) and Near(second.value, 0.5), "Every view's line follows the swing")
Fire("PLAYER_SWING", 2.5, 0)
now = 102
driver.scripts.OnUpdate()
assert(Near(first.value, 0.4), "A new swing restarts the line")
Fire("WEAPON_SLOT_CHANGED")
now = 103.5
driver.scripts.OnUpdate()
assert(Near(first.value, 0.5), "A weapon change restarts it at the new speed")
now = 105
driver.scripts.OnUpdate()
assert(first.value == 0 and not driver.scripts.OnUpdate, "Ends empty and stops updating")
-- Settings sample, without losing a real swing.
addon.UpdateSwingLine(db, true)
now = 2.6 * 41.25
driver.scripts.OnUpdate()
assert(math.abs(first.value - 0.25) < 1e-6)
addon.UpdateSwingLine(db, false)
assert(first.value == 0 and not driver.scripts.OnUpdate)
Fire("PLAYER_SWING", 2, 0)
Fire("PLAYER_ENTERING_WORLD")
assert(first.value == 0 and not driver.scripts.OnUpdate)
for _, style in ipairs({"bar", "icon", "essential", "blizzard"}) do
    db.displayStyle = style
    addon.StyleSwingLine(first, Region(), db)
    addon.UpdateSwingLine(db, false)
    assert(not first.shown and not driver.events.PLAYER_SWING, "Swing timer bar only")
end
io.write("Swing line tests passed.\n")
