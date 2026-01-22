-- Application state management

State = {
    -- Application states
    LOADING = "loading",
    TIMEZONE_ERROR = "timezone_error",
    SCHEDULE_VIEW = "schedule_view",
    QR_VIEW = "qr_view",
    DEVROOMS_VIEW = "devrooms_view",

    -- Current state
    currentState = "loading",
    currentCategoryIndex = 1,
    visibleCategoryIndex = 1,
    hiddenCategories = {},
}

function State.init()
    State.currentState = State.LOADING
    State.currentCategoryIndex = 1
    State.visibleCategoryIndex = 1
    State.hiddenCategories = Persistence.loadHiddenCategories()
end

function State.getCurrentCategory()
    return EventStore.getCategoryByIndex(State.currentCategoryIndex)
end

-- Get list of visible (non-hidden) categories
function State.getVisibleCategories()
    local visible = {}
    for i = 1, EventStore.getCategoryCount() do
        local category = EventStore.getCategoryByIndex(i)
        if category and not State.hiddenCategories[category] then
            table.insert(visible, { index = i, name = category })
        end
    end
    return visible
end

function State.getVisibleCategoryCount()
    local count = 0
    for i = 1, EventStore.getCategoryCount() do
        local category = EventStore.getCategoryByIndex(i)
        if category and not State.hiddenCategories[category] then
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
    ScheduleView.scrollToActiveEvent()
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
        ScheduleView.scrollToActiveEvent()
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
