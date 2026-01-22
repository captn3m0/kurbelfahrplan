-- Event store for organizing and accessing parsed events

EventStore = {
    allEvents = {},
    eventsByCategory = {},
    categoryNames = {},
}

function EventStore.init(events)
    EventStore.allEvents = events or {}
    EventStore.eventsByCategory = {}
    EventStore.categoryNames = {}

    local categorySet = {}

    -- Build category map
    for _, event in ipairs(EventStore.allEvents) do
        local categories = event.CATEGORIES or {}
        for _, category in ipairs(categories) do
            if not categorySet[category] then
                categorySet[category] = true
                table.insert(EventStore.categoryNames, category)
            end
            if not EventStore.eventsByCategory[category] then
                EventStore.eventsByCategory[category] = {}
            end
            table.insert(EventStore.eventsByCategory[category], event)
        end
    end

    -- Sort category names alphabetically
    table.sort(EventStore.categoryNames)

    -- Sort events within each category by start time
    for _, catEvents in pairs(EventStore.eventsByCategory) do
        table.sort(catEvents, function(a, b)
            return (a.DTSTART_epoch or 0) < (b.DTSTART_epoch or 0)
        end)
    end

    print("EventStore initialized with " .. #EventStore.allEvents .. " events in " .. #EventStore.categoryNames .. " categories")
end

function EventStore.getEventsForCategory(category)
    return EventStore.eventsByCategory[category] or {}
end

function EventStore.getCategoryIndex(categoryName)
    for i, name in ipairs(EventStore.categoryNames) do
        if name == categoryName then
            return i
        end
    end
    return 1
end

function EventStore.getCategoryByIndex(index)
    return EventStore.categoryNames[index]
end

function EventStore.getCategoryCount()
    return #EventStore.categoryNames
end

-- Find the first event in a category where DTEND > current time
function EventStore.findFirstActiveEventIndex(category)
    local events = EventStore.getEventsForCategory(category)
    local currentEpoch = getCurrentEpoch()

    for i, event in ipairs(events) do
        if event.DTEND_epoch and event.DTEND_epoch > currentEpoch then
            return i
        end
    end
    return 1  -- Default to first event if all have ended
end
