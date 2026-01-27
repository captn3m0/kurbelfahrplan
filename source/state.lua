-- Application state management

-- FOSDEM 2026 dates
local DAY1_MONTH, DAY1_DATE = 1, 31  -- Jan 31
local DAY2_MONTH, DAY2_DATE = 2, 1   -- Feb 1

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
    INDIAFOSS_VIEW = "indiafoss_view",

    -- Track previous state for overlay returns
    previousState = nil,

    -- Day filter options
    DAY_FILTER_BOTH = "Both",
    DAY_FILTER_DAY1 = "Day 1",
    DAY_FILTER_DAY2 = "Day 2",

    -- Current state
    currentState = "main_menu",
    currentCategoryIndex = 1,
    visibleCategoryIndex = 1,
    hiddenCategories = {},
    dayFilter = "Both",  -- "Both", "Day 1", or "Day 2"
}

function State.init()
    State.currentState = State.SCHEDULE_VIEW
    State.currentCategoryIndex = 1
    State.visibleCategoryIndex = 1
    State.hiddenCategories = Persistence.loadHiddenCategories()
    State.dayFilter = Persistence.loadDayFilter()
end

-- Get current day (1 or 2), defaults to 1 if not during FOSDEM
function State.getToday()
    local now = playdate.getTime()
    if now.month == DAY1_MONTH and now.day == DAY1_DATE then
        return 1
    elseif now.month == DAY2_MONTH and now.day == DAY2_DATE then
        return 2
    else
        -- Not during FOSDEM, default to Day 1 for testing
        return 1
    end
end

function State.getCurrentCategory()
    return EventStore.getCategoryByIndex(State.currentCategoryIndex)
end

-- Check if category should be visible based on hidden and day filters
function State.isCategoryVisible(category)
    if not category then return false end
    if State.hiddenCategories[category] then return false end
    if State.dayFilter ~= State.DAY_FILTER_BOTH then
        -- Only show categories with events on the selected day
        local day = (State.dayFilter == State.DAY_FILTER_DAY1) and 1 or 2
        if not EventStore.categoryHasEventsOnDay(category, day) then
            return false
        end
    end
    return true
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
