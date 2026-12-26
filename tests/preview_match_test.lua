-- The settings sample and the native display are drawn by separate code. This
-- draws both on recording widgets and checks that every layout looks the same.
local now = 5000
local methods = {}
local meta = {__index = function(_, key)
    if methods[key] then return methods[key] end
    if type(key) == "string" and key:match("^%u") then return function() end end
end}
local function Widget(kind, parent)
    return setmetatable({kind = kind, parent = parent, shown = true, points = {}, look = {}, scripts = {}}, meta)
end
for _, kind in ipairs({"Texture", "FontString", "MaskTexture", "AnimationGroup", "Animation"}) do
    methods["Create" .. kind] = function(self) return Widget(kind, self) end
end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(shown) self.shown = shown and true or false end
function methods:SetParent(parent) self.parent = parent end
function methods:GetParent() return self.parent end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetSize(width, height) self.look.size = width .. "x" .. height end
function methods:ClearAllPoints() self.points = {} end
function methods:SetPoint(point, target, relative, x, y)
    if type(target) ~= "table" then target, relative, x, y = self.parent, point, target, relative end
    self.points[#self.points + 1] = {point, target, relative, x or 0, y or 0}
end
function methods:SetAllPoints(target) self.points = {{"ALL", target or self.parent, "", 0, 0}} end
function methods:SetTexture(texture) self.look.texture = tostring(texture) end
methods.SetAtlas = methods.SetTexture
function methods:SetColorTexture(...) self.look.texture = table.concat({...}, ",") end
function methods:SetTexCoord(...) self.look.coords = table.concat({...}, ",") end
function methods:SetVertexColor(...) self.look.color = table.concat({...}, ",") end
function methods:SetBackdropBorderColor(...) self.look.color = table.concat({...}, ",") end
function methods:AddMaskTexture() self.look.masks = (self.look.masks or 0) + 1 end
function methods:RemoveMaskTexture() self.look.masks = self.look.masks - 1 end
function methods:SetStatusBarTexture(texture)
    self.fill = self.fill or Widget("Fill", self)
    self.look.fill = texture
end
function methods:GetStatusBarTexture()
    local bar = self
    self.fill = self.fill or Widget("Fill", self)
    self.fill.SetAtlas = function(_, atlas) bar.look.fill = atlas end
    return self.fill
end
function methods:SetStatusBarColor(red, green, blue) self.look.color = table.concat({red, green, blue}, ",") end
function methods:SetFontObject(object) self.look.font, self.look.textColor = object, nil end
function methods:SetTextColor(...) self.look.textColor = table.concat({...}, ",") end
function methods:SetText(text) self.text = text end
function methods:GetFont() return "default.ttf", 12, "" end
function methods:SetFont() return true end
function methods:GetFrameLevel() return 1 end
function methods:GetEffectiveScale() return 1 end
function methods:GetCenter() return 0, 0 end
function methods:SetScript(event, handler) self.scripts[event] = handler end
function methods:AddAuraSlot(_, _, options) options.initializeFrame(Widget("Button", self)) end
methods.AddAuraGroup = methods.AddAuraSlot
local root
CreateFrame = function(kind, name, parent)
    local frame = Widget(kind, parent)
    if name == "PallySealCooldownsFrame" then root = frame end
    return frame
end
UIParent, DEFAULT_CHAT_FRAME = Widget("UIParent"), Widget("Chat")
SlashCmdList, UISpecialFrames = {}, {}
wipe = function(values) for key in pairs(values) do values[key] = nil end end
UnitClass = function() return "Paladin", "PALADIN" end
UnitAffectingCombat = function() return false end
UnitIsDeadOrGhost, InCombatLockdown = UnitAffectingCombat, UnitAffectingCombat
GetTime = function() return now end
C_Texture = {GetAtlasInfo = function(atlas) return {file = atlas} end}
C_Spell = {GetSpellName = function(id) return "Seal " .. id end, GetSpellTexture = function() return "icon" end}
C_UnitAuras = {GetAuraDataBySpellName = function() end}
PlaySound = function() end
SOUNDKIT = {RAID_WARNING = 1}
CustomAuraContainerAuraProcessingPolicy = {None = 0}
AuraContainerSortMethod, AuraContainerSortDirection = {Default = 0}, {Normal = 0}

local addon, native, apply = {}, nil, nil
for line in io.lines("PallySealCooldowns/PallySealCooldowns.toc") do
    local file = line:match("^(%w+%.lua)")
    if file then assert(loadfile("PallySealCooldowns/" .. file))("PallySealCooldowns", addon) end
end
addon.CreateMinimapButton, addon.RefreshSettings = function() end, function() end
addon.RegisterSettings = function(_, callback) apply = callback end
local create = addon.CreateNativeDisplay
addon.CreateNativeDisplay = function(...)
    native = create(...)
    return native
end
root.scripts.OnEvent(root, "ADDON_LOADED", "PallySealCooldowns")
assert(native, "The native display must build")

-- The sample's widgets are locals of the tracker file, read by name.
local sample, visited = {}, {}
local function Collect(func)
    if visited[func] then return end
    visited[func] = true
    for index = 1, 200 do
        local name, value = debug.getupvalue(func, index)
        if not name then break end
        if type(value) == "function" then Collect(value)
        elseif type(value) == "table" and getmetatable(value) == meta then sample[name] = sample[name] or value end
    end
end
Collect(addon.SetSettingsPreview)
Collect(root.scripts.OnUpdate)
for _, name in ipairs({"icon", "bar", "barBackground", "background", "border", "customBorder", "title", "timer"}) do
    assert(sample[name], "The tracker file no longer has a widget named " .. name)
end

local function Visible(region)
    while region do
        if not region.shown or region.alpha == 0 then return false end
        region = region.parent
    end
    return true
end
local function Look(region, names)
    if not Visible(region) then return "hidden" end
    local parts = {}
    for key, value in pairs(region.look) do parts[#parts + 1] = key .. "=" .. tostring(value) end
    table.sort(parts)
    for _, point in ipairs(region.points) do
        parts[#parts + 1] = string.format("%s>%s.%s %s,%s", point[1], names[point[2]] or "?", point[3], point[4], point[5])
    end
    return table.concat(parts, " ")
end
local function Compare(label, view, active)
    local names = {[root] = "root", [view.frame] = "root", [sample.icon] = "icon", [view.icon] = "icon",
        [sample.bar] = "bar", [view.bar] = "bar"}
    -- Blizzard fills in the active seal's icon and colors its timer.
    if active then sample.icon.look.texture, view.icon.look.texture = nil, nil end
    local pairsToMatch = {icon = {"icon", "icon"}, fill = {"bar", "bar"}, ["bar background"] = {"barBackground", "back"},
        backing = {"background", "backing"}, border = {"border", "border"}}
    -- The swing bar's fixed label is a widget of its own on the native display.
    if PallySealCooldownsDB.displayStyle ~= "swing" then pairsToMatch.name = {"title", "name"} end
    -- An empty bar has no visible fill to color.
    if not active then sample.bar.look.color, view.bar.look.color = nil, nil end
    for part, keys in pairs(pairsToMatch) do
        local shown, live = Look(sample[keys[1]], names), Look(view[keys[2]], names)
        assert(shown == live, label .. ": " .. part .. " differs\n  preview: " .. shown .. "\n  live:    " .. live)
    end
    local corner = view.edges[5]
    assert(Visible(sample.customBorder) == Visible(corner), label .. ": custom border shown on only one")
    if Visible(corner) then
        local shown, live = sample.customBorder.points[1], corner.points[1]
        assert(names[shown[2]] == names[live[2]] and shown[4] == live[4] and shown[5] == live[5],
            label .. ": custom border is placed differently")
    end
end

local db = PallySealCooldownsDB
local function Tick(time)
    now = time
    root.scripts.OnUpdate(root, 0.5)
end
local function Check(style, border)
    local label = style .. " with border " .. border
    db.displayStyle, db.border, db.swingIcon = style, border, true
    -- The Essential layout's own extras, so its bar and name are compared too.
    db.cdmShowBar, db.cdmShowName = true, true
    apply()
    local start = now + 1000
    now = start
    addon.SetSettingsPreview(true)
    -- The native display is hidden under the sample; show it to compare.
    native.stage.alpha = 1
    Tick(start)
    Compare(label .. ", active", native.present, true)
    Tick(start + 26)
    Compare(label .. ", refresh due", native.present, true)
    assert(sample.timer.text == (style == "swing" and "4.0" or "4"), label .. ": countdown differs from the native one")
    Tick(start + 31)
    Compare(label .. ", missing", native.missing, false)
    addon.SetSettingsPreview(false)
    Tick(start + 31.5)
    for name, region in pairs(sample) do
        if region.kind == "Texture" or region.kind == "FontString" or region.kind == "StatusBar" then
            assert(not Visible(region), label .. ": the sample's " .. name .. " stays after settings close")
        end
    end
end
for _, style in ipairs({"icon", "bar", "essential", "swing"}) do
    for _, border in ipairs({"default", "solid", "tooltip", "none"}) do Check(style, border) end
end

-- Without a seal the display is drawn inside a clip, which must not cut off what
-- reaches above the tracker: leftover slivers of an emblem looked like black lines.
local clipTop = native.clip.points[1]
assert(clipTop[2] == native.presence and clipTop[3] == "TOPRIGHT" and clipTop[4] == -1,
    "An active seal still shuts the missing-seal clip")
db.echoEmblem, db.echoPosition, db.border = "circles", "above", "default"
-- Keep the empty emblem on screen out of combat, to measure it.
db.echoHideEmpty = false
for _, style in ipairs({"bar", "swing"}) do
    for _, height in ipairs({15, 30, 60}) do
        db.displayStyle, db.swingHeight = style, height
        apply()
        local box = assert(addon.EchoLayout(db))
        -- The tallest emblem reaches 16 above its center at scale 1.
        assert(Visible(native.missing.echoBase) and box.y + 16 * box.scale <= clipTop[5],
            style .. ": the emblem above the bar is cut off without a seal")
    end
end
for _, style in ipairs({"icon", "bar", "essential"}) do
    db.displayStyle = style
    apply()
    assert(native.missing.border.points[1][5] <= clipTop[5], style .. ": the icon border is cut off without a seal")
end
-- The glow, raised by the bounce.
assert(20 + 8 <= clipTop[5], "The missing-seal alert is cut off")
io.write("Preview match tests passed.\n")
