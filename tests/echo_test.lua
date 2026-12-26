local addon = {}
local secret = {}
issecretvalue = function(value) return value == secret end
C_Spell = {GetSpellName = function(id) return "Echo " .. id end}
local function Region()
    return setmetatable({}, {__index = function(_, key)
        if key == "SetShown" then return function(self, shown) self.shown = shown end end
        if key == "Hide" then return function(self) self.shown = false end end
        if key == "SetText" then return function(self, text) self.text = text end end
        if key == "SetTexture" then return function(self, texture) self.texture = texture end end
        if key == "SetVertexColor" then return function(self, ...) self.color = {...} end end
        if key == "Play" then return function(self) self.plays = (rawget(self, "plays") or 0) + 1 end end
        if key == "Stop" then return function(self) self.stops = (rawget(self, "stops") or 0) + 1 end end
        if key == "GetFrameLevel" then return function() return 5 end end
        if key:find("^Create") then return function() return Region() end end
        return function() end
    end})
end
CreateFrame = function() return Region() end
for _, file in ipairs({"SealLogic", "Appearance", "CooldownManager", "Echo"}) do
    assert(loadfile("PallySealCooldowns/" .. file .. ".lua"))("PallySealCooldowns", addon)
end

local db = {displayStyle = "swing", barWidth = 188}
addon.NormalizeDisplayOptions(db)
assert(db.echoEmblem == "none" and db.echoPulse and addon.EchoLayout(db) == nil, "Off by default")
local bad = {echoEmblem = "sparkles", echoPulse = false}
addon.NormalizeDisplayOptions(bad)
assert(bad.echoAlert == false and bad.echoAlertSize == 36 and bad.echoAlertHeight == 160)
bad.echoAlertSize, bad.echoAlertHeight, bad.echoAlertText = 500, -9999, "  "
addon.NormalizeDisplayOptions(bad)
assert(bad.echoAlertSize == 72 and bad.echoAlertHeight == -400, "Alert settings are kept in range")
assert(bad.echoAlertText == nil, "A blank message is the default")
assert(bad.echoEmblem == "none" and bad.echoBorder == false and bad.echoPulse == false)

-- Centered on the bar, sized by it, with every art file present.
db.echoEmblem = "crest"
local box = addon.EchoLayout(db)
assert(box.x == 213 and box.y == -15 and box.scale == 1 and box.width == 128 and box.height == 64)
db.swingWidth, db.swingHeight = 213, 60
assert(addon.EchoLayout(db).width <= 213 * 0.56, "Leaves room on a narrow bar")
db.swingWidth = 852
assert(addon.EchoLayout(db).scale < 1.61)
db.displayStyle = "bar"
box = addon.EchoLayout(db)
assert(box.x == 126 and box.y == -15 and box.width < 188 * 0.56)
assert(db.echoPosition == "middle" and addon.EchoReplacesName(db))
db.echoPosition = "above"
box = addon.EchoLayout(db)
assert(box.x == 126 and box.y - 16 * box.scale == -3 and not addon.EchoReplacesName(db))
db.displayStyle = "swing"
box = addon.EchoLayout(db)
assert(box.y - 16 * box.scale == 2 and not addon.EchoReplacesName(db), "Above the swing timer bar")
assert(addon.SwingLabelWidth(db) == addon.SwingSize(db) - 65, "The label has the whole bar")
db.echoPosition = "middle"
assert(addon.EchoLayout(db).y == -30 and not addon.EchoReplacesName(db), "Swing bar keeps its label")
assert(addon.SwingLabelWidth(db) < addon.SwingSize(db) - 65)
db.displayStyle, db.echoPosition = "bar", "middle"
for _, choice in ipairs(addon.EchoEmblems) do
    if choice.art then
        for _, file in ipairs({"Base", "Lit1", "Lit2", "Lit3", "Glow1", "Glow2", "Glow3", "Burst"}) do
            assert(io.open("PallySealCooldowns/Emblems/" .. choice.art .. file .. ".tga", "rb")):close()
        end
    end
end
for _, style in ipairs({"icon", "essential", "blizzard"}) do
    db.displayStyle = style
    assert(addon.EchoLayout(db) == nil, "Bar layouts only")
end
db.displayStyle = "swing"

-- The swing label stops short of the emblem.
db.displayStyle, db.swingWidth, db.swingHeight = "swing", 426, 30
assert(addon.SwingLabelWidth(db) == 213 - 64 - 5 - 12)
-- With the seal icon shown, the emblem centers on the fill after it.
db.swingIcon = true
local fillLeft, fillWidth = addon.SwingBarArea(db)
assert(fillLeft > addon.SwingInsetX and addon.EchoLayout(db).x == fillLeft + fillWidth / 2,
    "With the seal icon, the emblem centers on the fill")
db.swingIcon = nil
assert(addon.EchoLayout(db).x == 213, "Without it, on the bar")
db.echoEmblem = "none"
assert(addon.SwingLabelWidth(db) == 426 - 65)
db.echoEmblem = "crest"
assert(not addon.SwingNamesSeal(db))
-- The icon layouts have their own segmented border.
db.displayStyle, db.echoBorder = "icon", true
box = addon.EchoLayout(db)
assert(box.art == "Border" and box.x == 28 and box.y == -28 and math.abs(box.scale - 1.2) < 1e-9)
assert(addon.IconBarOffset(db) == -5, "The thin bar clears the border")
db.displayStyle, db.cdmIconSize = "essential", 40
box = addon.EchoLayout(db)
assert(box.art == "BorderIn" and box.x == 20 and box.y == -20 and math.abs(box.scale * 26.3 - 20) < 1e-9)
assert(addon.IconBarOffset(db) == -2 and not addon.EchoReplacesName(db))
db.displayStyle = "blizzard"
assert(addon.EchoLayout(db) == nil)
db.displayStyle, db.echoBorder = "swing", false
assert(addon.EchoLayout(db).art == "Crest", "Bars keep their emblem")
for _, art in ipairs({"Border", "BorderIn"}) do
    for _, file in ipairs({"Base", "Lit1", "Lit2", "Lit3", "Glow1", "Glow2", "Glow3", "Burst"}) do
        assert(io.open("PallySealCooldowns/Emblems/" .. art .. file .. ".tga", "rb")):close()
    end
end

-- Fallback and sample.
local echo = addon.CreateLegacyEcho(Region(), Region())
addon.LayoutLegacyEcho(echo, db)
assert(echo.base.shown and echo.base.texture:find("CrestBase", 1, true))
assert(#echo.parts == 10, "A glow, lit piece, and icon per Echo, and the burst")
local function Shown()
    local shown = {}
    for _, part in ipairs(echo.parts) do
        if part.frame.shown then shown[#shown + 1] = part.kind .. (part.piece or "") end
    end
    return table.concat(shown, " ")
end
db.displayStyle = "bar"
addon.CoverLegacyEcho(echo, db, true)
assert(echo.base.shown == false)
db.displayStyle = "swing"
addon.CoverLegacyEcho(echo, db, true)
assert(echo.base.shown, "Only the short bar's text covers the emblem")
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 1}, db)
assert(Shown() == "Glow1 Lit1" and echo.parts[2].texture.color[3] == 1)
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 2}, db)
assert(Shown() == "Glow1 Lit1 Glow2 Lit2" and not rawget(echo.pulse, "plays"))
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 3}, db)
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 3}, db)
assert(Shown() == "Glow1 Lit1 Glow2 Lit2 Glow3 Lit3 Burst" and echo.pulse.plays == 1)
db.echoPulse = false
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 3}, db)
assert(Shown() == "Glow1 Lit1 Glow2 Lit2 Glow3 Lit3" and echo.pulse.stops == 1)
addon.ShowLegacyEcho(echo, nil, db)
assert(Shown() == "")
-- The seal icon emblems also show the echoed seal's icon in each lit slot.
assert(io.open("PallySealCooldowns/Emblems/IconMask.tga", "rb")):close()
db.echoPulse = true
for _, choice in ipairs({{"circles", "Circles", true}, {"squares", "Squares", false}, {"circles", "Circles", true}}) do
    db.echoEmblem = choice[1]
    addon.LayoutLegacyEcho(echo, db)
    assert(echo.base.texture:find(choice[2] .. "Base", 1, true))
    addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 2}, db)
    assert(Shown() == "Glow1 Lit1 Icon1 Glow2 Lit2 Icon2", "Icons show with their lit pieces")
    for _, part in ipairs(echo.parts) do
        if part.kind == "Icon" then
            assert(part.texture.texture == 132347, "The Command Echo shows Seal of Command's icon")
            assert(part.masked == choice[3], "Circles mask the icon round; squares do not")
        end
    end
end
addon.ShowLegacyEcho(echo, {id = 1328206, stacks = 1}, db)
assert(echo.parts[3].texture.texture == 135960, "Another seal's Echo shows its own icon")
db.echoEmblem = "wax"
addon.LayoutLegacyEcho(echo, db)
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 3}, db)
assert(not Shown():find("Icon", 1, true), "Other emblems show no icons")
-- The active seal's box beside the seal icon emblems, in the other shape.
local labelWidth = addon.SwingLabelWidth(db)
assert(not addon.SealBoxAvailable(db) and addon.SealBoxLayout(db) == nil)
db.echoEmblem = "circles"
assert(addon.SealBoxAvailable(db) and addon.SealBoxLayout(db) == nil, "Off by default")
db.echoSealBox = true
box = addon.EchoLayout(db)
local sealBox = addon.SealBoxLayout(db)
assert(sealBox.art == "SquareBox" and not sealBox.round and sealBox.x == box.x - 62 * box.scale and sealBox.y == box.y)
assert(io.open("PallySealCooldowns/Emblems/SquareBoxBase.tga", "rb")):close()
assert(io.open("PallySealCooldowns/Emblems/CircleBoxBase.tga", "rb")):close()
assert(db.echoPosition == "middle" and addon.SwingLabelWidth(db) < labelWidth, "The label stays clear of the box")
addon.LayoutLegacyEcho(echo, db)
addon.CoverLegacyEcho(echo, db, false)
assert(echo.base.sealRing.shown and echo.base.sealRing.texture:find("SquareBoxBase", 1, true))
addon.ShowLegacySealBox(echo, 135957)
assert(echo.sealBox.frame.shown and echo.sealBox.icon.texture == 135957 and not echo.sealBox.masked)
addon.ShowLegacySealBox(echo, nil)
assert(not echo.sealBox.frame.shown, "Empty without a seal")
db.echoEmblem = "squares"
assert(addon.SealBoxLayout(db).art == "CircleBox" and addon.SealBoxLayout(db).round)
addon.LayoutLegacyEcho(echo, db)
assert(echo.sealBox.masked, "The round box masks the icon")
addon.CoverLegacyEcho(echo, db, true)
addon.ShowLegacySealBox(echo, 135957)
assert(echo.sealBox.frame.shown, "Only the small bar's middle emblem is covered")
db.echoEmblem = "wax"
addon.LayoutLegacyEcho(echo, db)
addon.CoverLegacyEcho(echo, db, false)
addon.ShowLegacySealBox(echo, 135957)
assert(not echo.base.sealRing.shown and not echo.sealBox.frame.shown, "Other emblems have no box")
-- Hiding the empty emblem: on by default, out of combat only, never with an Echo stored.
assert(db.echoHideEmpty == true and addon.EchoIdle(db, false, false, nil), "On by default")
db.echoHideEmpty = false
addon.NormalizeDisplayOptions(db)
assert(db.echoHideEmpty == false and not addon.EchoIdle(db, false, false, nil), "Turning it off is kept")
db.echoHideEmpty, db.echoEmblem = true, "circles"
assert(addon.EchoIdle(db, false, false, nil))
assert(not addon.EchoIdle(db, true, false, nil), "Always shown in combat")
assert(not addon.EchoIdle(db, false, true, nil), "Unreadable auras keep it")
assert(not addon.EchoIdle(db, false, false, {id = 1311703, stacks = 1}), "Stored Echoes keep it")
addon.LayoutLegacyEcho(echo, db)
addon.CoverLegacyEcho(echo, db, false, true)
addon.ShowLegacySealBox(echo, nil)
assert(not echo.base.shown and not echo.base.sealRing.shown, "The empty emblem and box hide")
addon.ShowLegacySealBox(echo, 135957)
assert(not echo.base.shown and echo.base.sealRing.shown and echo.sealBox.frame.shown, "A box with a seal stays")
addon.CoverLegacyEcho(echo, db, false, false)
addon.ShowLegacySealBox(echo, nil)
assert(echo.base.shown and echo.base.sealRing.shown, "Both return")
db.echoHideEmpty, db.echoEmblem = false, "wax"
addon.LayoutLegacyEcho(echo, db)
addon.CoverLegacyEcho(echo, db, false)
db.echoSealBox = false

-- The Echo timer: off by default, gone with the Echo.
GetTime = function() return 100 end
assert(db.echoTimer == false)
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 1, expires = 112.4}, db)
assert(not echo.timer.shown, "Off by default")
db.echoTimer = true
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 1, expires = 112.4}, db)
assert(echo.timer.shown and echo.timer.text == 12, "Rounds down, like the game's buff icons")
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 1}, db)
assert(not echo.timer.shown, "No timer without a readable end time")
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 1, expires = 100}, db)
assert(not echo.timer.shown, "No timer at zero")
addon.ShowLegacyEcho(echo, addon.SampleEcho(2.5), db)
assert(echo.timer.shown and echo.timer.text == 14, "The sample shows it too")
addon.ShowLegacyEcho(echo, nil, db)
assert(not echo.timer.shown)
db.echoTimer = false

local aura = {applications = 2}
assert(addon.FindEcho(function(_, name) return name == "Echo 1311703" and aura or nil end).stacks == 2)
aura.applications = secret
assert(addon.FindEcho(function(_, name) return name == "Echo 1311703" and aura or nil end).stacks == 1)
assert(addon.FindEcho(function() return secret end) == nil and addon.FindEcho(function() error("x") end) == nil)

assert(addon.SampleEcho(0) == nil and addon.SampleEcho(2).stacks == 1 and addon.SampleEcho(6).stacks == 3)
assert(addon.SampleEcho(10).id == addon.EchoSeals[2].id)
-- Without the talent (another spec or talent build), nothing of the Echoes shows.
assert(addon.EchoTalentMissing == false and addon.UpdateEchoTalent() == false, "No API keeps the emblem")
local asked
IsPlayerSpell = function(id) asked = id; return false end
db.displayStyle, db.echoEmblem, db.echoSealBox, db.echoPosition = "bar", "circles", true, "middle"
assert(addon.UpdateEchoTalent() and addon.EchoTalentMissing and asked == 1310735)
assert(addon.UpdateEchoTalent() == false, "Reports only changes")
assert(addon.EchoLayout(db) == nil and addon.SealBoxLayout(db) == nil)
assert(not addon.EchoReplacesName(db), "The short bar shows the seal name again")
assert(addon.EchoArtLayout(db) and addon.SealBoxAvailable(db), "Settings still offer the emblem's options")
echo = addon.CreateLegacyEcho(Region(), Region())
addon.LayoutLegacyEcho(echo, db)
addon.CoverLegacyEcho(echo, db, false)
addon.ShowLegacyEcho(echo, {id = 1311703, stacks = 3}, db)
assert(not echo.base.shown and not echo.boxShown and Shown() == "")
db.displayStyle, db.echoBorder = "icon", true
assert(addon.EchoLayout(db) == nil and addon.IconBarOffset(db) == -2, "No border room on the icon")
IsPlayerSpell = function() return true end
assert(addon.UpdateEchoTalent() and not addon.EchoTalentMissing and addon.IconBarOffset(db) == -5)
-- Unreadable answers keep the emblem.
for _, answer in ipairs({function() return secret end, function() error("x") end,
    function() return nil end}) do
    IsPlayerSpell = answer
    assert(addon.UpdateEchoTalent() == false and not addon.EchoTalentMissing)
end
IsPlayerSpell = nil
assert(addon.EchoTalentName() == "Echo 1310735", "Named by the client")
C_Spell.GetSpellName = function() return secret end
assert(addon.EchoTalentName() == "Unsealed Wrath")
io.write("Echo tests passed.\n")
