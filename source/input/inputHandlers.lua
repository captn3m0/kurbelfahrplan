-- Input handlers for different application states

InputHandlers = {
    crankAccumulator = 0,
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
        if event and event.URL and #event.URL > 0 then
            State.currentState = State.QR_VIEW
            QROverlay.show(event.URL)
            playdate.inputHandlers.push(InputHandlers.qrHandlers)
        end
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
        State.currentState = State.SCHEDULE_VIEW
        playdate.inputHandlers.pop()
    end,

    -- Block other inputs while QR is visible
    AButtonDown = function() end,
    upButtonDown = function() end,
    downButtonDown = function() end,
    leftButtonDown = function() end,
    rightButtonDown = function() end,
    cranked = function() end,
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
        State.currentState = State.SCHEDULE_VIEW
        playdate.inputHandlers.pop()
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
