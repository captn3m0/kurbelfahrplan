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
local MENU_WIDTH = 140
local MENU_X = 236
local LOGO_COLUMN_WIDTH = 220

function MainMenu.init()
    MainMenu.font = gfx.font.new("fonts/quizshow")
    MainMenu.image = gfx.image.new("images/menu")

    MainMenu.gridview = playdate.ui.gridview.new(MENU_WIDTH, MENU_CELL_HEIGHT + MENU_CELL_SPACING)
    MainMenu.gridview:setNumberOfRows(#MainMenu.menuItems)
    MainMenu.gridview:setContentInset(0, 0, 0, 0)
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
    -- Logo centered in the left column, menu centered vertically on the right
    if MainMenu.image then
        local w, h = MainMenu.image:getSize()
        MainMenu.image:draw(math.floor((LOGO_COLUMN_WIDTH - w) / 2), math.floor((Config.SCREEN_HEIGHT - h) / 2))
    end
    local rowHeight = MENU_CELL_HEIGHT + MENU_CELL_SPACING
    local menuHeight = #MainMenu.menuItems * rowHeight
    local menuY = math.floor((Config.SCREEN_HEIGHT - menuHeight + MENU_CELL_SPACING) / 2)
    MainMenu.gridview:drawInRect(MENU_X, menuY, MENU_WIDTH, menuHeight)
end
