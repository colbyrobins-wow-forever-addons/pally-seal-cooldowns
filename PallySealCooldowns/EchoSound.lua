local _, addon = ...

-- Sounds for the Unsealed Wrath talent (1310735). Each melee attack that lands
-- stores an Echo of the active seal (up to 3, for 15 seconds); landing an
-- attack with a different seal unleashes them. Echo auras are secret in combat
-- (lookups come back empty, not marked secret), so a melee swing from
-- PLAYER_SWING counts only when an aura change on the player comes with it:
-- a landed attack stores or refreshes an Echo, a miss changes nothing. An
-- unrelated aura change at the same moment can still count a miss. The sounds
-- are off by default and assume the talent, which nothing readable confirms.
addon.EchoDuration = 15
local db
local registered = false
local echoSeal, echoCount, echoExpires = nil, 0, 0
-- A landed swing's aura change follows within EchoAuraWindow (server lag),
-- or arrives up to EchoAuraLead before the swing event.
addon.EchoAuraWindow, addon.EchoAuraLead = 0.75, 0.25
local swingAt, swingSeal, auraAt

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

local function Record(detail)
    if addon.DebugEnabled and addon.DebugEnabled() then addon.DebugRecord(db, "echo", detail) end
end

local function Count(seal, now, lag)
    local result = addon.CountEchoSwing(seal, now)
    Record(string.format("hit seal=%s count=%d lag=%.2f%s", tostring(seal), echoCount, lag,
        result and " play=" .. result or ""))
    return result
end

local function Play(result)
    if result == "max" and db.echoMaxSound then
        addon.PlayWarning(db, "echoMax")
    elseif result == "unleash" and db.echoUnleashSound then
        addon.PlayWarning(db, "echoUnleash")
    end
end

local function Reset()
    addon.ResetEchoCount()
    swingAt, swingSeal, auraAt = nil, nil, nil
end

local function OnEvent(_, event, first, second)
    local now = GetTime()
    if event == "PLAYER_SWING" then
        local types = Enum and Enum.PlayerSwingType or {}
        if not addon.IsReadable(second)
            or (second ~= (types.MainHand or 0) and second ~= (types.OffHand or 1)) then return end
        local seal = addon.ActiveSealName and addon.ActiveSealName()
        if swingAt then Record("miss seal=" .. tostring(swingSeal)) end
        if auraAt and now - auraAt <= addon.EchoAuraLead then
            local lag = auraAt - now
            swingAt, auraAt = nil, nil
            Play(Count(seal, now, lag))
        else
            swingAt, swingSeal = now, seal
        end
    elseif event == "UNIT_AURA" then
        if addon.IsReadable(first) and first ~= "player" then return end
        if swingAt and now - swingAt <= addon.EchoAuraWindow then
            local seal, lag = swingSeal, now - swingAt
            swingAt = nil
            Play(Count(seal, now, lag))
        else
            if swingAt then Record(string.format("miss seal=%s aura-after=%.2f", tostring(swingSeal), now - swingAt)) end
            swingAt, auraAt = nil, now
        end
    else
        Reset()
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
    if not wanted then
        pcall(driver.UnregisterEvent, driver, "UNIT_AURA")
    elseif driver.RegisterUnitEvent then
        pcall(driver.RegisterUnitEvent, driver, "UNIT_AURA", "player")
    else
        pcall(driver.RegisterEvent, driver, "UNIT_AURA")
    end
    Reset()
end
