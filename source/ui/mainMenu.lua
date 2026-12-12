-- Main menu screen with rounded rectangles

MainMenu = {
    gridview = nil,
    menuItems = { "SCHEDULE", "SAVED", "TRACKS", "ABOUT" },
    font = nil,
    image = nil,
}

local gfx <const> = playdate.graphics

local MENU_CELL_HEIGHT = 24
local MENU_CELL_SPACING = 8
local MENU_CORNER_RADIUS = 8
local MENU_INSET = 20

function MainMenu.init()
    MainMenu.font = gfx.font.new("fonts/quizshow")
    MainMenu.image = gfx.image.new("images/menu")

    MainMenu.gridview = playdate.ui.gridview.new(120, MENU_CELL_HEIGHT + MENU_CELL_SPACING)
    MainMenu.gridview:setNumberOfRows(#MainMenu.menuItems)
    MainMenu.gridview:setContentInset(MENU_INSET, MENU_INSET, MENU_INSET, MENU_INSET)
    MainMenu.gridview:setSelectedRow(1)

    function MainMenu.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local itemText = MainMenu.menuItems[row]
        if not itemText then return end

        local rectY = y
        local rectHeight = height - MENU_CELL_SPACING

        if selected then
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRoundRect(x, rectY, width, rectHeight, MENU_CORNER_RADIUS)
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        else
            gfx.setColor(gfx.kColorBlack)
            gfx.setLineWidth(3)
            gfx.drawRoundRect(x, rectY, width, rectHeight, MENU_CORNER_RADIUS)
            gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
        end

        gfx.pushContext()
        gfx.setFont(MainMenu.font)
        gfx.drawTextAligned(itemText, x + width / 2, rectY + (rectHeight / 2) - 6, kTextAlignment.center)
        gfx.popContext()

        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
end

function MainMenu.getSelectedItem()
    local row = MainMenu.gridview:getSelectedRow()
    return MainMenu.menuItems[row]
end

function MainMenu.draw()
    gfx.clear(gfx.kColorWhite)
    if MainMenu.image then
        MainMenu.image:draw(0, 0)
    end
    MainMenu.gridview:drawInRect(230, 0, 200, Config.SCREEN_HEIGHT)
end
