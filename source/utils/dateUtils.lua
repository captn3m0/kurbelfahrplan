-- Date utilities for parsing ICS date format

-- Parse ICS date format: YYYYMMDDTHHMMSS (e.g., 20260201T090000)
-- Returns a table compatible with playdate.epochFromTime()
function parseICSDate(dateStr)
    if not dateStr or #dateStr < 15 then
        return nil
    end

    local year = tonumber(dateStr:sub(1, 4))
    local month = tonumber(dateStr:sub(5, 6))
    local day = tonumber(dateStr:sub(7, 8))
    -- Skip the 'T' at position 9
    local hour = tonumber(dateStr:sub(10, 11))
    local minute = tonumber(dateStr:sub(12, 13))
    local second = tonumber(dateStr:sub(14, 15))

    if not (year and month and day and hour and minute and second) then
        return nil
    end

    return {
        year = year,
        month = month,
        day = day,
        hour = hour,
        minute = minute,
        second = second,
        millisecond = 0
    }
end

-- Format time for display based on user preference
-- 24h: 0900, 12h: 0900a or 0100p
function formatTimeForDisplay(timeTable)
    if not timeTable then
        return "????"
    end

    if playdate.shouldDisplay24HourTime() then
        return string.format("%02d%02d", timeTable.hour, timeTable.minute)
    else
        local hour = timeTable.hour
        local suffix = "a"
        if hour >= 12 then
            suffix = "p"
            if hour > 12 then
                hour = hour - 12
            end
        end
        if hour == 0 then
            hour = 12
        end
        return string.format("%02d%02d%s", hour, timeTable.minute, suffix)
    end
end

-- Trim whitespace from string
function trimWhitespace(str)
    if not str then
        return ""
    end
    return str:match("^%s*(.-)%s*$")
end
