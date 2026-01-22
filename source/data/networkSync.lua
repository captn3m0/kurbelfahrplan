-- Network synchronization for downloading ICS schedule

NetworkSync = {
    isDownloading = false,
    downloadCallback = nil,
    http = nil,
    receivedData = "",
}

function NetworkSync.downloadSchedule(callback)
    if NetworkSync.isDownloading then
        callback(false, "Download already in progress")
        return
    end

    NetworkSync.isDownloading = true
    NetworkSync.downloadCallback = callback
    NetworkSync.receivedData = ""

    NetworkSync.http = playdate.network.http.new(
        Config.ICS_URL_HOST,
        443,
        true,  -- useSSL
        "Download FOSDEM schedule for offline viewing"
    )

    if not NetworkSync.http then
        NetworkSync.isDownloading = false
        callback(false, "Could not create HTTP connection")
        return
    end

    NetworkSync.http:setRequestCompleteCallback(function()
        NetworkSync.onRequestComplete()
    end)

    NetworkSync.http:setRequestCallback(function()
        NetworkSync.onDataAvailable()
    end)

    local success, err = NetworkSync.http:get(Config.ICS_URL_PATH)
    if not success then
        NetworkSync.isDownloading = false
        callback(false, err or "Failed to start download")
    end
end

function NetworkSync.onDataAvailable()
    if NetworkSync.http then
        local data = NetworkSync.http:read(65536)  -- Read up to 64KB at a time
        if data then
            NetworkSync.receivedData = NetworkSync.receivedData .. data
        end
    end
end

function NetworkSync.onRequestComplete()
    local callback = NetworkSync.downloadCallback
    NetworkSync.isDownloading = false
    NetworkSync.downloadCallback = nil

    if not NetworkSync.http then
        if callback then callback(false, "No HTTP connection") end
        return
    end

    local status = NetworkSync.http:getResponseStatus()

    if status == 200 then
        -- Read any remaining data
        local remaining = NetworkSync.http:read(65536)
        while remaining and #remaining > 0 do
            NetworkSync.receivedData = NetworkSync.receivedData .. remaining
            remaining = NetworkSync.http:read(65536)
        end

        -- Write to file
        local file = playdate.file.open(Config.ICS_FILE_PATH, playdate.file.kFileWrite)
        if file then
            local written = file:write(NetworkSync.receivedData)
            file:close()
            if written and written > 0 then
                print("Schedule downloaded: " .. written .. " bytes")
                if callback then callback(true) end
            else
                if callback then callback(false, "Could not write file") end
            end
        else
            if callback then callback(false, "Could not create file") end
        end
    else
        if callback then callback(false, "HTTP error: " .. (status or "unknown")) end
    end

    NetworkSync.http:close()
    NetworkSync.http = nil
    NetworkSync.receivedData = ""
end

function NetworkSync.scheduleExists()
    return playdate.file.exists(Config.ICS_FILE_PATH)
end
