-- Devrooms filter view for toggling category visibility

DevroomsFilter = {
    visible = false,
    gridview = nil,
}

local gfx <const> = playdate.graphics

function DevroomsFilter.init()
    DevroomsFilter.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    DevroomsFilter.gridview:setContentInset(0, 0, 0, 0)

    function DevroomsFilter.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local category = EventStore.getCategoryByIndex(row)
        if not category then return end

        local isHidden = State.hiddenCategories[category] == true
        local isMainTrack = category == Config.MAIN_TRACK

        if selected then
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(x, y, width, height)
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        else
            gfx.setColor(gfx.kColorWhite)
            gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
        end

        local checkbox
        if isMainTrack then
            checkbox = "[*]"  -- Always visible, locked
        elseif isHidden then
            checkbox = "[ ]"
        else
            checkbox = "[x]"
        end

        local displayText = checkbox .. " " .. category
        gfx.drawTextInRect(displayText, x + 4, y, width - 8, height, nil, "...", kTextAlignment.left)

        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
end

function DevroomsFilter.show()
    DevroomsFilter.visible = true
    DevroomsFilter.gridview:setNumberOfRows(EventStore.getCategoryCount())
    DevroomsFilter.gridview:setSelectedRow(1)
end

function DevroomsFilter.hide()
    DevroomsFilter.visible = false
    Persistence.saveHiddenCategories(State.hiddenCategories)
end

function DevroomsFilter.isVisible()
    return DevroomsFilter.visible
end

function DevroomsFilter.toggleSelectedCategory()
    local row = DevroomsFilter.gridview:getSelectedRow()
    local category = EventStore.getCategoryByIndex(row)

    if not category then return end

    -- Prevent hiding Main Track
    if category == Config.MAIN_TRACK then
        return
    end

    if State.hiddenCategories[category] then
        State.hiddenCategories[category] = nil
    else
        State.hiddenCategories[category] = true
    end
end

function DevroomsFilter.draw()
    if not DevroomsFilter.visible then return end

    gfx.clear(gfx.kColorWhite)

    -- Header
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawTextAligned("Devrooms Filter", 200, 8, kTextAlignment.center)

    -- Instructions
    gfx.setImageDrawMode(gfx.kDrawModeCopy)
    gfx.drawTextAligned("A: Toggle  B: Back", 200, Config.SCREEN_HEIGHT - 16, kTextAlignment.center)

    -- Gridview
    local gridY = Config.HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY - 20
    DevroomsFilter.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
end
