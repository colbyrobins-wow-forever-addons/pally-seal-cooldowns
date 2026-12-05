local addon = {}
local secret = {}
local now, driver, seal = 100, nil, "Seal of Command"
issecretvalue = function(value) return value == secret end
GetTime = function() return now end
Enum = {PlayerSwingType = {MainHand = 0, OffHand = 1, Ranged = 2}}
CreateFrame = function()
    driver = setmetatable({scripts = {}, events = {}}, {__index = {
        SetScript = function(self, name, handler) self.scripts[name] = handler end,
        RegisterEvent = function(self, event) self.events[event] = true end,
        UnregisterEvent = function(self, event) self.events[event] = nil end,
    }})
    return driver
end
for _, file in ipairs({"SealLogic", "Echo", "EchoSound"}) do
    assert(loadfile("PallySealCooldowns/" .. file .. ".lua"))("PallySealCooldowns", addon)
end
addon.ActiveSealName = function() return seal end
local played = {}
addon.PlayWarning = function(_, alert) played[#played + 1] = alert end

-- The count itself.
assert(addon.CountEchoSwing("Seal of Command", 0) == nil)
assert(addon.CountEchoSwing("Seal of Command", 1) == nil)
assert(addon.CountEchoSwing("Seal of Command", 2) == "max", "The third swing stores the third Echo")
assert(addon.CountEchoSwing("Seal of Command", 3) == nil, "Further swings at 3 stay quiet")
assert(addon.CountEchoSwing("Seal of Fury", 4) == "unleash", "A different seal unleashes the Echoes")
assert(addon.CountEchoSwing("Seal of Fury", 5) == nil, "The unleashing swing stores the first new Echo")
assert(addon.CountEchoSwing("Seal of Fury", 6) == "max")
assert(addon.CountEchoSwing("Seal of Command", 6 + addon.EchoDuration) == nil, "Expired Echoes unleash nothing")
assert(addon.CountEchoSwing(nil, 22) == nil and addon.CountEchoSwing("Seal of Fury", 23) == "unleash",
    "A swing with no seal neither stores nor unleashes")
addon.ResetEchoCount()
assert(addon.CountEchoSwing("Seal of Fury", 24) == nil)
assert(addon.CountEchoSwing("Seal of Fury", 24 + addon.EchoDuration) == nil, "An expired count starts over")

-- Events and settings.
local db = {echoMaxSound = false, echoUnleashSound = false}
addon.UpdateEchoSounds(db)
assert(not driver.events.PLAYER_SWING, "Nothing listens while both sounds are off")
db.echoMaxSound = true
addon.UpdateEchoSounds(db)
assert(driver.events.PLAYER_SWING and driver.events.PLAYER_DEAD)
local function Swing(swingType)
    now = now + 2
    driver.scripts.OnEvent(driver, "PLAYER_SWING", 2, swingType)
end
Swing(2); Swing(secret); Swing(2)
Swing(0); Swing(1)
assert(#played == 0, "Ranged and unreadable swings are not counted")
Swing(0)
assert(played[1] == "echoMax" and #played == 1, "Main- and off-hand swings count")
seal = "Seal of Righteousness"
Swing(0)
assert(#played == 1, "The unleash sound is off")
db.echoUnleashSound = true
addon.UpdateEchoSounds(db)
Swing(0)
seal = "Seal of Command"
Swing(0)
assert(played[2] == "echoUnleash" and #played == 2)
Swing(0)
driver.scripts.OnEvent(driver, "PLAYER_DEAD")
Swing(0); Swing(0)
assert(#played == 2, "Death clears the count")
db.echoMaxSound, db.echoUnleashSound = false, false
addon.UpdateEchoSounds(db)
assert(not driver.events.PLAYER_SWING, "Turning both off stops listening")
io.write("Echo sound tests passed.\n")
