-- Saved talks view

SavedView = {
    gridview = nil,
}

local gfx <const> = playdate.graphics

-- Cache for saved events split by section
local sectionEvents = {}
local sectionCount = 0

function SavedView.init()
    SavedView.gridview = playdate.ui.gridview.new(0, Config.CELL_HEIGHT)
    SavedView.gridview:setContentInset(0, 0, 0, 0)
    SavedView.gridview:setSectionHeaderHeight(Config.CELL_HEIGHT)

    function SavedView.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local events = sectionEvents[section] or {}
        EventCell.draw(events[row], selected, x, y, width, height)
    end

    function SavedView.gridview:drawSectionHeader(section, x, y, width, height)
        EventCell.drawSectionHeader(sectionEvents[section], x, y, width, height)
    end
end

function SavedView.refresh()
    local savedItems = QROverlay.getSavedItems()

    -- Collect event IDs to look up
    local eventIds = {}
    for key, _ in pairs(savedItems) do
        local itemType, itemId = key:match("^(.+):(.+)$")
        if itemType == "event" and itemId then
            eventIds[itemId] = true
        end
    end

    -- Single scan to get all saved events
    local events = EventStore.getEventsById(eventIds)

    -- Split by day
    local day1Events = {}
    local day2Events = {}
    for _, event in ipairs(events) do
        local day = EventCell.getDayFromEvent(event)
        if day == 1 then
            table.insert(day1Events, event)
        else
            table.insert(day2Events, event)
        end
    end

    -- Sort by start time
    local function sortByTime(a, b)
        return (a.DTSTART_epoch or 0) < (b.DTSTART_epoch or 0)
    end
    table.sort(day1Events, sortByTime)
    table.sort(day2Events, sortByTime)

    -- Build sections (always show both days for saved view)
    sectionEvents, sectionCount = EventCell.configureSections(
        SavedView.gridview, day1Events, day2Events, State.DAY_FILTER_BOTH
    )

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
