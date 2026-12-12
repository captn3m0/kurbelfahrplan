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

function Persistence.saveLanguageFilter(languageFilter)
    local data = playdate.datastore.read(SETTINGS_KEY) or {}
    data.languageFilter = languageFilter
    playdate.datastore.write(data, SETTINGS_KEY)
end

function Persistence.loadLanguageFilter()
    local data = playdate.datastore.read(SETTINGS_KEY)
    if data and data.languageFilter and State.isValidLanguageFilter(data.languageFilter) then
        return data.languageFilter
    end
    return State.LANGUAGE_FILTER_ALL
end

function Persistence.saveTimeFormat(timeFormat)
    local data = playdate.datastore.read(SETTINGS_KEY) or {}
    data.timeFormat = timeFormat
    playdate.datastore.write(data, SETTINGS_KEY)
end

-- Defaults to the Playdate system setting until changed in the app
function Persistence.loadTimeFormat()
    local data = playdate.datastore.read(SETTINGS_KEY)
    if data and (data.timeFormat == State.TIME_24H or data.timeFormat == State.TIME_12H) then
        return data.timeFormat
    end
    return playdate.shouldDisplay24HourTime() and State.TIME_24H or State.TIME_12H
end
