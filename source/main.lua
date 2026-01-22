-- FOSDEM 2026 Playdate Schedule Reader
-- Main entry point

-- Import CoreLibs
import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/ui"
import "CoreLibs/timer"
import "CoreLibs/nineslice"
import "CoreLibs/qrcode"

-- Import application modules
import "config"
import "utils/dateUtils"
import "utils/timeUtils"
import "data/persistence"
import "data/eventStore"
import "data/icsParser"
import "data/networkSync"
import "state"
import "ui/warningScreen"
import "ui/scheduleView"
import "ui/qrOverlay"
import "ui/devroomsFilter"
import "input/inputHandlers"

-- Local constants
local gfx <const> = playdate.graphics

-- Loading state message
local loadingMessage = "Loading..."

-- Deferred initialization flags (network requests must happen from playdate.update)
local needsInitialization = true
local initializationStarted = false
local needsRefresh = false

-- Setup System Menu
local function setupSystemMenu()
    local menu = playdate.getSystemMenu()

    menu:addMenuItem("Refresh Schedule", function()
        -- Set flag to trigger download in next update cycle
        -- (network requests must happen from playdate.update)
        needsRefresh = true
        State.currentState = State.LOADING
        loadingMessage = "Downloading..."
    end)

    menu:addMenuItem("Devrooms", function()
        if State.currentState == State.SCHEDULE_VIEW then
            State.currentState = State.DEVROOMS_VIEW
            DevroomsFilter.show()
            playdate.inputHandlers.push(InputHandlers.devroomsHandlers)
        end
    end)
end

-- Load and parse the schedule
function loadSchedule()
    loadingMessage = "Parsing schedule..."

    local events, error = parseICSFile(Config.ICS_FILE_PATH)

    if not events then
        loadingMessage = "Parse error:\n" .. (error or "Unknown error")
        print("Failed to parse ICS file: " .. (error or "unknown"))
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
    ScheduleView.init()
    DevroomsFilter.init()

    -- Set initial category to Main Track
    State.setToMainTrack()

    -- Switch to schedule view
    State.currentState = State.SCHEDULE_VIEW
    playdate.inputHandlers.push(InputHandlers.scheduleHandlers)

    print("Schedule loaded successfully!")
end

-- Application setup (called at load time - no network requests allowed here)
local function setup()
    -- Validate timezone
    if not isValidTimezone() then
        State.currentState = State.TIMEZONE_ERROR
        needsInitialization = false
        print("Invalid timezone detected")
        return
    end

    -- Setup system menu
    setupSystemMenu()

    -- Mark that we need to initialize (will happen in first update cycle)
    needsInitialization = true
    State.currentState = State.LOADING
    loadingMessage = "Loading..."
end

-- Deferred initialization (called from playdate.update - network requests allowed)
local function deferredInit()
    if initializationStarted then
        return
    end
    initializationStarted = true

    if NetworkSync.scheduleExists() then
        loadingMessage = "Loading schedule..."
        -- Use a timer to allow the loading screen to draw first
        playdate.timer.performAfterDelay(100, function()
            loadSchedule()
        end)
    else
        loadingMessage = "Downloading schedule..."
        NetworkSync.downloadSchedule(function(success, error)
            if success then
                loadSchedule()
            else
                loadingMessage = "Download failed:\n" .. (error or "Unknown error")
                print("Failed to download schedule: " .. (error or "unknown"))
            end
        end)
    end
end

-- Draw loading screen
local function drawLoadingScreen()
    gfx.clear(gfx.kColorWhite)

    -- Draw title
    gfx.drawTextAligned("*FOSDEM Schedule*", 200, 80, kTextAlignment.center)

    -- Draw loading message
    gfx.drawTextAligned(loadingMessage, 200, 120, kTextAlignment.center)

    -- Draw simple spinner animation
    local frame = math.floor(playdate.getCurrentTimeMilliseconds() / 200) % 4
    local spinnerChars = { "|", "/", "-", "\\" }
    gfx.drawTextAligned(spinnerChars[frame + 1], 200, 150, kTextAlignment.center)
end

-- Main update loop
function playdate.update()
    -- Run deferred initialization if needed (network requests must happen here)
    if needsInitialization and not initializationStarted then
        deferredInit()
    end

    -- Handle deferred refresh request
    if needsRefresh then
        needsRefresh = false
        NetworkSync.downloadSchedule(function(success, error)
            if success then
                loadSchedule()
            else
                loadingMessage = "Download failed:\n" .. (error or "Unknown error")
            end
        end)
    end

    -- Handle different states
    if State.currentState == State.TIMEZONE_ERROR then
        WarningScreen.draw()
    elseif State.currentState == State.LOADING then
        drawLoadingScreen()
    elseif State.currentState == State.SCHEDULE_VIEW then
        gfx.clear(gfx.kColorWhite)
        ScheduleView.draw()
    elseif State.currentState == State.QR_VIEW then
        gfx.clear(gfx.kColorWhite)
        ScheduleView.draw()  -- Draw schedule in background
        QROverlay.draw()     -- Draw overlay on top
    elseif State.currentState == State.DEVROOMS_VIEW then
        DevroomsFilter.draw()
    end

    -- Required for gridview animations, QR code generation, and timers
    playdate.timer.updateTimers()
end

-- Lifecycle callbacks
function playdate.gameWillTerminate()
    Persistence.saveHiddenCategories(State.hiddenCategories)
end

function playdate.deviceWillSleep()
    Persistence.saveHiddenCategories(State.hiddenCategories)
end

function playdate.deviceWillLock()
    Persistence.saveHiddenCategories(State.hiddenCategories)
end

-- Start the application
setup()
