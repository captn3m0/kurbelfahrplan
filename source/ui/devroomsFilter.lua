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
        local isToggleAll = (row == 1)
        local category = nil
        local isChecked = false

        if isToggleAll then
            -- Check if all non-main-track categories are visible
            local allVisible = true
            for i = 1, EventStore.getCategoryCount() do
                local cat = EventStore.getCategoryByIndex(i)
                if cat and cat ~= Config.MAIN_TRACK and State.hiddenCategories[cat] then
                    allVisible = false
                    break
                end
            end
            isChecked = allVisible
        else
            category = EventStore.getCategoryByIndex(row - 1)
            if not category then return end
            local isHidden = State.hiddenCategories[category] == true
            isChecked = not isHidden
        end

        -- Draw selection highlight
        if selected then
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(x, y, width, height)
        end

        -- Radio button dimensions
        local outerRadius = 6
        local innerRadius = 3
        local circleX = x + 12
        local circleY = y + height / 2 - 3

        -- Draw outer circle
        if selected then
            gfx.setColor(gfx.kColorWhite)
        else
            gfx.setColor(gfx.kColorBlack)
        end
        gfx.drawCircleAtPoint(circleX, circleY, outerRadius)

        -- Draw inner filled circle if checked
        if isChecked then
            gfx.fillCircleAtPoint(circleX, circleY, innerRadius)
        end

        -- Draw text
        if selected then
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        else
            gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
        end

        local textX = x + 24
        local displayText = isToggleAll and "Toggle All (BEWARE)" or category
        gfx.drawTextInRect(displayText, textX, y, width - textX - 4, height, nil, "...", kTextAlignment.left)

        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
end

function DevroomsFilter.show()
    DevroomsFilter.visible = true
    DevroomsFilter.gridview:setNumberOfRows(EventStore.getCategoryCount() + 1)  -- +1 for Toggle All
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

    -- Row 1 is "Toggle All"
    if row == 1 then
        -- Check if all non-main-track categories are currently visible
        local allVisible = true
        for i = 1, EventStore.getCategoryCount() do
            local cat = EventStore.getCategoryByIndex(i)
            if cat and cat ~= Config.MAIN_TRACK and State.hiddenCategories[cat] then
                allVisible = false
                break
            end
        end

        -- Toggle all: if all visible, hide all; if any hidden, show all
        for i = 1, EventStore.getCategoryCount() do
            local cat = EventStore.getCategoryByIndex(i)
            if cat and cat ~= Config.MAIN_TRACK then
                if allVisible then
                    State.hiddenCategories[cat] = true
                else
                    State.hiddenCategories[cat] = nil
                end
            end
        end
        return
    end

    -- Regular category row (offset by 1 for Toggle All)
    local category = EventStore.getCategoryByIndex(row - 1)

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
    gfx.drawTextAligned("A: Toggle  B: Back", 200, Config.SCREEN_HEIGHT - 20, kTextAlignment.center)

    -- Gridview
    local gridY = Config.HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY - 22
    DevroomsFilter.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
end
