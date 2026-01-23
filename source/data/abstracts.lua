-- Abstracts loader

Abstracts = {
    data = {},
}

function Abstracts.load()
    print("load called")
    local file = playdate.file.open("abstracts.json", playdate.file.kFileRead)
    if not file then
        print("Could not open abstracts.json")
        return
    end

    local content = file:read(2048 * 1024)  -- Read up to 2MB
    file:close()

    if content then
        Abstracts.data = json.decode(content) or {}
        print("Loaded " .. Abstracts.count() .. " abstracts")
    else
        print("Failed to load Abstracts")
    end
end

function Abstracts.get(eventId)
    if eventId and Abstracts.data[eventId] then
        return Abstracts.data[eventId]
    end
    return nil
end

function Abstracts.count()
    local count = 0
    for _ in pairs(Abstracts.data) do
        count = count + 1
    end
    return count
end
