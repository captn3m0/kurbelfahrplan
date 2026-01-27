-- Saved talks view

SavedView = {
    gridview = nil,
}

local gfx <const> = playdate.graphics

-- Day constants
local DAY1_MONTH = 1   -- January
local DAY2_MONTH = 2   -- February

-- Cache for saved events split by section
local sectionEvents = { {}, {} }
local sectionCount = 0

-- Fonts
local timeFont = nil
local regularFont = nil

function SavedView.init()
    -- Load fonts
    timeFont = gfx.font.new("fonts/Blades of Steel")
    regularFont = gfx.getSystemFont()

    SavedView.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    SavedView.gridview:setContentInset(0, 0, 0, 0)
    SavedView.gridview:setSectionHeaderHeight(Config.CELL_HEIGHT)

    -- Override drawCell
    function SavedView.gridview:drawCell(section, row, column, selected, x, y, width, height)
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

        -- Draw time with custom font (scaled up)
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
    function SavedView.gridview:drawSectionHeader(section, x, y, width, height)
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

function SavedView.refresh()
    -- Get all saved event IDs
    local savedItems = QROverlay.getSavedItems()

    -- Split events by day
    local day1Events = {}
    local day2Events = {}

    -- Find events that are saved
    for key, _ in pairs(savedItems) do
        -- Parse key format "type:id"
        local itemType, itemId = key:match("^(.+):(.+)$")
        if itemType == "event" and itemId then
            -- Find this event in the EventStore
            local event = EventStore.getEventById(itemId)
            if event and event.DTSTART and event.DTSTART.month then
                if event.DTSTART.month == DAY1_MONTH then
                    table.insert(day1Events, event)
                elseif event.DTSTART.month == DAY2_MONTH then
                    table.insert(day2Events, event)
                end
            end
        end
    end

    -- Sort by start time
    table.sort(day1Events, function(a, b)
        return (a.DTSTART_epoch or 0) < (b.DTSTART_epoch or 0)
    end)
    table.sort(day2Events, function(a, b)
        return (a.DTSTART_epoch or 0) < (b.DTSTART_epoch or 0)
    end)

    -- Build sections
    sectionEvents = {}
    sectionCount = 0

    if #day1Events > 0 then
        sectionCount = sectionCount + 1
        sectionEvents[sectionCount] = day1Events
    end
    if #day2Events > 0 then
        sectionCount = sectionCount + 1
        sectionEvents[sectionCount] = day2Events
    end

    -- Configure gridview sections
    if sectionCount == 0 then
        SavedView.gridview:setNumberOfSections(1)
        SavedView.gridview:setNumberOfRowsInSection(1, 0)
    else
        SavedView.gridview:setNumberOfSections(sectionCount)
        for i = 1, sectionCount do
            SavedView.gridview:setNumberOfRowsInSection(i, #sectionEvents[i])
        end
    end

    -- Select first item
    if sectionCount > 0 and #sectionEvents[1] > 0 then
        SavedView.gridview:setSelection(1, 1, 1)
    end
end

function SavedView.getSelectedEvent()
    local section, row, _ = SavedView.gridview:getSelection()
    local events = sectionEvents[section] or {}
    return events[row]
end

function SavedView.hasSavedEvents()
    return sectionCount > 0
end

function SavedView.draw()
    gfx.clear(gfx.kColorWhite)

    -- Draw header
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, Config.HEADER_HEIGHT)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawTextInRect("Saved Talks", 8, 2, Config.SCREEN_WIDTH - 16, Config.HEADER_HEIGHT - 4, nil, "...", kTextAlignment.left)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)

    -- Draw gridview or empty message
    local gridY = Config.HEADER_HEIGHT
    local gridHeight = Config.SCREEN_HEIGHT - gridY

    if sectionCount == 0 then
        gfx.drawTextAligned("No saved talks yet.\nPress (A) on a talk to save it.",
            Config.SCREEN_WIDTH / 2, gridY + gridHeight / 2 - 20, kTextAlignment.center)
    else
        SavedView.gridview:drawInRect(0, gridY, Config.SCREEN_WIDTH, gridHeight)
    end
end
