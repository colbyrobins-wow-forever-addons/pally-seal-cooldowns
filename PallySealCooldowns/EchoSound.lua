local _, addon = ...

-- Sounds for the Unsealed Wrath talent (1310735). Each melee attack stores an
-- Echo of the active seal (up to 3, for 15 seconds); landing an attack with a
-- different seal unleashes them. Echo auras are secret in combat, so this
-- counts melee swings from PLAYER_SWING, whose type is readable, with the seal
-- the tracker knows is active. Swings that miss and special attacks are not
-- told apart, so the count is an estimate. The sounds are off by default and
-- assume the talent, since nothing readable confirms a passive talent.
addon.EchoDuration = 15
local db
local registered = false
local echoSeal, echoCount, echoExpires = nil, 0, 0

function addon.EchoSoundsWanted(settings)
    return settings.echoMaxSound == true or settings.echoUnleashSound == true
end

-- Counts one melee swing made with seal; returns "max" when the third Echo is
-- stored, "unleash" when it releases Echoes of another seal, or nil.
function addon.CountEchoSwing(seal, now)
    if type(seal) ~= "string" then return nil end
    local live = echoSeal ~= nil and echoCount > 0 and now < echoExpires
    local unleashed = live and echoSeal ~= seal
    local previous = live and not unleashed and echoCount or 0
    echoSeal, echoCount = seal, math.min(addon.EchoMaxStacks, previous + 1)
    echoExpires = now + addon.EchoDuration
    if unleashed then return "unleash" end
    if previous < addon.EchoMaxStacks and echoCount == addon.EchoMaxStacks then return "max" end
    return nil
end

function addon.ResetEchoCount()
    echoSeal, echoCount, echoExpires = nil, 0, 0
end

local function OnEvent(_, event, _, swingType)
    if event ~= "PLAYER_SWING" then
        addon.ResetEchoCount()
        return
    end
    local types = Enum and Enum.PlayerSwingType or {}
    if not addon.IsReadable(swingType)
        or (swingType ~= (types.MainHand or 0) and swingType ~= (types.OffHand or 1)) then return end
    local result = addon.CountEchoSwing(addon.ActiveSealName and addon.ActiveSealName(), GetTime())
    if result == "max" and db.echoMaxSound then
        addon.PlayWarning(db, "echoMax")
    elseif result == "unleash" and db.echoUnleashSound then
        addon.PlayWarning(db, "echoUnleash")
    end
end

local driver = CreateFrame("Frame")
driver:SetScript("OnEvent", OnEvent)

-- Listens only while either sound is on.
function addon.UpdateEchoSounds(settings)
    db = settings
    local wanted = addon.EchoSoundsWanted(db)
    if wanted == registered then return end
    registered = wanted
    for _, event in ipairs({"PLAYER_SWING", "PLAYER_ENTERING_WORLD", "PLAYER_DEAD"}) do
        pcall(wanted and driver.RegisterEvent or driver.UnregisterEvent, driver, event)
    end
    addon.ResetEchoCount()
end
