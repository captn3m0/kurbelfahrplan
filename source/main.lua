-- 40c3 Playdate Schedule Reader
-- Main entry point

-- Import CoreLibs
import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/ui"
import "CoreLibs/timer"
import "CoreLibs/nineslice"

-- Import application modules
import "config"
import "utils/dateUtils"
import "utils/timeUtils"
import "data/persistence"
import "data/eventStore"
import "data/abstracts"
import "data/eventParser"
import "state"
import "ui/warningScreen"
import "ui/mainMenu"
import "ui/eventCell"
import "ui/scheduleView"
import "ui/qrOverlay"
import "ui/devroomsFilter"
import "ui/mapView"
import "ui/standsView"
import "ui/savedView"
import "ui/birthdayEasterEgg"
import "input/inputHandlers"
import "utils/shaker"

-- Local constants
local gfx <const> = playdate.graphics

-- Loading state message
local loadingMessage = "Loading..."

-- Shaker for easter egg
local shaker = nil

-- Setup System Menu
local function setupSystemMenu()
    local menu = playdate.getSystemMenu()

    local function applyFilterChange()
        if State.isCategoryVisible(State.getCurrentCategory()) then
            State.ensureValidCategory()
            ScheduleView.updateRowCount()
            ScheduleView.scrollToActiveEvent()
        else
            State.setToMainTrack()
        end
    end

    menu:addOptionsMenuItem("Days", State.getDayFilterOptions(), State.dayFilter, function(value)
        State.dayFilter = value
        Persistence.saveDayFilter(value)
        applyFilterChange()
    end)

    menu:addOptionsMenuItem("Language", State.getLanguageOptions(), State.languageFilter, function(value)
        State.languageFilter = value
        Persistence.saveLanguageFilter(value)
        applyFilterChange()
    end)

    menu:addOptionsMenuItem("Time", { State.TIME_24H, State.TIME_12H }, State.timeFormat, function(value)
        State.timeFormat = value
        Persistence.saveTimeFormat(value)
    end)
end

-- Load and parse the schedule
function loadSchedule()
    loadingMessage = "Parsing schedule..."

    local events, error = parseScheduleFile("schedule.json")

    if not events then
        loadingMessage = "Parse error:\n" .. (error or "Unknown error")
        print("Failed to parse schedule: " .. (error or "unknown"))
        return
    end

    if #events == 0 then
        loadingMessage = "No events found in schedule"
        return
    end

    -- Initialize event store
    EventStore.init(events)

    -- Initialize state
    State.init()

    -- Initialize UI components
    EventCell.init()
    MainMenu.init()
    ScheduleView.init()
    DevroomsFilter.init()
    MapView.init()
    StandsView.init()
    SavedView.init()

    -- Set initial category to Main Track
    State.setToMainTrack()

    -- Switch to main menu
    State.currentState = State.MAIN_MENU
    playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)

    print("Schedule loaded successfully!")
end

-- Application setup (called at load time - no network requests allowed here)
local function setup()
    Abstracts.load()

    -- Menu options depend on the loaded schedule (languages)
    loadSchedule()
    setupSystemMenu()

    -- Initialize easter egg shaker
    BirthdayEasterEgg.init()
    shaker = Shaker.new(function()
        BirthdayEasterEgg.show()
    end, { sensitivity = Shaker.kSensitivityMedium, threshold = 0.5, samples = 40 })
    playdate.startAccelerometer()
    shaker:setEnabled(true)
end

-- Draw loading screen
local function drawLoadingScreen()
    gfx.clear(gfx.kColorWhite)

    -- Draw title
    gfx.drawTextAligned("*Kurbelfahrplan*", 200, 80, kTextAlignment.center)

    -- Draw loading message
    gfx.drawTextAligned(loadingMessage, 200, 120, kTextAlignment.center)

    -- Draw simple spinner animation
    local frame = math.floor(playdate.getCurrentTimeMilliseconds() / 200) % 4
    local spinnerChars = { "|", "/", "-", "\\" }
    gfx.drawTextAligned(spinnerChars[frame + 1], 200, 150, kTextAlignment.center)
end

-- Main update loop
function playdate.update()
    -- Handle different states
    if State.currentState == State.TIMEZONE_ERROR then
        WarningScreen.draw()
    elseif State.currentState == State.LOADING then
        drawLoadingScreen()
    elseif State.currentState == State.MAIN_MENU then
        MainMenu.draw()
    elseif State.currentState == State.SCHEDULE_VIEW then
        gfx.clear(gfx.kColorWhite)
        ScheduleView.draw()
    elseif State.currentState == State.QR_VIEW then
        gfx.clear(gfx.kColorWhite)
        ScheduleView.draw()  -- Draw schedule in background
        QROverlay.draw()     -- Draw overlay on top
    elseif State.currentState == State.DEVROOMS_VIEW then
        DevroomsFilter.draw()
    elseif State.currentState == State.MAP_VIEW then
        MapView.update()
        MapView.draw()
    elseif State.currentState == State.STANDS_VIEW then
        StandsView.draw()
    elseif State.currentState == State.ABOUT_VIEW then
        gfx.clear(gfx.kColorWhite)
        QROverlay.draw()
    elseif State.currentState == State.SAVED_VIEW then
        SavedView.draw()
    elseif State.currentState == State.BIRTHDAY_VIEW then
        BirthdayEasterEgg.draw()
    end

    -- Update shaker for easter egg detection
    if shaker then
        shaker:update()
    end

    -- Required for gridview animations, QR code generation, and timers
    playdate.timer.updateTimers()
end

-- Lifecycle callbacks
local function saveSettings()
    Persistence.saveHiddenCategories(State.hiddenCategories)
    Persistence.saveDayFilter(State.dayFilter)
    Persistence.saveLanguageFilter(State.languageFilter)
end

function playdate.gameWillTerminate()
    saveSettings()
end

function playdate.deviceWillSleep()
    saveSettings()
end

function playdate.deviceWillLock()
    saveSettings()
end

-- Start the application
setup()
