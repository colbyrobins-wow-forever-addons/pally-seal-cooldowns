local addon = {}
for _, file in ipairs({"SealLogic", "Diagnostics", "Appearance", "CooldownManager", "Echo", "SwingLine", "NativePrototype", "NativeDisplay"}) do
    assert(loadfile("PallySealCooldowns/" .. file .. ".lua"))("PallySealCooldowns", addon)
end
local combat, failGroup, failFills = false, false, false
local configurations, groups, slots, messages = 0, {}, {}, {}
InCombatLockdown = function() return combat end
CustomAuraContainerAuraProcessingPolicy = {None = 0}
AuraContainerSortMethod = {Default = 0}
AuraContainerSortDirection = {Normal = 0}
Enum = {LuaCurveType = {Step = 0}, DurationTextBindingProperty = {RemainingDuration = 0},
    StatusBarTimerDirection = {ElapsedTime = 0, RemainingTime = 1},
    NumericRuleFormatRounding = {Nearest = 0, Up = 1, Down = 2}}
local rejectFormatter = false
local formatter = {SetBreakpoints = function(self, rules) self.rules = rules end}
-- The first formatter created is the whole-second one; later ones are new objects.
local createdFormatters = 0
C_StringUtil = {CreateNumericRuleFormatter = function()
    createdFormatters = createdFormatters + 1
    if createdFormatters == 1 then return formatter end
    return {SetBreakpoints = formatter.SetBreakpoints}
end}
CreateColor = function(...) return {...} end
C_UnitAuras = setmetatable({}, {__index = function() error("No aura state queries allowed") end})
-- Font strings keep a set font until a font object resets them, like the client.
local fontStrings = {}
local function Widget(kind)
    local created = setmetatable({kind = kind}, {__index = function(_, key)
        if key == "GetFont" then return function(self)
            local font = rawget(self, "font")
            if font then return font[1], font[2], font[3] end
            return "default.ttf", 12, ""
        end end
        if key == "SetFont" then return function(self, ...) self.font = {...} return true end end
        if key == "SetFontObject" then return function(self, object) self.font, self.fontObject = nil, object end end
        if key == "GetFrameLevel" then return function() return 1 end end
        if key == "GetWidth" or key == "GetHeight" or key == "GetSize"
            or key == "GetEffectiveScale" or key == "GetText" or key == "IsShown" then
            return function() error("No native state/geometry inspection allowed") end
        end
        if key == "SetBackdrop" or key == "SetBackdropBorderColor" then
            return function() error("Backdrop arithmetic cannot consume secret native geometry") end
        end
        if key == "AddMaskTexture" then return function(self) self.masks = (rawget(self, "masks") or 0) + 1 end end
        if key == "RemoveMaskTexture" then return function(self) self.masks = rawget(self, "masks") - 1 end end
        if key == "CreateTexture" or key == "CreateFontString" or key == "CreateMaskTexture" or key == "CreateAnimationGroup"
            or key == "CreateAnimation" then return function() return Widget(key) end end
        if key == "SetText" then return function(self, text) self.text = text end end
        if key == "SetTexture" then return function(self, texture) self.texture = texture end end
        if key == "SetAtlas" then return function(self, atlas) self.atlas = atlas end end
        if key == "SetColorTexture" then return function(self) self.atlas = false end end
        if key == "SetVertexColor" then return function(self, ...) self.vertexColor = {...} end end
        if key == "SetSpellName" then return function(self, region) self.spellName = region end end
        if key == "ClearSpellName" then return function(self) self.spellName = false end end
        if key == "SetStatusBarTexture" then return function(self, texture) self.fill = texture end end
        if key == "SetStatusBarColor" then return function(self, ...) self.fillColor = {...} end end
        if key == "GetStatusBarTexture" then return function(self)
            self.fillTexture = rawget(self, "fillTexture") or Widget("FillTexture")
            return self.fillTexture
        end end
        if key == "SetDesaturated" then return function(self, value) self.desaturated = value end end
        if key == "SetTexCoord" then return function(self, ...) self.texCoord = {...} end end
        if key == "SetFrameLevel" then return function(self, level) self.level = level end end
        if key == "SetTextColor" then return function(self, ...) self.color = {...} end end
        if key == "AddPoint" then return function(self, ...)
            self.points = rawget(self, "points") or {}
            self.points[#self.points + 1] = {...}
        end end
        if key == "SetAlpha" then return function(self, alpha) self.alpha = alpha end end
        if key == "SetSwipeTexture" then return function(self, texture) self.swipeTexture = texture end end
        if key == "SetSwipeColor" then return function(self, ...) self.swipeColor = {...} end end
        if key == "SetReverse" then return function(self, reverse) self.reverse = reverse end end
        if key == "SetParent" then return function(self, parent)
            if rawget(self, "refuseParent") == parent then error("Reparenting disallowed") end
            self.parent = parent
        end end
        if key == "GetParent" then return function(self) return rawget(self, "parent") end end
        if key == "SetSize" then return function(self, w, h) self.width, self.height = w, h end end
        if key == "SetIcon" then return function(self, icon) self.boundIcon = icon end end
        if key == "Show" then return function(self) self.shown = true end end
        if key == "Hide" then return function(self) self.shown = false end end
        if key == "SetShown" then return function(self, shown) self.shown = shown end end
        if key == "SetEnabled" then return function(self, enabled)
            assert(not combat)
            configurations = configurations + 1
            self.enabled = enabled
        end end
        if key == "SetPoint" then return function(self, ...) self.point = {...} end end
        if key == "SetClipsChildren" then return function(self, value) self.clips = value end end
        if key == "SetDurationText" then return function(self, text, options)
            if rejectFormatter and options and options.textFormatter then error("formatter rejected") end
            self.textOptions = options
        end end
        if key == "SetDurationBar" then return function(self, bar, options)
            self.boundBar, self.barOptions = bar, options
        end end
        if key == "AddAuraSlot" then return function(container, name, filter, options)
            local echo = name:find("^Echo") ~= nil
            local sealFill = name:find("^SealFill") ~= nil
            if failFills and sealFill then error("Seal fill slot unavailable") end
            assert(filter == "HELPFUL" and (sealFill
                or (options.candidateFilters.includeSpellIDs[20375] == true) ~= echo))
            local button = Widget("NativeButton")
            button.spellIDs = options.candidateFilters.includeSpellIDs
            button.container = container
            slots[name] = button
            options.initializeFrame(button)
        end end
        if key == "AddAuraGroup" then return function(_, name, filter, options)
            if failGroup then error("Native presence unavailable") end
            assert(filter == "HELPFUL" and options.maxFrameCount == 1)
            groups[name] = options
            options.initializeFrame(Widget("NativeGroupButton"))
        end end
        if key == "SetScale" then return function(self, scale) self.scale = scale end end
        if key == "SetApplicationBar" then return function(self, bar, options)
            self.appBar, self.appOptions = bar, options
        end end
        if key == "SetAuraGroupLayout" then return function(_, name, layout) groups[name].layout = layout end end
        if key == "Play" then return function(self) self.plays = (rawget(self, "plays") or 0) + 1 end end
        return function() end
    end})
    if kind == "CreateFontString" then fontStrings[#fontStrings + 1] = created end
    return created
end
C_CurveUtil = {CreateColorCurve = function() return Widget("Curve") end}
CreateFrame = function(kind, _, parent, template)
    assert(template ~= "BackdropTemplate", "Native descendants must not install backdrop size callbacks")
    local created = Widget(kind)
    created.createdIn = parent
    return created
end
C_Texture = {GetAtlasInfo = function() return {} end}
local root = Widget("Root")
local db = {displayStyle = "icon", barWidth = 188, counterMode = "refresh", threshold = 5,
    showSealName = true, showStatusText = true}
addon.NormalizeAppearance(db)
addon.NormalizeDisplayOptions(db)
-- On by default; its own checks below turn it on.
db.echoHideEmpty = false
local function Message(text) messages[#messages + 1] = text end
local display = addon.CreateNativeDisplay(root, db, Message)
assert(display and #messages == 0, messages[1])
assert(display.clip.clips and display.container.enabled and display.presence.enabled)
assert(display.clip.point[2] == root, "Missing clip must use fixed root geometry")
assert(slots.Seal.boundBar and slots.Seal.textOptions.textColor)
-- The countdown shows bare numbers: no unit suffix such as "12s".
assert(slots.Seal.textOptions.textFormatter == formatter, "Countdown binds the plain-number formatter")
local rules = formatter.rules
assert(rules[1].threshold == 0 and rules[1].format == "%d" and rules[1].rounding == 1)
assert(rules[2].threshold == 60 and rules[2].format == "%d:%02d")
for _, rule in ipairs(rules) do
    assert(not rule.format:find("s", 1, true), "No seconds unit in any countdown format")
end
assert(slots.Warning.textOptions.textFormatter == nil, "REFRESH SEAL text keeps its literal format")
rejectFormatter = true
assert(display:Apply(db))
assert(slots.Seal.textOptions and slots.Seal.textOptions.textFormatter == nil
    and slots.Seal.textOptions.textColor, "A rejected formatter falls back to the native default")
rejectFormatter = false
assert(display:Apply(db) and slots.Seal.textOptions.textFormatter == formatter)
assert(slots.Seal.barOptions.direction == nil, "Native bar keeps its default fill unless countdown is chosen")
db.barCountdown = true
assert(display:Apply(db))
assert(slots.Seal.barOptions.direction == Enum.StatusBarTimerDirection.RemainingTime,
    "Countdown option binds the native bar to remaining time")
db.barCountdown = false
assert(display:Apply(db) and slots.Seal.barOptions.direction == nil)
assert(slots.Warning.textOptions.textFormat.formatString == "REFRESH SEAL")
local iconWidth = groups.Presence.layout.elementWidth
display:UpdateCombat(true)
display:UpdateCombat(true)
assert(display.pulse.plays == 1, "Polling must not restart native missing animations")
display:UpdateCombat(false)
db.displayStyle, db.barWidth = "bar", 250
assert(display:Apply(db))
assert(display.present.frame.width == 282 and display.missing.frame.width == 282)
assert(groups.Presence.layout.elementWidth > iconWidth, "Missing gate follows the chosen layout width")
local before = configurations
combat = true
db.displayStyle = "icon"
assert(not display:Apply(db) and configurations == before, "Native styling defers in combat")
combat = false
assert(display:Apply(db) and display.present.frame.width == 56)
-- Reproduce the reported gold-preset failure on reconfiguration after binding.
db.border, db.borderSize, db.borderColor = "tooltip", 12, "gold"
assert(display:Apply(db), "Gold border must not invoke BackdropTemplate or read secret geometry")
assert(display.present.edges[1].width == 12)
db.displayStyle = "bar"
assert(display:Apply(db), "Gold border must also work on the bar layout")
db.border = "none"
assert(display:Apply(db) and not display.present.edges[1].shown)
db.border = "solid"
assert(display:Apply(db) and display.present.edges[1].shown)
-- Essential-matching style: padding-free frame at the matched size, masked icon.
db.border, db.scale = "default", 1
db.displayStyle, db.cdmIconSize = "essential", 40
assert(display:Apply(db))
assert(display.present.frame.width == 40 and display.present.icon.width == 40)
assert(display.missing.frame.width == 40 and display.present.bar.width == 40)
assert(groups.Presence.layout.elementHeight == 40, "Missing gate follows the matched size")
assert(display.present.icon.masks == 1 and display.missing.icon.masks == 1)
assert(display:Apply(db) and display.present.icon.masks == 1, "Re-applying does not stack masks")
db.cdmIconSize = 0
assert(display:Apply(db) and display.present.frame.width == 50, "Auto size defaults to Blizzard's 50 px")
-- Blizzard's Essential icon has only its art: values from CooldownViewer.xml and
-- ITEM_COOLDOWN_COLOR.
local function SameColor(actual, ...)
    local expected = {...}
    for index = 1, #expected do
        if actual[index] ~= expected[index] then return false end
    end
    return #actual == #expected
end
local matched = display.present
assert(matched.border.point[4] == 9 and matched.border.point[5] == -8, "Overlay margins match Blizzard's at 50 px")
assert(matched.cooldown.swipeTexture == "Interface\\HUD\\UI-HUD-CoolDownManager-Icon-Swipe")
assert(SameColor(matched.cooldown.swipeColor, 0, 0, 0, 0.7) and matched.cooldown.reverse == false)
assert(matched.border.parent == matched.frame, "The swipe draws over the overlay, like Blizzard's")
assert(matched.bar.alpha == 0 and matched.name.shown == false and matched.status.shown == false,
    "No bar or text below the icon by default")
assert(slots.Seal.spellName == false and display.warningText.shown == false,
    "The hidden name and refresh text are not bound")
db.cdmIconSize = 40
assert(display:Apply(db) and matched.border.point[4] == 7 and matched.border.point[5] == -6,
    "Overlay margins scale with the icon")
db.cdmIconSize = 0
db.cdmShowBar, db.cdmShowName, db.cdmShowStatus = true, true, true
assert(display:Apply(db) and matched.bar.alpha == 1 and matched.name.shown == true)
assert(slots.Seal.spellName == matched.name and display.warningText.shown == true,
    "The Essential layout's own options add the extras back")
db.cdmShowBar, db.cdmShowName, db.cdmShowStatus = nil, nil, nil
db.displayStyle = "bar"
assert(display:Apply(db) and matched.border.parent == matched.overlay, "Only Essential draws its swipe over the border")
-- The small bar has the settings preview's Cooldown Manager art.
for _, view in ipairs({display.present, display.missing}) do
    assert(view.icon.masks == 1, "Small bar's icon has Blizzard's rounded corners")
    assert(view.bar.fill == "UI-HUD-CoolDownManager-Bar", "Small bar uses Blizzard's bar fill")
    assert(view.back.atlas == "UI-HUD-CoolDownManager-Bar-BG", "Small bar has Blizzard's metal outline")
    assert(view.back.point[1] == "BOTTOMRIGHT" and view.back.point[4] == 4 and view.back.point[5] == -7,
        "The outline reaches past the bar")
    assert(view.border.point[4] == 6 and view.border.point[5] == -5, "Icon border has the preview's margins")
    assert(view.name.fontObject == "GameFontHighlightSmall", "Small bar's seal name is white")
end
assert(display.present.back.vertexColor[2] == 1 and display.missing.back.vertexColor[2] == 0.45,
    "The outline turns red without a seal, as on the preview")
db.statusbar = "flat"
assert(display:Apply(db) and display.present.bar.fill == "Interface\\Buttons\\WHITE8X8"
    and display.present.back.atlas == "UI-HUD-CoolDownManager-Bar-BG", "A chosen bar texture replaces only the fill")
db.statusbar = "default"
local barAtlasInfo = C_Texture.GetAtlasInfo
C_Texture.GetAtlasInfo = function() end
assert(display:Apply(db) and display.present.bar.fill == "Interface\\TargetingFrame\\UI-StatusBar"
    and not display.present.back.atlas, "Clients without the art get the plain bar")
C_Texture.GetAtlasInfo = barAtlasInfo
assert(display:Apply(db) and display.present.back.atlas)
db.displayStyle = "icon"
assert(display:Apply(db) and display.present.icon.masks == 1 and display.present.backing.shown and not display.present.back.atlas
    and display.missing.back.vertexColor[2] == 1
    and display.present.bar.fill == "Interface\\TargetingFrame\\UI-StatusBar", "Other layouts drop the small bar's art")
assert(display:Apply(db) and display.present.frame.width == 56 and display.present.icon.width == 52)
-- Other layouts keep the cooldown template's look and their own text options.
assert(matched.cooldown.swipeTexture == "Interface\\Buttons\\WHITE8X8")
assert(SameColor(matched.cooldown.swipeColor, 0, 0, 0, 0.64) and matched.cooldown.reverse == true)
assert(matched.border.parent == matched.overlay and matched.border.point[4] == 8 and matched.border.point[5] == -7)
assert(matched.name.shown == true and slots.Seal.spellName == matched.name)
-- Swing timer bar: Blizzard's swing timer atlases, no visible icon, tenths.
db.displayStyle, db.swingWidth = "swing", 426
assert(display:Apply(db))
local swingArt = display.present.swing
assert(display.present.frame.width == 426 and display.present.frame.height == 30,
    "Default size matches Blizzard's main-hand timer")
assert(display.missing.frame.width == 426 and groups.Presence.layout.elementHeight == 30,
    "Missing gate follows the swing bar size")
assert(display.present.bar.width == 416 and display.present.bar.height == 22,
    "Bar uses Blizzard's 5/4 px insets")
assert(display.present.icon.alpha == 0 and display.present.cooldown.alpha == 0,
    "Icon and swipe stay bound but invisible")
assert(display.present.bar.alpha == 1 and display.present.back.alpha == 0)
assert(swingArt.back.atlas == "ui-swingtimerbar-background" and swingArt.back.shown)
assert(swingArt.frame.atlas == "ui-swingtimerbar-frame" and swingArt.frame.shown)
assert(swingArt.shadow.atlas == "ui-swingtimerbar-textshadow-left" and swingArt.shadow.shown)
assert(swingArt.pip.atlas == "ui-swingtimerbar-pip" and swingArt.pip.shown, "Pip marks the running seal")
assert(display.missing.swing.pip.shown == false, "No pip without a seal")
assert(not swingArt.edges[1].shown, "Atlas frame replaces the drawn fallback")
assert(display.present.bar.fill == "ui-swingtimerbar-filling-mainhand")
assert(display.present.bar.fillColor[2] == 1, "Atlas fill keeps its own color")
assert(not display.present.border.shown and not display.present.edges[1].shown, "Icon borders stay hidden")
assert(display.present.label.text == "Seal Timer" and display.present.label.shown
    and display.missing.label.text == "Seal Timer" and display.missing.label.shown,
    "Swing bar shows a fixed Seal Timer label")
assert(display.present.label ~= slots.Seal.spellName, "The label is never a natively bound region")
assert(display.present.name.shown == false and display.missing.name.shown == false,
    "Seal name text is hidden in the swing layout")
-- Reported in game: the label was hidden by Show seal name and missing-text off.
db.showSealName, db.showMissingText = false, false
assert(display:Apply(db) and display.present.label.shown and display.missing.label.shown
    and swingArt.shadow.shown, "Seal Timer ignores the seal-name and missing-text options")
db.showSealName, db.showMissingText = true, true
assert(display:Apply(db))
assert(slots.Seal.spellName == false, "Seal name binding is cleared so it cannot replace the label")
local tenths = slots.Seal.textOptions.textFormatter
assert(tenths and tenths ~= formatter and tenths.rules[1].format == "%.1f", "Swing bar counts in tenths")
assert(display.glow.point[2] == display.missing.frame, "Missing glow surrounds the whole bar")
-- Reported in game: the square icon glow stretched over the bar was a gold smear.
assert(display.glow.square.shown == false and #display.glow.halo == 8, "The bar has its own halo")
for index, piece in ipairs(display.glow.halo) do
    assert(piece.shown and piece.texture == "Interface\\AddOns\\PallySealCooldowns\\SwingGlow")
    assert(index > 4 or piece.width == 16 and piece.height == 16, "Corners keep their size on any bar")
end
local glowFile = assert(io.open("PallySealCooldowns/SwingGlow.tga", "rb"), "The halo's texture ships with the addon")
glowFile:close()
db.statusbar = "flat"
assert(display:Apply(db) and display.present.bar.fill == "Interface\\Buttons\\WHITE8X8"
    and display.present.bar.fillColor[2] == 0.72, "A chosen bar texture replaces the atlas fill")
db.statusbar = "default"
db.border = "none"
assert(display:Apply(db) and swingArt.back.shown and not swingArt.frame.shown
    and not swingArt.edges[1].shown, "Border None removes the frame")
db.border = "default"
-- Clients without the swing timer atlases get the drawn bronze frame.
local atlasInfo = C_Texture.GetAtlasInfo
C_Texture.GetAtlasInfo = function(name) if not name:find("swingtimer", 1, true) then return {} end end
assert(display:Apply(db) and swingArt.edges[1].shown and swingArt.corners[1].shown)
assert(not swingArt.frame.shown and not swingArt.pip.shown and not swingArt.shadow.shown)
assert(display.present.bar.fill == "Interface\\TargetingFrame\\UI-StatusBar"
    and display.present.bar.fillColor[2] == 0.72)
C_Texture.GetAtlasInfo = atlasInfo
db.displayStyle = "icon"
assert(display:Apply(db) and not swingArt.back.shown and not swingArt.frame.shown
    and not swingArt.edges[1].shown and not swingArt.pip.shown)
assert(slots.Seal.spellName == display.present.name and display.missing.name.text == "No active seal",
    "Other layouts show the seal name again")
assert(display.present.name.shown and not display.present.label.shown and not display.missing.label.shown)
assert(display.present.icon.alpha == 1 and display.present.cooldown.alpha == 1 and display.present.back.alpha == 1)
assert(slots.Seal.textOptions.textFormatter == formatter, "Other layouts keep whole seconds")
assert(display.glow.point[2] == display.missing.icon)
assert(display.glow.square.shown and not display.glow.halo[1].shown, "Icons keep the square glow")
-- The thin icon-layout bar can be hidden; the bar layout always shows its bar.
assert(display.present.bar.alpha == 1, "Icon bar shows by default")
db.showIconBar = false
assert(display:Apply(db) and display.present.bar.alpha == 0 and display.missing.bar.alpha == 0)
assert(slots.Seal.boundBar == display.present.bar, "Hidden bar stays bound to the native timer")
db.displayStyle = "bar"
assert(display:Apply(db) and display.present.bar.alpha == 1, "Bar layout ignores the icon-bar option")
assert(display.glow.point[2] == display.missing.frame and display.glow.point[4] == 15
    and display.glow.halo[1].shown and not display.glow.square.shown, "The small bar's halo surrounds its icon and bar")
db.displayStyle, db.showIconBar = "icon", true
assert(display:Apply(db) and display.present.bar.alpha == 1)
-- Missing-seal options: alert parts, hiding, text, symbol, icon, and color.
assert(display.missing.frame.alpha == 1, "Missing display shows by default")
display:UpdateCombat(true)
assert(display.glow.shown and display.pulse.plays and display.bounce.plays)
local pulses, bounces = display.pulse.plays, display.bounce.plays
display:UpdateCombat(false)
db.missingAlert = "glow"
assert(display:Apply(db))
display:UpdateCombat(true)
assert(display.pulse.plays == pulses + 1 and display.bounce.plays == bounces, "Glow only skips bounce")
display:UpdateCombat(false)
db.missingAlert = "bounce"
assert(display:Apply(db))
display:UpdateCombat(true)
assert(display.pulse.plays == pulses + 1 and display.bounce.plays == bounces + 1, "Bounce only skips glow")
assert(display.glow.shown == false)
display:UpdateCombat(false)
db.missingAlert = "none"
assert(display:Apply(db))
display:UpdateCombat(true)
assert(display.pulse.plays == pulses + 1 and display.bounce.plays == bounces + 1, "None plays nothing")
display:UpdateCombat(false)
db.missingAlert = "both"
db.hideWhenMissing = true
assert(display:Apply(db) and display.missing.frame.alpha == 0, "Hide when missing clears the missing clip")
assert(rawget(display.present.frame, "alpha") == nil, "Active seal display is unaffected")
db.hideWhenMissing = false
assert(display:Apply(db) and display.missing.frame.alpha == 1)
db.showMissingText = false
assert(display:Apply(db))
assert(display.missing.name.shown == false and display.missing.status.shown == false)
assert(display.present.name.shown == true, "Active seal name keeps its own toggle")
db.showMissingText = true
db.missingSymbol, db.missingIcon, db.warningColor = "none", "wisdom", "yellow"
assert(display:Apply(db))
assert(display.missing.timer.text == "" and display.missing.icon.texture:find("RighteousnessAura", 1, true))
assert(display.missing.timer.color[2] == 0.9, "Missing symbol uses the warning color")
assert(slots.Seal.textOptions.textColor.curve.points[1][2][2] == 0.9,
    "Countdown warning uses the warning color")
db.missingSymbol, db.missingIcon, db.warningColor = "bang", "might", "red"
assert(display:Apply(db) and display.missing.timer.text == "!")
-- A zero time reads like Blizzard's idle swing timer: "0.0" in white.
db.missingSymbol = "zero"
assert(display:Apply(db) and display.missing.timer.text == "0.0")
assert(SameColor(display.missing.timer.color, 1, 1, 1), "Zero time is white, not the warning color")
db.missingSymbol = "bang"
assert(display:Apply(db) and display.missing.timer.color[2] ~= 1, "The symbol keeps the warning color")
-- Returning to the game default font, outline, and sizes restores every text,
-- including the status, swing label, and REFRESH SEAL texts.
for _, style in ipairs({"icon", "swing"}) do
    db.displayStyle = style
    db.font, db.outline, db.timerSize, db.nameSize = "arial", "THICKOUTLINE", 20, 14
    assert(display:Apply(db))
    db.font, db.outline, db.timerSize, db.nameSize = "default", "default", 0, 0
    assert(display:Apply(db))
    for _, fontString in ipairs(fontStrings) do
        local path, size, flags = fontString:GetFont()
        assert(path == "default.ttf" and size == 12 and flags == "",
            "Default font settings restore every native text: " .. style)
    end
end
-- Echo emblem: off by default; each emblem has its own set, styled only once.
local echo = display.echo
local function Active()
    local active
    for art, set in pairs(echo.sets) do
        assert((set.frame.shown == true) == (set.container.enabled == true), "Hidden sets are disabled")
        if set.frame.shown then
            assert(not active, "Two emblems never show together")
            active = art
        end
    end
    return active, active and echo.sets[active]
end
assert(echo and Active() == nil and not display.present.echoBase.shown)
assert(next(echo.sets) == nil, "No native pieces until an emblem is chosen")
local function Freeze(art, set)
    -- Per seal: a glow and a lit texture for each piece, and one burst; the
    -- seal icon emblems add the seal's icon to each piece.
    local icons = art == "Circles" or art == "Squares"
    assert(#set.parts == (icons and 60 or 42))
    for _, part in ipairs(set.parts) do
        if part.kind == "Icon" then
            assert(icons and type(part.texture.texture) == "number", "Icons are the seal's icon file")
        else
            assert(part.texture.texture:find(art .. part.kind .. (part.piece or ""), 1, true))
        end
        assert(part.frame.point[2] == set.frame, "Art never follows its clip")
        part.frame.SetPoint = function() error("Native pieces must not be moved") end
        part.texture.SetTexture = function() error("Native pieces must not be restyled") end
    end
    for name, stacks in pairs({EchoTwo = 2, EchoThree = 3, EchoBurst = 3}) do
        local button = slots[name .. 1311703]
        assert(button.appBar.kind == "StatusBar" and button.appBar.fillColor[4] == 0, "Only the art on the bar shows")
        assert(button.appOptions.minApplications == stacks and button.appOptions.maxApplications > stacks)
    end
end
local frozen = {}
db.displayStyle = "swing"
for _, choice in ipairs({{"gems", "Gems"}, {"crest", "Crest"}, {"wax", "Wax"}, {"circles", "Circles"},
    {"squares", "Squares"}, {"crest", "Crest"}}) do
    db.echoEmblem = choice[1]
    assert(display:Apply(db))
    local art, set = Active()
    if not frozen[art] then
        Freeze(art, set)
        frozen[art] = true
    end
    assert(art == choice[2] and set.burst.enabled and set.pulser.shown)
    assert(set.frame.point[2] == root and set.frame.point[4] == 213 and set.frame.point[5] == -15)
    assert(display.present.echoBase.texture:find(art .. "Base", 1, true))
end
-- The active seal's box: Blizzard binds its icon; the ring is in the unlit art.
local sealBox, ring = display.sealBox, display.present.echoBase.sealRing
assert(slots.SealBox.boundIcon == sealBox.icon and not sealBox.frame.shown and not ring.shown, "Off by default")
db.echoEmblem, db.echoSealBox = "circles", true
assert(display:Apply(db) and sealBox.frame.shown and ring.shown and ring.texture:find("SquareBoxBase", 1, true))
assert(sealBox.frame.point[2] == root and sealBox.frame.point[4] < 213 - 60 and not sealBox.masked,
    "A square box left of the circles")
db.echoEmblem = "squares"
assert(display:Apply(db) and ring.texture:find("CircleBoxBase", 1, true) and sealBox.masked, "A round box by squares")
-- Hiding the empty emblem swaps in one of ours, which can return in combat.
local ours, inButton, missingBase = display.echoBase, display.present.echoBase, display.missing.echoBase
assert(not ours.shown and inButton.shown, "Off: the emblem in Blizzard's button")
db.echoHideEmpty = true
assert(display:Apply(db) and ours.shown and not inButton.shown and missingBase.shown)
assert(ours.texture == missingBase.texture and ours.point[2] == root and display.echoClip.clips)
assert(ring.shown and not ours.sealRing.shown, "The active seal's ring stays with the seal")
display:UpdateEchoIdle(true)
assert(ours.holder.shown == false and missingBase.holder.shown == false)
combat = true
inButton.holder.SetShown = function() error("Nothing in Blizzard's button may change in combat") end
display:UpdateEchoIdle(false)
assert(ours.holder.shown and missingBase.holder.shown, "Returns in combat")
combat, inButton.holder.SetShown = false, nil
db.echoHideEmpty = false
assert(display:Apply(db) and not ours.shown and inButton.shown)
db.echoEmblem = "gems"
assert(display:Apply(db) and not sealBox.frame.shown and not ring.shown, "Only beside the seal icon emblems")
db.echoSealBox = false
-- Swing line: ours, never inside a native aura button, which rejects updates in combat.
local line = display.swingLine
assert(not line.shown and display.presentClip.clips)
db.swingLine, db.displayStyle, db.hideWhenMissing = true, "swing", false
assert(display:Apply(db) and line.shown and line.width == 416 and line.height == 3)
assert(line.parent == display.stage, "Shows with and without a seal")
assert(line.point[2] == root and line.point[4] == 5 and line.point[5] == -4, "Just under the top border")
db.hideWhenMissing = true
assert(display:Apply(db) and line.parent == display.presentClip, "Hides with the tracker when no seal is active")
-- The client may refuse parenting into the clip (an in-game error on each
-- settings change); the line is not moved again, and a refusal is not an error.
line.refuseParent = display.presentClip
assert(display:Apply(db) and line.parent == display.presentClip, "An unchanged parent is left alone")
line.parent = display.stage
assert(display:Apply(db) and line.parent == display.stage, "A refused move keeps the line where it is")
line.refuseParent = nil
db.hideWhenMissing, db.displayStyle = false, "bar"
assert(display:Apply(db) and not line.shown)
db.swingLine = false
-- The swing bar's label can be the active seal, or the missing-seal text.
db.displayStyle, db.swingSealName, db.showMissingText = "swing", false, true
assert(display:Apply(db) and slots.Seal.spellName == false and display.present.label.shown and not display.present.name.shown)
db.swingSealName = true
assert(display:Apply(db) and slots.Seal.spellName == display.present.name)
assert(display.present.name.shown and not display.present.label.shown)
assert(display.missing.name.shown and not display.missing.label.shown)
db.showMissingText = false
assert(display:Apply(db) and display.missing.label.shown and not display.missing.name.shown and display.present.name.shown)
db.swingSealName, db.showMissingText = false, true
-- Swing bar seal icon: Blizzard's bound icon shows at the left and the fill,
-- label, and swing line start after it.
local present, missing = display.present, display.missing
assert(display:Apply(db) and present.icon.alpha == 0 and present.bar.width == 416, "No icon by default")
local labelWithout = addon.SwingLabelWidth(db)
db.swingIcon, db.swingLine = true, true
assert(display:Apply(db))
assert(present.icon.alpha == 1 and missing.icon.alpha == 1 and slots.Seal.boundIcon == present.icon,
    "The icon Blizzard binds to the active seal shows")
assert(present.icon.width == 22 and present.icon.height == 22 and present.icon.point[4] == 5)
assert(present.icon.texCoord[1] == 0.08 and present.icon.texCoord[4] == 0.92, "Trimmed of its edge")
assert(present.bar.width == 393 and present.bar.point[4] == 28 and missing.bar.point[4] == 28,
    "The fill starts after the icon")
-- The emblem stays centered on the fill, half the icon's room to the right.
assert(addon.SwingLabelWidth(db) == labelWithout - 23 / 2, "The label gives the icon its room")
assert(line.width == 393 and line.point[4] == 28, "The swing line runs over the fill only")
assert(missing.icon.texture:find("SealOfMight", 1, true), "The placeholder icon shows without a seal")
db.displayStyle = "icon"
assert(display:Apply(db) and present.icon.texCoord[1] == 0 and present.icon.texCoord[4] == 1)
db.displayStyle, db.swingIcon, db.swingLine = "swing", false, false
assert(display:Apply(db) and present.icon.alpha == 0 and present.bar.width == 416 and present.bar.point[4] == 5)
-- Seal colors: one slot per seal, each with a fill in its color. Blizzard
-- shows only the active seal's, so the color holds in combat.
assert(display.fills == nil and slots.SealFillfury == nil, "No seal fills until seal colors are chosen")
db.swingSealColors = true
assert(display:Apply(db))
local fills = display.fills
assert(fills and #fills == #addon.SealGroups and fills.container.enabled and fills.container.shown)
local covered = {}
for _, fill in ipairs(fills) do
    local slot = slots["SealFill" .. fill.seal.key]
    assert(slot == fill.button, "Each seal has its own slot")
    for id in pairs(slot.spellIDs) do
        assert(not covered[id], "A rank shows only one seal's fill")
        covered[id] = true
    end
    assert(slot.spellIDs[fill.seal.base], "A slot matches its own seal")
    assert(slot.boundBar == fill.bar and slot.barOptions.direction == nil, "Bound like the seal's bar")
    assert(fill.bar.point[2] == root and fill.bar.point[4] == 5 and fill.bar.point[5] == -4
        and fill.bar.width == 416 and fill.bar.height == 22, "Over the bar, from settings only")
    assert(fill.bar.fill == "ui-swingtimerbar-filling-mainhand" and fill.bar.fillTexture.desaturated == true)
end
for id in pairs(addon.NativeSealFilters().includeSpellIDs) do assert(covered[id], "Every rank has a fill") end
local command = slots.SealFillcommand.boundBar
assert(command.fillColor[1] == 1 and command.fillColor[2] == 0.6 and command.fillColor[3] == 0.1,
    "Command starts orange, its Echo's color")
assert(present.bar.fillColor[4] == 0 and missing.bar.fillColor[4] == 1, "The seal's fill replaces the bar's")
assert(command.level == present.barLevel and present.bar.level == present.barLevel + 1
    and present.overlay.level == present.barLevel + 2, "Fill, then the pip and shadow, then the text")
assert(swingArt.pip.shown, "The pip still marks the running seal")
db.swingColorCommand, db.swingColorFury = "default", "blue"
assert(display:Apply(db) and display.fills == fills, "Fills are built once")
assert(command.fillTexture.desaturated == false and command.fillColor[2] == 1, "Bar's own color: the atlas fill")
assert(slots.SealFillfury.boundBar.fillColor[3] == 1 and slots.SealFillfury.boundBar.fillColor[1] == 0.35)
db.swingIcon, db.barCountdown, db.statusbar = true, true, "flat"
assert(display:Apply(db) and command.width == 393 and command.point[4] == 28, "Fills follow the icon")
assert(slots.SealFillcommand.barOptions.direction == Enum.StatusBarTimerDirection.RemainingTime,
    "Fills count down with the bar")
assert(command.fill == "Interface\\Buttons\\WHITE8X8", "Fills use the chosen texture")
db.swingIcon, db.barCountdown, db.statusbar = false, false, "default"
before = configurations
combat = true
db.swingColorFury = "red"
assert(not display:Apply(db) and configurations == before, "Seal colors change outside combat only")
combat = false
db.swingSealColors = false
assert(display:Apply(db) and not fills.container.enabled and fills.container.shown == false,
    "Off: the fills hide, not just stop updating")
assert(present.bar.fillColor[4] == 1 and present.bar.level == present.barLevel
    and present.overlay.level == present.overlayLevel, "Off: the bar is drawn as before")
db.swingSealColors, db.displayStyle = true, "bar"
db.displayStyle = "swing"
assert(display:Apply(db) and fills.container.shown == true, "Back on: the fills show again")
db.displayStyle = "bar"
assert(display:Apply(db) and not fills.container.enabled and fills.container.shown == false
    and present.bar.fillColor[4] == 1, "Seal colors are for the swing bar only, and hide on other layouts")
-- A client that refuses the fills keeps the bar's own fill, and says so once.
failFills, db.displayStyle = true, "swing"
local messagesBefore = #messages
-- The second display's slots must not replace the first's in later checks.
local displaySlots = {}
for name, button in pairs(slots) do displaySlots[name] = button end
local refused = addon.CreateNativeDisplay(root, db, Message)
for name in pairs(slots) do slots[name] = displaySlots[name] end
assert(refused and refused.fills == nil and #messages == messagesBefore + 1
    and messages[#messages]:find("Seal colors unavailable", 1, true))
assert(refused.present.bar.fillColor[4] == 1 and refused.present.bar.level == refused.present.barLevel,
    "Without fills the bar keeps its own")
assert(refused:Apply(db) and #messages == messagesBefore + 1, "Not retried on each change")
failFills, db.swingSealColors, db.displayStyle = false, false, "swing"
assert(display:Apply(db))
-- Icon layouts: the segmented border, with its own sets.
db.echoBorder, db.displayStyle = true, "icon"
assert(display:Apply(db) and (Active()) == "Border" and display.present.bar.point[5] == -5)
assert(display.present.echoBase.texture:find("BorderBase", 1, true))
db.displayStyle = "essential"
assert(display:Apply(db) and (Active()) == "BorderIn" and display.present.bar.point[5] == -2)
db.echoBorder = false
assert(display:Apply(db) and Active() == nil)
-- Small icon layout: the middle emblem replaces the seal name, not the warning.
db.displayStyle, db.echoPosition, db.showMissingText = "bar", "middle", true
assert(addon.ShowsPart(db, "showSealName") and display:Apply(db))
assert(slots.Seal.spellName == false and not display.present.name.shown and display.missing.name.shown)
assert(display.present.echoBase.shown and not display.missing.echoBase.shown)
db.showMissingText = false
assert(display:Apply(db) and display.missing.echoBase.shown and not display.missing.name.shown)
db.showMissingText, db.echoPosition = true, "above"
assert(display:Apply(db) and slots.Seal.spellName and display.present.name.shown and display.missing.echoBase.shown)
db.echoPosition, db.echoEmblem = "middle", "none"
assert(display:Apply(db) and slots.Seal.spellName and display.present.name.shown, "None brings the name back")
db.echoPulse, db.displayStyle, db.echoEmblem = false, "bar", "gems"
assert(display:Apply(db))
local _, gems = Active()
assert(gems == echo.sets.Gems and not gems.burst.enabled and not gems.pulser.shown)
assert(math.abs(gems.frame.point[4] * gems.frame.scale - (32 + db.barWidth / 2)) < 1e-6)
for _, style in ipairs({"icon", "essential", "blizzard"}) do
    db.displayStyle = style
    assert(display:Apply(db) and Active() == nil, "Bar layouts only")
    assert(not display.present.echoBase.shown)
end
-- The Echo timer: built when first turned on, with Blizzard's countdown per Echo.
assert(echo.timer == nil and slots.EchoTimer1311703 == nil, "Nothing built while off")
db.displayStyle, db.echoEmblem, db.echoTimer = "swing", "crest", true
assert(display:Apply(db) and echo.timer.frame.shown and echo.timer.container.enabled)
assert(#echo.timer.texts == #addon.EchoSeals)
local echoRules = slots.EchoTimer1311703.textOptions.textFormatter.rules
assert(echoRules[1].format == "%d" and echoRules[1].rounding == 2,
    "Whole seconds rounded down like buff icons, even on the swing bar")
local function TimerPoint() return echo.timer.texts[1].point end
assert(TimerPoint()[1] == "LEFT" and TimerPoint()[2] == root and TimerPoint()[4] == 213 + 60 + 3
    and TimerPoint()[5] == -15, "Just right of the crest's wings")
assert(echo.timer.texts[1].font[2] == 12, "Sized with the emblem")
db.echoEmblem = "circles"
assert(display:Apply(db) and TimerPoint()[4] == 213 + 44 + 3, "Closer beside the narrower emblems")
local builtTexts = echo.timer.texts
db.displayStyle, db.echoBorder = "essential", true
assert(display:Apply(db) and echo.timer.texts == builtTexts
    and TimerPoint()[1] == "BOTTOM" and echo.timer.texts[1].font[2] == 12 and math.abs(TimerPoint()[5] - 2) < 1e-6,
    "Just above the icon's border")
db.echoTimer = false
assert(display:Apply(db) and not echo.timer.frame.shown and not echo.timer.container.enabled)
db.echoTimer, db.echoBorder = true, false
assert(display:Apply(db) and not echo.timer.frame.shown, "No timer without an emblem or border")
db.echoTimer = false
db.echoEmblem = "none"
-- The screen alert at 3 Echoes: off by default, on any layout, gated by stacks.
UIParent = Widget("UIParent")
local alertTimers = {}
C_Timer = {After = function(_, run) alertTimers[#alertTimers + 1] = run end}
db.displayStyle = "blizzard"
addon.UpdateEchoAlert(db, false, Message)
assert(db.echoAlert == false and slots.EchoAlert1311703 == nil, "Nothing built while off")
db.echoAlert, combat = true, true
addon.UpdateEchoAlert(db, false, Message)
assert(addon.EchoAlertPending and slots.EchoAlert1311703 == nil, "Waits for combat to end")
combat = false
addon.UpdateEchoAlert(db, false, Message)
assert(not addon.EchoAlertPending and #alertTimers == 0, "No sample while settings are closed")
local alertStrings = {}
for _, text in ipairs(fontStrings) do
    if rawget(text, "text") == addon.EchoAlertText then alertStrings[#alertStrings + 1] = text end
end
assert(#alertStrings == #addon.EchoSeals, "One text per Echo")
for _, seal in ipairs(addon.EchoSeals) do
    local options = slots["EchoAlert" .. seal.id].appOptions
    assert(options.minApplications == 3 and options.maxApplications == 4, "Only at 3 Echoes")
end
local alertFrame = alertStrings[1].point[2]
assert(alertFrame.shown and alertFrame.point[2] == UIParent and alertFrame.point[5] == 160)
assert(alertStrings[1].font[2] == 36)
-- Echoes outlive a seal change until a hit lands, so the alert also follows the
-- active seal, in combat too. Before a seal is known, every Echo alerts.
C_Spell = {GetSpellName = function(id) return "Seal " .. id end}
local function Alerting(id)
    local container = slots["EchoAlert" .. id].container
    assert(container.enabled)
    local holder = container.createdIn.createdIn
    assert(holder.createdIn == alertFrame, "Hidden from outside the pulse")
    return holder.shown
end
for _, seal in ipairs(addon.EchoSeals) do assert(Alerting(seal.id), "Unknown seal: every Echo alerts") end
combat = true
addon.UpdateEchoAlertSeal("Seal 20375")
assert(Alerting(1311703) and not Alerting(1311704), "Command's Echoes alert while Command is active")
addon.UpdateEchoAlertSeal("Seal 20154")
assert(not Alerting(1311703) and Alerting(1311704), "Switching to Righteousness ends Command's alert")
addon.UpdateEchoAlertSeal(nil)
assert(not Alerting(1311703) and Alerting(1311704), "Losing track of the seal does not bring it back")
addon.UpdateEchoAlertSeal("Seal 20920")
assert(Alerting(1311703), "Any rank; switching back alerts again")
addon.UpdateEchoAlertSeal("Seal 21082")
for _, seal in ipairs(addon.EchoSeals) do assert(not Alerting(seal.id), "Crusader stores no Echo") end
for _, seal in ipairs(addon.EchoSeals) do
    for _, group in ipairs(addon.SealGroups) do
        addon.UpdateEchoAlertSeal("Seal " .. group.base)
        assert(Alerting(seal.id) == (group.key == seal.seal))
    end
end
combat = false
-- Changing it with settings open shows a sample; only the last change's timer hides it.
db.echoAlertSize, db.echoAlertHeight = 50, -100
addon.UpdateEchoAlert(db, true, Message)
assert(alertFrame.point[5] == -100 and alertStrings[1].font[2] == 50)
local sample = fontStrings[#fontStrings].point[2]
assert(sample ~= alertFrame and sample.shown and sample.point[5] == -100 and #alertTimers == 1)
addon.UpdateEchoAlert(db, true, Message)
assert(#alertTimers == 1, "Other settings show no sample")
db.echoAlertHeight = 0
addon.UpdateEchoAlert(db, true, Message)
alertTimers[1]()
assert(sample.shown)
alertTimers[2]()
assert(not sample.shown)
-- The player's own message, on the alert and its sample.
db.echoAlertText = "Twist now"
addon.UpdateEchoAlert(db, true, Message)
assert(#alertTimers == 3 and sample.shown and fontStrings[#fontStrings].text == "Twist now")
for _, text in ipairs(alertStrings) do assert(text.text == "Twist now") end
db.echoAlertText = nil
addon.UpdateEchoAlert(db, true, Message)
assert(alertStrings[1].text == addon.EchoAlertText, "Empty brings back the default")
-- The Text settings style the alert, so changing them refreshes its sample too.
local fontBefore, timersBefore = db.font, #alertTimers
db.font = "skurri"
addon.UpdateEchoAlert(db, true, Message)
assert(#alertTimers == timersBefore + 1 and sample.shown, "A new font shows the sample")
assert(fontStrings[#fontStrings].font[1] == "Fonts\\SKURRI.TTF" and alertStrings[1].font[1] == "Fonts\\SKURRI.TTF",
    "The sample and the alert both use the chosen font")
-- Going back to the default clears the old font even where giving a text the
-- font object it already has changes nothing.
GameFontHighlightHugeOutline = {GetFont = function() return "Fonts\\FRIZQT__.TTF", 20, "OUTLINE" end}
for _, text in ipairs(alertStrings) do rawset(text, "SetFontObject", function() end) end
db.font = "default"
addon.UpdateEchoAlert(db, true, Message)
for _, text in ipairs(alertStrings) do
    assert(text.font[1] == "Fonts\\FRIZQT__.TTF" and text.font[2] == db.echoAlertSize and text.font[3] == "OUTLINE",
        "The alert drops its earlier font")
end
local alertFonts, sampleFont = addon.DescribeEchoAlertFonts()
assert(alertFonts == sampleFont and alertFonts:find("FRIZQT", 1, true), "Status reports the fonts really used")
GameFontHighlightHugeOutline = nil
db.font = fontBefore
-- Closing settings ends the sample at once and leaves the real alert alone.
addon.UpdateEchoAlert(db, true, Message)
assert(sample.shown and alertFrame.shown)
addon.HideEchoAlertSample()
assert(not sample.shown and alertFrame.shown, "Only the sample ends with settings")
db.echoAlert = false
addon.UpdateEchoAlert(db, true, Message)
assert(not alertFrame.shown and not sample.shown)
db.displayStyle = "icon"
failGroup = true
assert(addon.CreateNativeDisplay(root, db, Message) == nil)
assert(messages[#messages]:find("using estimated tracker", 1, true))
io.write("Native display integration tests passed.\n")
