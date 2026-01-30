-- Event store for organizing and accessing parsed events

-- Day constants (FOSDEM 2026: Jan 31 = Day 1, Feb 1 = Day 2)
local DAY1_MONTH = 1   -- January
local DAY2_MONTH = 2   -- February

EventStore = {
    allEvents = {},
    eventsByCategory = {},
    categoryNames = {},
    categoryDays = {},  -- category -> { day1 = bool, day2 = bool }
}

function EventStore.init(events)
    EventStore.allEvents = events or {}
    EventStore.eventsByCategory = {}
    EventStore.categoryNames = {}
    EventStore.categoryDays = {}

    local categorySet = {}

    -- Build category map
    for _, event in ipairs(EventStore.allEvents) do
        local category = event.CATEGORY
        if category and #category > 0 then
            if not categorySet[category] then
                categorySet[category] = true
                table.insert(EventStore.categoryNames, category)
                EventStore.categoryDays[category] = { day1 = false, day2 = false }
            end
            if not EventStore.eventsByCategory[category] then
                EventStore.eventsByCategory[category] = {}
            end
            table.insert(EventStore.eventsByCategory[category], event)

            -- Track which days this category has events (use month for reliable detection)
            if event.DTSTART and event.DTSTART.month then
                if event.DTSTART.month == DAY1_MONTH then
                    EventStore.categoryDays[category].day1 = true
                elseif event.DTSTART.month == DAY2_MONTH then
                    EventStore.categoryDays[category].day2 = true
                end
            end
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

    print("EventStore: " .. #EventStore.allEvents .. " events, " .. #EventStore.categoryNames .. " categories")
end

-- Check if category has events on the given day (1 or 2)
function EventStore.categoryHasEventsOnDay(category, day)
    local days = EventStore.categoryDays[category]
    if not days then return false end
    if day == 1 then return days.day1 end
    if day == 2 then return days.day2 end
    return false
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
