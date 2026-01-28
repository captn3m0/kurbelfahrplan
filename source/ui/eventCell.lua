-- Shared event cell and section header drawing utilities

local gfx <const> = playdate.graphics

-- Day constants (FOSDEM 2026: Jan 31 = Day 1, Feb 1 = Day 2)
local DAY1_MONTH <const> = 1   -- January
local DAY2_MONTH <const> = 2   -- February

EventCell = {
    timeFont = nil,
    regularFont = nil,
    timeScale = 1.8,
}

function EventCell.init()
    EventCell.timeFont = gfx.font.new("fonts/Blades of Steel")
    EventCell.regularFont = gfx.getSystemFont()
end

-- Draw a single event cell
function EventCell.draw(event, selected, x, y, width, height)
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

    -- Draw time with custom font (scaled up)
    gfx.setFont(EventCell.timeFont)
    local timeWidth, timeHeight = gfx.getTextSize(timeStr)
    local timeImg = gfx.image.new(timeWidth, timeHeight)
    gfx.pushContext(timeImg)
    gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
    gfx.drawText(timeStr, 0, 0)
    gfx.popContext()
    local scaledWidth = math.floor(timeWidth * EventCell.timeScale)
    local scaledHeight = math.floor(timeHeight * EventCell.timeScale)
    timeImg:drawScaled(x + 4, y + (height - scaledHeight) / 2, EventCell.timeScale)

    -- Draw summary with regular font
    gfx.setFont(EventCell.regularFont)
    local summaryX = x + 4 + scaledWidth + 8
    local summaryWidth = width - summaryX
    gfx.drawTextInRect(summary, summaryX, y + 2, summaryWidth, height, nil, "...", kTextAlignment.left)

    gfx.setImageDrawMode(gfx.kDrawModeCopy)
end

-- Draw a day section header
function EventCell.drawSectionHeader(sectionEvents, x, y, width, height)
    local dayNumber = 1
    if sectionEvents and sectionEvents[1] and sectionEvents[1].DTSTART then
        dayNumber = (sectionEvents[1].DTSTART.month == DAY2_MONTH) and 2 or 1
    end

    local dayText = "Day " .. dayNumber
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(x, y, width, height)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawTextAligned(dayText, x + width / 2, y + 4, kTextAlignment.center)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)
end

-- Get day number from event (1 or 2)
function EventCell.getDayFromEvent(event)
    if event and event.DTSTART and event.DTSTART.month then
        return (event.DTSTART.month == DAY2_MONTH) and 2 or 1
    end
    return 1
end

-- Split events into day1 and day2 tables
function EventCell.splitByDay(events)
    local day1Events = {}
    local day2Events = {}

    for _, event in ipairs(events) do
        if event.DTSTART and event.DTSTART.month then
            if event.DTSTART.month == DAY1_MONTH then
                table.insert(day1Events, event)
            elseif event.DTSTART.month == DAY2_MONTH then
                table.insert(day2Events, event)
            end
        end
    end

    return day1Events, day2Events
end

-- Configure gridview sections from day-split events
function EventCell.configureSections(gridview, day1Events, day2Events, dayFilter)
    local sectionEvents = {}
    local sectionCount = 0

    if dayFilter == State.DAY_FILTER_BOTH then
        if #day1Events > 0 then
            sectionCount = sectionCount + 1
            sectionEvents[sectionCount] = day1Events
        end
        if #day2Events > 0 then
            sectionCount = sectionCount + 1
            sectionEvents[sectionCount] = day2Events
        end
    elseif dayFilter == State.DAY_FILTER_DAY1 then
        if #day1Events > 0 then
            sectionCount = 1
            sectionEvents[1] = day1Events
        end
    elseif dayFilter == State.DAY_FILTER_DAY2 then
        if #day2Events > 0 then
            sectionCount = 1
            sectionEvents[1] = day2Events
        end
    end

    if sectionCount == 0 then
        gridview:setNumberOfSections(1)
        gridview:setNumberOfRowsInSection(1, 0)
    else
        gridview:setNumberOfSections(sectionCount)
        for i = 1, sectionCount do
            gridview:setNumberOfRowsInSection(i, #sectionEvents[i])
        end
    end

    return sectionEvents, sectionCount
end
