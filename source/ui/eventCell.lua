-- Shared event cell and section header drawing utilities

local gfx <const> = playdate.graphics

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
    local first = sectionEvents and sectionEvents[1]
    local dayText = first and ("Day " .. EventCell.getDayFromEvent(first)) or "No talks match these filters"
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(x, y, width, height)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawTextAligned(dayText, x + width / 2, y + 4, kTextAlignment.center)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)
end

function EventCell.getDayFromEvent(event)
    return (event and event.DAY) or 1
end

-- Split events into one list per conference day
function EventCell.splitByDay(events)
    local byDay = {}
    for i = 1, #Config.DAYS do
        byDay[i] = {}
    end
    for _, event in ipairs(events) do
        local list = byDay[EventCell.getDayFromEvent(event)]
        if list then
            table.insert(list, event)
        end
    end
    return byDay
end

-- Configure gridview sections from day-split events (filterDay nil = all days)
function EventCell.configureSections(gridview, byDay, filterDay)
    local sectionEvents = {}
    local sectionCount = 0

    for day, events in ipairs(byDay) do
        if #events > 0 and (filterDay == nil or filterDay == day) then
            sectionCount = sectionCount + 1
            sectionEvents[sectionCount] = events
        end
    end

    if sectionCount == 0 then
        -- Gridview rejects 0 rows, so keep one blank placeholder row
        gridview:setNumberOfSections(1)
        gridview:setNumberOfRowsInSection(1, 1)
    else
        gridview:setNumberOfSections(sectionCount)
        for i = 1, sectionCount do
            gridview:setNumberOfRowsInSection(i, #sectionEvents[i])
        end
    end

    return sectionEvents, sectionCount
end
