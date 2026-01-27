-- IndiaFOSS Easter Egg - triggered by shaking the Playdate

local gfx <const> = playdate.graphics

IndiaFossEasterEgg = {
    image = nil,
    hideTimer = nil,
    previousState = nil,
    previousHandlers = nil,
}

function IndiaFossEasterEgg.init()
    IndiaFossEasterEgg.image = gfx.image.new("images/indiafoss")
end

function IndiaFossEasterEgg.show()
    -- Don't trigger if already showing or in error state
    if State.currentState == State.INDIAFOSS_VIEW or
       State.currentState == State.TIMEZONE_ERROR or
       State.currentState == State.LOADING then
        return
    end

    -- Store previous state
    IndiaFossEasterEgg.previousState = State.currentState

    -- Switch to easter egg state
    State.currentState = State.INDIAFOSS_VIEW

    -- Pop current handlers (we don't want any input)
    playdate.inputHandlers.pop()

    -- Start 10 second timer to auto-hide
    IndiaFossEasterEgg.hideTimer = playdate.timer.new(10000, function()
        IndiaFossEasterEgg.hide()
    end)
end

function IndiaFossEasterEgg.hide()
    if IndiaFossEasterEgg.hideTimer then
        IndiaFossEasterEgg.hideTimer:remove()
        IndiaFossEasterEgg.hideTimer = nil
    end

    -- Restore previous state
    local returnState = IndiaFossEasterEgg.previousState or State.MAIN_MENU
    State.currentState = returnState
    IndiaFossEasterEgg.previousState = nil

    -- Push appropriate handlers for the return state
    if returnState == State.MAIN_MENU then
        playdate.inputHandlers.push(InputHandlers.mainMenuHandlers)
    elseif returnState == State.SCHEDULE_VIEW then
        playdate.inputHandlers.push(InputHandlers.scheduleHandlers)
    elseif returnState == State.QR_VIEW then
        playdate.inputHandlers.push(InputHandlers.qrHandlers)
    elseif returnState == State.DEVROOMS_VIEW then
        playdate.inputHandlers.push(InputHandlers.devroomsHandlers)
    elseif returnState == State.MAP_VIEW then
        playdate.inputHandlers.push(InputHandlers.mapHandlers)
    elseif returnState == State.STANDS_VIEW then
        playdate.inputHandlers.push(InputHandlers.standsHandlers)
    elseif returnState == State.SAVED_VIEW then
        playdate.inputHandlers.push(InputHandlers.savedHandlers)
    elseif returnState == State.ABOUT_VIEW then
        playdate.inputHandlers.push(InputHandlers.qrHandlers)
    end
end

function IndiaFossEasterEgg.draw()
    gfx.clear(gfx.kColorWhite)
    if IndiaFossEasterEgg.image then
        IndiaFossEasterEgg.image:draw(0, 0)
    end
end
