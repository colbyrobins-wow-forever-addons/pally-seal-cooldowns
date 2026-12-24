local _, addon = ...

-- Sounds for the Unsealed Wrath talent (1310735). Each melee attack that lands
-- stores an Echo of the active seal (up to 3, for 15 seconds); landing an
-- attack with a different seal unleashes them. Echo auras are secret in combat
-- (lookups come back empty, not marked secret), so a melee swing from
-- PLAYER_SWING counts only when an aura change on the player comes with it:
-- a landed attack stores or refreshes an Echo, a miss changes nothing. The
-- change's contents are secret, but whether it added, updated or only removed
-- auras is not: a removal alone stores nothing, though with another seal it
-- is the unleash. An unrelated aura change at the same moment can still count
-- a miss. The sounds
-- are off by default, and silent when the client says the talent is not learned.
local db
local registered = false
local echoSeal, echoCount, echoExpires = nil, 0, 0
-- A landed swing's aura change follows within EchoAuraWindow (server lag),
-- or arrives up to EchoAuraLead before the swing event.
addon.EchoAuraWindow, addon.EchoAuraLead = 0.75, 0.25
local swingAt, swingSeal, auraAt, auraKind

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

-- A swing with seal whose only aura change was a removal: it unleashes Echoes
-- of another seal and stores nothing. Returns "unleash" or nil.
function addon.UnleashEchoes(seal, now)
    if type(seal) ~= "string" then return nil end
    local live = echoSeal ~= nil and echoCount > 0 and now < echoExpires
    if not live or echoSeal == seal then return nil end
    echoSeal, echoCount, echoExpires = seal, 0, 0
    return "unleash"
end

-- "store" when a UNIT_AURA change added or updated an aura, "remove" when it
-- only removed some, nil when that cannot be told.
function addon.EchoAuraKind(info)
    if not addon.IsReadable(info) or type(info) ~= "table" then return nil end
    local full = info.isFullUpdate
    if addon.IsReadable(full) and full == true then return nil end
    local function Has(key)
        local values = info[key]
        if not addon.IsReadable(values) then return true end
        return values ~= nil and (type(values) ~= "table" or #values > 0)
    end
    if Has("addedAuras") or Has("updatedAuraInstanceIDs") then return "store" end
    if Has("removedAuraInstanceIDs") then return "remove" end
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

-- Out of combat the Echo aura can be read, so the count is checked against it
-- and corrected. Only trusted while the active seal's own aura reads back, as
-- lookups come back empty once combat restricts them.
local function Sync(source)
    if UnitAffectingCombat and UnitAffectingCombat("player") then return end
    local query = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
    local active = addon.ActiveSealName and addon.ActiveSealName()
    if not query or not addon.FindEcho or type(active) ~= "string" then return end
    local ok, sealAura = pcall(query, "player", active, "HELPFUL")
    if not ok or not addon.IsReadable(sealAura) or type(sealAura) ~= "table" then return end
    local found, echo = pcall(addon.FindEcho, query)
    if not found then return end
    local now = GetTime()
    local live = echoSeal ~= nil and echoCount > 0 and now < echoExpires
    local counted, real, seal = live and echoCount or 0, echo and echo.stacks or 0, nil
    if echo then
        -- Each Echo shares its seal's icon; another seal's Echo is unleashed by the next hit.
        seal = sealAura.icon == echo.icon and active or "echo " .. echo.id
    end
    if real == counted and (not echo or seal == echoSeal) then return end
    Record(string.format("check %s real=%s x%d counted=%s x%d", source, tostring(seal), real,
        tostring(live and echoSeal or nil), counted))
    if echo then
        echoSeal, echoCount, echoExpires = seal, real, echo.expires or now + addon.EchoDuration
    else
        addon.ResetEchoCount()
    end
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
    swingAt, swingSeal, auraAt, auraKind = nil, nil, nil, nil
end

-- A swing met its aura change. Returns false when the swing stored nothing and
-- stays pending, as a store may still follow.
local function Match(seal, now, lag, kind)
    if kind ~= "remove" then
        Play(Count(seal, now, lag))
        return true
    end
    local result = addon.UnleashEchoes(seal, now)
    Record(string.format("removal seal=%s lag=%.2f%s", tostring(seal), lag, result and " play=unleash" or ""))
    Play(result)
    return false
end

local function OnEvent(_, event, first, second)
    local now = GetTime()
    if event == "PLAYER_SWING" then
        local types = Enum and Enum.PlayerSwingType or {}
        Record(string.format("swing type=%s t=%.2f", addon.IsReadable(second) and tostring(second) or "restricted", now))
        if not addon.IsReadable(second)
            or (second ~= (types.MainHand or 0) and second ~= (types.OffHand or 1)) then return end
        local seal = addon.ActiveSealName and addon.ActiveSealName()
        if swingAt then Record("miss seal=" .. tostring(swingSeal)) end
        swingAt, swingSeal = now, seal
        if auraAt and now - auraAt <= addon.EchoAuraLead then
            local lag, kind = auraAt - now, auraKind
            auraAt, auraKind = nil, nil
            if Match(seal, now, lag, kind) then swingAt = nil end
        end
    elseif event == "UNIT_AURA" then
        if addon.IsReadable(first) and first ~= "player" then return end
        local kind = addon.EchoAuraKind(second)
        if swingAt and now - swingAt <= addon.EchoAuraWindow then
            if Match(swingSeal, now, now - swingAt, kind) then swingAt = nil end
        else
            if swingAt then Record(string.format("miss seal=%s aura-after=%.2f", tostring(swingSeal), now - swingAt)) end
            swingAt, auraAt, auraKind = nil, now, kind
        end
        Sync("aura")
    elseif event == "PLAYER_REGEN_ENABLED" then
        Sync("combat-end")
    else
        Reset()
    end
end

local driver = CreateFrame("Frame")
driver:SetScript("OnEvent", OnEvent)

-- Listens only while either sound is on and the talent is not known to be missing.
function addon.UpdateEchoSounds(settings)
    db = settings
    local wanted = addon.EchoSoundsWanted(db) and not addon.EchoTalentMissing
    if wanted == registered then return end
    registered = wanted
    for _, event in ipairs({"PLAYER_SWING", "PLAYER_ENTERING_WORLD", "PLAYER_DEAD", "PLAYER_REGEN_ENABLED"}) do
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
