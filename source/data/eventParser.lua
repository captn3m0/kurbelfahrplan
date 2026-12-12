-- Event parser for compact JSON schedule format
-- Format: Array of arrays, each event is:
-- [ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND, DAY, LANGS]

-- Parse date format: YYYYMMDDTHHMMSS (e.g., 20260201T090000)
local function parseDate(dateStr)
    if not dateStr or #dateStr < 15 then
        return nil
    end

    return {
        year = tonumber(dateStr:sub(1, 4)),
        month = tonumber(dateStr:sub(5, 6)),
        day = tonumber(dateStr:sub(7, 8)),
        hour = tonumber(dateStr:sub(10, 11)),
        minute = tonumber(dateStr:sub(12, 13)),
        second = tonumber(dateStr:sub(14, 15)),
        millisecond = 0
    }
end

-- Parse the JSON schedule file and return a list of event tables
function parseScheduleFile(filePath)
    local file = playdate.file.open(filePath, playdate.file.kFileRead)
    if not file then
        return nil, "Could not open file: " .. filePath
    end

    local content = file:read(2048 * 1024)
    file:close()

    if not content then
        return nil, "Could not read file content"
    end

    local data = json.decode(content)
    if not data then
        return nil, "Could not parse JSON"
    end

    local events = {}

    local function parseLanguages(value)
        local set = {}
        for code in string.gmatch(value or "", "[^,]+") do
            set[code] = true
        end
        return set
    end

    for _, e in ipairs(data) do
        local dtstart = parseDate(e[5])
        local dtend = parseDate(e[6])

        table.insert(events, {
            EVENT_ID = e[1],
            SUMMARY = e[2],
            CATEGORY = e[3] or "",
            LOCATION = e[4],
            DTSTART = dtstart,
            DTEND = dtend,
            DAY = e[7] or 1,
            LANGS = parseLanguages(e[8]),
            LANGS_TEXT = string.upper(e[8] or ""),
            DTSTART_epoch = dtstart and playdate.epochFromTime(dtstart) or 0,
            DTEND_epoch = dtend and playdate.epochFromTime(dtend) or 0,
        })
    end

    return events
end
