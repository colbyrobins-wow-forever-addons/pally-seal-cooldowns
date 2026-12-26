local scripts, queries, blocked = {}, 0, false
local trackerFrame
local animationPlays, animationStops = 0, 0
local now, cooldownStart, cooldownDuration = 100, nil, nil
local counterText, trackerShown, cooldownShown, barValue
-- Hiding the tracker stops its animations in the client, so hides are counted.
local trackerHides = 0
local smallTexts, smallStrings = {}, {}
local trimmedTextures = {}
local widget = {}
setmetatable(widget, {__index = function(_, name)
    if name == "CreateAnimationGroup" or name == "CreateAnimation"
        or name == "GetStatusBarTexture" or name == "CreateMaskTexture" then
        return function() return widget end
    end
    if name == "GetFrameLevel" then return function() return 1 end end
    if name == "SetCooldown" then
        return function(_, start, duration) cooldownStart, cooldownDuration = start, duration end
    end
    if name == "SetValue" then
        return function(_, value) barValue = value end
    end
    if name == "Play" then
        return function() animationPlays = animationPlays + 1 end
    end
    if name == "Stop" then
        return function() animationStops = animationStops + 1 end
    end
    if name == "SetScript" then
        return function(_, event, handler) scripts[event] = handler end
    end
    if name == "CreateFontString" then
        return function(_, _, _, font)
            if font == "GameFontHighlightHugeOutline" then
                return setmetatable({SetText = function(_, text) counterText = text end},
                    {__index = widget})
            end
            -- Seal name (title) and status text use this font.
            if font == "GameFontNormalSmall" then
                local fontString = setmetatable({SetText = function(self, text)
                    smallTexts[text] = true
                    self.text = text
                end, SetShown = function(self, shown) self.shown = shown end}, {__index = widget})
                smallStrings[#smallStrings + 1] = fontString
                return fontString
            end
            return widget
        end
    end
    if name == "CreateTexture" then
        -- Each texture records its coordinates; the rest is the shared stub.
        return function()
            local texture = setmetatable({SetTexCoord = function(self, ...) self.texCoord = {...} end},
                {__index = widget})
            trimmedTextures[#trimmedTextures + 1] = texture
            return texture
        end
    end
    return function() end
end})
CreateFrame = function(kind, name)
    if kind == "Cooldown" then
        return setmetatable({Show = function() cooldownShown = true end,
            Hide = function() cooldownShown = false end}, {__index = widget})
    end
    if name == "PallySealCooldownsFrame" then
        trackerFrame = setmetatable({Show = function() trackerShown = true end,
            Hide = function()
                trackerShown = false
                trackerHides = trackerHides + 1
            end,
            SetShown = function(_, shown)
                trackerShown = shown and true or false
                if not shown then trackerHides = trackerHides + 1 end
            end,
            ClearAllPoints = function(self) self.point = nil end,
            SetPoint = function(self, ...) self.point = {...} end,
            EnableMouse = function(self, enabled) self.mouse = enabled end,
            SetAlpha = function(self, alpha) self.alpha = alpha end,
            StartMoving = function(self) self.moving = true end}, {__index = widget})
        return trackerFrame
    end
    return widget
end
UIParent = widget
DEFAULT_CHAT_FRAME = widget
SlashCmdList = {}
UISpecialFrames = {}
wipe = function(values) for key in pairs(values) do values[key] = nil end end
UnitClass = function() return "Paladin", "PALADIN" end
UnitAffectingCombat = function() return false end
local playerDead = false
UnitIsDeadOrGhost = function() return playerDead end
GetTime = function() return now end
C_Spell = {GetSpellName = function(id) return "Seal " .. id end}
C_UnitAuras = {GetAuraDataBySpellName = function()
    queries = queries + 1
    if blocked then error("Auras cannot be accessed when secret while tainted") end
    return nil
end}
local earlySounds = 0
SOUNDKIT = {RAID_WARNING = 1}
PlaySound = function() earlySounds = earlySounds + 1 end
local addon = {}
assert(loadfile("PallySealCooldowns/SealLogic.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Diagnostics.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/NativePrototype.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Appearance.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/CooldownManager.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Echo.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/SwingLine.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/EchoSound.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Minimap.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Styles.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/NativeDisplay.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/PallySealCooldowns.lua"))("PallySealCooldowns", addon)
scripts.OnEvent(widget, "ADDON_LOADED", "PallySealCooldowns")
assert(queries > 0)
assert(PallySealCooldownsDB.soundChoice == "chime")
assert(PallySealCooldownsDB.echoMaxSound == false and PallySealCooldownsDB.echoUnleashSound == false,
    "Echo sounds are off by default")
assert(PallySealCooldownsDB.echoMaxSoundChoice == "shimmer" and PallySealCooldownsDB.echoUnleashSoundChoice == "radiant")
assert(earlySounds == 0, "Default missing alert is combat-only")
assert(animationPlays == 0, "No missing-seal animation outside combat")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(animationPlays == 2, "Missing seal in combat starts glow and bounce")
local previous = queries
for index = 1, 150 do scripts.OnUpdate(widget, 0.1) end
assert(queries > previous, "Live aura data must be polled in combat")
assert(animationPlays == 2, "Frame updates must not restart animations")
assert(earlySounds == 1, "Missing alert plays once on combat entry")
blocked = true
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(queries > previous, "Combat aura events must attempt reconciliation")
local stopsAfterRestriction = animationStops
PallySealCooldownsDB.sound = false
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "target", "cast", 20154)
assert(animationStops == stopsAfterRestriction, "Other player casts must not change the alert")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 999)
assert(animationStops == stopsAfterRestriction, "Unrelated spells must not change the alert")
-- Exact reported regression: cast while combat aura reads remain blocked.
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 20154)
assert(animationStops == 2, "Seal cast must stop glow and bounce immediately")
assert(cooldownStart == 100 and cooldownDuration == 30)
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
assert(PallySealCooldownsDB.displayStyle == "bar")
assert(counterText == "30", "Changing layout must preserve the running timer")
assert(smallTexts["Seal 20154"], "Other layouts show the seal name")
smallTexts = {}
-- Choosing the swing layout is when Blizzard's swing bar fonts are read;
-- without its bar the player is told it will be read later.
-- The seal icon is trimmed on the swing bar, as on the native display, and
-- drawn whole again on other layouts. Other art (Echo emblems) may be
-- trimmed on every layout, so only the textures the layout changes count.
local function Trimmed()
    local textures = {}
    for _, texture in ipairs(trimmedTextures) do
        local coords = rawget(texture, "texCoord")
        if coords and coords[1] == 0.08 and coords[4] == 0.92 then textures[texture] = true end
    end
    return textures
end
local trimmedOnBar = Trimmed()
local swingChat = {}
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) swingChat[#swingChat + 1] = text end}
SlashCmdList.PALLYSEALCOOLDOWNS("style swing")
assert(PallySealCooldownsDB.displayStyle == "swing")
DEFAULT_CHAT_FRAME = widget
assert(#swingChat == 1 and swingChat[1]:find("Couldn't read Blizzard's swing timer fonts", 1, true),
    "An unreadable Blizzard bar is reported when the swing layout is chosen")
local swingTrimmed = {}
for texture in pairs(Trimmed()) do
    if not trimmedOnBar[texture] then swingTrimmed[#swingTrimmed + 1] = texture end
end
assert(#swingTrimmed == 1, "The swing bar trims the seal icon")
scripts.OnUpdate(widget, 0.1)
SlashCmdList.PALLYSEALCOOLDOWNS("lock")
assert(#swingChat == 1, "Only choosing the layout reads, so other changes report nothing")
-- Fonts already remembered are kept, and choosing the layout again says
-- nothing about an unreadable Blizzard bar.
local savedFonts = PallySealCooldownsDB.blizzardSwingFonts
savedFonts.label, savedFonts.timer = {"Fonts/Saved.ttf", 12, ""}, {"Fonts/Saved.ttf", 14, "OUTLINE"}
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) swingChat[#swingChat + 1] = text end}
SlashCmdList.PALLYSEALCOOLDOWNS("style swing")
DEFAULT_CHAT_FRAME = widget
assert(#swingChat == 1 and savedFonts.label[2] == 12 and savedFonts.timer[2] == 14,
    "Remembered fonts are kept, with no warning")
savedFonts.label, savedFonts.timer = nil, nil
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
smallTexts = {}
SlashCmdList.PALLYSEALCOOLDOWNS("style swing")
DEFAULT_CHAT_FRAME = widget
assert(counterText == "30.0", "Swing timer bar shows tenths")
assert(smallTexts["Seal Timer"] and not smallTexts["Seal 20154"], "Swing bar label reads Seal Timer")
-- Reported in game: Show seal name off hid the label.
PallySealCooldownsDB.showSealName = false
scripts.OnUpdate(widget, 0.1)
local labelShown = false
for _, fontString in ipairs(smallStrings) do
    if fontString.text == "Seal Timer" and fontString.shown then labelShown = true end
end
assert(labelShown, "Seal Timer stays visible with Show seal name off")
PallySealCooldownsDB.showSealName = true
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
assert(swingTrimmed[1].texCoord[1] == 0 and swingTrimmed[1].texCoord[4] == 1,
    "Other layouts draw the whole icon")
-- The creator's layout by command; another layout then replaces it cleanly.
DEFAULT_CHAT_FRAME = {AddMessage = function() end}
SlashCmdList.PALLYSEALCOOLDOWNS("style creator")
assert(addon.LayoutKey(PallySealCooldownsDB) == "creator" and PallySealCooldownsDB.echoEmblem == "circles")
SlashCmdList.PALLYSEALCOOLDOWNS("style swing")
assert(addon.LayoutKey(PallySealCooldownsDB) == "swing" and PallySealCooldownsDB.echoEmblem == "none")
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
DEFAULT_CHAT_FRAME = widget
SlashCmdList.PALLYSEALCOOLDOWNS("style invalid")
assert(PallySealCooldownsDB.displayStyle == "bar")
SlashCmdList.PALLYSEALCOOLDOWNS("style icon")
assert(PallySealCooldownsDB.displayStyle == "icon")
assert(counterText == "30", "Default mode shows the full countdown")
SlashCmdList.PALLYSEALCOOLDOWNS("counter refresh")
assert(counterText == "", "Refresh mode hides the early countdown immediately")
now = 125
scripts.OnUpdate(widget, 0.1)
assert(counterText == "5.0", "Countdown appears exactly at the warning threshold")
assert(math.abs(barValue - 25 / 30) < 1e-9, "Estimated bar fills up by default")
PallySealCooldownsDB.barCountdown = true
scripts.OnUpdate(widget, 0.1)
assert(math.abs(barValue - 5 / 30) < 1e-9, "Countdown option drains the estimated bar")
PallySealCooldownsDB.barCountdown = false
-- Swing bar seal colors: the fallback finds the seal by name and keeps its
-- color through the refresh warning, like the native bar.
local barColor, fillDesaturated
widget.SetStatusBarColor = function(_, ...) barColor = {...} end
widget.SetDesaturated = function(_, value) fillDesaturated = value end
PallySealCooldownsDB.displayStyle, PallySealCooldownsDB.swingSealColors = "swing", true
scripts.OnUpdate(widget, 0.1)
assert(fillDesaturated == true and barColor[1] == 1 and barColor[2] == 0.9 and barColor[3] == 0.4,
    "Righteousness tints the desaturated fill yellow, even while refresh is due")
PallySealCooldownsDB.swingSealColors = false
scripts.OnUpdate(widget, 0.1)
assert(fillDesaturated == false and barColor[2] == 0.35, "Without seal colors refresh is the warning color")
widget.SetStatusBarColor, widget.SetDesaturated = nil, nil
PallySealCooldownsDB.displayStyle = "icon"
SlashCmdList.PALLYSEALCOOLDOWNS("warn 3")
scripts.OnUpdate(widget, 0.1)
assert(counterText == "", "Counter follows a changed warning threshold")
SlashCmdList.PALLYSEALCOOLDOWNS("counter always")
assert(counterText == "5.0", "Always mode restores countdown immediately")
SlashCmdList.PALLYSEALCOOLDOWNS("counter invalid")
assert(PallySealCooldownsDB.counterMode == "always", "Invalid mode preserves setting")
SlashCmdList.PALLYSEALCOOLDOWNS("counter refresh")
now = 100
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.1)
assert(counterText == "", "Restricted aura events preserve the combat cast timer")
assert(animationPlays == 2)
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "sound-test", 20154)
now = 127
local soundCount, warningKit, warningChannel = 0, nil, nil
SOUNDKIT = {RAID_WARNING = 1, TELL_MESSAGE = 2}
PlaySound = function(kit, channel)
    soundCount = soundCount + 1
    warningKit, warningChannel = kit, channel
end
PallySealCooldownsDB.sound = true
PallySealCooldownsDB.soundChoice, PallySealCooldownsDB.soundChannel = "whisper", "SFX"
scripts.OnUpdate(widget, 0.1)
scripts.OnUpdate(widget, 0.1)
assert(soundCount == 1 and warningKit == 2 and warningChannel == "SFX",
    "Automatic warning must play selected sound once per expiration")
PallySealCooldownsDB.sound = false
now = 131
scripts.OnUpdate(widget, 0.1)
assert(counterText == "?", "Expired restricted estimates must not claim a confirmed missing seal")
assert(soundCount == 1, "Expired restricted estimates must not play missing-seal audio")
now = 132
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast2", 20375)
assert(counterText == "", "Switching seals must start a fresh timer")
assert(cooldownStart == 132 and cooldownDuration == 30)
now = 140
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast3", 20375)
assert(cooldownStart == 140, "Recasting must restart the timer")
blocked = false
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    queries = queries + 1
    if name == "Seal 20375" then
        return {icon = 123, duration = 45, expirationTime = 177}
    end
end
now = 141
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(cooldownStart == 132 and cooldownDuration == 45, "Combat exit reconciles actual aura")
assert(PallySealCooldownsDB.sealDurations["Seal 20375"] == 45)
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
now = 150
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast4", 20375)
assert(cooldownStart == 150 and cooldownDuration == 45, "Cast timer uses learned duration")
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
now = 151
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
local stopsBeforeExit = animationStops
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(animationStops == stopsBeforeExit + 2, "Combat exit stops missing-seal animation")
blocked = true
C_UnitAuras.GetAuraDataBySpellName = function() error("restricted") end
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.1)
-- Hidden trackers must still respond to combat events and settings changes.
PallySealCooldownsDB.hideOutOfCombat = true
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(trackerShown == false, "Combat-only tracker must hide outside combat")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(trackerShown == true, "Hidden tracker must appear on combat entry")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(trackerShown == false)
addon.CreateSettings = function(_, apply)
    PallySealCooldownsDB.hideOutOfCombat = false
    apply()
    return {Show = function() end, Synchronize = function() end, IsShown = function() return false end,
        ClearAllPoints = function() end, SetPoint = function() end}
end
SlashCmdList.PALLYSEALCOOLDOWNS("")
assert(trackerShown == true, "Disabling combat-only visibility must show immediately")
-- Readable combat changes must replace estimates without waiting for combat exit.
SlashCmdList.PALLYSEALCOOLDOWNS("counter always")
now = 200
local liveAura = {icon = 123, duration = 45, expirationTime = 245, auraInstanceID = 42}
local liveName = "Seal 20375"
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    queries = queries + 1
    if name == liveName then return liveAura end
end
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(counterText == "45" and cooldownShown)
liveAura.expirationTime = 220
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(counterText == "20", "Combat duration changes reconcile immediately")
liveName = "Seal 20154"
liveAura = {icon = 124, duration = 30, expirationTime = 230, auraInstanceID = 43}
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {42}})
assert(counterText == "30", "Replacement wins over the old aura removal")
liveAura = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(counterText == "30" and cooldownShown,
    "Empty combat lookup preserves the known seal as an estimate")
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {43}})
assert(counterText == "!" and not cooldownShown, "Cancellation clears timer and swipe in combat")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "delayed", 20154)
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(counterText == "30", "Empty snapshot immediately after cast must allow API catch-up")
now = 200.6
scripts.OnUpdate(widget, 0.5)
assert(counterText ~= "!" and cooldownShown,
    "Empty combat polling must preserve casts beyond the grace period")
liveAura = {icon = 124, duration = 30, expirationTime = 230, auraInstanceID = 44}
scripts.OnEvent(widget, "UNIT_AURA", "player")
C_UnitAuras.GetAuraDataBySpellName = function() error("restricted") end
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {99}})
assert(counterText == "30", "Unrelated removal preserves restricted estimate")
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {44}})
assert(counterText == "?" and not cooldownShown,
    "Confirmed removal invalidates old timer even when replacement queries are restricted")
-- Sound latches survive restricted reads, reset on recovery, and respect combat options.
local db = PallySealCooldownsDB
db.missingSound, db.missingCombatOnly = true, true
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
local before = soundCount
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == before + 1, "Combat entry missing alert plays once")
C_UnitAuras.GetAuraDataBySpellName = function() error("restricted") end
scripts.OnEvent(widget, "UNIT_AURA", "player")
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(soundCount == before + 1, "Restricted reads do not rearm missing warning")
local aura = {icon = 123, duration = 30, expirationTime = now + 30, auraInstanceID = 45}
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 20154" then return aura end
end
scripts.OnEvent(widget, "UNIT_AURA", "player")
aura = nil
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {45}})
assert(soundCount == before + 2, "Recovery rearms missing warning")
db.missingSound = false
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(soundCount == before + 2, "Missing sound toggle suppresses alerts")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
db.missingSound, db.missingCombatOnly = true, false
scripts.OnUpdate(widget, 0.5)
assert(soundCount == before + 3, "Missing sound can be enabled outside combat")
db.sound, db.refreshCombatOnly = true, true
aura = {icon = 123, duration = 30, expirationTime = now + 2}
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(soundCount == before + 3, "Refresh sound is suppressed outside combat")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnUpdate(widget, 0.1)
assert(soundCount == before + 4, "Suppressed refresh plays once on combat entry")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
db.refreshCombatOnly = false
aura.expirationTime = now + 1
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(soundCount == before + 5, "Refresh can sound outside combat")
now = now + 2
scripts.OnUpdate(widget, 0.1)
assert(soundCount == before + 6, "Confirmed expiration triggers missing sound")

-- Visibility must not change independently configured audio behavior.
db.hideOutOfCombat = true
aura = {icon = 123, duration = 30, expirationTime = now + 2}
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(not trackerShown and soundCount == before + 7,
    "Hidden tracker still plays an enabled out-of-combat refresh warning")
aura = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
assert(not trackerShown and soundCount == before + 8,
    "Hidden tracker plays missing warning once")
db.refreshCombatOnly, db.missingCombatOnly = true, true
aura = {icon = 123, duration = 30, expirationTime = now + 1}
scripts.OnEvent(widget, "UNIT_AURA", "player")
aura = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(soundCount == before + 8, "Hidden tracker respects both combat-only options")

-- Unknown status must remain silent even with no previous missing-sound latch.
C_UnitAuras.GetAuraDataBySpellName = function() error("restricted") end
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == before + 8, "Restricted combat entry must not play missing audio")
local secret = {}
issecretvalue = function(value) return value == secret end
C_UnitAuras.GetAuraDataBySpellName = function() return secret end
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(soundCount == before + 8, "Secret aura results must not play missing audio")
issecretvalue = nil

-- Reload the addon chunk to exercise initialization against persisted preferences.
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
local function ReloadWithSettings(saved)
    PallySealCooldownsDB = saved
    assert(loadfile("PallySealCooldowns/PallySealCooldowns.lua"))("PallySealCooldowns", addon)
    scripts.OnEvent(widget, "ADDON_LOADED", "PallySealCooldowns")
    return PallySealCooldownsDB
end
for _, choice in ipairs({"raid", "whisper", "click", "chime", "readycheck", "alarm", "meow", "shimmer", "beeps",
    "media:Kitty"}) do
    local saved = ReloadWithSettings({sound = false, soundChoice = choice, soundChannel = "Dialog"})
    assert(not saved.sound and not saved.missingSound,
        "Previously disabled sounds must keep both alerts disabled")
    assert(saved.soundChoice == choice and saved.soundChannel == "Dialog",
        "Existing refresh choice and channel survive initialization")
    assert(saved.missingSoundChoice == "raid" and saved.refreshCombatOnly and saved.missingCombatOnly)
end
for _, enabled in ipairs({false, true}) do
    local saved = {
        sound = enabled, missingSound = not enabled,
        soundChoice = "whisper", missingSoundChoice = "click", soundChannel = "SFX",
        refreshCombatOnly = enabled, missingCombatOnly = not enabled,
    }
    for reload = 1, 2 do
        saved = ReloadWithSettings(saved)
        assert(saved.sound == enabled and saved.missingSound == not enabled)
        assert(saved.refreshCombatOnly == enabled and saved.missingCombatOnly == not enabled)
        assert(saved.soundChoice == "whisper" and saved.missingSoundChoice == "click"
            and saved.soundChannel == "SFX", "Independent sound preferences survive reloads")
    end
end
local repaired = ReloadWithSettings({soundChoice = "invalid", missingSoundChoice = "invalid",
    soundChannel = "invalid"})
assert(repaired.soundChoice == "chime" and repaired.missingSoundChoice == "raid"
    and repaired.soundChannel == "Master", "Invalid audio choices use supported defaults")
repaired = ReloadWithSettings({soundChoice = "media:", missingSoundChoice = 42})
assert(repaired.soundChoice == "chime" and repaired.missingSoundChoice == "raid")
repaired = ReloadWithSettings({echoMaxSound = "yes", echoMaxSoundChoice = "invalid",
    echoUnleashSound = true, echoUnleashSoundChoice = "bell"})
assert(repaired.echoMaxSound == false and repaired.echoMaxSoundChoice == "shimmer"
    and repaired.echoUnleashSound == true and repaired.echoUnleashSoundChoice == "bell",
    "Echo sound settings are repaired and kept")
repaired = ReloadWithSettings({soundChoice = "media:None", missingSoundChoice = "media:None"})
assert(repaired.soundChoice == "chime" and repaired.missingSoundChoice == "raid",
    "Silent SharedMedia None sounds are repaired to defaults")

-- The Essential Cooldowns icon always snaps to Blizzard's Essential bar,
-- blocks dragging, and falls back to the saved position with a single warning
-- once the world is up. Other layouts never snap.
local chat = {}
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) chat[#chat + 1] = text end}
EssentialCooldownViewer = nil
local iconBarDB = ReloadWithSettings({})
assert(iconBarDB.showIconBar == true, "Icon bar defaults to shown")
assert(ReloadWithSettings({showIconBar = false}).showIconBar == false, "Hidden icon bar persists")
-- An old saved snap checkbox is dropped; the layout decides.
local snapDB = ReloadWithSettings({displayStyle = "essential", snapToCDM = false, snapSide = "top",
    snapGap = 4, locked = false, x = 10, y = 20})
assert(snapDB.snapToCDM == nil, "The old snap setting is removed")
assert(trackerFrame.point[1] == "CENTER" and trackerFrame.point[4] == 10,
    "Bar not loaded yet keeps the saved position")
assert(#chat == 0, "No warning before the world has loaded")
scripts.OnEvent(widget, "PLAYER_ENTERING_WORLD")
scripts.OnEvent(widget, "PLAYER_ENTERING_WORLD")
assert(#chat == 1 and chat[1]:find("not found", 1, true), "Fallback warns once")
local essential = {}
EssentialCooldownViewer = essential
scripts.OnEvent(widget, "ADDON_LOADED", "Blizzard_CooldownViewer")
assert(trackerFrame.point[1] == "BOTTOM" and trackerFrame.point[2] == essential
    and trackerFrame.point[3] == "TOP" and trackerFrame.point[5] == 4,
    "Blizzard's bar loading late still snaps the Essential icon")
assert(trackerFrame.mouse == false, "Snapped tracker ignores the mouse")
trackerFrame.moving = false
scripts.OnDragStart(trackerFrame)
assert(not trackerFrame.moving, "Snapped tracker cannot be dragged")
-- Other layouts stay free and draggable and never warn about the bar.
local warnings = #chat
for _, style in ipairs({"icon", "bar", "swing"}) do
    snapDB.displayStyle = style
    scripts.OnEvent(widget, "EDIT_MODE_LAYOUTS_UPDATED")
    assert(trackerFrame.point[1] == "CENTER" and trackerFrame.mouse == true,
        style .. " keeps its saved position")
end
EssentialCooldownViewer = nil
scripts.OnEvent(widget, "EDIT_MODE_LAYOUTS_UPDATED")
assert(#chat == warnings, "Only the Essential icon warns that the bar is missing")
EssentialCooldownViewer = essential
snapDB.displayStyle = "essential"
scripts.OnEvent(widget, "EDIT_MODE_LAYOUTS_UPDATED")
assert(trackerFrame.point[2] == essential, "Switching back to Essential snaps again")
snapDB.displayStyle = "icon"
scripts.OnEvent(widget, "EDIT_MODE_LAYOUTS_UPDATED")
scripts.OnDragStart(trackerFrame)
assert(trackerFrame.moving, "Leaving Essential makes the tracker draggable")
-- A scaled tracker stays where it is dropped: the saved offset is in UIParent
-- units and SetPoint takes the frame's own scaled units.
snapDB.scale = 2
trackerFrame.GetScale = function() return 2 end
trackerFrame.GetCenter = function() return 300, 150 end
local parentCenter = rawget(widget, "GetCenter")
widget.GetCenter = function() return 500, 400 end
scripts.OnDragStop(trackerFrame)
widget.GetCenter = parentCenter
assert(snapDB.x == 100 and snapDB.y == -100, "Drop saves the offset in UIParent units")
assert(trackerFrame.point[4] == 50 and trackerFrame.point[5] == -50,
    "Scaled tracker is placed back exactly where it was dropped")
snapDB.scale = 1
EssentialCooldownViewer = nil
DEFAULT_CHAT_FRAME = widget

-- Missing-seal options on the estimated (non-native) display.
local missingDB = ReloadWithSettings({missingSymbol = "none", missingAlert = "glow"})
scripts.OnUpdate(widget, 0.1)
assert(counterText == "", "Missing symbol None removes the exclamation mark")
missingDB.missingSymbol = "zero"
scripts.OnUpdate(widget, 0.5)
assert(counterText == "0.0", "Zero time replaces the exclamation mark")
missingDB.missingSymbol = "none"
scripts.OnUpdate(widget, 0.5)
local playsBefore = animationPlays
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(animationPlays == playsBefore + 1, "Glow only starts one animation")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
missingDB.missingAlert = "none"
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(animationPlays == playsBefore + 1, "Combat alert None starts no animation")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
missingDB.hideWhenMissing = true
scripts.OnUpdate(widget, 0.1)
assert(trackerShown == false, "Hide when missing hides the tracker without a seal")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "hide-missing", 20154)
assert(trackerShown == true, "Casting a seal shows the hidden tracker")
missingDB.hideWhenMissing = false
missingDB.missingSymbol, missingDB.missingAlert = "bang", "both"
ReloadWithSettings(missingDB)

-- Blizzard Cooldown Manager layout: Blizzard shows the seal, so this addon draws
-- nothing, but its invisible frame keeps polling so the sound alerts still play.
SlashCmdList.PALLYSEALCOOLDOWNS("style blizzard")
assert(missingDB.displayStyle == "blizzard" and trackerFrame.alpha == 0, "/psc style blizzard hides the tracker")
SlashCmdList.PALLYSEALCOOLDOWNS("style icon")
assert(trackerFrame.alpha == 1, "Other layouts draw the tracker again")
local alertsDB = ReloadWithSettings({displayStyle = "blizzard", hideOutOfCombat = true,
    hideWhenMissing = true, locked = false, missingSound = true})
assert(alertsDB.displayStyle == "blizzard", "The layout survives a reload")
assert(trackerFrame.alpha == 0 and trackerFrame.mouse == false, "Nothing is drawn or clickable")
trackerFrame.moving = false
scripts.OnDragStart(trackerFrame)
assert(not trackerFrame.moving, "The invisible tracker cannot be dragged")
local alertSounds, alertPlays = soundCount, animationPlays
scripts.OnUpdate(widget, 0.1)
assert(trackerShown == true, "Hide options never hide the frame that polls auras")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(soundCount == alertSounds + 1, "The missing-seal sound plays on combat entry")
assert(animationPlays == alertPlays, "No glow or bounce plays on the invisible tracker")
assert(trackerShown == true, "Hide when missing does not stop polling")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "alerts-only", 20154)
now = now + 26
scripts.OnUpdate(widget, 0.5)
assert(soundCount == alertSounds + 2, "The refresh sound plays at the warning threshold")
assert(trackerFrame.alpha == 0, "An active seal draws nothing either")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
ReloadWithSettings(missingDB)

GetBuildInfo = function() return "test-client", "12345", "date", 16001 end
SlashCmdList.PALLYSEALCOOLDOWNS("debug on")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
local log = PallySealCooldownsDB.debugLog
assert(table.concat(log, "\n"):find("combat enter", 1, true))
assert(table.concat(log, "\n"):find("=empty", 1, true))
local count = #log
for index = 1, 100 do scripts.OnUpdate(widget, 0.5) end
assert(#log == count, "Stable polling does not flood the diagnostic buffer")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "debug-cast", 20154)
assert(table.concat(log, "\n"):find("recognized=true", 1, true))
SlashCmdList.PALLYSEALCOOLDOWNS("debug off")

-- Captured Forever regression: a successful cast is invisible throughout
-- combat, then returns with the same expiration immediately on combat exit.
SlashCmdList.PALLYSEALCOOLDOWNS("counter always")
now = 133199.8
local restored = {icon = 123, duration = 30, expirationTime = 133229.8, auraInstanceID = 99}
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "regression", 20375)
now = 133200.9
local soundsBefore = soundCount
scripts.OnUpdate(widget, 0.5)
assert(counterText ~= "!" and counterText ~= "?" and cooldownShown,
    "Captured combat lookup must keep the cast countdown")
assert(soundCount == soundsBefore, "Empty lookup must not play a false missing alert")
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 20375" then return restored end
end
now = 133201.5
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(cooldownStart == 133199.8 and cooldownDuration == 30,
    "Combat exit reconciles the captured expiration")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(counterText ~= "!" and cooldownShown, "Combat entry retains a precombat seal")
now = 133230
scripts.OnUpdate(widget, 0.5)
scripts.OnUpdate(widget, 0.5)
assert(counterText == "?" and not cooldownShown,
    "Expired combat estimate stays unavailable instead of falsely missing")
assert(soundCount == soundsBefore, "Unknown expiration must not play missing audio")
local alertSeal
local updateAlertSeal = addon.UpdateEchoAlertSeal
addon.UpdateEchoAlertSeal = function(name) alertSeal = name return updateAlertSeal(name) end
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "switch", 20154)
assert(alertSeal == "Seal 20154", "The cast itself tells the screen alert the new seal")
addon.UpdateEchoAlertSeal = updateAlertSeal
now = 133231
scripts.OnUpdate(widget, 0.5)
assert(counterText ~= "!" and cooldownShown, "Switching seals survives empty combat queries")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(counterText == "!" and not cooldownShown,
    "Readable empty lookup outside combat clears the estimate")
io.write("Addon event regression tests passed.\n")
-- Delta additions attach an instance ID to an invisible combat cast, allowing
-- cancellation/dispel removal events to clear it without a name lookup.
now = 300
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "delta-cast", 20154)
local hiddenTiming = {}
issecretvalue = function(value) return value == hiddenTiming end
scripts.OnEvent(widget, "UNIT_AURA", "player", {addedAuras = {
    {name = "Seal 20154", auraInstanceID = 200, duration = hiddenTiming, expirationTime = hiddenTiming},
}})
now = 301
scripts.OnUpdate(widget, 0.5)
assert(counterText ~= "!" and cooldownShown, "Addition retains the cast estimate with hidden timing")
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {999}})
assert(counterText ~= "!", "Unrelated delta removals do not clear the seal")
local beforeRemoval = soundCount
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {200}})
scripts.OnUpdate(widget, 0.5)
assert(counterText == "!" and not cooldownShown and soundCount == beforeRemoval + 1,
    "Matched delta removal clears timer and warns once despite empty combat lookups")
issecretvalue = nil

-- Combat-log confirmation also handles a cast with no known instance ID.
local destination, removedName, subevent = "player-guid", "Seal 20154", "SPELL_AURA_REMOVED"
UnitGUID = function() return "player-guid" end
CombatLogGetCurrentEventInfo = function()
    return now, subevent, false, "source-guid", "unused", 0, 0,
        destination, "unused", 0, 0, 20154, removedName, 2, "BUFF"
end
ReloadWithSettings({sound = false, missingSound = true})
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "log-cast", 20154)
destination = "other-guid"
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
assert(counterText ~= "!", "Other characters' removals are ignored")
destination, removedName = "player-guid", "Other buff"
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
assert(counterText ~= "!", "Other buffs are ignored")
removedName, subevent = "Seal 20154", "SPELL_AURA_APPLIED"
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
assert(counterText ~= "!", "Application must not be treated as removal")
subevent = "SPELL_AURA_REMOVED"
beforeRemoval = soundCount
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
assert(counterText == "!" and not cooldownShown and soundCount == beforeRemoval + 1,
    "Confirmed combat-log removal clears a cast-only estimate and warns once")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "restricted-log", 20154)
CombatLogGetCurrentEventInfo = function() error("restricted") end
scripts.OnEvent(widget, "COMBAT_LOG_EVENT_UNFILTERED")
assert(counterText ~= "!", "Unavailable combat log must not claim removal")
local originalSpellName = C_Spell.GetSpellName
C_Spell.GetSpellName = function(id)
    if id == 20424 then return "Seal 20154" end
    return originalSpellName(id)
end
local startBefore = cooldownStart
now = now + 1
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "damage-effect", 20424)
assert(cooldownStart == startBefore, "Command damage effect must not restart a buff timer")
local spellProbeCalls = 0
C_Spell.GetSpellName = function(id)
    if id == 20305 then return "Seal 21082" end
    return originalSpellName(id)
end
C_UnitAuras.GetPlayerAuraBySpellID = function(id)
    if id == 20305 then spellProbeCalls = spellProbeCalls + 1 end
end
SlashCmdList.PALLYSEALCOOLDOWNS("debug on")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "rank-probe", 20305)
scripts.OnUpdate(widget, 0.5)
assert(spellProbeCalls > 0, "Compatibility probes include the exact seal rank cast")
assert(counterText ~= "!", "Empty probe results do not clear the combat estimate")
-- Native presentation must not be overwritten by legacy polling/cast timers.
local appliedNative, combatUpdates = 0, 0
addon.CreateNativeDisplay = function()
    return {
        Apply = function() appliedNative = appliedNative + 1 end,
        UpdateCombat = function() combatUpdates = combatUpdates + 1 end,
        UpdateEchoIdle = function() end,
    }
end
ReloadWithSettings({sound = false, missingSound = false})
local legacyText = counterText
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "native-cast", 20154)
scripts.OnUpdate(widget, 0.5)
assert(counterText == legacyText and not cooldownShown,
    "Legacy timer renders must stay hidden once native display owns the tracker")
assert(combatUpdates > 0)
local lockdown = true
InCombatLockdown = function() return lockdown end
SlashCmdList.PALLYSEALCOOLDOWNS("style bar")
assert(appliedNative == 0, "Native layout changes are deferred during lockdown")
lockdown = false
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(appliedNative > 0, "Pending native layout applies after combat")

-- Native refresh audio must survive the same empty/restricted combat lookups
-- as the cast timer. Reproduce repeated fights with Crusader and Righteousness.
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
local nativeDB = ReloadWithSettings({sound = true, missingSound = false})
local nativeSounds = soundCount
for fight = 1, 14 do
    now = 1000 + fight * 40
    scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
    local spell = fight % 2 == 0 and 21082 or 20154
    scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "native-refresh", spell)
    now = now + 24
    scripts.OnUpdate(widget, 0.5)
    assert(soundCount == nativeSounds + fight - 1, "No warning before threshold")
    now = now + 1
    scripts.OnUpdate(widget, 0.5)
    scripts.OnUpdate(widget, 0.5)
    assert(soundCount == nativeSounds + fight, "Each combat cast warns once at threshold")
    now = now + 6
    scripts.OnUpdate(widget, 0.5)
    assert(soundCount == nativeSounds + fight, "Expired estimate adds no warning")
    scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
end

nativeSounds = soundCount
now = 2000
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "first", 20154)
now = 2020
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "switch", 21082)
now = 2025
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds, "Switching seals cancels the old warning deadline")
nativeDB.sound = false
now = 2045
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds, "Disabled refresh sound stays silent")
nativeDB.sound = true
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 1, "New seal warns at its own deadline")

-- Readable removal cancels a pending native reminder.
now = 2100
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "removed", 20154)
scripts.OnEvent(widget, "UNIT_AURA", "player", {addedAuras = {
    {name = "Seal 20154", duration = 30, expirationTime = 2130, auraInstanceID = 301},
}})
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {301}})
now = 2125
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 1, "Confirmed removal cancels native refresh audio")

-- Hidden timing without a known cast must remain silent. A successful cast
-- supplies readable timing even when subsequent queries return secret values.
local secretTiming = {}
issecretvalue = function(value) return value == secretTiming end
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 20154" then
        return {duration = secretTiming, expirationTime = secretTiming}
    end
end
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 1, "Unknown secret timing cannot trigger native audio")
now = 2200
scripts.OnEvent(widget, "UNIT_SPELLCAST_SUCCEEDED", "player", "secret-timing", 20154)
now = 2225
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 2, "Cast reminder survives secret aura timing")
issecretvalue = nil

-- A precombat observed seal retains its deadline through restricted combat.
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
now = 2300
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 20154" then return {duration = 30, expirationTime = 2330} end
end
scripts.OnEvent(widget, "UNIT_AURA", "player")
C_UnitAuras.GetAuraDataBySpellName = function() return nil end
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
now = 2325
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 3, "Precombat seal warns during empty combat queries")

scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
now = 2400
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 21082" then return {duration = 30, expirationTime = 2430} end
end
scripts.OnEvent(widget, "UNIT_AURA", "player")
now = 2425
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 3, "Combat-only preference blocks out-of-combat audio")
nativeDB.refreshCombatOnly = false
nativeDB.hideOutOfCombat = true
scripts.OnUpdate(widget, 0.5)
scripts.OnUpdate(widget, 0.5)
assert(soundCount == nativeSounds + 4, "Out-of-combat warning plays once with tracker hidden")
io.write("Native refresh sound regression tests passed.\n")

-- The native display cannot detect a missing seal in combat, so the combat-only
-- default must not silence its missing-seal sound. Reproduces default settings.
local liveSeal
C_UnitAuras.GetAuraDataBySpellName = function(_, name)
    if name == "Seal 20154" then return liveSeal end
end
local missingBefore = soundCount
local nativeMissingDB = ReloadWithSettings({sound = false, missingSound = true})
assert(nativeMissingDB.missingCombatOnly == true, "Test covers the default setting")
scripts.OnEvent(widget, "PLAYER_ENTERING_WORLD")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore, "Login or reload without a seal stays silent")
now = 3000
liveSeal = {duration = 30, expirationTime = 3030, auraInstanceID = 501}
scripts.OnEvent(widget, "UNIT_AURA", "player")
liveSeal = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 1, "A seal ending outside combat warns once")
-- A seal lost in combat cannot be detected until combat ends.
liveSeal = {duration = 30, expirationTime = 3030, auraInstanceID = 502}
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
liveSeal = nil
scripts.OnEvent(widget, "UNIT_AURA", "player", {removedAuraInstanceIDs = {502}})
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 1, "Native display stays silent in combat")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 2, "A seal lost in combat warns once after combat")
-- The enable checkbox still applies.
nativeMissingDB.missingSound = false
liveSeal = {duration = 30, expirationTime = 3030, auraInstanceID = 503}
scripts.OnEvent(widget, "UNIT_AURA", "player")
liveSeal = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 2, "Disabled missing sound stays silent")
-- Death removes the seal, but none can be cast and the player already knows.
nativeMissingDB.missingSound = true
liveSeal = {duration = 30, expirationTime = 3030, auraInstanceID = 504}
scripts.OnEvent(widget, "UNIT_AURA", "player")
playerDead = true
liveSeal = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 2, "Dying does not play the missing sound")
playerDead = false
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 2, "Resurrecting does not play the missing sound")
liveSeal = {duration = 30, expirationTime = 3030, auraInstanceID = 505}
scripts.OnEvent(widget, "UNIT_AURA", "player")
liveSeal = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
scripts.OnUpdate(widget, 0.5)
assert(soundCount == missingBefore + 3, "A later seal rearms the warning")
-- The slash command resets the same settings as the settings button.
local resetDB = ReloadWithSettings({displayStyle = "essential", cdmIconSize = 40, snapGap = 9, scale = 1.5})
SlashCmdList.PALLYSEALCOOLDOWNS("reset")
assert(resetDB.cdmIconSize == 0 and resetDB.snapGap == 1 and resetDB.scale == 1, "/psc reset covers the layout")
-- Slash commands that change settings refresh any open settings view.
local realRefresh, refreshes = addon.RefreshSettings, 0
addon.RefreshSettings = function() refreshes = refreshes + 1 end
local changing = {"lock", "unlock", "sound", "sound", "style bar", "counter always", "warn 7.6", "scale 1", "reset"}
for _, command in ipairs(changing) do SlashCmdList.PALLYSEALCOOLDOWNS(command) end
assert(refreshes == #changing, "Every setting a slash command changes shows in open settings")
assert(resetDB.threshold == 8, "/psc warn uses whole seconds, like the Warning time slider")
SlashCmdList.PALLYSEALCOOLDOWNS("status")
SlashCmdList.PALLYSEALCOOLDOWNS("warn 99")
assert(refreshes == #changing and resetDB.threshold == 8, "Rejected or read-only commands change nothing")
addon.RefreshSettings = realRefresh
-- While settings are open out of combat, the tracker loops a sample seal drawn
-- with the addon's own widgets in place of the native display.
local previewStates, echoIdle = {}, nil
addon.CreateNativeDisplay = function()
    return {
        Apply = function() end,
        UpdateCombat = function() end,
        UpdateEchoIdle = function(_, idle) echoIdle = idle end,
        SetPreview = function(_, on) previewStates[#previewStates + 1] = on end,
    }
end
lockdown = false
now = 4900
-- Hide empty Echoes outside combat, from the real events and lookups.
local echoDB = ReloadWithSettings({displayStyle = "swing", echoEmblem = "crest", sound = false, missingSound = false})
local lookup, storedEcho = C_UnitAuras.GetAuraDataBySpellName, nil
local echoName = C_Spell.GetSpellName(addon.EchoSeals[1].id)
C_UnitAuras.GetAuraDataBySpellName = function(unit, name, ...)
    if name == echoName then return storedEcho end
    return lookup(unit, name, ...)
end
scripts.OnUpdate(widget, 0.5)
assert(echoIdle == true, "Empty Echoes hide out of combat by default")
echoDB.echoHideEmpty = false
scripts.OnUpdate(widget, 0.5)
assert(echoIdle == false, "Turned off, they stay")
echoDB.echoHideEmpty = true
scripts.OnUpdate(widget, 0.5)
assert(echoIdle == true)
storedEcho = {applications = 2}
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(echoIdle == false, "A stored Echo brings them back")
storedEcho = nil
scripts.OnEvent(widget, "UNIT_AURA", "player")
assert(echoIdle == true)
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(echoIdle == false, "Combat brings them back at once")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(echoIdle == true, "They hide again after combat")
C_UnitAuras.GetAuraDataBySpellName = lookup
now = 5000
local previewDB = ReloadWithSettings({hideOutOfCombat = true, hideWhenMissing = true, sound = true,
    refreshCombatOnly = false, missingSound = true, missingCombatOnly = false})
scripts.OnUpdate(widget, 0.5)
assert(not trackerShown, "Hidden out of combat before settings open")
local previewSounds, previewPlays = soundCount, animationPlays
smallTexts = {}
addon.SetSettingsPreview(true)
local hidesDuringSample = trackerHides
assert(previewStates[#previewStates] == true, "The sample replaces the native widgets")
assert(trackerShown, "The sample shows even when the tracker hides out of combat")
assert(cooldownStart == 5000 and cooldownDuration == 30 and cooldownShown, "The sample runs a 30 second swipe")
assert(counterText == "30" and smallTexts["Seal 20154"] and smallTexts.SAMPLE, "The sample is labeled")
now = 5026
scripts.OnUpdate(widget, 0.5)
assert(counterText == "4" and smallTexts["REFRESH SEAL"], "The sample reaches the refresh warning")
assert(soundCount == previewSounds, "The sample never plays sounds")
now = 5031
scripts.OnUpdate(widget, 0.5)
assert(counterText == addon.MissingSymbol(previewDB) and not cooldownShown, "The sample then has no seal")
assert(animationPlays == previewPlays and trackerShown,
    "The sample's missing seal has no combat alert covering the border")
assert(trackerHides == hidesDuringSample,
    "Hide outside combat never hides the sample, which would stop its combat alert")
assert(soundCount == previewSounds, "The sample's missing seal plays no sound")
now = 5034
scripts.OnUpdate(widget, 0.5)
assert(cooldownStart == 5034 and counterText == "30", "The sample loops")
previewDB.missingAlert = "glow"
scripts.OnUpdate(widget, 0.5)
assert(counterText == addon.MissingSymbol(previewDB) and animationPlays == previewPlays + 1,
    "A new combat alert choice jumps to the missing seal and shows the alert")
now = 5038
scripts.OnUpdate(widget, 0.5)
assert(cooldownStart == 5038 and counterText == "30", "The sample loops after showing the alert")
now = 5069
scripts.OnUpdate(widget, 0.5)
assert(counterText == addon.MissingSymbol(previewDB) and animationPlays == previewPlays + 1,
    "The alert shows only once per change")
previewDB.threshold = 30
now = 5070
scripts.OnUpdate(widget, 0.5)
assert(cooldownDuration == 40, "The sample outlasts a long warning time")
previewDB.threshold = 5
scripts.OnEvent(widget, "PLAYER_REGEN_DISABLED")
assert(previewStates[#previewStates] == false, "Combat ends the sample")
scripts.OnEvent(widget, "PLAYER_REGEN_ENABLED")
assert(previewStates[#previewStates] == true, "The sample resumes after combat while settings stay open")
SlashCmdList.PALLYSEALCOOLDOWNS("style blizzard")
assert(previewStates[#previewStates] == false, "No sample when Blizzard's Cooldown Manager shows the seal")
SlashCmdList.PALLYSEALCOOLDOWNS("style icon")
assert(previewStates[#previewStates] == true)
local hideAlertSample, alertSampleHides = addon.HideEchoAlertSample, 0
addon.HideEchoAlertSample = function() alertSampleHides = alertSampleHides + 1 return hideAlertSample() end
addon.SetSettingsPreview(true)
assert(alertSampleHides == 0, "Open settings keep the screen alert's sample")
addon.SetSettingsPreview(false)
assert(alertSampleHides == 1, "Closing settings ends the screen alert's sample")
addon.HideEchoAlertSample = hideAlertSample
assert(previewStates[#previewStates] == false, "Closing settings restores the native widgets")
scripts.OnUpdate(widget, 0.5)
assert(not trackerShown, "Closing settings restores the hidden tracker")
assert(soundCount == previewSounds, "No sound played throughout the sample")
io.write("Native missing-seal sound regression tests passed.\n")
