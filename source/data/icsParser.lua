-- ICS file parser for FOSDEM schedule

-- Parse a single ICS line and return key, value pair
local function parseICSLine(line)
    if not line then
        return nil, nil
    end

    -- Handle lines with parameters (e.g., "DTSTART;TZID=Europe-Brussels:20260201T090000")
    local colonPos = line:find(":")
    if not colonPos then
        return nil, nil
    end

    local keyPart = line:sub(1, colonPos - 1)
    local value = line:sub(colonPos + 1)

    -- Extract just the key name (before any semicolon)
    local semicolonPos = keyPart:find(";")
    local key = semicolonPos and keyPart:sub(1, semicolonPos - 1) or keyPart

    return key, value
end

-- Split comma-separated categories
local function splitCategories(categoriesStr)
    local categories = {}
    for cat in categoriesStr:gmatch("([^,]+)") do
        local trimmed = trimWhitespace(cat)
        if trimmed and #trimmed > 0 then
            table.insert(categories, trimmed)
        end
    end
    return categories
end

-- Parse the ICS file and return a list of event tables
function parseICSFile(filePath)
    local events = {}
    local file = playdate.file.open(filePath, playdate.file.kFileRead)

    if not file then
        return nil, "Could not open file: " .. filePath
    end

    local currentEvent = nil
    local line = file:readline()

    while line do
        line = trimWhitespace(line)

        if line == "BEGIN:VEVENT" then
            currentEvent = {}
        elseif line == "END:VEVENT" then
            if currentEvent then
                -- Calculate epoch times for sorting/comparison
                if currentEvent.DTSTART then
                    currentEvent.DTSTART_epoch = timeToEpoch(currentEvent.DTSTART)
                end
                if currentEvent.DTEND then
                    currentEvent.DTEND_epoch = timeToEpoch(currentEvent.DTEND)
                end
                -- Ensure categories is always a table
                if not currentEvent.CATEGORIES then
                    currentEvent.CATEGORIES = {}
                end
                table.insert(events, currentEvent)
            end
            currentEvent = nil
        elseif currentEvent then
            local key, value = parseICSLine(line)
            if key and value then
                if key == "DTSTART" or key == "DTEND" then
                    currentEvent[key] = parseICSDate(value)
                elseif key == "CATEGORIES" then
                    currentEvent[key] = splitCategories(value)
                elseif key == "SUMMARY" or key == "URL" or key == "LOCATION" then
                    currentEvent[key] = value
                end
            end
        end

        line = file:readline()
    end

    file:close()
    return events
end
