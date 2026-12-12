-- Event store for organizing and accessing parsed events

EventStore = {
    allEvents = {},
    eventsByCategory = {},
    categoryNames = {},
    languages = {},  -- language codes, most common first
}

function EventStore.init(events)
    EventStore.allEvents = events or {}
    EventStore.eventsByCategory = {}
    EventStore.categoryNames = {}
    EventStore.languages = {}

    local categorySet = {}
    local languageCounts = {}

    -- Build category map
    for _, event in ipairs(EventStore.allEvents) do
        local category = event.CATEGORY
        if category and #category > 0 then
            if not categorySet[category] then
                categorySet[category] = true
                table.insert(EventStore.categoryNames, category)
            end
            if not EventStore.eventsByCategory[category] then
                EventStore.eventsByCategory[category] = {}
            end
            table.insert(EventStore.eventsByCategory[category], event)

            for code in pairs(event.LANGS or {}) do
                if not languageCounts[code] then
                    table.insert(EventStore.languages, code)
                end
                languageCounts[code] = (languageCounts[code] or 0) + 1
            end
        end
    end

    table.sort(EventStore.languages, function(a, b)
        if languageCounts[a] ~= languageCounts[b] then
            return languageCounts[a] > languageCounts[b]
        end
        return a < b
    end)

    -- Sort category names alphabetically
    table.sort(EventStore.categoryNames)

    -- Sort events within each category by start time
    for _, catEvents in pairs(EventStore.eventsByCategory) do
        table.sort(catEvents, function(a, b)
            return (a.DTSTART_epoch or 0) < (b.DTSTART_epoch or 0)
        end)
    end

    print("EventStore: " .. #EventStore.allEvents .. " events, " .. #EventStore.categoryNames .. " categories")
end

function EventStore.getLanguageName(code)
    return Config.LANGUAGE_NAMES[code] or string.upper(code)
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

-- Find events by IDs (single scan, returns list)
function EventStore.getEventsById(eventIds)
    local results = {}
    for _, event in ipairs(EventStore.allEvents) do
        if eventIds[event.EVENT_ID] then
            table.insert(results, event)
        end
    end
    return results
end
