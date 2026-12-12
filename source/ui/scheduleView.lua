-- Main schedule view using gridview

ScheduleView = {
    gridview = nil,
}

local gfx <const> = playdate.graphics

-- Cache for events split by section
local sectionEvents = {}
local sectionCount = 0

function ScheduleView.init()
    ScheduleView.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    ScheduleView.gridview:setContentInset(0, 0, 0, 0)
    ScheduleView.gridview:setSectionHeaderHeight(Config.CELL_HEIGHT)

    function ScheduleView.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local events = sectionEvents[section] or {}
        EventCell.draw(events[row], selected, x, y, width, height)
    end

    function ScheduleView.gridview:drawSectionHeader(section, x, y, width, height)
        EventCell.drawSectionHeader(sectionEvents[section], x, y, width, height)
    end
end

function ScheduleView.updateRowCount()
    local category = State.getCurrentCategory()
    if not State.isCategoryVisible(category) then
        sectionEvents, sectionCount = EventCell.configureSections(ScheduleView.gridview, {}, nil)
        return
    end

    local allEvents = {}
    for _, event in ipairs(EventStore.getEventsForCategory(category)) do
        if State.eventMatchesLanguage(event) then
            table.insert(allEvents, event)
        end
    end
    sectionEvents, sectionCount = EventCell.configureSections(
        ScheduleView.gridview, EventCell.splitByDay(allEvents), State.getFilterDay()
    )
end

function ScheduleView.scrollToTop()
    if sectionCount > 0 and sectionEvents[1] and #sectionEvents[1] > 0 then
        ScheduleView.gridview:setSelection(1, 1, 1)
        ScheduleView.gridview:setScrollPosition(0, 0)
    end
end

function ScheduleView.scrollToActiveEvent()
    local category = State.getCurrentCategory()
    if not category or sectionCount == 0 then return end

    local currentEpoch = getCurrentEpoch()

    for section = 1, sectionCount do
        local events = sectionEvents[section] or {}
        for row, event in ipairs(events) do
            if event.DTEND_epoch and event.DTEND_epoch > currentEpoch then
                ScheduleView.gridview:setSelection(section, row, 1)
                return
            end
        end
    end

    -- Default to first event
    if sectionEvents[1] and #sectionEvents[1] > 0 then
        ScheduleView.gridview:setSelection(1, 1, 1)
    end
end

function ScheduleView.getSelectedEvent()
    local section, row, _ = ScheduleView.gridview:getSelection()
    local events = sectionEvents[section] or {}
    return events[row]
end

function ScheduleView.draw()
    -- Draw header
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)

    local category = State.getCurrentCategory()
    if not State.isCategoryVisible(category) then
        category = "No tracks selected"
    end
    local fontHeight = gfx.getSystemFont():getHeight()
    local textY = math.floor((Config.HEADER_HEIGHT - fontHeight) / 2)
    local inset = 8

    -- Arrows hint that left/right (or the crank) switches tracks
    if State.getVisibleCategoryCount() > 1 then
        local mid = Config.HEADER_HEIGHT / 2
        local right = Config.SCREEN_WIDTH
        gfx.setColor(gfx.kColorWhite)
        gfx.fillTriangle(6, mid, 14, mid - 6, 14, mid + 6)
        gfx.fillTriangle(right - 6, mid, right - 14, mid - 6, right - 14, mid + 6)
        inset = 22
    end

    gfx.drawTextInRect(category, inset, textY, Config.SCREEN_WIDTH - inset * 2, fontHeight, nil, "...", kTextAlignment.center)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)

    -- Draw gridview
    local gridY = Config.HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY
    ScheduleView.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
end
