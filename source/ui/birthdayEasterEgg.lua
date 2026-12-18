-- Birthday Easter Egg (29.12) - triggered by shaking the Playdate

local gfx <const> = playdate.graphics

BirthdayEasterEgg = {
    qrImage = nil,
    hideTimer = nil,
    previousState = nil,
    previousHandlers = nil,
}

function BirthdayEasterEgg.init()
    BirthdayEasterEgg.qrImage = gfx.image.new("images/signal")
end

function BirthdayEasterEgg.show()
    -- Don't trigger if already showing or in error state
    if State.currentState == State.BIRTHDAY_VIEW or
       State.currentState == State.TIMEZONE_ERROR or
       State.currentState == State.LOADING then
        return
    end

    -- Store previous state
    BirthdayEasterEgg.previousState = State.currentState

    -- Switch to easter egg state
    State.currentState = State.BIRTHDAY_VIEW

    -- Pop current handlers (we don't want any input)
    playdate.inputHandlers.pop()

    -- Auto-hide after 20 seconds, long enough to scan the QR code
    BirthdayEasterEgg.hideTimer = playdate.timer.new(20000, function()
        BirthdayEasterEgg.hide()
    end)
end

function BirthdayEasterEgg.hide()
    if BirthdayEasterEgg.hideTimer then
        BirthdayEasterEgg.hideTimer:remove()
        BirthdayEasterEgg.hideTimer = nil
    end

    -- Restore previous state
    local returnState = BirthdayEasterEgg.previousState or State.MAIN_MENU
    State.currentState = returnState
    BirthdayEasterEgg.previousState = nil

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

local BIRTHDAY_MONTH <const> = 12
local BIRTHDAY_DAY <const> = 29

function BirthdayEasterEgg.isBirthday()
    local now = playdate.getTime()
    return now.month == BIRTHDAY_MONTH and now.day == BIRTHDAY_DAY
end

function BirthdayEasterEgg.draw()
    gfx.clear(gfx.kColorWhite)

    local qrSize = 0
    if BirthdayEasterEgg.qrImage then
        qrSize = BirthdayEasterEgg.qrImage:getSize()
        BirthdayEasterEgg.qrImage:draw(400 - qrSize - 6, (240 - qrSize) / 2)
    end

    local headline = BirthdayEasterEgg.isBirthday() and "*Today is Nemo's birthday!*" or "*Nemo's birthday is on 29.12!*"
    local body = "Come celebrate with me at Recurse Center Assembly.\n\nScan to message me on Signal and find out where the party is.\n\nSignal: nemo.02"
    local textWidth = 400 - qrSize - 24
    local _, headlineHeight = gfx.drawTextInRect(headline, 10, 14, textWidth, 60)
    gfx.drawTextInRect(body, 10, 14 + headlineHeight + 12, textWidth, 240 - headlineHeight - 40)
end
