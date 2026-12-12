-- Application state management

State = {
    -- Application states
    LOADING = "loading",
    TIMEZONE_ERROR = "timezone_error",
    MAIN_MENU = "main_menu",
    SCHEDULE_VIEW = "schedule_view",
    QR_VIEW = "qr_view",
    DEVROOMS_VIEW = "devrooms_view",
    MAP_VIEW = "map_view",
    STANDS_VIEW = "stands_view",
    ABOUT_VIEW = "about_view",
    SAVED_VIEW = "saved_view",
    BIRTHDAY_VIEW = "birthday_view",

    -- Track previous state for overlay returns
    previousState = nil,

    -- Day filter options
    DAY_FILTER_ALL = "All",
    LANGUAGE_FILTER_ALL = "All",
    TIME_24H = "24h",
    TIME_12H = "12h",

    -- Current state
    currentState = "main_menu",
    currentCategoryIndex = 1,
    visibleCategoryIndex = 1,
    hiddenCategories = {},
    dayFilter = "All",  -- "All" or "Day N"
    languageFilter = "All",  -- "All" or a language name
    timeFormat = "24h",  -- "24h" or "12h"
}

function State.init()
    State.currentState = State.SCHEDULE_VIEW
    State.currentCategoryIndex = 1
    State.visibleCategoryIndex = 1
    State.hiddenCategories = Persistence.loadHiddenCategories()
    State.dayFilter = Persistence.loadDayFilter()
    State.languageFilter = Persistence.loadLanguageFilter()
    State.timeFormat = Persistence.loadTimeFormat()
end

function State.getDayFilterOptions()
    local options = { State.DAY_FILTER_ALL }
    for i = 1, #Config.DAYS do
        table.insert(options, "Day " .. i)
    end
    return options
end

function State.isValidDayFilter(value)
    for _, option in ipairs(State.getDayFilterOptions()) do
        if option == value then return true end
    end
    return false
end

-- Day number selected by the filter, or nil for all days
function State.getFilterDay()
    return tonumber(string.match(State.dayFilter or "", "^Day (%d+)$"))
end

function State.getLanguageOptions()
    local options = { State.LANGUAGE_FILTER_ALL }
    for _, code in ipairs(EventStore.languages) do
        table.insert(options, EventStore.getLanguageName(code))
    end
    return options
end

function State.isValidLanguageFilter(value)
    for _, option in ipairs(State.getLanguageOptions()) do
        if option == value then return true end
    end
    return false
end

-- Language code selected by the filter, or nil for all languages
function State.getFilterLanguage()
    for _, code in ipairs(EventStore.languages) do
        if EventStore.getLanguageName(code) == State.languageFilter then
            return code
        end
    end
    return nil
end

function State.eventMatchesLanguage(event)
    local code = State.getFilterLanguage()
    return code == nil or (event.LANGS ~= nil and event.LANGS[code] == true)
end

-- Get current conference day, defaults to 1 outside the congress
function State.getToday()
    local now = playdate.getTime()
    local epoch = playdate.epochFromTime(now) - Config.DAY_ROLLOVER_HOUR * 3600
    local shifted = playdate.timeFromEpoch(epoch, 0)
    for i, d in ipairs(Config.DAYS) do
        if shifted.month == d.month and shifted.day == d.day then
            return i
        end
    end
    return 1
end

function State.getCurrentCategory()
    return EventStore.getCategoryByIndex(State.currentCategoryIndex)
end

-- Check if category should be visible based on hidden and day filters
function State.isCategoryVisible(category)
    if not category then return false end
    if State.hiddenCategories[category] then return false end
    local day = State.getFilterDay()
    for _, event in ipairs(EventStore.getEventsForCategory(category)) do
        if (day == nil or event.DAY == day) and State.eventMatchesLanguage(event) then
            return true
        end
    end
    return false
end

-- Get list of visible categories
function State.getVisibleCategories()
    local visible = {}
    for i = 1, EventStore.getCategoryCount() do
        local category = EventStore.getCategoryByIndex(i)
        if State.isCategoryVisible(category) then
            table.insert(visible, { index = i, name = category })
        end
    end
    return visible
end

function State.getVisibleCategoryCount()
    local count = 0
    for i = 1, EventStore.getCategoryCount() do
        local category = EventStore.getCategoryByIndex(i)
        if State.isCategoryVisible(category) then
            count = count + 1
        end
    end
    return count
end

-- Find the visible index for the current category
function State.findVisibleIndex()
    local visibleCategories = State.getVisibleCategories()
    local currentCategory = State.getCurrentCategory()

    for i, cat in ipairs(visibleCategories) do
        if cat.name == currentCategory then
            return i
        end
    end
    return 1
end

-- Set category by visible index (skips hidden categories)
function State.setVisibleCategory(visibleIndex)
    local visibleCategories = State.getVisibleCategories()

    if #visibleCategories == 0 then
        ScheduleView.updateRowCount()
        return
    end

    -- Wrap around
    if visibleIndex < 1 then
        visibleIndex = #visibleCategories
    elseif visibleIndex > #visibleCategories then
        visibleIndex = 1
    end

    State.visibleCategoryIndex = visibleIndex
    State.currentCategoryIndex = visibleCategories[visibleIndex].index

    ScheduleView.updateRowCount()
    ScheduleView.scrollToTop()
end

function State.nextCategory()
    local currentVisibleIndex = State.findVisibleIndex()
    State.setVisibleCategory(currentVisibleIndex + 1)
end

function State.previousCategory()
    local currentVisibleIndex = State.findVisibleIndex()
    State.setVisibleCategory(currentVisibleIndex - 1)
end

-- Set to Main Track category
function State.setToMainTrack()
    if not State.isCategoryVisible(Config.MAIN_TRACK) then
        State.setVisibleCategory(1)
        return
    end
    local mainTrackIndex = EventStore.getCategoryIndex(Config.MAIN_TRACK)
    if mainTrackIndex then
        State.currentCategoryIndex = mainTrackIndex
        State.visibleCategoryIndex = State.findVisibleIndex()
        ScheduleView.updateRowCount()
        ScheduleView.scrollToTop()
    end
end

-- Ensure current category is still visible after filter changes
function State.ensureValidCategory()
    local currentCategory = State.getCurrentCategory()
    if currentCategory and State.hiddenCategories[currentCategory] then
        -- Current category was hidden, switch to first visible
        State.setVisibleCategory(1)
    else
        -- Update visible index
        State.visibleCategoryIndex = State.findVisibleIndex()
    end
end
