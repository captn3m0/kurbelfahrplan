-- Warning screen for timezone validation errors

WarningScreen = {}

local gfx <const> = playdate.graphics

function WarningScreen.draw()
    gfx.clear(gfx.kColorWhite)

    local message = "Timezone must be set to\nCET (+01:00)"

    -- Draw a border box
    gfx.setColor(gfx.kColorBlack)
    gfx.drawRect(50, 80, 300, 80)

    -- Draw warning icon (simple exclamation)
    gfx.fillTriangle(200, 90, 190, 110, 210, 110)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(198, 94, 4, 10)
    gfx.fillRect(198, 106, 4, 4)

    -- Draw message
    gfx.setColor(gfx.kColorBlack)
    gfx.drawTextAligned(message, 200, 120, kTextAlignment.center)
end
