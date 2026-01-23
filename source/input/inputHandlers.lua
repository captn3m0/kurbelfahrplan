-- Input handlers for different application states

InputHandlers = {
    crankAccumulator = 0,
}

-- Handlers for main menu
InputHandlers.mainMenuHandlers = {
    upButtonDown = function()
        MainMenu.gridview:selectPreviousRow(true)
    end,

    downButtonDown = function()
        MainMenu.gridview:selectNextRow(true)
    end,

    AButtonDown = function()
        local item = MainMenu.getSelectedItem()
        if item == "SCHEDULE" then
            State.currentState = State.SCHEDULE_VIEW
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.scheduleHandlers)
        elseif item == "SAVED" then
            State.currentState = State.SAVED_VIEW
            SavedView.refresh()
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.savedHandlers)
        elseif item == "DEVROOMS" then
            State.currentState = State.DEVROOMS_VIEW
            DevroomsFilter.show()
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.devroomsHandlers)
        elseif item == "MAPS" then
            State.currentState = State.MAP_VIEW
            MapView.loadCurrentMap()
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.mapHandlers)
        elseif item == "STANDS" then
            State.currentState = State.STANDS_VIEW
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.standsHandlers)
        elseif item == "ABOUT" then
            State.previousState = State.MAIN_MENU
            State.currentState = State.ABOUT_VIEW
            QROverlay.showGeneric({
                type = "about",
                id = "ABOUT",
                title = "Kurbelfahrplan",
                subtitle = nil,
                description = "Kurbelfahrplan is a FOSDEM schedule app for the Playdate made by Nemo. Made with help from Claude Code with lots of <3 in Berlin.\n\nCome find the author at the FOSS United + FLOSS/fund booth in Building K, Level 2 for an easter egg!",
                saveAble = false,
            })
            playdate.inputHandlers.pop()
            playdate.inputHandlers.push(InputHandlers.qrHandlers)
        end
    end,

    cranked = function(change, acceleratedChange)
        if change > 5 then
            MainMenu.gridview:selectNextRow(true)
        elseif change < -5 then
            MainMenu.gridview:selectPreviousRow(true)
        end
    end,
}

-- Handlers for main schedule view
InputHandlers.scheduleHandlers = {
    upButtonDown = function()
        ScheduleView.gridview:selectPreviousRow(false)
    end,

    downButtonDown = function()
        ScheduleView.gridview:selectNextRow(false)
    end,

    leftButtonDown = function()
        State.previousCategory()
    end,

    rightButtonDown = function()
        State.nextCategory()
    end,

    AButtonDown = function()
        local event = ScheduleView.getSelectedEvent()
        if event and event.EVENT_ID then
            State.previousState = State.SCHEDULE_VIEW
            State.currentState = State.QR_VIEW
            QROverlay.show(event)
            playdate.inputHandlers.push(InputHandlers.qrHandlers)
        end
    end,

    BButtonDown = function()
        State.currentState = State.MAIN_MENU
        playdate.inputHandlers.pop()
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
    end,

    cranked = function(change, acceleratedChange)
        InputHandlers.crankAccumulator = InputHandlers.crankAccumulator + change

        if InputHandlers.crankAccumulator > Config.CRANK_THRESHOLD then
            State.nextCategory()
            InputHandlers.crankAccumulator = 0
        elseif InputHandlers.crankAccumulator < -Config.CRANK_THRESHOLD then
            State.previousCategory()
            InputHandlers.crankAccumulator = 0
        end
    end,
}

-- Handlers for QR code overlay
InputHandlers.qrHandlers = {
    BButtonDown = function()
        QROverlay.hide()
        playdate.inputHandlers.pop()

        -- Return to appropriate state and push correct handlers
        local returnState = State.previousState or State.SCHEDULE_VIEW
        State.currentState = returnState
        State.previousState = nil

        if returnState == State.MAIN_MENU then
            playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
        elseif returnState == State.SCHEDULE_VIEW then
            playdate.inputHandlers.push(InputHandlers.scheduleHandlers)
        elseif returnState == State.SAVED_VIEW then
            SavedView.refresh()  -- Refresh in case save state changed
            playdate.inputHandlers.push(InputHandlers.savedHandlers)
        elseif returnState == State.STANDS_VIEW then
            playdate.inputHandlers.push(InputHandlers.standsHandlers)
        elseif returnState == State.MAP_VIEW then
            playdate.inputHandlers.push(InputHandlers.mapHandlers)
        end
    end,

    AButtonDown = function()
        QROverlay.toggleSave()
    end,

    cranked = function(change, acceleratedChange)
        QROverlay.scroll(change)
    end,

    -- Block navigation while overlay is visible
    upButtonDown = function() end,
    downButtonDown = function() end,
    leftButtonDown = function() end,
    rightButtonDown = function() end,
}

-- Handlers for devrooms filter view
InputHandlers.devroomsHandlers = {
    upButtonDown = function()
        DevroomsFilter.gridview:selectPreviousRow(false)
    end,

    downButtonDown = function()
        DevroomsFilter.gridview:selectNextRow(false)
    end,

    AButtonDown = function()
        DevroomsFilter.toggleSelectedCategory()
    end,

    BButtonDown = function()
        DevroomsFilter.hide()
        State.currentState = State.MAIN_MENU
        playdate.inputHandlers.pop()
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
        -- Ensure current category is still visible
        State.ensureValidCategory()
    end,

    cranked = function(change, acceleratedChange)
        -- Use crank for scrolling in filter view
        if change > 5 then
            DevroomsFilter.gridview:selectNextRow(false)
        elseif change < -5 then
            DevroomsFilter.gridview:selectPreviousRow(false)
        end
    end,
}

-- Handlers for saved view
InputHandlers.savedHandlers = {
    upButtonDown = function()
        SavedView.gridview:selectPreviousRow(false)
    end,

    downButtonDown = function()
        SavedView.gridview:selectNextRow(false)
    end,

    AButtonDown = function()
        local event = SavedView.getSelectedEvent()
        if event and event.EVENT_ID then
            State.previousState = State.SAVED_VIEW
            State.currentState = State.QR_VIEW
            QROverlay.show(event)
            playdate.inputHandlers.push(InputHandlers.qrHandlers)
        end
    end,

    BButtonDown = function()
        State.currentState = State.MAIN_MENU
        playdate.inputHandlers.pop()
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
    end,

    cranked = function(change, acceleratedChange)
        if change > 5 then
            SavedView.gridview:selectNextRow(false)
        elseif change < -5 then
            SavedView.gridview:selectPreviousRow(false)
        end
    end,
}

-- Handlers for stands view
InputHandlers.standsHandlers = {
    upButtonDown = function()
        StandsView.selectPreviousStand()
    end,

    downButtonDown = function()
        StandsView.selectNextStand()
    end,

    leftButtonDown = function()
        StandsView.previousLocation()
    end,

    rightButtonDown = function()
        StandsView.nextLocation()
    end,

    BButtonDown = function()
        State.currentState = State.MAIN_MENU
        playdate.inputHandlers.pop()
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
    end,

    cranked = function(change, acceleratedChange)
        if change > 5 then
            StandsView.selectNextStand()
        elseif change < -5 then
            StandsView.selectPreviousStand()
        end
    end,
}

-- Handlers for map view (direction keys handled in MapView.update for continuous panning)
InputHandlers.mapHandlers = {
    AButtonDown = function()
        MapView.nextMap()
    end,

    BButtonDown = function()
        State.currentState = State.MAIN_MENU
        playdate.inputHandlers.pop()
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
    end,

    cranked = function(change, acceleratedChange)
        -- Use crank to pan vertically
        MapView.pan(0, change / 2)
    end,
}
