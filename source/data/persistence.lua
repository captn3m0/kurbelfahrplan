-- Persistence for saving and loading user preferences

Persistence = {}

local SETTINGS_KEY = "settings"

function Persistence.saveHiddenCategories(hiddenCategories)
    local data = playdate.datastore.read(SETTINGS_KEY) or {}
    data.hidden = hiddenCategories or {}
    playdate.datastore.write(data, SETTINGS_KEY)
end

function Persistence.loadHiddenCategories()
    local data = playdate.datastore.read(SETTINGS_KEY)
    if data and data.hidden then
        -- Ensure "Main Track" is never hidden
        data.hidden[Config.MAIN_TRACK] = nil
        return data.hidden
    end
    return {}
end

function Persistence.saveDayFilter(dayFilter)
    local data = playdate.datastore.read(SETTINGS_KEY) or {}
    data.dayFilter = dayFilter
    playdate.datastore.write(data, SETTINGS_KEY)
end

function Persistence.loadDayFilter()
    local data = playdate.datastore.read(SETTINGS_KEY)
    if data and data.dayFilter and State.isValidDayFilter(data.dayFilter) then
        return data.dayFilter
    end
    return State.DAY_FILTER_ALL
end
