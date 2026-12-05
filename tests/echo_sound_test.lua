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
assert(not driver.events.PLAYER_SWING and not driver.events.UNIT_AURA, "Nothing listens while both sounds are off")
db.echoMaxSound = true
addon.UpdateEchoSounds(db)
assert(driver.events.PLAYER_SWING and driver.events.UNIT_AURA and driver.events.PLAYER_DEAD)
local function Fire(...) driver.scripts.OnEvent(driver, ...) end
-- A swing that lands: the Echo's aura change follows within the window.
local function Swing(swingType, landed)
    now = now + 2
    Fire("PLAYER_SWING", 2, swingType)
    if landed ~= false then
        now = now + 0.05
        Fire("UNIT_AURA", "player", secret)
    end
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
Swing(0, false)
assert(#played == 1, "A missed swing with another seal unleashes nothing")
Swing(0)
assert(played[2] == "echoUnleash" and #played == 2)
-- Misses never count toward 3.
Swing(0, false); Swing(0, false); Swing(0)
assert(#played == 2, "Missed swings store no Echo")
Swing(0)
assert(played[3] == "echoMax" and #played == 3, "Only landed swings reach 3")
-- The aura change may arrive first; too late or unrelated, it does not count.
seal = "Seal of Fury"
now = now + 2
Fire("UNIT_AURA", "player", secret)
now = now + 0.05
Fire("PLAYER_SWING", 2, 0)
assert(played[4] == "echoUnleash", "An aura change just before the swing counts")
now = now + 2
Fire("PLAYER_SWING", 2, 0)
now = now + addon.EchoAuraWindow + 0.1
Fire("UNIT_AURA", "player", secret)
Fire("UNIT_AURA", "target", secret)
now = now + 2
Fire("PLAYER_SWING", 2, 0)
assert(#played == 4, "A late aura change counts no swing")
Swing(0)
Fire("PLAYER_DEAD")
Swing(0); Swing(0)
assert(#played == 4, "Death clears the count")
-- Server lag: the aura change may follow the swing by most of a second.
Fire("PLAYER_SWING", 2, 0)
now = now + 0.6
Fire("UNIT_AURA", "player", secret)
now = now + 2
Fire("PLAYER_SWING", 2, 0)
now = now + 0.6
Fire("UNIT_AURA", "player", secret)
assert(played[5] == "echoMax" and #played == 5, "Lagged aura changes still count")
-- An aura change well before the swing does not.
now = now + 2
Fire("UNIT_AURA", "player", secret)
now = now + addon.EchoAuraLead + 0.1
Fire("PLAYER_SWING", 2, 0)
seal = "Seal of Command"
now = now + 2
Fire("PLAYER_SWING", 2, 0)
assert(#played == 5, "An early aura change counts no swing")
db.echoMaxSound, db.echoUnleashSound = false, false
addon.UpdateEchoSounds(db)
assert(not driver.events.PLAYER_SWING and not driver.events.UNIT_AURA, "Turning both off stops listening")
io.write("Echo sound tests passed.\n")
