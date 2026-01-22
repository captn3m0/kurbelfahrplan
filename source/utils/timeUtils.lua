-- Time utilities for timezone validation and epoch conversion

-- Calculate offset between local and GMT time
-- Returns offset in seconds (positive for east of GMT, e.g., +3600 for CET)
function getTimezoneOffset()
    local timeTable = playdate.getTime()

    -- Interpret the SAME time table two different ways:
    -- epochFromTime treats it as local time
    -- epochFromGMTTime treats it as GMT time
    local asLocalEpoch = playdate.epochFromTime(timeTable)
    local asGMTEpoch = playdate.epochFromGMTTime(timeTable)

    -- Example for CET (+1) when local time is 14:00:
    -- asLocalEpoch: "14:00 local" = 13:00 UTC = epoch X
    -- asGMTEpoch: "14:00 GMT" = 14:00 UTC = epoch X + 3600
    -- Difference: 3600 seconds
    return asGMTEpoch - asLocalEpoch
end

-- Check if device timezone is set to CET (+01:00)
function isValidTimezone()
    local offset = getTimezoneOffset()
    return offset == Config.CET_OFFSET_SECONDS
end

-- Get current time as epoch seconds (since Jan 1, 2000)
function getCurrentEpoch()
    local currentTime = playdate.getTime()
    return playdate.epochFromTime(currentTime)
end

-- Convert a time table to epoch seconds
function timeToEpoch(timeTable)
    if not timeTable then
        return 0
    end
    return playdate.epochFromTime(timeTable)
end
