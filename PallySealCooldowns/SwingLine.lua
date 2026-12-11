local _, addon = ...

-- A thin main-hand swing timer under the top border of the swing timer bar.
-- Like Blizzard's swing timer it follows PLAYER_SWING, whose duration is
-- readable in combat. The native display and the fallback/sample have a line
-- each, never inside a native aura button: those reject changes in combat.
local lines = {}
local driver
local registered, sampling = false, false
local duration, endTime
local sampleDuration = 2.6
local lineRGB = {0.6, 0.92, 1}

function addon.SwingLineShown(db)
    return db.displayStyle == "swing" and db.swingLine == true
end

-- From settings only: native geometry is secret.
function addon.StyleSwingLine(line, frame, db)
    local shown = addon.SwingLineShown(db)
    line:SetShown(shown)
    if not shown then return end
    local _, height = addon.SwingSize(db)
    -- Over the fill only, clear of the seal icon.
    local left, width = addon.SwingBarArea(db)
    line:SetSize(width, math.max(2, math.floor(height * 0.1 + 0.5)))
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -addon.SwingInsetY)
end

local function SetValue(value)
    for _, line in ipairs(lines) do line:SetValue(value) end
end

local function Update()
    local now = GetTime()
    if sampling then
        SetValue(now % sampleDuration / sampleDuration)
    elseif endTime and now < endTime then
        SetValue(1 - (endTime - now) / duration)
    else
        duration, endTime = nil, nil
        driver:SetScript("OnUpdate", nil)
        SetValue(0)
    end
end

local function Start(swing)
    if not addon.IsFiniteNumber(swing) or swing <= 0 then return end
    duration, endTime = swing, GetTime() + swing
    driver:SetScript("OnUpdate", Update)
end

local function OnEvent(_, event, swing, swingType)
    if event == "PLAYER_SWING" then
        local mainHand = Enum and Enum.PlayerSwingType and Enum.PlayerSwingType.MainHand or 0
        if addon.IsReadable(swingType) and swingType == mainHand then Start(swing) end
    elseif event == "WEAPON_SLOT_CHANGED" then
        -- Changing weapons restarts a swing in progress, as Blizzard's does.
        if endTime then
            local ok, speed = pcall(UnitAttackSpeed, "player")
            if ok then Start(speed) end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        duration, endTime = nil, nil
        Update()
    end
end
function addon.CreateSwingLine(parent, level)
    if not driver then
        driver = CreateFrame("Frame")
        driver:SetScript("OnEvent", OnEvent)
    end
    local line = CreateFrame("StatusBar", nil, parent)
    line:SetFrameLevel(level)
    line:EnableMouse(false)
    line:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    line:SetStatusBarColor(lineRGB[1], lineRGB[2], lineRGB[3], 1)
    line:SetMinMaxValues(0, 1)
    line:SetValue(0)
    line.back = line:CreateTexture(nil, "BACKGROUND")
    line.back:SetAllPoints(line)
    line.back:SetColorTexture(0, 0, 0, 0.65)
    line:Hide()
    lines[#lines + 1] = line
    return line
end

-- Listens only while the line is on; the settings sample loops a swing.
function addon.UpdateSwingLine(db, sample)
    local wanted = addon.SwingLineShown(db)
    if wanted ~= registered then
        registered = wanted
        for _, event in ipairs({"PLAYER_SWING", "WEAPON_SLOT_CHANGED", "PLAYER_ENTERING_WORLD"}) do
            pcall(wanted and driver.RegisterEvent or driver.UnregisterEvent, driver, event)
        end
        if not wanted then duration, endTime = nil, nil end
    end
    local running = wanted and sample == true
    if running == sampling then return end
    sampling = running
    if sampling then driver:SetScript("OnUpdate", Update) else Update() end
end
