-- Main schedule view using gridview

ScheduleView = {
    gridview = nil,
}

local gfx <const> = playdate.graphics

-- Day constants (FOSDEM 2026: Jan 31 = Day 1, Feb 1 = Day 2)
local DAY1_MONTH = 1   -- January
local DAY2_MONTH = 2   -- February

-- Cache for events split by section
local sectionEvents = { {}, {} }  -- [1] = Day 1 events, [2] = Day 2 events
local sectionCount = 1

-- Fonts
local timeFont = nil
local regularFont = nil

function ScheduleView.init()
    -- Load fonts
    timeFont = gfx.font.new("fonts/Blades of Steel")
    regularFont = gfx.getSystemFont()

    -- Create gridview with cell width 0 (full width) and appropriate height
    ScheduleView.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    ScheduleView.gridview:setContentInset(0, 0, 0, 0)
    ScheduleView.gridview:setSectionHeaderHeight(Config.CELL_HEIGHT)

    -- Override drawCell - now uses section to find the right event
    function ScheduleView.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local events = sectionEvents[section] or {}
        local event = events[row]
        if not event then return end

        local timeStr = formatTimeForDisplay(event.DTSTART)
        local summary = event.SUMMARY or "Untitled"

        if selected then
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(x, y, width, height)
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        else
            gfx.setColor(gfx.kColorWhite)
            gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
        end

        -- Draw time with xmen font (scaled up)
        gfx.setFont(timeFont)
        local timeWidth, timeHeight = gfx.getTextSize(timeStr)
        local scale = 1.8
        local timeImg = gfx.image.new(timeWidth, timeHeight)
        gfx.pushContext(timeImg)
        gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
        gfx.drawText(timeStr, 0, 0)
        gfx.popContext()
        local scaledWidth = math.floor(timeWidth * scale)
        local scaledHeight = math.floor(timeHeight * scale)
        timeImg:drawScaled(x + 4, y + (height - scaledHeight) / 2, scale)

        -- Draw summary with regular font
        gfx.setFont(regularFont)
        local summaryX = x + 4 + scaledWidth + 8
        local summaryWidth = width - summaryX
        gfx.drawTextInRect(summary, summaryX, y + 2, summaryWidth, height, nil, "...", kTextAlignment.left)

        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end

    -- Override drawSectionHeader for Day 1/Day 2 headers
    function ScheduleView.gridview:drawSectionHeader(section, x, y, width, height)
        -- Determine which day this section represents
        local dayNumber = 1
        local events = sectionEvents[section]
        if events and events[1] and events[1].DTSTART then
            dayNumber = (events[1].DTSTART.month == DAY2_MONTH) and 2 or 1
        end

        local dayText = "Day " .. dayNumber
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(x, y, width, height)
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawTextAligned(dayText, x + width / 2, y + 4, kTextAlignment.center)
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
end

-- Split events into sections by day and update the gridview
function ScheduleView.updateSections()
    local category = State.getCurrentCategory()
    if not category then
        sectionEvents = { {}, {} }
        sectionCount = 0
        ScheduleView.gridview:setNumberOfSections(1)
        ScheduleView.gridview:setNumberOfRowsInSection(1, 0)
        return
    end

    local allEvents = EventStore.getEventsForCategory(category)

    -- Split events by day
    local day1Events = {}
    local day2Events = {}

    for _, event in ipairs(allEvents) do
        if event.DTSTART and event.DTSTART.month then
            if event.DTSTART.month == DAY1_MONTH then
                table.insert(day1Events, event)
            elseif event.DTSTART.month == DAY2_MONTH then
                table.insert(day2Events, event)
            end
        end
    end

    -- Determine which sections to show based on day filter
    sectionEvents = {}
    sectionCount = 0

    if State.dayFilter == State.DAY_FILTER_BOTH then
        -- Show both days (each as a section if they have events)
        if #day1Events > 0 then
            sectionCount = sectionCount + 1
            sectionEvents[sectionCount] = day1Events
        end
        if #day2Events > 0 then
            sectionCount = sectionCount + 1
            sectionEvents[sectionCount] = day2Events
        end
    elseif State.dayFilter == State.DAY_FILTER_DAY1 then
        if #day1Events > 0 then
            sectionCount = 1
            sectionEvents[1] = day1Events
        end
    elseif State.dayFilter == State.DAY_FILTER_DAY2 then
        if #day2Events > 0 then
            sectionCount = 1
            sectionEvents[1] = day2Events
        end
    end

    -- Configure gridview sections
    if sectionCount == 0 then
        ScheduleView.gridview:setNumberOfSections(1)
        ScheduleView.gridview:setNumberOfRowsInSection(1, 0)
    else
        ScheduleView.gridview:setNumberOfSections(sectionCount)
        for i = 1, sectionCount do
            ScheduleView.gridview:setNumberOfRowsInSection(i, #sectionEvents[i])
        end
    end
end

function ScheduleView.updateRowCount()
    ScheduleView.updateSections()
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

    -- Find the first active event across all sections
    local currentEpoch = getCurrentEpoch()

    for section = 1, sectionCount do
        local events = sectionEvents[section] or {}
        if #events > 0 then
            for row, event in ipairs(events) do
                if event.DTEND_epoch and event.DTEND_epoch > currentEpoch then
                    ScheduleView.gridview:setSelection(section, row, 1)
                    return
                end
            end
        end
    end

    -- Default to first event in first section
    if sectionEvents[1] and #sectionEvents[1] > 0 then
        ScheduleView.gridview:setSelection(1, 1, 1)
    end
end

function ScheduleView.getSelectedEvent()
    local section, row, _ = ScheduleView.gridview:getSelection()
    local events = sectionEvents[section] or {}
    return events[row]
end

-- Get all events currently displayed (for compatibility)
function ScheduleView.getCurrentEvents()
    local allDisplayed = {}
    for i = 1, sectionCount do
        for _, event in ipairs(sectionEvents[i] or {}) do
            table.insert(allDisplayed, event)
        end
    end
    return allDisplayed
end

function ScheduleView.draw()
    -- Draw header (black background, white text)
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)

    local category = State.getCurrentCategory() or "No Category"
    local headerText = category

    -- Left-aligned header, wrap to two lines if needed
    gfx.drawTextInRect(headerText, 8, 2, Config.SCREEN_WIDTH - 16, Config.HEADER_HEIGHT - 4, nil, "...", kTextAlignment.left)

    -- Reset draw mode
    gfx.setImageDrawMode(gfx.kDrawModeCopy)

    -- Draw gridview (no sub-header anymore)
    local gridY = Config.HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY
    ScheduleView.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
end
