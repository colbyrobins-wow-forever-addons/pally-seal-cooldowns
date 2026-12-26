local widgets = {}
local function Widget(kind, parent)
    local widget = {kind = kind, scripts = {}, parent = parent, shown = true}
    setmetatable(widget, {__index = function(_, name)
        if name == "SetScript" or name == "HookScript" then
            return function(self, event, handler) self.scripts[event] = handler end
        elseif name == "SetSize" then
            return function(self, width, height) self.width, self.height = width, height end
        elseif name == "GetWidth" then
            return function(self) return rawget(self, "width") end
        elseif name == "SetPoint" then
            return function(self, ...) self.point = {...} end
        elseif name == "SetScrollChild" then
            return function(self, child) self.child = child end
        elseif name == "SetChecked" or name == "SetText" then
            return function(self, value) self.value = value end
        elseif name == "GetChecked" or name == "GetText" then
            return function(self) return self.value end
        elseif name == "SetValue" then
            return function(self, value)
                self.value = value
                self.scripts.OnValueChanged(self, value)
            end
        elseif name == "Show" or name == "Hide" or name == "SetShown" then
            return function(self, value)
                if name == "SetShown" then self.shown = value and true or false
                else self.shown = name == "Show" end
            end
        elseif name == "SetEnabled" then
            return function(self, value) self.enabled = value end
        elseif name == "SetParent" then
            return function(self, value) self.parent = value end
        elseif name == "IsShown" then
            return function(self) return self.shown end
        elseif name == "GetPoint" then
            return function(self) return unpack(rawget(self, "point") or {}) end
        elseif name == "GetParent" then
            return function(self) return rawget(self, "parent") end
        elseif name == "SetupMenu" then
            return function(self, generator) self.generator = generator end
        elseif name == "SetDefaultText" then
            return function(self, text) self.defaultText = text end
        elseif name == "CreateTexture" or name == "CreateFontString" then
            return function(self) return Widget("Region", self) end
        end
        return function() end
    end})
    widgets[#widgets + 1] = widget
    return widget
end
CreateFrame = function(kind, _, parent) return Widget(kind, parent) end
UIParent = Widget("Root")
UISpecialFrames = {}
local addon = {}
assert(loadfile("PallySealCooldowns/SealLogic.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Appearance.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/CooldownManager.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Echo.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/SwingLine.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
assert(loadfile("PallySealCooldowns/Styles.lua"))("PallySealCooldowns", addon)
local db = {locked = true, sound = true, counterMode = "always", threshold = 5, scale = 1}
db.barWidth, db.showSealName, db.showStatusText = 188, true, true
db.soundChoice, db.soundChannel = "raid", "Master"
addon.NormalizeAppearance(db)
addon.NormalizeCooldownManager(db)
addon.NormalizeDisplayOptions(db)
SOUNDKIT = {RAID_WARNING = 1, TELL_MESSAGE = 2, IG_MAINMENU_OPTION = 3}
local playedKit, playedChannel
PlaySound = function(kit, channel) playedKit, playedChannel = kit, channel end
local applied = 0
local panel = addon.CreateSettings(db, function() applied = applied + 1 end)
panel:Synchronize()
assert(applied == 0, "Opening settings must not change stored values")
local content = panel.content

-- Controls are found by visible label so layout order can change freely.
local function Label(widget)
    if widget.kind == "Button" then return widget.value end
    for _, region in ipairs(widgets) do
        if region.kind == "Region" and region.parent == widget and type(region.value) == "string" then
            return region.value
        end
    end
end
local function Find(kind, prefix)
    for _, widget in ipairs(widgets) do
        local label = widget.kind == kind and not rawget(widget, "key") and Label(widget)
        if type(label) == "string" and label:sub(1, #prefix) == prefix then return widget end
    end
    error("Missing " .. kind .. ": " .. prefix)
end
local function Click(check, value)
    check.value = value
    check.scripts.OnClick(check)
end
-- The top edge of a control: sliders sit 25 px below their label.
local function Top(widget)
    return widget.point[3] + (widget.kind == "Slider" and 25 or 0)
end

-- One scrolling page: the layout choice first, then every section in order.
local order = {
    {"Button", "Layout: "},
    {"Button", "Reset this layout"},
    {"CheckButton", "Lock tracker position"},
    {"Slider", "Display size: "},
    {"Button", "Reset position and size"},
    {"CheckButton", "Show seal name"},
    {"CheckButton", "Show status text"},
    {"CheckButton", "Show duration bar under icon"},
    {"CheckButton", "Show countdown only when refresh is due"},
    {"CheckButton", "Show Echo border"},
    {"CheckButton", "Hide outside combat"},
    {"CheckButton", "Show missing-seal text"},
    {"Button", "Missing symbol: "},
    {"Button", "Placeholder icon: "},
    {"CheckButton", "Hide tracker when no seal is active"},
    {"Slider", "Warning time: "},
    {"Button", "Warning color: "},
    {"CheckButton", "Play refresh warning sound"},
    {"CheckButton", "Refresh sound only in combat"},
    {"Button", "Refresh sound: "},
    {"Button", "Combat alert: "},
    {"CheckButton", "Play missing-seal sound"},
    {"CheckButton", "Missing sound only in combat"},
    {"Button", "Missing sound: "},
    {"CheckButton", "Show screen alert at 3 Echoes"},
    {"CheckButton", "Play sound at 3 Echoes"},
    {"Button", "3 Echoes sound: "},
    {"CheckButton", "Play sound when Echoes are unleashed"},
    {"Button", "Unleash sound: "},
    {"Button", "Audio channel: "},
    {"Button", "Default"},
    {"Button", "Font: "},
    {"Button", "Outline: "},
    {"CheckButton", "Text shadow"},
    {"Slider", "Countdown font size: "},
    {"Slider", "Seal name font size: "},
    {"Button", "Border: "},
    {"Button", "Border color: "},
    {"Slider", "Custom border thickness: "},
    {"Button", "Bar texture: "},
    {"CheckButton", "Bar counts down"},
}
local borderBefore, iconBarBefore = db.border, db.showIconBar
db.displayStyle, db.border, db.showIconBar = "icon", "solid", true
panel:Synchronize()
assert(Top(Find("Button", "Layout: ")) == -10, "The layout choice is the first setting")
local previous
for _, entry in ipairs(order) do
    local widget = Find(entry[1], entry[2])
    assert(widget.parent == content, entry[2] .. " is on the one settings page")
    assert(widget.shown, entry[2] .. " is shown for the large icon")
    assert(not previous or Top(widget) < previous, entry[2] .. " follows the setting before it")
    previous = Top(widget)
end
for _, choice in ipairs(addon.PresetChoices) do
    assert(Find("Button", choice.label).parent == content, choice.label .. " preset is on the one page")
end
-- A sound choice's Test button sits beside it.
local function TestBeside(selector)
    for _, widget in ipairs(widgets) do
        local point = rawget(widget, "point")
        if widget.kind == "Button" and widget.value == "Test" and point and point[2] == selector then
            return widget
        end
    end
    error("Missing Test button")
end
local function HeadingTop(label)
    for _, widget in ipairs(widgets) do
        if widget.kind == "Region" and widget.parent == content and widget.value == label and widget.shown then
            return widget.point[3]
        end
    end
end
previous = 0
for _, label in ipairs({"Position & size", "What to show", "Refresh warning", "No seal active", "Style"}) do
    local top = HeadingTop(label)
    assert(top and top < previous, label .. " section follows the one before it")
    previous = top
end
db.border, db.showIconBar = borderBefore, iconBarBefore
panel:Synchronize()
local counts = {}
for _, widget in ipairs(widgets) do
    counts[widget.kind] = (counts[widget.kind] or 0) + 1
end
assert(counts.EditBox == counts.Slider + 2 * addon.MaxCustomSounds + 2,
    "Every slider has a value box, plus each custom slot's name and path, the alert message, and a style's name")
assert(counts.CheckButton == 26 and counts.Slider == 12, "No controls are lost")
assert(counts.ScrollFrame == 1, "All settings share one scrolling page")

-- General page.
local lock = Find("CheckButton", "Lock tracker position")
assert(lock.value == true)
Click(lock, false)
assert(db.locked == false)
local counter = Find("CheckButton", "Show countdown only when refresh is due")
assert(counter.value == false)
Click(counter, true)
assert(db.counterMode == "refresh")
-- Layout page: one selector chooses among the three layouts.
db.displayStyle = "icon"
panel:Synchronize()
local layout = Find("Button", "Layout: ")
assert(layout.value == "Layout: Large icon  >")
local applies = applied
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "bar" and applied == applies + 1, "Layout applies immediately")
assert(layout.value == "Layout: Small icon with timer bar  >")
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "essential")
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "swing" and layout.value == "Layout: Swing timer bar  >")
local ownLook = {}
for key, value in pairs(db) do ownLook[key] = value end
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "blizzard" and layout.value == "Layout: Blizzard Cooldown Manager  >")
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "swing" and db.echoEmblem == "circles" and layout.value == "Layout: " .. addon.CreatorLabel .. "  >")
assert(addon.CreatorLabel:find("The Creator's layout", 1, true))
local credited = false
for _, widget in ipairs(widgets) do
    if type(widget.value) == "string" and widget.value:find("Colby's personal setup", 1, true) then credited = true end
end
assert(credited, "It says whose layout it is")
assert(panel.undoReset.shown, "The creator's layout can be undone")
panel.undoReset.scripts.OnClick(panel.undoReset)
for key, value in pairs(ownLook) do
    assert(key == "displayStyle" or db[key] == value, "Undo restores " .. key)
end
assert(layout.value == "Layout: Blizzard Cooldown Manager  >" and not panel.undoReset.shown)
layout.scripts.OnClick(layout, "LeftButton")
layout.scripts.OnClick(layout, "LeftButton")
assert(db.displayStyle == "icon", "Layouts cycle back to the large icon")
layout.scripts.OnClick(layout, "RightButton")
assert(addon.LayoutKey(db) == "creator", "The creator's layout is last")
layout.scripts.OnClick(layout, "RightButton")
assert(db.displayStyle == "blizzard", "Right-click cycles layouts backward")
for key, value in pairs(ownLook) do
    assert(key == "displayStyle" or db[key] == value, "Stepping past the creator's layout keeps " .. key)
end
db.displayStyle = "icon"
panel:Synchronize()
local hide = Find("CheckButton", "Hide outside combat")
Click(hide, true)
assert(db.hideOutOfCombat == true)
panel:Synchronize()
assert(hide.value == true, "Combat visibility preference must be restored")
Click(hide, false)
assert(db.hideOutOfCombat == false)
Find("Slider", "Warning time: "):SetValue(8)
Find("Slider", "Display size: "):SetValue(1.25)
assert(db.threshold == 8 and db.scale == 1.25)
Click(Find("CheckButton", "Show seal name"), false)
Click(Find("CheckButton", "Show status text"), false)
assert(db.showSealName == false and db.showStatusText == false)
Find("Slider", "Bar width: "):SetValue(250)
assert(db.barWidth == 250)
-- Icon-layout duration bar toggle.
db.showIconBar = true
panel:Synchronize()
local iconBar = Find("CheckButton", "Show duration bar under icon")
assert(iconBar.value == true)
Click(iconBar, false)
assert(db.showIconBar == false)
Click(iconBar, true)
assert(db.showIconBar == true)
-- Essential Cooldowns icon placement: it always snaps, so there is no
-- on/off setting; position and gap apply live.
assert(db.snapToCDM == nil and db.snapSide == "right")
assert(db.cdmIconSize == 0 and db.snapGap == 1)
local beforeSnap = applied
local side = Find("Button", "Snap position: ")
assert(side.value == "Snap position: Right of bar  >")
side.scripts.OnClick(side, "LeftButton")
assert(db.snapSide == "left" and applied == beforeSnap + 1)
side.scripts.OnClick(side, "RightButton")
side.scripts.OnClick(side, "RightButton")
assert(db.snapSide == "bottom", "Right-click cycles snap sides backward")
local size = Find("Slider", "Essential icon size: ")
size:SetValue(40)
assert(db.cdmIconSize == 40)
size:SetValue(10)
assert(db.cdmIconSize == 0, "Sizes below 16 return to following Blizzard")
Find("Slider", "Gap from bar: "):SetValue(6)
assert(db.snapGap == 6)
panel:Synchronize()
assert(side.value == "Snap position: Below bar  >", "Snap preferences restore in the window")
db.snapSide, db.snapGap = "right", 1
panel:Synchronize()

-- Alerts page: missing-seal behavior.
assert(db.missingAlert == "both" and db.hideWhenMissing == false and db.showMissingText == true)
local alert = Find("Button", "Combat alert: ")
assert(alert.value == "Combat alert: Glow and bounce  >")
for _, expected in ipairs({"glow", "bounce", "none", "both"}) do
    alert.scripts.OnClick(alert, "LeftButton")
    assert(db.missingAlert == expected, "Combat alert cycles to " .. expected)
end
local hideMissing = Find("CheckButton", "Hide tracker when no seal is active")
Click(hideMissing, true)
assert(db.hideWhenMissing == true)
Click(hideMissing, false)
local missingText = Find("CheckButton", "Show missing-seal text")
assert(missingText.value == true)
Click(missingText, false)
assert(db.showMissingText == false and db.showSealName == false,
    "Missing text toggle is separate from the seal-name toggle")
Click(missingText, true)
local symbol = Find("Button", "Missing symbol: ")
symbol.scripts.OnClick(symbol, "LeftButton")
assert(db.missingSymbol == "none" and symbol.value == "Missing symbol: None  >")
symbol.scripts.OnClick(symbol, "LeftButton")
assert(db.missingSymbol == "zero" and symbol.value == "Missing symbol: Zero time (0.0)  >")
symbol.scripts.OnClick(symbol, "LeftButton")
assert(db.missingSymbol == "bang")
local placeholder = Find("Button", "Placeholder icon: ")
placeholder.scripts.OnClick(placeholder, "LeftButton")
assert(db.missingIcon == "righteousness")
placeholder.scripts.OnClick(placeholder, "RightButton")
assert(db.missingIcon == "might" and placeholder.value == "Placeholder icon: Default  >")
local warningColor = Find("Button", "Warning color: ")
warningColor.scripts.OnClick(warningColor, "LeftButton")
assert(db.warningColor == "orange")
warningColor.scripts.OnClick(warningColor, "RightButton")
assert(db.warningColor == "red")

-- Alerts page: sounds.
local soundButton = Find("Button", "Refresh sound: ")
local channelButton = Find("Button", "Audio channel: ")
local refreshPreview = TestBeside(soundButton)
local missingButton = Find("Button", "Missing sound: ")
local missingPreview = TestBeside(missingButton)
soundButton.scripts.OnClick()
channelButton.scripts.OnClick()
assert(db.soundChoice == "whisper" and db.soundChannel == "SFX")
refreshPreview.scripts.OnClick()
assert(playedKit == 2 and playedChannel == "SFX", "Preview must use selected sound and channel")
db.sound = false
refreshPreview.scripts.OnClick()
assert(playedKit == 2, "Explicit preview works when automatic sounds are disabled")
Find("Button", "Reset position and size").scripts.OnClick()
assert(db.x == 0 and db.y == -160 and db.scale == 1)
assert(Find("Slider", "Display size: ").value == 1, "Reset refreshes the general page")
local styleBeforeReset, widthBeforeReset = db.displayStyle, db.barWidth
db.displayStyle, db.barWidth = "bar", 250
panel:Synchronize()
Find("Button", "Reset position and size").scripts.OnClick()
assert(db.barWidth == 188 and Find("Slider", "Bar width: ").value == 188, "Reset covers the layout's bar width")
db.displayStyle, db.barWidth = styleBeforeReset, widthBeforeReset
panel:Synchronize()
db.missingSoundChoice = "raid"
panel:Synchronize()
missingButton.scripts.OnClick()
assert(db.missingSoundChoice == "whisper" and db.soundChoice == "whisper")
db.soundChoice = "click"
missingPreview.scripts.OnClick()
assert(playedKit == 2, "Missing preview uses its independent choice")
for label, key in pairs({["Refresh sound only in combat"] = "refreshCombatOnly",
    ["Play missing-seal sound"] = "missingSound", ["Missing sound only in combat"] = "missingCombatOnly"}) do
    Click(Find("CheckButton", label), true)
    assert(db[key] == true)
end
-- The combat-only option cannot apply to the native display's missing sound.
assert(Find("CheckButton", "Missing sound only in combat").shown ~= false,
    "Estimated tracker keeps the missing sound combat-only option")
addon.NativeDisplayActive = true
panel:Synchronize()
assert(Find("CheckButton", "Missing sound only in combat").shown == false,
    "Native display hides the missing sound combat-only option")
assert(Find("CheckButton", "Refresh sound only in combat").shown ~= false,
    "Refresh sound keeps its combat-only option")
addon.NativeDisplayActive = nil
panel:Synchronize()

-- Appearance page.
local countdown = Find("CheckButton", "Bar counts down")
assert(countdown.value == false, "Bar fills up unless countdown is chosen")
Click(countdown, true)
assert(db.barCountdown == true, "Bar countdown choice must save")
panel:Synchronize()
assert(countdown.value == true, "Bar countdown choice must be restored in the window")
local filePlayed
PlaySoundFile = function(path, channel)
    filePlayed = path
    assert(channel == "SFX")
    return true
end
db.soundChoice = "chime"
addon.PlayWarning(db)
assert(filePlayed:find("RefreshChime.wav", 1, true), "Chime uses bundled audio")
PlaySoundFile = function() return false end
addon.PlayWarning(db)
assert(playedKit == 1, "Unavailable chime falls back to raid warning")
-- Explicit previews bypass automatic enable/combat filters on every channel.
db.sound, db.missingSound = false, false
db.refreshCombatOnly, db.missingCombatOnly = true, true
db.soundChoice, db.missingSoundChoice = "chime", "whisper"
for _, channel in ipairs({"Master", "SFX", "Dialog"}) do
    db.soundChannel = channel
    local fileCalls, kitCalls = 0, 0
    PlaySoundFile = function(path, actualChannel)
        fileCalls = fileCalls + 1
        assert(path == "Interface\\AddOns\\PallySealCooldowns\\Sounds\\RefreshChime.wav")
        assert(actualChannel == channel)
        return true
    end
    PlaySound = function(kit, actualChannel)
        kitCalls = kitCalls + 1
        assert(kit == SOUNDKIT.TELL_MESSAGE and actualChannel == channel)
    end
    refreshPreview.scripts.OnClick()
    missingPreview.scripts.OnClick()
    assert(fileCalls == 1 and kitCalls == 1,
        "Each preview plays only its selected sound on the shared channel")
    -- Both failed playback and a missing playback API must fall back exactly once.
    for _, available in ipairs({true, false}) do
        PlaySoundFile = available and function() return false end or nil
        PlaySound = function(kit, actualChannel)
            kitCalls = kitCalls + 1
            assert(kit == SOUNDKIT.RAID_WARNING and actualChannel == channel)
        end
        local previousCalls = kitCalls
        refreshPreview.scripts.OnClick()
        assert(kitCalls == previousCalls + 1, "Chime fallback plays exactly once")
    end
end
-- Every bundled sound ships with the addon, and keys and labels are unique.
local seenKeys, seenLabels, bundled = {}, {}, 0
for _, choice in ipairs(addon.SoundChoices) do
    assert(not seenKeys[choice.key] and not seenLabels[choice.label], "Duplicate sound " .. choice.key)
    seenKeys[choice.key], seenLabels[choice.label] = true, true
    local sources = (choice.file and 1 or 0) + (choice.kit and 1 or 0) + (choice.kitID and 1 or 0)
    assert(sources == 1, "Sound uses exactly one source: " .. choice.key)
    if choice.file then
        local prefix = "Interface\\AddOns\\PallySealCooldowns\\"
        assert(choice.file:sub(1, #prefix) == prefix, "Bundled sound path points at this addon")
        local handle = io.open("PallySealCooldowns/" .. choice.file:sub(#prefix + 1):gsub("\\", "/"), "rb")
        assert(handle and handle:read(4) == "RIFF", "Bundled sound file exists: " .. choice.file)
        handle:close()
        bundled = bundled + 1
    end
end
assert(bundled == 32, "Gentle chime, fourteen generated sounds, and cat meow are bundled, each also loud")
-- Each bundled sound has a loud copy, listed as its own choice.
local byKey = {}
for _, choice in ipairs(addon.SoundChoices) do byKey[choice.key] = choice end
for _, choice in ipairs(addon.SoundChoices) do
    if choice.file and not choice.key:find("loud$") then
        local loud = byKey[choice.key .. "loud"]
        assert(loud and loud.label == "Loud: " .. choice.label
            and loud.file == (choice.file:gsub("%.wav$", "Loud.wav")), "Loud copy of " .. choice.key)
    end
end
assert(addon.IsValidSoundChoice("bellloud"), "A loud choice is kept on load")
-- Added built-in sounds: bundled cat meow and extra game sounds.
PlaySoundFile = function(path, channel)
    filePlayed = path
    return true
end
db.soundChannel = "Master"
db.soundChoice = "meow"
addon.PlayWarning(db)
assert(filePlayed == "Interface\\AddOns\\PallySealCooldowns\\Sounds\\CatMeow.wav", "Cat meow uses bundled audio")
local missingBefore = db.missingSoundChoice
db.missingSoundChoice = "bellloud"
addon.PlayWarning(db, "missing")
assert(filePlayed == "Interface\\AddOns\\PallySealCooldowns\\Sounds\\BrightBellLoud.wav", "Loud sounds play their file")
db.missingSoundChoice = missingBefore
SOUNDKIT.READY_CHECK, SOUNDKIT.ALARM_CLOCK_WARNING_3 = 8, 9
PlaySound = function(kit) playedKit = kit end
for choice, kit in pairs({readycheck = 8, alarm = 9}) do
    db.soundChoice = choice
    addon.PlayWarning(db)
    assert(playedKit == kit, "Game sound choice plays its sound kit")
end
db.echoUnleashSoundChoice = "orbimpact"
addon.PlayWarning(db, "echoUnleash")
assert(playedKit == 97597, "Game sounds listed by ID play that sound kit")
PlaySound = function(kit) playedKit = kit return kit ~= 97597 end
playedKit, filePlayed = nil, nil
addon.PlayWarning(db, "echoUnleash")
assert(filePlayed:find("RadiantBurst.wav", 1, true),
    "A game sound that fails to play falls back to that alert's default")
PlaySound = function(kit) playedKit = kit end
-- A sound the client cannot play falls back to that alert's own default.
SOUNDKIT.ALARM_CLOCK_WARNING_3 = nil
db.soundChoice, db.missingSoundChoice, playedKit, filePlayed = "alarm", "alarm", nil, nil
addon.PlayWarning(db)
assert(filePlayed:find("RefreshChime.wav", 1, true) and playedKit == nil,
    "Missing refresh sound kit falls back to the gentle chime")
filePlayed = nil
addon.PlayWarning(db, "missing")
assert(playedKit == SOUNDKIT.RAID_WARNING and filePlayed == nil,
    "Missing missing-seal sound kit falls back to raid warning")
-- SharedMedia sounds follow the built-ins, skip "None", and play by path.
LibStub = function(name, silent)
    assert(name == "LibSharedMedia-3.0" and silent)
    return {
        List = function(_, kind) return kind == "sound" and {"None", "Kitty"} or {} end,
        Fetch = function(_, kind, key, noDefault)
            assert(kind == "sound" and noDefault)
            return key == "Kitty" and "Interface\\AddOns\\Pack\\kitty.ogg" or nil
        end,
    }
end
local options = addon.SoundOptions()
assert(#options == #addon.SoundChoices + 2 and options[#options].key == "media:Kitty"
    and options[#options - 1].key == "custom",
    "Built-ins, then a custom file, then SharedMedia sounds without None")
assert(not addon.IsValidSoundChoice("media:None") and addon.IsValidSoundChoice("media:Kitty"),
    "SharedMedia's silent None sound is never a valid alert choice")
db.soundChoice = options[#options - 1].key
panel:Synchronize()
playedKit, filePlayed = nil, nil
soundButton.scripts.OnClick()
assert(db.soundChoice == "media:Kitty", "Refresh selector cycles into SharedMedia sounds")
assert(playedKit == nil and filePlayed == nil, "Cycling buttons never play a preview")
missingButton.scripts.OnClick(nil, "RightButton")
assert(playedKit == nil and filePlayed == nil, "Cycling the missing sound never plays a preview")
assert(soundButton.value == "Refresh sound: Kitty  >")
addon.PlayWarning(db)
assert(filePlayed == "Interface\\AddOns\\Pack\\kitty.ogg", "SharedMedia sound plays its fetched file")
db.missingSoundChoice = "media:Kitty"
filePlayed = nil
missingPreview.scripts.OnClick()
assert(filePlayed == "Interface\\AddOns\\Pack\\kitty.ogg", "Missing alert can use SharedMedia sounds")
db.soundChoice, playedKit, filePlayed = "media:Removed", nil, nil
panel:Synchronize()
assert(soundButton.value == "Refresh sound: Removed (unavailable)")
addon.PlayWarning(db)
assert(filePlayed:find("RefreshChime.wav", 1, true) and playedKit == nil,
    "Removed SharedMedia refresh sound falls back to the gentle chime, not raid warning")
db.missingSoundChoice, filePlayed = "media:Removed", nil
addon.PlayWarning(db, "missing")
assert(filePlayed == nil and playedKit == SOUNDKIT.RAID_WARNING,
    "Removed SharedMedia missing-seal sound falls back to raid warning")
LibStub = nil
-- A custom file: addons cannot browse files, so the player types a path,
-- which is cleaned into the form the game plays.
for typed, expected in pairs({
    ["Interface\\MySounds\\alert.wav"] = "Interface\\MySounds\\alert.wav",
    ["  interface/MySounds/Alert.OGG  "] = "Interface\\MySounds\\Alert.OGG",
    ['"C:\\Program Files (x86)\\World of Warcraft\\_forever_\\Interface\\MySounds\\a.mp3"']
        = "Interface\\MySounds\\a.mp3",
    ["Interface\\\\MySounds\\\\alert.wav"] = "Interface\\MySounds\\alert.wav",
    ["Interface\\MySounds\\alert.txt"] = false,
    -- A file name alone is in the suggested folder.
    [" alert.wav "] = "Interface\\MySounds\\alert.wav",
    ["alert"] = false,
    ["C:alert.wav"] = false,
    ["   "] = false,
    ["C:\\Users\\me\\Desktop\\alert.wav"] = false,
    ["MyInterface\\alert.wav"] = false,
    ["Interface\\..\\WTF\\alert.wav"] = false,
    ["Interface\\MySounds\\alert"] = false,
    -- A full path is cut only at the Interface folder inside the game folder.
    ["C:\\Interface\\WoW\\_forever_\\Interface\\MySounds\\a.wav"] = "Interface\\MySounds\\a.wav",
    ["D:/Games/_retail_/Interface/AddOns/Pack/a.ogg"] = "Interface\\AddOns\\Pack\\a.ogg",
    ["\\Interface\\MySounds\\alert.wav"] = "Interface\\MySounds\\alert.wav",
    ["Sound\\Interface\\RaidWarning.ogg"] = false,
    ["C:\\Interface\\MySounds\\a.wav"] = false,
}) do
    assert(addon.NormalizeSoundPath(typed) == (expected or nil), "Path " .. typed)
end
assert(addon.NormalizeSoundPath(nil) == nil and addon.NormalizeSoundPath(5) == nil)
assert(addon.IsValidSoundChoice("custom"), "A custom file is a valid choice")
-- One custom file is shared by every alert that chooses it. A test build's
-- per-alert paths hand over the first usable one, in alert order.
local paths = {customSoundPath = "Desktop\\x.wav", soundCustomPath = "Desktop\\b.wav",
    missingSoundCustomPath = "interface/MySounds/a.wav", echoMaxSoundCustomPath = "Interface\\Other\\c.wav",
    echoUnleashSoundCustomPath = 7}
addon.NormalizeCustomSoundPaths(paths)
assert(paths.customSoundPath == "Interface\\MySounds\\a.wav" and paths.soundCustomPath == nil
    and paths.missingSoundCustomPath == nil and paths.echoMaxSoundCustomPath == nil
    and paths.echoUnleashSoundCustomPath == nil, "The first usable per-alert path becomes the shared one")
local kept = {customSoundPath = "Interface\\Mine\\k.ogg", soundCustomPath = "Interface\\Old\\o.wav"}
addon.NormalizeCustomSoundPaths(kept)
assert(kept.customSoundPath == "Interface\\Mine\\k.ogg" and kept.soundCustomPath == nil,
    "A saved shared path wins over old per-alert ones")
local customFiles = {}
PlaySoundFile = function(path)
    filePlayed = path
    return customFiles[path] == true
end
customFiles["Interface\\AddOns\\PallySealCooldowns\\Sounds\\RefreshChime.wav"] = true
customFiles["Interface\\MySounds\\alert.wav"] = true
db.soundChoice, db.customSoundPath, db.soundChannel = "custom", "Interface\\MySounds\\alert.wav", "Dialog"
assert(addon.PlayWarning(db) == true and filePlayed == "Interface\\MySounds\\alert.wav",
    "A custom file plays its path")
db.echoMaxSoundChoice, filePlayed = "custom", nil
assert(addon.PlayWarning(db, "echoMax") == true and filePlayed == "Interface\\MySounds\\alert.wav",
    "Every alert set to Custom file plays the same file")
db.echoMaxSoundChoice = "shimmer"
db.customSoundPath = "Interface\\MySounds\\missing.wav"
assert(addon.PlayWarning(db) == false and filePlayed:find("RefreshChime.wav", 1, true),
    "A custom file the game cannot find falls back to the alert's default")
db.customSoundPath = nil
assert(addon.PlayWarning(db) == false and filePlayed:find("RefreshChime.wav", 1, true),
    "A custom choice without a path falls back to the alert's default")
-- Test says in chat whether the custom file played, since a failure plays the default.
local said = {}
local function Said(text) said[#said + 1] = text end
db.customSoundPath = "Interface\\MySounds\\alert.wav"
addon.TestWarning(db, "refresh", Said)
assert(said[1] == "Playing Interface\\MySounds\\alert.wav.")
db.customSoundPath = "Interface\\MySounds\\missing.wav"
addon.TestWarning(db, "refresh", Said)
assert(said[2]:find("couldn't play Interface\\MySounds\\missing.wav", 1, true)
    and said[2]:find("restart the game", 1, true))
db.customSoundPath = nil
addon.TestWarning(db, "refresh", Said)
assert(said[3]:find("Type the custom sound's path first", 1, true))
db.soundChoice = "chime"
addon.TestWarning(db, "refresh", Said)
assert(#said == 3, "Built-in sounds say nothing")
assert(addon.ShortSoundPath("interface\\mysounds\\a.wav") == "a.wav" and addon.ShortSoundPath(nil) == nil)
for _, path in ipairs({"Interface\\Other\\a.wav", "Interface\\MySounds\\sub\\a.wav"}) do
    assert(addon.ShortSoundPath(path) == path, "Other folders show the whole path")
end
-- The custom sound list in the Sounds section: one line per sound, the first
-- always shown; a note under each alert using one names it and points there.
local chat = {}
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) chat[#chat + 1] = text end}
local function Note(text)
    for _, widget in ipairs(widgets) do
        if widget.kind == "Region" and widget.shown and type(widget.value) == "string"
            and widget.value:find(text, 1, true) then return widget end
    end
end
local row1, row2, row3 = unpack(panel.customSoundRows)
local function Enter(box, text)
    box:SetText(text)
    box.scripts.OnEnterPressed(box)
end
local function Leave(box, text)
    box:SetText(text)
    box.scripts.OnEditFocusLost(box)
end
local function SoundMenu() return addon.SoundOptions() end
local alertPath = "Interface\\MySounds\\alert.wav"
db.soundChoice, db.missingSoundChoice = "chime", "whisper"
addon.UpdateCustomSoundChoice(db)
panel:Synchronize()
assert(#panel.customSoundRows == addon.MaxCustomSounds)
assert(row1.file.shown and row1.file.value == "" and row1.name.value == "" and not row2.file.shown,
    "One empty row at first")
assert(not row1.remove.shown, "A lone empty row has nothing to remove")
assert(row1.file.placeholder.shown and row1.file.placeholder.value == "alert.wav"
    and row1.name.placeholder.value == "Custom file", "Empty boxes say what goes in them")
assert(not Note("No file for") and not Note("change it under"), "No note while no alert uses a custom sound")
assert(HeadingTop("Sounds") < HeadingTop("Unsealed Wrath") and HeadingTop("Sounds") > HeadingTop("Style")
    and row1.file.point[5] < HeadingTop("Sounds"),
    "Shared sound settings get their own section, after the alerts and before Style")
assert(SoundMenu()[#SoundMenu()].label == "Custom file", "Without a file, Custom file follows the built-ins")
db.missingSoundChoice = "custom"
panel:Synchronize()
assert(Note("No file for Custom file yet;\nset one under Sounds."), "The alert says where to set the file")
-- Enter on a new file saves and plays it; the box shows only the file name.
Enter(row1.file, "alert.wav")
assert(db.customSoundPath == alertPath and row1.file.value == "alert.wav" and filePlayed == alertPath)
assert(Note("Playing alert.wav.") and #chat == 0, "The result shows under the list, not in chat")
assert(not row1.file.placeholder.shown and row1.remove.shown)
assert(Note("Plays alert.wav; change it under"), "The note names the file it plays")
assert(SoundMenu()[1].label == "alert" and row1.name.placeholder.value == "alert",
    "Without a name, the menus use the file's name")
-- Only a new file plays or reapplies the settings.
local appliesBefore = applied
filePlayed = nil
Enter(row1.file, "interface/MySounds/alert.wav")
Leave(row1.file, "alert.wav")
row1.file:SetText("other.wav")
row1.file.scripts.OnEscapePressed(row1.file)
assert(row1.file.value == "alert.wav" and applied == appliesBefore and filePlayed == nil,
    "The same file, or Escape, changes nothing")
-- A refused file is explained under the list and, as the window may be
-- closing, in chat; only once.
Enter(row1.file, "C:\\Users\\me\\Desktop\\alert.wav")
row1.file.scripts.OnEditFocusLost(row1.file)
assert(db.customSoundPath == alertPath and row1.file.value == "alert.wav" and #chat == 1
    and chat[1]:find("inside the game's Interface folder", 1, true) and Note("Not saved."))
Leave(row1.file, "C:\\left.wav")
assert(#chat == 2, "Leaving the box reports a refused file")
-- Test plays just this file, whether or not an alert uses it.
db.missingSoundChoice, filePlayed = "whisper", nil
row1.test.scripts.OnClick()
assert(filePlayed == alertPath and Note("Playing alert.wav.") and not Note("Not saved.") and #chat == 2)
row1.file:SetText("Interface\\Typed\\gone.ogg")
row1.test.scripts.OnClick()
assert(db.customSoundPath == "Interface\\Typed\\gone.ogg" and row1.file.value == "Interface\\Typed\\gone.ogg"
    and filePlayed == "Interface\\Typed\\gone.ogg" and Note("couldn't play gone.ogg"),
    "Test saves a typed file first, and a missing one plays nothing else")
panel.scripts.OnShow(panel)
assert(not Note("couldn't play gone.ogg"), "Reopening the settings clears the last result")
Leave(row1.file, "  ")
assert(db.customSoundPath == nil, "Clearing the box clears the file")
row1.test.scripts.OnClick()
assert(Note("Type a file name first"), "Test without a file says what to do")
-- An alert's Test saves a typed file too. Refused with none saved, the
-- refusal is the only message.
db.missingSoundChoice = "custom"
row1.file:SetText("alert.wav")
missingPreview.scripts.OnClick()
assert(db.customSoundPath == alertPath and filePlayed == alertPath and chat[#chat]:find("Playing " .. alertPath, 1, true))
Leave(row1.file, "")
local chatBefore = #chat
row1.file:SetText("C:\\foo.txt")
missingPreview.scripts.OnClick()
assert(#chat == chatBefore + 1 and chat[#chat]:find("inside the game's Interface folder", 1, true))
row1.file:SetText("C:\\foo.txt")
row1.test.scripts.OnClick()
assert(#chat == chatBefore + 2 and Note("Not saved."))
-- Names.
assert(addon.CleanSoundName("  My   loud |cffff0000alert  ") == "My loud cffff0000alert")
assert(addon.CleanSoundName("   ") == nil and addon.CleanSoundName(nil) == nil)
assert(#addon.CleanSoundName(string.rep("a", 50)) == 32, "Names fit a menu")
-- Cut by characters, never mid-letter: "é" is two bytes.
assert(addon.CleanSoundName(string.rep("\195\169", 40)) == string.rep("\195\169", 32),
    "A long accented name keeps 32 whole letters")
assert(addon.CleanSoundName(string.rep("a", 31) .. "\195\169\195\169") == string.rep("a", 31) .. "\195\169",
    "A two-byte letter at the limit is kept whole")
Enter(row1.name, "  My loud alert ")
assert(db.customSoundName == "My loud alert" and row1.name.value == "My loud alert", "Enter saves the name")
assert(SoundMenu()[#SoundMenu()].label == "My loud alert", "The name shows even before a file is set")
Enter(row1.file, "alert.wav")
local menu = SoundMenu()
assert(menu[1].key == "custom" and menu[1].label == "My loud alert" and #menu == #addon.SoundChoices + 1,
    "A set file leads the list under its name, listed once")
db.soundChoice = "custom"
panel:Synchronize()
assert(soundButton.value == "Refresh sound: My loud alert  >", "The selector shows the name")
assert(Note("Plays My loud alert (alert.wav); change it under"), "The note gives the name and the file")
row1.name:SetText("Dropped")
row1.name.scripts.OnEscapePressed(row1.name)
assert(db.customSoundName == "My loud alert" and row1.name.value == "My loud alert", "Escape keeps the saved name")
Leave(row1.name, "")
assert(db.customSoundName == nil and SoundMenu()[1].label == "alert", "An empty name goes back to the file's")
local named = {customSoundName = " Bell |r ", customSoundPath = "interface/x/b.ogg"}
addon.NormalizeCustomSoundPaths(named)
assert(named.customSoundName == "Bell r" and addon.SoundOptions()[1].label == "Bell r",
    "Saved names are cleaned on load")
addon.UpdateCustomSoundChoice(db)
-- Several custom files: slot 1 keeps the original keys, and Add shows more.
assert(addon.CustomSoundSlot("custom") == 1 and addon.CustomSoundSlot("custom20") == 20)
for _, key in ipairs({"custom0", "custom1", "custom02", "custom21", "customx"}) do
    assert(not addon.IsValidSoundChoice(key), key .. " is not a custom slot")
end
local addButton = Find("Button", "Add a sound")
local focused
for slot, row in ipairs(panel.customSoundRows) do row.file.SetFocus = function() focused = slot end end
Leave(row1.file, "")
addButton.scripts.OnClick()
assert(focused == 1 and not row2.file.shown, "Add goes to an empty row before making another")
row1.file:SetText("alert.wav")
addButton.scripts.OnClick()
assert(db.customSoundPath == alertPath and db.customSoundCount == 2 and row2.file.shown and focused == 2,
    "Add saves a file typed without Enter, then goes to the new row")
menu = SoundMenu()
assert(menu[1].key == "custom" and menu[#menu].key == "custom2" and menu[#menu].label == "Custom file 2",
    "A new row without a file follows the built-ins")
row2.file:SetText("C:\\bad.wav")
focused = nil
addButton.scripts.OnClick()
assert(Note("Not saved.") and focused == nil and db.customSoundCount == 2, "A refused file stops Add")
customFiles["Interface\\MySounds\\second.ogg"] = true
Enter(row2.file, "second.ogg")
Enter(row2.name, "Second")
addButton.scripts.OnClick()
Enter(row3.file, "third.ogg")
menu = SoundMenu()
assert(menu[2].label == "Second" and menu[3].key == "custom3" and menu[3].label == "third"
    and #menu == #addon.SoundChoices + 3, "Set files lead the menu in order")
db.soundChoice, db.missingSoundChoice, db.echoMaxSoundChoice = "custom", "custom2", "custom3"
panel:Synchronize()
assert(Note("Plays alert.wav; change it under") and Note("Plays Second (second.ogg); change it under"),
    "Each alert's note names its own file")
assert(addon.PlayWarning(db, "refresh") and filePlayed == alertPath)
assert(addon.PlayWarning(db, "missing") and filePlayed == "Interface\\MySounds\\second.ogg",
    "Alerts can play different custom files")
-- Removing a row moves later ones up, and their alerts follow them.
row3.name:SetText("Typed")
row1.remove.scripts.OnClick()
assert(db.customSoundCount == 2 and row1.file.value == "second.ogg" and row1.name.value == "Second"
    and row2.file.value == "third.ogg" and not row3.file.shown and db.customSoundPath3 == nil
    and db.customSoundName3 == nil, "Later rows move up")
assert(row2.name.value == "Typed", "Another row's typed text is kept")
assert(db.soundChoice == "chime" and db.missingSoundChoice == "custom" and db.echoMaxSoundChoice == "custom2",
    "Alerts follow their sound, and the removed one's go back to their default")
assert(Note("Removed alert."))
Enter(row1.file, "second.ogg")
row1.remove.scripts.OnClick()
row1.remove.scripts.OnClick()
assert(db.customSoundCount == 1 and db.customSoundPath == nil and db.customSoundName == nil and row1.file.shown
    and not row1.remove.shown and db.missingSoundChoice == "raid" and db.echoMaxSoundChoice == "shimmer",
    "Removing the last sound leaves one empty row")
for slot = 1, addon.MaxCustomSounds do
    Enter(panel.customSoundRows[slot].file, slot .. ".wav")
    addButton.scripts.OnClick()
end
assert(db.customSoundCount == addon.MaxCustomSounds and not addButton.shown and not addon.AddCustomSound(db),
    "Add hides at the limit")
while db.customSoundPath do row1.remove.scripts.OnClick() end
assert(not addon.RemoveCustomSound(db, 2), "A row not shown cannot be removed")
-- Loading cleans every slot and shows each one in use, whatever the count says.
local slots = {customSoundCount = "bad", customSoundPath3 = "interface/x/c.ogg", customSoundName3 = " C ",
    customSoundPath2 = "Desktop\\x.wav"}
addon.NormalizeCustomSoundPaths(slots)
assert(slots.customSoundCount == 3 and slots.customSoundPath3 == "Interface\\x\\c.ogg"
    and slots.customSoundName3 == "C" and slots.customSoundPath2 == nil)
slots = {customSoundCount = 99, soundChoice = "custom4"}
addon.NormalizeCustomSoundPaths(slots)
assert(slots.customSoundCount == addon.MaxCustomSounds, "The count stays within the limit")
slots = {soundChoice = "custom14"}
addon.NormalizeCustomSoundPaths(slots)
assert(slots.customSoundCount == 14, "A slot an alert uses is shown")
addon.UpdateCustomSoundChoice(db)
DEFAULT_CHAT_FRAME = nil
db.soundChoice, db.missingSoundChoice, db.soundChannel = "chime", "whisper", "Master"
local fontButton = Find("Button", "Font: ")
fontButton.scripts.OnClick()
assert(db.font == "arial", "Font choice applies immediately")
fontButton.scripts.OnClick(nil, "RightButton")
assert(db.font == "default", "Right click cycles backward")
Find("Slider", "Countdown font size: "):SetValue(22)
Find("Slider", "Seal name font size: "):SetValue(14)
assert(db.timerSize == 22 and db.nameSize == 14)
Click(Find("CheckButton", "Text shadow"), false)
assert(not db.fontShadow)
for _, widget in ipairs(widgets) do
    if widget.kind == "Region" and type(widget.value) == "string"
        and widget.value:find("Installed SharedMedia", 1, true) then
        assert(widget.parent == content, "Appearance help must scroll with controls")
    end
end

-- Presets page.
local function Preset(label) Find("Button", label).scripts.OnClick() end
Preset("Minimal")
assert(db.border == "solid" and db.borderSize == 1, "Minimal preset applies")
Preset("High Contrast")
assert(db.outline == "THICKOUTLINE" and db.borderSize == 3)
Preset("Classic Gold")
assert(db.border == "tooltip" and db.borderColor == "gold")
Preset("Paladin Pink")
assert(db.font == "arial" and db.borderColor == "pink")
assert(Find("Button", "Border color: ").value:find("Paladin pink", 1, true),
    "Presets refresh the appearance controls")
Preset("Clean Text")
assert(db.border == "none" and db.timerSize == 16)
Preset("Default")
assert(db.font == "default" and db.timerSize == 0 and db.border == "default")
assert(db.threshold == 8 and db.counterMode == "refresh", "Presets preserve gameplay settings")

-- Only settings that apply to the chosen layout are shown, without gaps.
local function Shown(kind, label) return Find(kind, label).shown end
local function Choose(style)
    db.displayStyle = style
    panel:Synchronize()
end
db.showIconBar, db.border = true, "solid"
Choose("icon")
assert(Shown("CheckButton", "Show duration bar under icon") and not Shown("Slider", "Essential icon size: "))
assert(not Shown("Slider", "Bar width: ") and Shown("Button", "Bar texture: "),
    "Icon layouts keep texture options for their thin bar")
assert(Shown("CheckButton", "Show seal name") and Shown("Button", "Placeholder icon: "))
assert(Shown("Button", "Border color: ") and Shown("Slider", "Custom border thickness: "))
Click(Find("CheckButton", "Show duration bar under icon"), false)
assert(not Shown("Button", "Bar texture: ") and not Shown("CheckButton", "Bar counts down"),
    "Hiding the icon bar hides its options immediately")
Click(Find("CheckButton", "Show duration bar under icon"), true)
Choose("essential")
assert(Shown("Slider", "Essential icon size: "))
assert(Shown("Button", "Snap position: ") and Shown("Slider", "Gap from bar: "),
    "Snap placement belongs to the Essential Cooldowns icon")
-- The same checkboxes control the Essential icon's own values, off by default.
db.cdmShowBar, db.cdmShowName, db.cdmShowStatus = false, false, false
db.showSealName, db.showStatusText = true, true
panel:Synchronize()
local essentialName = Find("CheckButton", "Show seal name")
local essentialStatus = Find("CheckButton", "Show status text")
local essentialBar = Find("CheckButton", "Show duration bar under icon")
assert(essentialName.value == false and essentialStatus.value == false and essentialBar.value == false,
    "Essential checkboxes show its values, not other layouts'")
assert(not Shown("Button", "Bar texture: "), "Without the Essential bar its options are hidden")
Click(essentialName, true)
Click(essentialStatus, true)
Click(essentialBar, true)
assert(db.cdmShowName == true and db.cdmShowStatus == true and db.cdmShowBar == true)
assert(Shown("Button", "Bar texture: "), "The Essential bar brings back its options")
Click(essentialName, false)
Click(essentialStatus, false)
Click(essentialBar, false)
assert(db.showSealName == true and db.showStatusText == true and db.showIconBar == true,
    "Other layouts' values are untouched")
Choose("icon")
assert(essentialBar.value == true)
local layoutSelector = Find("Button", "Layout: ")
layoutSelector.scripts.OnClick(layoutSelector, "LeftButton")
layoutSelector.scripts.OnClick(layoutSelector, "LeftButton")
assert(db.displayStyle == "essential" and essentialBar.value == false,
    "Choosing a layout refreshes its checkboxes")
Choose("bar")
assert(Shown("Slider", "Bar width: ") and not Shown("CheckButton", "Show duration bar under icon"))
assert(not Shown("CheckButton", "Show Echo border") and not Shown("CheckButton", "Show main-hand swing line"))
assert(Shown("Button", "Echo emblem: ") and not Shown("CheckButton", "Pulse at 3")
    and not Shown("CheckButton", "Show Echo timer") and not Shown("CheckButton", "Hide empty Echoes"))
db.echoEmblem = "crest"
panel:Synchronize()
assert(Shown("Button", "Emblem position: "), "The small icon bar chooses where its emblem goes")
db.displayStyle = "swing"
panel:Synchronize()
assert(Shown("CheckButton", "Show active seal"))
assert(Shown("Button", "Emblem position: ") and Shown("CheckButton", "Show main-hand swing line"),
    "The swing timer bar chooses where its emblem goes too")
db.displayStyle = "bar"
panel:Synchronize()
assert(Shown("CheckButton", "Pulse at 3") and Shown("CheckButton", "Show Echo timer")
    and Shown("CheckButton", "Hide empty Echoes"),
    "The pulse, timer, and hiding options appear with an emblem")
db.echoEmblem = "none"
panel:Synchronize()
assert(Top(Find("Slider", "Bar width: ")) == Top(Find("Slider", "Display size: ")) - 60,
    "Bar width moves up into the space of the hidden Essential options")
assert(Top(Find("CheckButton", "Show countdown only")) == Top(Find("CheckButton", "Show status text")) - 35,
    "What to show closes the gap left by the icon bar option")
Choose("swing")
assert(Shown("Slider", "Swing bar width: ") and not Shown("Slider", "Bar width: "),
    "The swing bar has its own wider range")
assert(Shown("Button", "Bar texture: ") and Shown("CheckButton", "Bar counts down"))
local swingSlider = Find("Slider", "Swing bar width: ")
local barBeforeSwing = db.barWidth
swingSlider:SetValue(500)
assert(db.swingWidth == 500 and db.barWidth == barBeforeSwing, "Swing width is separate from Bar width")
assert(Shown("Slider", "Swing bar height: ") and Top(Find("Slider", "Swing bar height: ")) == Top(swingSlider) - 60,
    "Swing bar height follows the width")
Find("Slider", "Swing bar height: "):SetValue(40)
assert(db.swingHeight == 40, "Swing bar height applies")
-- Match Blizzard's size sits under the swing sliders and copies the live bar.
local matchSize = Find("Button", "Match Blizzard's size")
assert(Shown("Button", "Match Blizzard's size")
    and Top(matchSize) == Top(Find("Slider", "Swing bar height: ")) - 60,
    "Match Blizzard's size follows the swing height")
local realMatch = addon.MatchBlizzardSwingSize
addon.MatchBlizzardSwingSize = function(target) target.swingWidth, target.swingHeight, target.scale = 450, 32, 1.1 end
matchSize.scripts.OnClick()
addon.MatchBlizzardSwingSize = realMatch
assert(db.swingWidth == 450 and db.swingHeight == 32 and db.scale == 1.1
    and Find("Slider", "Swing bar width: ").value == 450, "Match Blizzard's size applies and updates the sliders")
Find("Slider", "Swing bar width: "):SetValue(500)
Find("Slider", "Swing bar height: "):SetValue(40)
Find("Slider", "Display size: "):SetValue(1)
-- Width sliders step by 1 px with arrows and take a typed value.
local function Beside(slider)
    local found = {}
    for _, widget in ipairs(widgets) do
        local point = rawget(widget, "point")
        if point and point[2] == slider then
            found[widget.kind == "EditBox" and "input" or widget.value] = widget
        end
    end
    return found
end
local swingFine = Beside(swingSlider)
assert(swingFine["<"] and swingFine[">"] and swingFine.input, "Swing width has arrows and a value box")
assert(swingFine.input.shown and swingFine["<"].shown, "Fine controls show with their slider")
assert(swingFine.input.value == "500", "The value box shows the width")
swingFine[">"].scripts.OnClick(swingFine[">"])
assert(db.swingWidth == 501 and swingFine.input.value == "501")
swingFine["<"].scripts.OnClick(swingFine["<"])
swingFine["<"].scripts.OnClick(swingFine["<"])
assert(db.swingWidth == 499, "The left arrow narrows by 1 px")
swingFine.input.value = "640"
swingFine.input.scripts.OnEnterPressed(swingFine.input)
assert(db.swingWidth == 640 and swingSlider.value == 640, "A typed width applies")
swingFine.input.value = "9000"
swingFine.input.scripts.OnEnterPressed(swingFine.input)
assert(db.swingWidth == 852 and swingFine.input.value == "852", "A typed width is clamped to the range")
swingFine[">"].scripts.OnClick(swingFine[">"])
assert(db.swingWidth == 852, "The right arrow stops at the maximum")
swingFine.input.value = ""
swingFine.input.scripts.OnEnterPressed(swingFine.input)
assert(db.swingWidth == 852 and swingFine.input.value == "852", "An empty entry restores the width")
swingFine.input.value = "300"
swingFine.input.scripts.OnEscapePressed(swingFine.input)
assert(db.swingWidth == 852 and swingFine.input.value == "852", "Escape discards the typed width")
local barFine = Beside(Find("Slider", "Bar width: "))
assert(not barFine.input.shown and not barFine["<"].shown, "Hidden sliders hide their fine controls")
barFine.input.value = "50"
barFine.input.scripts.OnEnterPressed(barFine.input)
assert(db.barWidth == 120 and db.swingWidth == 852, "Bar width has its own box and range")
-- Every slider has the same fine controls.
for _, widget in ipairs(widgets) do
    if widget.kind == "Slider" then
        local fine = Beside(widget)
        assert(fine["<"] and fine[">"] and fine.input, "Each slider has arrows and a value box")
    end
end
-- Decimal sliders step by their own step and accept typed decimals.
local scaleSlider = Find("Slider", "Display size: ")
local scaleFine = Beside(scaleSlider)
local scaleBefore = db.scale
db.scale = 1
panel:Synchronize()
assert(scaleFine.input.value == "1.00", "Decimal values show two places")
scaleFine[">"].scripts.OnClick(scaleFine[">"])
assert(db.scale == 1.05 and scaleFine.input.value == "1.05", "The right arrow adds one 0.05 step")
scaleFine.input.value = "1.37"
scaleFine.input.scripts.OnEnterPressed(scaleFine.input)
assert(math.abs(db.scale - 1.35) < 1e-9, "A typed decimal rounds to the step")
scaleFine.input.value = "abc"
scaleFine.input.scripts.OnEnterPressed(scaleFine.input)
assert(math.abs(db.scale - 1.35) < 1e-9 and scaleFine.input.value == "1.35", "Text that is not a number is ignored")
scaleFine.input.value = "0.1"
scaleFine.input.scripts.OnEnterPressed(scaleFine.input)
assert(db.scale == 0.5, "A typed decimal is clamped to the range")
db.scale = scaleBefore
-- Arrows step across the gap that snaps small sizes to 0.
local iconFine = Beside(Find("Slider", "Essential icon size: "))
local iconBefore = db.cdmIconSize
db.cdmIconSize = 0
panel:Synchronize()
iconFine[">"].scripts.OnClick(iconFine[">"])
assert(db.cdmIconSize == 16, "From 0 the right arrow jumps to the smallest custom size")
iconFine[">"].scripts.OnClick(iconFine[">"])
assert(db.cdmIconSize == 17)
iconFine["<"].scripts.OnClick(iconFine["<"])
iconFine["<"].scripts.OnClick(iconFine["<"])
assert(db.cdmIconSize == 0, "Below the smallest custom size the left arrow returns to 0")
iconFine.input.value = "10"
iconFine.input.scripts.OnEnterPressed(iconFine.input)
assert(db.cdmIconSize == 0 and iconFine.input.value == "0", "A typed size in the gap snaps to 0")
db.cdmIconSize = iconBefore
local timerFine = Beside(Find("Slider", "Countdown font size: "))
local timerBefore = db.timerSize
db.timerSize = 0
addon.LayoutFontSizes = {timer = 14}
panel:Synchronize()
assert(Label(Find("Slider", "Countdown font size: ")) == "Countdown font size: Default (14 px)",
    "A font size of 0 names the layout's real size")
addon.LayoutFontSizes = nil
panel:Synchronize()
assert(Label(Find("Slider", "Countdown font size: ")) == "Countdown font size: Default",
    "Without a measured size, 0 still reads as the default")
timerFine[">"].scripts.OnClick(timerFine[">"])
assert(Label(Find("Slider", "Countdown font size: ")) == "Countdown font size: 8 px")
assert(db.timerSize == 8, "Font sizes jump from 0 to 8 px")
db.timerSize = timerBefore
panel:Synchronize()
db.barWidth = barBeforeSwing
db.swingWidth = 426
panel:Synchronize()
assert(not Shown("CheckButton", "Show seal name"), "Seal Timer label replaces the seal name")
assert(not Shown("Button", "Placeholder icon: ") and Shown("Button", "Missing symbol: "))
assert(not Shown("Button", "Border color: ") and not Shown("Slider", "Custom border thickness: "))
assert(Shown("Button", "Border: ") and Shown("Button", "Warning color: "))
assert(Find("Slider", "Label font size: "), "The name size slider names the swing label")
assert(Top(Find("Button", "Bar texture: ")) == Top(Find("Button", "Border: ")) - 35,
    "Bar texture closes the gap left by both border options")
assert(not Shown("Button", "Classic Gold") and not Shown("Button", "Paladin Pink"))
assert(not Shown("Button", "Snap position: ") and not Shown("Slider", "Gap from bar: "),
    "Snapping is not offered for the swing bar")
assert(Shown("Button", "Minimal") and Shown("Button", "Clean Text"))
-- The seal icon brings back the placeholder for it; seal colors reveal one
-- color per seal, right after the bar options.
assert(Shown("CheckButton", "Show seal icon") and Shown("CheckButton", "Color the bar by seal"))
assert(not Shown("Button", "Righteousness: ") and not Shown("Button", "Crusader: "), "Colors wait for the checkbox")
Click(Find("CheckButton", "Show seal icon"), true)
assert(db.swingIcon == true and Shown("Button", "Placeholder icon: "), "The icon has a placeholder without a seal")
Click(Find("CheckButton", "Show seal icon"), false)
assert(not Shown("Button", "Placeholder icon: "))
Click(Find("CheckButton", "Color the bar by seal"), true)
assert(db.swingSealColors == true)
local sealColorTop = Top(Find("CheckButton", "Color the bar by seal"))
for _, seal in ipairs(addon.SealGroups) do
    local selector = Find("Button", seal.label .. ": ")
    assert(selector.shown and Top(selector) == sealColorTop - 35, seal.label .. " follows the one before it")
    sealColorTop = Top(selector)
end
local fury = Find("Button", "Fury: ")
assert(fury.value == "Fury: Red  >")
fury.scripts.OnClick(fury, "LeftButton")
assert(db.swingColorFury == "orange" and fury.value == "Fury: Orange  >", "A seal's color cycles like any choice")
fury.scripts.OnClick(fury, "RightButton")
Click(Find("CheckButton", "Color the bar by seal"), false)
assert(not Shown("Button", "Fury: "))
Choose("bar")
assert(not Shown("CheckButton", "Show seal icon") and not Shown("CheckButton", "Color the bar by seal"),
    "Seal icon and colors are swing bar options")
Choose("icon")
db.border = "none"
panel:Synchronize()
assert(not Shown("Button", "Border color: ") and not Shown("Slider", "Custom border thickness: "))
db.border = "default"
panel:Synchronize()
assert(Shown("Button", "Border color: ") and not Shown("Slider", "Custom border thickness: "),
    "The default border has a color but no thickness")
assert(Shown("CheckButton", "Show seal name") and Shown("Button", "Classic Gold"))
assert(not Shown("Button", "Snap position: ") and not Shown("Slider", "Gap from bar: "),
    "Only the Essential Cooldowns icon snaps")

-- Blizzard Cooldown Manager layout: Blizzard shows the seal, so only the sound
-- alerts and the refresh warning time apply.
local function TextShown(text)
    for _, widget in ipairs(widgets) do
        if widget.kind == "Region" and widget.parent == content and widget.shown
            and type(widget.value) == "string" and widget.value:find(text, 1, true) then return widget end
    end
end
assert(not TextShown("draws nothing"), "Other layouts do not show the alerts-only note")
assert(TextShown("A 52 px icon"), "The chosen layout is described under the layout choice")
db.showIconBar = true
Choose("blizzard")
local alertsOnlyNote = TextShown("draws nothing")
assert(alertsOnlyNote and not TextShown("A 52 px icon"),
    "The layout explains that Blizzard's Cooldown Manager shows the seal")
assert(alertsOnlyNote.point[3] == -45, "The note sits directly under the layout choice")
for _, hidden in ipairs({{"CheckButton", "Show active seal"}, {"CheckButton", "Show main-hand swing line"}, {"Button", "Echo emblem: "}, {"CheckButton", "Show Echo border"}, {"CheckButton", "Pulse at 3"}, {"CheckButton", "Show Echo timer"}, {"CheckButton", "Lock tracker position"}, {"CheckButton", "Hide outside combat"},
    {"CheckButton", "Show countdown only"}, {"CheckButton", "Show seal name"}, {"CheckButton", "Show status text"},
    {"Slider", "Display size: "}, {"Button", "Reset position and size"},
    {"CheckButton", "Show duration bar under icon"}, {"Button", "Bar texture: "}, {"CheckButton", "Bar counts down"},
    {"Slider", "Essential icon size: "}, {"Slider", "Bar width: "}, {"Slider", "Swing bar width: "},
    {"Slider", "Swing bar height: "}, {"Button", "Match Blizzard's size"},
    {"Button", "Combat alert: "}, {"CheckButton", "Hide tracker when no seal"},
    {"CheckButton", "Show missing-seal text"}, {"Button", "Missing symbol: "}, {"Button", "Placeholder icon: "},
    {"Button", "Font: "}, {"Button", "Border: "}, {"Button", "Warning color: "}, {"Button", "Minimal"},
    {"CheckButton", "Show seal icon"}, {"CheckButton", "Color the bar by seal"}, {"Button", "Fury: "}}) do
    assert(not Shown(hidden[1], hidden[2]), hidden[2] .. " does not apply when nothing is drawn")
end
for _, label in ipairs({"Position & size", "What to show", "Missing-seal look", "Style"}) do
    assert(not HeadingTop(label), label .. " section is hidden when nothing is drawn")
end
for _, kept in ipairs({{"Slider", "Warning time: "}, {"CheckButton", "Play refresh warning sound"},
    {"CheckButton", "Refresh sound only in combat"}, {"Button", "Refresh sound: "}, {"Button", "Audio channel: "},
    {"CheckButton", "Play missing-seal sound"},
    {"CheckButton", "Missing sound only in combat"}, {"Button", "Missing sound: "},
    {"CheckButton", "Show screen alert at 3 Echoes"},
    {"CheckButton", "Play sound at 3 Echoes"}, {"Button", "3 Echoes sound: "},
    {"CheckButton", "Play sound when Echoes are unleashed"}, {"Button", "Unleash sound: "},
}) do
    assert(Shown(kept[1], kept[2]), kept[2] .. " stays available for the alerts")
end
assert(TestBeside(Find("Button", "Refresh sound: ")).shown and TestBeside(Find("Button", "Missing sound: ")).shown,
    "Test buttons stay with their sounds")
assert(HeadingTop("Refresh warning") == -45 - 52 - 14, "Refresh warning follows the layout note")
local warningSlider = Find("Slider", "Warning time: ")
assert(Top(warningSlider) == HeadingTop("Refresh warning") - 34, "The warning time leads the refresh alert")
assert(Top(Find("CheckButton", "Play refresh warning sound")) == Top(warningSlider) - 60,
    "Refresh sounds close the gap left by the warning color")
assert(not Shown("Slider", "Alert text size: ") and not Shown("Slider", "Alert height: "))
db.echoAlert = true
panel:Synchronize()
assert(Shown("Slider", "Alert text size: ") and Shown("Slider", "Alert height: "), "The alert's options follow it")
local messageBox
for _, widget in ipairs(widgets) do
    local placeholder = widget.kind == "EditBox" and rawget(widget, "placeholder")
    if placeholder and placeholder.value == addon.EchoAlertText then messageBox = widget end
end
assert(messageBox.shown and messageBox.value == "" and messageBox.placeholder.shown, "Empty shows the default in gray")
local appliedBefore = applied
messageBox.value = "  Twist |cffff0000now  "
messageBox.scripts.OnEnterPressed(messageBox)
assert(db.echoAlertText == "Twist cffff0000now" and applied == appliedBefore + 1, "Color codes cannot break the text")
messageBox.scripts.OnEditFocusLost(messageBox)
assert(applied == appliedBefore + 1, "Leaving the box unchanged applies nothing")
messageBox.value = "typo"
messageBox.scripts.OnEscapePressed(messageBox)
assert(messageBox.value == "Twist cffff0000now", "Escape discards the edit")
messageBox.value = string.rep("a", 60)
messageBox.scripts.OnEditFocusLost(messageBox)
assert(#db.echoAlertText == 40, "Long messages are cut")
messageBox.value = ""
messageBox.scripts.OnEnterPressed(messageBox)
assert(db.echoAlertText == nil and messageBox.placeholder.shown, "Empty brings back the default")
db.echoAlertText, db.echoAlertSize, db.echoAlertHeight = "Twist", 60, -50
panel:Synchronize()
local resetAlert = Find("Button", "Reset alert to default")
appliedBefore = applied
resetAlert.scripts.OnClick(resetAlert)
assert(resetAlert.shown and db.echoAlertText == nil and db.echoAlertSize == 36 and db.echoAlertHeight == 160
    and db.echoAlert and applied == appliedBefore + 1, "Reset restores the alert's look and leaves it on")
assert(messageBox.value == "" and Find("Slider", "Alert text size: ").value == 36
    and Find("Slider", "Alert height: ").value == 160, "Reset updates the controls")
db.echoAlert = false
panel:Synchronize()
warningSlider:SetValue(12)
assert(db.threshold == 12, "The refresh warning time can be changed in this layout")
warningSlider:SetValue(8)
assert(Top(Find("CheckButton", "Play missing-seal sound")) == HeadingTop("No seal active") - 34,
    "Missing-seal sounds close the gap left by the visual options")
assert(#addon.PresetChoicesFor(db) == 0, "No preset applies to the alerts-only layout")
Choose("icon")
assert(Shown("Button", "Combat alert: ") and Shown("Button", "Font: "),
    "Leaving the layout restores the tracker options")
assert(HeadingTop("Position & size") and HeadingTop("What to show") and HeadingTop("Style"))
assert(Top(Find("CheckButton", "Play missing-seal sound")) < Top(Find("Button", "Placeholder icon: ")))

-- No tabs or sub-pages: showing the one page refreshes it and applies live settings.
for _, widget in ipairs(widgets) do
    assert(not (widget.kind == "Button" and rawget(widget, "key")), "Settings have no page tabs")
end
local before = applied
panel.scripts.OnShow(panel)
assert(applied == before + 1, "Showing settings refreshes them and applies live settings")

-- Any shown settings view turns on the tracker's sample seal.
local previews = {}
addon.SetSettingsPreview = function(wanted) previews[#previews + 1] = wanted end
panel.scripts.OnShow(panel)
assert(previews[#previews] == true, "Showing settings starts the sample seal")
panel.scripts.OnHide(panel)
assert(previews[#previews] == false, "Hiding settings ends the sample seal")

-- Changes made elsewhere refresh every open view: the other view, or a slash command.
local second = addon.CreateSettings(db, function() applied = applied + 1 end)
local function FindIn(view, kind, prefix)
    for _, widget in ipairs(widgets) do
        local label = widget.kind == kind and widget.parent == view.content and Label(widget)
        if type(label) == "string" and label:sub(1, #prefix) == prefix then return widget end
    end
    error("Missing " .. kind .. ": " .. prefix)
end
local firstLock, secondLock = FindIn(panel, "CheckButton", "Lock tracker"), FindIn(second, "CheckButton", "Lock tracker")
db.locked, db.displayStyle = true, "icon"
panel.scripts.OnShow(panel)
second.scripts.OnShow(second)
Click(firstLock, false)
assert(db.locked == false and secondLock.value == false, "A change in one view refreshes the other")
db.locked, db.displayStyle = true, "bar"
addon.RefreshSettings()
assert(firstLock.value == true and secondLock.value == true, "A slash command's change shows in open views")
assert(FindIn(second, "Slider", "Bar width: ").shown and not FindIn(second, "CheckButton", "Show duration bar").shown,
    "A slash command's layout change relayouts open views")
second.scripts.OnHide(second)
db.locked = false
addon.RefreshSettings()
assert(secondLock.value == true and firstLock.value == false, "Closed views are left alone")
panel.scripts.OnHide(panel)
db.displayStyle = "icon"
panel:Synchronize()
-- Cycling buttons stay silent, so their help does not promise a preview.
local alertHelp = TextShown("Test plays even when")
assert(alertHelp and not alertHelp.value:find("Choosing a sound", 1, true))

local registrations, opened, registeredPanel = 0, nil, nil
local subcategories = 0
local combat = true
local rootCategory = {GetID = function() return 123 end}
InCombatLockdown = function() return combat end
Settings = {
    RegisterCanvasLayoutCategory = function(value, name)
        assert(name == "Pally Seal Cooldowns")
        registeredPanel = value
        return rootCategory
    end,
    RegisterCanvasLayoutSubcategory = function()
        subcategories = subcategories + 1
        return {}
    end,
    RegisterAddOnCategory = function() registrations = registrations + 1 end,
    OpenToCategory = function(id) opened = id end,
}
local function apply() applied = applied + 1 end
addon.RegisterSettings(db, apply)
assert(registrations == 0, "Registration waits until combat ends")
combat = false
addon.RegisterSettings(db, apply)
addon.RegisterSettings(db, apply)
assert(registrations == 1 and registeredPanel.embedded, "Register one native AddOns category")
assert(subcategories == 0 and registeredPanel.content, "Every setting is on the category's own page")

-- /psc and the minimap button open the movable window, not Blizzard's options.
-- The newest movable window (the first CreateSettings panel is not one).
local function Window()
    for index = #widgets, 1, -1 do
        local widget = widgets[index]
        if widget.kind == "Frame" and rawget(widget, "content") and not widget.embedded
            and widget ~= panel then return widget end
    end
end
db.settingsWindow = nil
addon.OpenSettings(db, apply)
local window = Window()
assert(opened == nil and window and window.shown, "Slash/minimap open the movable window")
assert(window ~= registeredPanel and window.content ~= registeredPanel.content,
    "The window and the AddOns page are separate views")
assert(window.point[1] == "RIGHT" and window.point[3] == "RIGHT",
    "The window first opens at the right edge, clear of the tracker")
assert(UISpecialFrames[#UISpecialFrames] == "PallySealCooldownsSettings", "Escape closes the window")
addon.OpenSettings(db, apply)
assert(not window.shown, "Slash/minimap toggle the window closed")
-- Dragging the window saves where it was left.
window.scripts.OnDragStop(window)
assert(db.settingsWindow and db.settingsWindow.point == "RIGHT" and db.settingsWindow.x == -20)
window.point = {"TOPLEFT", UIParent, "TOPLEFT", 40, -30}
window.scripts.OnDragStop(window)
assert(db.settingsWindow.point == "TOPLEFT" and db.settingsWindow.x == 40 and db.settingsWindow.y == -30)
-- Dragging the AddOns page saves nothing.
registeredPanel.point = {"CENTER", UIParent, "CENTER", 1, 2}
registeredPanel.scripts.OnDragStop(registeredPanel)
assert(db.settingsWindow.point == "TOPLEFT", "Only the movable window saves a position")

-- The AddOns page offers the movable window and closes Blizzard's options.
local detach
for _, widget in ipairs(widgets) do
    if widget.kind == "Button" and widget.value == "Open movable window" and widget.parent == registeredPanel then
        detach = widget
    end
end
assert(detach and detach.shown, "The AddOns page offers the movable window")
for _, widget in ipairs(widgets) do
    if widget.kind == "Button" and widget.value == "Open movable window" and widget.parent == window then
        assert(not widget.shown, "The window does not offer itself")
    end
end
local hidden
SettingsPanel = {IsShown = function() return true end}
HideUIPanel = function(frame) hidden = frame end
detach.scripts.OnClick(detach)
assert(hidden == SettingsPanel and window.shown, "The button swaps Blizzard's options for the window")
SettingsPanel, HideUIPanel = nil, nil
window:Hide()

-- A new session reopens the window where it was dragged.
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
addon.OpenSettings(db, apply)
local reopened = Window()
assert(reopened.point[1] == "TOPLEFT" and reopened.point[4] == 40 and reopened.point[5] == -30,
    "The window reopens where it was dragged")
db.settingsWindow = {point = "TOPLEFT", relativePoint = "TOPLEFT", x = 0 / 0, y = 1}
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
addon.OpenSettings(db, apply)
assert(Window() ~= reopened and Window().point[1] == "RIGHT", "An invalid saved position falls back to the right edge")
combat = true
local combatMessage
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) combatMessage = text end}
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
before = #widgets
addon.OpenSettings(db, apply)
assert(#widgets == before and combatMessage:find("after combat", 1, true), "Settings do not open in combat")
DEFAULT_CHAT_FRAME = nil
combat = false

-- Older clients register the one page through the legacy category API.
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
Settings = nil
local legacy = {}
InterfaceOptions_AddCategory = function(value) legacy[#legacy + 1] = value end
addon.RegisterSettings(db, apply)
assert(#legacy == 1 and legacy[1].embedded)

-- Without either API, the movable window still opens.
assert(loadfile("PallySealCooldowns/Settings.lua"))("PallySealCooldowns", addon)
InterfaceOptions_AddCategory = nil
before = #widgets
addon.OpenSettings(db, apply)
local standalone = widgets[before + 1]
assert(standalone and not standalone.embedded and standalone.shown)
addon.SetSettingsPreview = nil
-- Native dropdowns replace click-cycling where the client has the template.
assert(not panel.usesDropdowns, "Clients without the dropdown template keep cycling buttons")
DoesTemplateExist = function(name) return name == "WowStyle1DropdownTemplate" end
local ddb = {locked = true, sound = true, counterMode = "always", threshold = 5, scale = 1}
ddb.barWidth, ddb.showSealName, ddb.showStatusText = 188, true, true
ddb.soundChoice, ddb.missingSoundChoice, ddb.soundChannel = "raid", "raid", "Master"
addon.NormalizeAppearance(ddb)
addon.NormalizeCooldownManager(ddb)
addon.NormalizeDisplayOptions(ddb)
local ddApplied = 0
local ddPanel = addon.CreateSettings(ddb, function() ddApplied = ddApplied + 1 end)
assert(ddPanel.usesDropdowns)
ddPanel:Synchronize()
assert(ddApplied == 0, "Refreshing dropdowns must not change stored values")
local function Menu(dropdown)
    local radios, scroll = {}, nil
    local root = {
        SetScrollMode = function(_, height) scroll = height end,
        CreateRadio = function(_, text, isSelected, choose, value)
            radios[#radios + 1] = {text = text, isSelected = isSelected, choose = choose, value = value}
        end,
    }
    dropdown.generator(dropdown, root)
    return radios, scroll
end
local function Selected(radios)
    for _, radio in ipairs(radios) do
        if radio.isSelected() then return radio end
    end
end
local function Choose(dropdown, value)
    for _, radio in ipairs(Menu(dropdown)) do
        if radio.value == value then return radio.choose() end
    end
    error("Missing choice " .. value)
end
for _, label in ipairs({"Layout: ", "Bar texture: ", "Snap position: ", "Refresh sound: ",
    "Audio channel: ", "Combat alert: ", "Missing symbol: ", "Placeholder icon: ", "Missing sound: ",
    "Font: ", "Outline: ", "Border: ", "Border color: ", "Warning color: "}) do
    local dropdown = Find("DropdownButton", label)
    assert(#Menu(dropdown) > 1 and Selected(Menu(dropdown)), "Dropdown lists choices and marks the saved one")
end
local soundDrop = Find("DropdownButton", "Refresh sound: ")
local soundRadios, scroll = Menu(soundDrop)
assert(scroll and #soundRadios == #addon.SoundChoices + 1 and soundRadios[#soundRadios].value == "custom",
    "Sound list scrolls when long and ends with a custom file")
assert(Selected(soundRadios).value == "raid")
local played = {}
PlaySoundFile = function(path) played[#played + 1] = path return true end
PlaySound = function(kit) played[#played + 1] = kit end
Choose(soundDrop, "meow")
assert(ddb.soundChoice == "meow" and ddApplied == 1)
assert(#played == 1 and played[1]:find("CatMeow.wav", 1, true), "Choosing a refresh sound previews it")
assert(Selected(Menu(soundDrop)).value == "meow")
Choose(Find("DropdownButton", "Missing sound: "), "chime")
assert(ddb.missingSoundChoice == "chime" and ddb.soundChoice == "meow")
assert(#played == 2 and played[2]:find("RefreshChime.wav", 1, true), "Choosing a missing sound previews it")
Choose(Find("DropdownButton", "3 Echoes sound: "), "bell")
assert(ddb.echoMaxSoundChoice == "bell" and played[3]:find("BrightBell.wav", 1, true),
    "Choosing the 3 Echoes sound previews it")
Choose(Find("DropdownButton", "Unleash sound: "), "glass")
assert(ddb.echoUnleashSoundChoice == "glass" and ddb.echoMaxSoundChoice == "bell"
    and played[4]:find("GlassPing.wav", 1, true), "Each Echo sound keeps its own choice")
table.remove(played); table.remove(played)
Choose(Find("DropdownButton", "Font: "), "arial")
assert(ddb.font == "arial" and #played == 2, "Non-sound choices apply silently")
-- Choosing Custom file with no file set says so in chat, as its Test does.
local ddChat, chatFrame = {}, DEFAULT_CHAT_FRAME
DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) ddChat[#ddChat + 1] = text end}
Choose(Find("DropdownButton", "Missing sound: "), "custom")
assert(ddb.missingSoundChoice == "custom" and #ddChat == 1
    and ddChat[1]:find("Type the custom sound's path first", 1, true), "Choosing Custom file without a file says so")
Choose(Find("DropdownButton", "Missing sound: "), "chime")
assert(#ddChat == 1, "Built-in choices say nothing")
DEFAULT_CHAT_FRAME = chatFrame
table.remove(played); table.remove(played)
-- Arrows beside each dropdown step through its list, wrap, and preview.
local function DropArrows(dropdown)
    local found = {}
    for _, widget in ipairs(widgets) do
        local point = rawget(widget, "point")
        if widget.kind == "Button" and point and point[2] == dropdown then found[widget.value] = widget end
    end
    return found
end
local unleashDrop = Find("DropdownButton", "Unleash sound: ")
local unleashArrows = DropArrows(unleashDrop)
assert(unleashArrows["<"] and unleashArrows[">"], "Dropdowns have left and right arrows")
assert(TestBeside(unleashArrows[">"]), "Test sits after the right arrow")
local unleashIndex
for index, choice in ipairs(addon.SoundChoices) do
    if choice.key == ddb.echoUnleashSoundChoice then unleashIndex = index end
end
played = {}
unleashArrows[">"].scripts.OnClick(unleashArrows[">"])
assert(ddb.echoUnleashSoundChoice == addon.SoundChoices[unleashIndex + 1].key, "Right arrow picks the next sound")
assert(#played == 1, "Each arrow step previews the sound")
unleashArrows["<"].scripts.OnClick(unleashArrows["<"])
unleashArrows["<"].scripts.OnClick(unleashArrows["<"])
assert(ddb.echoUnleashSoundChoice == addon.SoundChoices[unleashIndex - 1].key, "Left arrow picks the previous sound")
assert(Selected(Menu(unleashDrop)).value == ddb.echoUnleashSoundChoice, "The dropdown shows the stepped choice")
local layoutArrows = DropArrows(Find("DropdownButton", "Layout: "))
local firstLayout = Menu(Find("DropdownButton", "Layout: "))[1].value
ddb.displayStyle = firstLayout
layoutArrows["<"].scripts.OnClick(layoutArrows["<"])
local layouts = Menu(Find("DropdownButton", "Layout: "))
assert(addon.LayoutKey(ddb) == "creator" and layouts[#layouts].value == "creator", "Stepping back from the first choice wraps to the last")
layoutArrows[">"].scripts.OnClick(layoutArrows[">"])
assert(ddb.displayStyle == firstLayout)
ddb.soundChoice = "media:Removed"
ddPanel:Synchronize()
assert(soundDrop.defaultText == "Removed (unavailable)" and not Selected(Menu(soundDrop)),
    "Unavailable saved media is named, not silently replaced")
assert(ddb.soundChoice == "media:Removed")
local styleHelp, soundHelp
for _, widget in ipairs(widgets) do
    if widget.kind == "Region" and type(widget.value) == "string" and widget.parent == ddPanel.content then
        if widget.value:find("^Font size 0") then styleHelp = widget.value end
        if widget.value:find("Test plays even when", 1, true) then soundHelp = widget.value end
    end
end
assert(styleHelp and not styleHelp:find("Left/right", 1, true), "Dropdown help does not mention cycling")
assert(soundHelp and soundHelp:find("Choosing a sound plays it", 1, true), "Dropdown picks preview sounds")
DoesTemplateExist = nil

-- Packing keeps sections in order and makes the tallest column as short as it can.
local function Packed(heights, columns) return table.concat(addon.PackColumns(heights, columns), ",") end
assert(Packed({100, 100, 100}, 3) == "1,2,3", "Equal sections get a column each")
assert(Packed({300, 100, 100, 100}, 2) == "1,2,2,2", "A tall section takes a column of its own")
assert(Packed({100, 100}, 4) == "1,2", "Never more columns than sections")
assert(Packed({50, 60, 70}, 1) == "1,1,1", "One column holds every section in order")
assert(#addon.PackColumns({}, 3) == 0, "No sections need no columns")

-- The movable window shows one tab of sections at a time, in up to two columns.
local cdb = {}
for key, value in pairs(db) do cdb[key] = value end
cdb.displayStyle, cdb.echoAlert = "bar", false
UIParent.width = 1920
rawset(UIParent, "GetHeight", function() return 900 end)
local wide = addon.CreateSettings(cdb, function() end, "PallySealCooldownsColumnsTest")
wide:Synchronize()
assert(wide:GetColumns() == 2, "A wide screen still gets only two columns")
assert(wide.width == 2 * addon.SettingsColumnWidth - 20 + 44 and wide.height <= 860,
    "The window is as wide as its columns and no taller than the screen")
local tabNames = {}
for index, tab in ipairs(wide.tabs) do tabNames[index] = tab.name end
assert(table.concat(tabNames, ",") == "General,Alerts,Sound files,Style", "The window has four tabs")
local tabSections = {
    {"Position & size", "What to show", "Missing-seal look"},
    {"Refresh warning", "No seal active", "Unsealed Wrath", "Echo sounds"},
    {"Sounds"},
    {"Saved styles", "Style", "Text", "Border & bar"},
}
local function Headings(view)
    local found = {}
    for _, widget in ipairs(widgets) do
        if widget.kind == "Region" and widget.parent == view.content and widget.shown then
            for _, names in ipairs(tabSections) do
                for _, name in ipairs(names) do
                    if widget.value == name then found[name] = {x = widget.point[2], y = widget.point[3]} end
                end
            end
        end
    end
    return found
end
local function ShowTab(view, index) view.tabs[index].button.scripts.OnClick(view.tabs[index].button) end
-- The General tab opens first, with the layout choice at its top left.
local layoutChoice = FindIn(wide, "Button", "Layout: ")
assert(layoutChoice.shown and layoutChoice.point[2] == 26 and layoutChoice.point[3] == -10,
    "The layout choice starts the first tab")
local heights = {}
for index, names in ipairs(tabSections) do
    ShowTab(wide, index)
    heights[index] = wide.height
    local headings, count, previousHeading = Headings(wide), 0, nil
    for _ in pairs(headings) do count = count + 1 end
    assert(count == #names, "Only the " .. wide.tabs[index].name .. " tab's sections are shown")
    for _, name in ipairs(names) do
        local heading = headings[name]
        assert(heading, name .. " is on the " .. wide.tabs[index].name .. " tab")
        -- Reading order: down a column, then on to the next column.
        assert(not previousHeading or heading.x > previousHeading.x
            or (heading.x == previousHeading.x and heading.y < previousHeading.y), name .. " follows in reading order")
        previousHeading = heading
    end
end
assert(not layoutChoice.shown, "Other tabs hide the layout choice")
assert(heights[1] == heights[2] and heights[2] == heights[3] and heights[3] == heights[4]
    and heights[1] > 300, "The window is the same size on every tab")
-- A click that shows more rows leaves every section where it was.
ShowTab(wide, 2)
local before, sizeBefore = Headings(wide), wide.height
Click(FindIn(wide, "CheckButton", "Show screen alert at 3 Echoes"), true)
assert(cdb.echoAlert == true and FindIn(wide, "Slider", "Alert text size: ").shown)
for name, heading in pairs(Headings(wide)) do
    assert(heading.x == before[name].x, name .. " stays in its column after a click")
end
-- Neither a click that adds rows nor switching tabs resizes the window.
assert(wide.height == sizeBefore, "A click that adds rows does not resize the window")
for index = 1, #wide.tabs do
    ShowTab(wide, index)
    assert(wide.height == sizeBefore, "The window keeps its size on the " .. wide.tabs[index].name .. " tab")
end
-- Showing the swing bar's seal icon adds Placeholder icon beside it on the
-- General tab, and leaves the window's size alone.
cdb.displayStyle, cdb.swingIcon = "swing", false
wide:Synchronize()
local swingSize = wide.height
ShowTab(wide, 1)
assert(not FindIn(wide, "Button", "Placeholder icon: ").shown)
Click(FindIn(wide, "CheckButton", "Show seal icon"), true)
assert(cdb.swingIcon == true and FindIn(wide, "Button", "Placeholder icon: ").shown,
    "Placeholder icon appears on the same tab as Show seal icon")
assert(wide.height == swingSize, "Show seal icon does not resize the window")
-- Reopening sizes the window again, to fit the tallest tab now.
cdb.echoAlert = false
wide.scripts.OnShow(wide)
local smaller = wide.height
cdb.echoAlert = true
wide.scripts.OnShow(wide)
assert(wide.height >= smaller, "Reopening fits the window to the rows now shown")
-- Switching layouts never resizes the window: it fits the tallest layout.
local layoutSize = wide.height
for _, layout in ipairs(addon.LayoutChoices) do
    cdb.displayStyle = layout.key
    wide:Synchronize()
    assert(wide.height == layoutSize, "The window keeps its size on the " .. layout.label .. " layout")
end
cdb.displayStyle = "bar"
wide:Synchronize()
ShowTab(wide, 2)
local function TextIn(view, text)
    for _, widget in ipairs(widgets) do
        if widget.kind == "Region" and widget.parent == view.content and widget.shown
            and type(widget.value) == "string" and widget.value:find(text, 1, true) then return widget end
    end
end
assert(TextIn(wide, "Test plays even when"), "The Test help is on the Alerts tab")
ShowTab(wide, 1)
assert(TextIn(wide, "Missing-seal text also follows") and FindIn(wide, "CheckButton", "Hide tracker when no seal").shown,
    "The missing-seal look is on the General tab")
ShowTab(wide, 2)
-- Switching tabs leaves (and so saves) the box being typed in.
local typing, cleared = {}, false
typing.ClearFocus = function() cleared = true end
GetCurrentKeyBoardFocus = function() return typing end
ShowTab(wide, 3)
assert(cleared, "Switching tabs takes focus from the box being typed in")
GetCurrentKeyBoardFocus = nil
-- Blizzard's Cooldown Manager layout leaves only the saved styles on that tab.
ShowTab(wide, 4)
cdb.displayStyle = "blizzard"
wide:Synchronize()
local styleHeadings = Headings(wide)
assert(wide.tabs[4].button.enabled == true and styleHeadings["Saved styles"] and not styleHeadings["Style"]
    and not styleHeadings["Text"], "Saved styles stay when there is nothing else to style")
cdb.displayStyle = "bar"
-- Blizzard's options page keeps every section on one page, in one column.
local embeddedWide = addon.CreateSettings(cdb, function() end)
embeddedWide:SetEmbedded(true)
embeddedWide:Synchronize()
assert(embeddedWide:GetColumns() == 1, "The embedded options page is one column")
-- A screen with room for one column still fits all the tab buttons.
UIParent.width = 600
local narrow = addon.CreateSettings(cdb, function() end, "PallySealCooldownsNarrowTest")
narrow:Synchronize()
assert(narrow:GetColumns() == 1 and narrow.width >= 58 + #narrow.tabs * 96, "The tabs fit a one-column window")
local embeddedHeadings, embeddedCount = Headings(embeddedWide), 0
for _ in pairs(embeddedHeadings) do embeddedCount = embeddedCount + 1 end
assert(embeddedCount == 12, "The embedded page shows every section")
-- The grip in the corner resizes the movable window, and the size is kept.
UIParent.width = 1920
cdb.displayStyle, cdb.settingsWindow = "bar", nil
local sized = addon.CreateSettings(cdb, function() end, "PallySealCooldownsGripTest")
rawset(sized, "GetHeight", function(self) return rawget(self, "height") end)
sized.point = {"RIGHT", UIParent, "RIGHT", -60, 0}
sized.scripts.OnShow(sized)
local grip = sized.resizeGrip
assert(grip.shown and sized:GetColumns() == 2, "The movable window has a resize grip")
local fitWidth, fitHeight = sized.width, sized.height
grip.scripts.OnDragStart(grip, "LeftButton")
-- Dragging narrower than two columns drops to one, live.
sized.width, sized.height = 520, 400
sized.scripts.OnSizeChanged(sized)
assert(sized:GetColumns() == 1 and sized.width == 520, "Narrowing the window drops to one column while dragging")
grip.scripts.OnDragStop(grip)
assert(cdb.settingsWindow.width == 520 and cdb.settingsWindow.height == 400
    and cdb.settingsWindow.point == "RIGHT", "The chosen size is saved with the position")
-- Reopening keeps the chosen size and its columns.
sized.scripts.OnShow(sized)
assert(sized.width == 520 and sized.height == 400 and sized:GetColumns() == 1, "Reopening keeps the chosen size")
-- Moving the window keeps the size too.
sized.point = {"TOPLEFT", UIParent, "TOPLEFT", 40, -30}
sized.scripts.OnDragStop(sized)
assert(cdb.settingsWindow.width == 520 and cdb.settingsWindow.x == 40, "Moving keeps the chosen size")
-- Widening while dragging brings the second column back.
grip.scripts.OnDragStart(grip, "LeftButton")
sized.width = 900
sized.scripts.OnSizeChanged(sized)
assert(sized:GetColumns() == 2, "Widening the window brings back two columns")
grip.scripts.OnDragStop(grip)
-- Double-click goes back to fitting the settings.
grip.scripts.OnDoubleClick(grip)
assert(cdb.settingsWindow.width == nil and sized.width == fitWidth and sized.height == fitHeight
    and sized:GetColumns() == 2, "Double-clicking the grip fits the settings again")
-- Clicks alone never start sizing, and every double-click fits the same size.
assert(grip.scripts.OnMouseDown == nil and grip.scripts.OnMouseUp == nil, "A click on the grip does not resize")
for _ = 1, 3 do
    sized.width, sized.height = sized.width - 7, sized.height - 5
    grip.scripts.OnDoubleClick(grip)
    assert(sized.width == fitWidth and sized.height == fitHeight, "Each double-click fits the same size")
end
-- Resizing only the height survives a little sideways drift, and the saved
-- size is whole pixels.
grip.scripts.OnDragStart(grip, "LeftButton")
sized.width, sized.height = fitWidth - 10.4, 450.3
sized.scripts.OnSizeChanged(sized)
assert(sized:GetColumns() == 2, "A small sideways drift keeps both columns")
grip.scripts.OnDragStop(grip)
assert(sized:GetColumns() == 2 and cdb.settingsWindow.width == fitWidth - 10
    and cdb.settingsWindow.height == 450, "The drifted size is saved in whole pixels")
assert(sized.width == fitWidth and sized.height == 450, "The window widens so the second column is not cut off")
sized.scripts.OnShow(sized)
assert(sized:GetColumns() == 2 and sized.width == fitWidth,
    "Reopening after a small drift keeps both columns, uncut")
grip.scripts.OnDoubleClick(grip)
-- Closing the window mid-drag ends the resize and keeps its size.
local stops = 0
rawset(sized, "StopMovingOrSizing", function() stops = stops + 1 end)
grip.scripts.OnDragStart(grip, "LeftButton")
sized.width, sized.height = 520, 400
sized.scripts.OnSizeChanged(sized)
sized.scripts.OnHide(sized)
assert(stops == 1 and cdb.settingsWindow.width == 520, "Closing the window ends the resize")
grip.scripts.OnDragStop(grip)
assert(stops == 1, "A late drag stop does nothing more")
sized.scripts.OnShow(sized)
grip.scripts.OnDoubleClick(grip)
assert(sized.width == fitWidth and sized.height == fitHeight, "The grip still works after closing mid-drag")
sized.scripts.OnHide(sized)
assert(stops == 1, "Closing the window normally stops nothing")
-- The window opens with two columns only where it clears the default tracker,
-- 110 px either side of the screen's center.
for _, screen in ipairs({{1365, 1}, {1600, 1}, {1907, 1}, {1908, 2}, {1920, 2}}) do
    UIParent.width = screen[1]
    sized.scripts.OnShow(sized)
    assert(sized:GetColumns() == screen[2], "Columns on a " .. screen[1] .. " px wide screen")
    assert(screen[1] - 20 - sized.width >= screen[1] / 2 + 110, "The window opens clear of the tracker")
end
-- A smaller screen still gives two columns to a player who widens the window.
UIParent.width = 1365
sized.scripts.OnShow(sized)
grip.scripts.OnDragStart(grip, "LeftButton")
sized.width = fitWidth
sized.scripts.OnSizeChanged(sized)
grip.scripts.OnDragStop(grip)
sized.scripts.OnShow(sized)
assert(sized:GetColumns() == 2 and sized.width == fitWidth, "Widening gives two columns on a smaller screen")
-- Blizzard's options page has no grip.
assert(not embeddedWide.resizeGrip.shown, "The embedded page has no resize grip")
cdb.settingsWindow = nil
UIParent.width = nil
rawset(UIParent, "GetHeight", nil)

-- Saved styles: the section saves, loads, updates, deletes, and undoes.
local sdb = {}
addon.NormalizeSettings(sdb)
local styleApplies = 0
local styled = addon.CreateSettings(sdb, function() styleApplies = styleApplies + 1 end)
styled.scripts.OnShow(styled)
local function Press(button) button.scripts.OnClick(button) end
local first, second = styled.styleRows[1], styled.styleRows[2]
assert(not first.load.shown and not styled.undoStyle.shown, "No styles yet")
Press(styled.saveStyle)
assert(#sdb.savedStyles == 0 and styled.styleStatus.region.value:find("Type a name", 1, true), "A style needs a name")
sdb.displayStyle, sdb.threshold = "swing", 9
styled.styleName:SetText("Raid")
Press(styled.saveStyle)
assert(first.load.shown and first.label.value == "Raid" and not second.load.shown and styled.styleName.value == "",
    "A saved style gets a row")
assert(styleApplies == 1, "Saving changes no settings")
sdb.displayStyle, sdb.threshold = "icon", 3
styled:Synchronize()
Press(first.load)
assert(sdb.displayStyle == "swing" and sdb.threshold == 9 and styleApplies == 2, "Load applies the style")
assert(FindIn(styled, "Slider", "Warning time: ").value == 9, "Load refreshes the controls")
assert(styled.undoStyle.shown)
Press(styled.undoStyle)
assert(sdb.displayStyle == "icon" and sdb.threshold == 3 and not styled.undoStyle.shown, "Undo brings the setup back")
Press(first.update)
assert(sdb.savedStyles[1].settings.threshold == 3 and #sdb.savedStyles == 1, "Update saves over the style")
Press(first.remove)
assert(#sdb.savedStyles == 0 and not first.load.shown and sdb.threshold == 3, "Delete keeps the current settings")
Press(styled.undoStyle)
assert(first.load.shown and first.label.value == "Raid", "Undo brings a deleted style back")

-- Reset this layout: one click, with its own Undo beside it.
assert(styled.resetLayout.shown and not styled.undoReset.shown, "Nothing to undo before a reset")
sdb.scale, sdb.font, sdb.echoTimer = 1.5, "arial", true
styled:Synchronize()
styleApplies = 0
Press(styled.resetLayout)
assert(sdb.scale == 1 and sdb.font == "default" and sdb.echoTimer == false and styleApplies == 1)
assert(FindIn(styled, "Slider", "Display size: ").value == 1, "The reset refreshes the controls")
assert(styled.undoReset.shown and not styled.undoStyle.shown, "Only the latest action offers its undo")
Press(styled.resetLayout)
assert(styled.undoReset.shown, "Clicking again keeps the undo")
Press(styled.undoReset)
assert(sdb.scale == 1.5 and sdb.font == "arial" and sdb.echoTimer == true and styleApplies == 2)
assert(not styled.undoReset.shown)
Press(styled.resetLayout)
Press(first.update)
assert(not styled.undoReset.shown and styled.undoStyle.shown, "A style action takes over the undo")
Press(styled.resetLayout)
assert(not styled.undoReset.shown and styled.undoStyle.shown, "A reset with nothing to change leaves that undo alone")
sdb.displayStyle = "blizzard"
styled:Synchronize()
assert(not styled.resetLayout.shown and not styled.undoReset.shown, "Blizzard's layout has nothing to reset")
styled.scripts.OnHide(styled)
io.write("Settings interaction tests passed.\n")
