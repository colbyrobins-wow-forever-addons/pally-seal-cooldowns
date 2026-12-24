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
-- Without the talent nothing listens, whatever the settings.
addon.EchoTalentMissing = true
addon.UpdateEchoSounds(db)
assert(not driver.events.PLAYER_SWING and not driver.events.UNIT_AURA, "Silent without the talent")
addon.EchoTalentMissing = false
addon.UpdateEchoSounds(db)
assert(driver.events.PLAYER_SWING and driver.events.UNIT_AURA, "Listens again with it")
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
-- Out of combat the real Echo aura is read and corrects the count.
local inCombat, realEcho, sealIcon = false, nil, 132347
UnitAffectingCombat = function() return inCombat end
C_Spell = {GetSpellName = function(id) return "Spell " .. id end}
C_UnitAuras = {GetAuraDataBySpellName = function(_, name)
    if inCombat then return nil end
    if name == seal then return sealIcon and {icon = sealIcon} end
    if realEcho and name == "Spell " .. realEcho.id then
        return {applications = realEcho.stacks, expirationTime = now + 10}
    end
end}
Fire("PLAYER_DEAD")
realEcho = {id = 1311703, stacks = 2}
Fire("UNIT_AURA", "player")
realEcho.stacks = 3
Swing(0)
assert(played[6] == "echoMax" and #played == 6, "The count follows the real stacks read out of combat")
Fire("PLAYER_DEAD")
realEcho.stacks = 2
inCombat = true
Fire("UNIT_AURA", "player")
Swing(0); Swing(0)
assert(#played == 6, "Nothing is read in combat")
Fire("PLAYER_DEAD")
inCombat, sealIcon = false, false
Fire("UNIT_AURA", "player")
inCombat, sealIcon = true, 132347
Swing(0); Swing(0)
assert(#played == 6, "Nothing is read while the seal itself cannot be read")
inCombat = false
realEcho = {id = 1311701, stacks = 2}
Fire("PLAYER_REGEN_ENABLED")
inCombat = true
Swing(0)
assert(played[7] == "echoUnleash", "Another seal's Echoes, read after combat, are unleashed by the next hit")
inCombat = false
realEcho = nil
Fire("PLAYER_REGEN_ENABLED")
inCombat = true
Swing(0); Swing(0)
assert(#played == 7, "Echoes that are gone after combat clear the count")
inCombat = false
UnitAffectingCombat, C_Spell, C_UnitAuras = nil, nil, nil
-- The aura change's kind: its lists are secret in combat but present or not.
local stored, updated, removed = {addedAuras = secret}, {updatedAuraInstanceIDs = secret},
    {removedAuraInstanceIDs = secret}
assert(addon.EchoAuraKind(stored) == "store" and addon.EchoAuraKind(updated) == "store")
assert(addon.EchoAuraKind({addedAuras = secret, removedAuraInstanceIDs = secret}) == "store")
assert(addon.EchoAuraKind(removed) == "remove" and addon.EchoAuraKind({removedAuraInstanceIDs = {1}}) == "remove")
assert(addon.EchoAuraKind({addedAuras = {}, removedAuraInstanceIDs = {1}}) == "remove", "Empty lists add nothing")
assert(addon.EchoAuraKind(secret) == nil and addon.EchoAuraKind(nil) == nil and addon.EchoAuraKind({}) == nil)
assert(addon.EchoAuraKind({isFullUpdate = true, removedAuraInstanceIDs = {1}}) == nil)
local function Hit(info, lag)
    now = now + 3
    Fire("PLAYER_SWING", 2, 0)
    if info then
        now = now + (lag or 0)
        Fire("UNIT_AURA", "player", info)
    end
end
-- From an in-game capture: three Righteousness Echoes, then Seal of Command.
-- The first Command hit only removed them, so Command's third Echo came a hit later.
Fire("PLAYER_DEAD")
seal = "Seal of Righteousness"
Hit(stored); Hit(updated); Hit(updated)
assert(played[8] == "echoMax" and #played == 8)
seal = "Seal of Command"
Hit(removed)
assert(played[9] == "echoUnleash" and #played == 9, "A removal with another seal is the unleash")
Hit(stored); Hit(nil); Hit(updated)
assert(#played == 9, "The unleashing removal stores no Echo")
Hit(updated)
assert(played[10] == "echoMax" and #played == 10, "The third stored Echo plays")
-- A removal with the same seal stores nothing; a store that follows still counts.
Fire("PLAYER_DEAD")
Hit(stored); Hit(removed); Hit(updated)
assert(#played == 10, "A removal alone is not a stored Echo")
now = now + 3
Fire("PLAYER_SWING", 2, 0)
Fire("UNIT_AURA", "player", removed)
now = now + 0.1
Fire("UNIT_AURA", "player", updated)
assert(played[11] == "echoMax" and #played == 11, "A store just after a removal counts the swing")
-- The removal may also come just before the swing.
seal = "Seal of Righteousness"
now = now + 3
Fire("UNIT_AURA", "player", removed)
now = now + 0.05
Fire("PLAYER_SWING", 2, 0)
assert(played[12] == "echoUnleash" and #played == 12, "An early removal with another seal unleashes")
db.echoMaxSound, db.echoUnleashSound = false, false
addon.UpdateEchoSounds(db)
assert(not driver.events.PLAYER_SWING and not driver.events.UNIT_AURA, "Turning both off stops listening")
io.write("Echo sound tests passed.\n")
