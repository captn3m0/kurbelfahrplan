-- Main schedule view using gridview

ScheduleView = {
    gridview = nil,
}

local gfx <const> = playdate.graphics

function ScheduleView.init()
    -- Create gridview with cell width 0 (full width) and appropriate height
    ScheduleView.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    ScheduleView.gridview:setContentInset(0, 0, 0, 0)

    -- Override drawCell
    function ScheduleView.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local events = ScheduleView.getCurrentEvents()
        local event = events[row]

        if not event then return end

        -- Draw selection highlight
        if selected then
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(x, y, width, height)
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        else
            gfx.setImageDrawMode(gfx.kDrawModeCopy)
        end

        -- Format time based on user preference
        local timeStr = formatTimeForDisplay(event.DTSTART)
        local summary = event.SUMMARY or "Untitled"
        local displayText = "[" .. timeStr .. "] " .. summary

        -- Draw with truncation if needed
        gfx.drawTextInRect(displayText, x + 4, y + 4, width - 8, height - 8, nil, "...", kTextAlignment.left)

        -- Reset draw mode
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
end

function ScheduleView.getCurrentEvents()
    local category = State.getCurrentCategory()
    if category then
        return EventStore.getEventsForCategory(category)
    end
    return {}
end

function ScheduleView.updateRowCount()
    local events = ScheduleView.getCurrentEvents()
    ScheduleView.gridview:setNumberOfRows(#events)
end

function ScheduleView.scrollToActiveEvent()
    local category = State.getCurrentCategory()
    if category then
        local activeIndex = EventStore.findFirstActiveEventIndex(category)
        ScheduleView.gridview:setSelectedRow(activeIndex)
        ScheduleView.gridview:scrollToRow(activeIndex)
    end
end

function ScheduleView.getSelectedEvent()
    local events = ScheduleView.getCurrentEvents()
    local row = ScheduleView.gridview:getSelectedRow()
    return events[row]
end

function ScheduleView.draw()
    -- Draw header (black background, white text)
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)

    local category = State.getCurrentCategory() or "No Category"
    local headerText = "< " .. category .. " >"
    gfx.drawTextAligned(headerText, 200, 8, kTextAlignment.center)

    -- Draw sub-header (location of selected event)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(0, Config.HEADER_HEIGHT, Config.SCREEN_WIDTH, Config.SUB_HEADER_HEIGHT)
    gfx.setColor(gfx.kColorBlack)

    local selectedEvent = ScheduleView.getSelectedEvent()
    if selectedEvent then
        local location = selectedEvent.LOCATION or "Unknown location"
        gfx.drawTextInRect(
            location,
            4,
            Config.HEADER_HEIGHT + 2,
            Config.SCREEN_WIDTH - 8,
            Config.SUB_HEADER_HEIGHT - 4,
            nil,
            "...",
            kTextAlignment.left
        )
    end

    -- Draw separator line
    gfx.drawLine(0, Config.HEADER_HEIGHT + Config.SUB_HEADER_HEIGHT - 1, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT + Config.SUB_HEADER_HEIGHT - 1)

    -- Draw gridview
    local gridY = Config.HEADER_HEIGHT + Config.SUB_HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY
    ScheduleView.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
end
