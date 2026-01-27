-- Map view with pan support

MapView = {
    currentMapIndex = 1,
    mapFiles = { "maps/CAMPUS", "maps/K1", "maps/K2", "maps/H" , "maps/U", "maps/AW"},
    mapImage = nil,
    panX = 0,
    panY = 0,
    panSpeed = 10,
}

local gfx <const> = playdate.graphics

function MapView.init()
    MapView.loadCurrentMap()
end

function MapView.loadCurrentMap()
    local mapPath = MapView.mapFiles[MapView.currentMapIndex]
    MapView.mapImage = gfx.image.new(mapPath)
    -- Reset pan position when loading new map
    MapView.panX = 0
    MapView.panY = 0
end

function MapView.nextMap()
    MapView.currentMapIndex = MapView.currentMapIndex + 1
    if MapView.currentMapIndex > #MapView.mapFiles then
        MapView.currentMapIndex = 1
    end
    MapView.loadCurrentMap()
end

function MapView.previousMap()
    MapView.currentMapIndex = MapView.currentMapIndex - 1
    if MapView.currentMapIndex < 1 then
        MapView.currentMapIndex = #MapView.mapFiles
    end
    MapView.loadCurrentMap()
end

function MapView.pan(dx, dy)
    if not MapView.mapImage then return end

    local imgWidth, imgHeight = MapView.mapImage:getSize()
    local screenWidth = Config.SCREEN_WIDTH
    local screenHeight = Config.SCREEN_HEIGHT

    -- Update pan position
    MapView.panX = MapView.panX + dx
    MapView.panY = MapView.panY + dy

    -- Clamp to image bounds
    local maxPanX = math.max(0, imgWidth - screenWidth)
    local maxPanY = math.max(0, imgHeight - screenHeight)

    MapView.panX = math.max(0, math.min(MapView.panX, maxPanX))
    MapView.panY = math.max(0, math.min(MapView.panY, maxPanY))
end

function MapView.update()
    -- Handle continuous panning when buttons are held
    if playdate.buttonIsPressed(playdate.kButtonUp) then
        MapView.pan(0, -MapView.panSpeed)
    end
    if playdate.buttonIsPressed(playdate.kButtonDown) then
        MapView.pan(0, MapView.panSpeed)
    end
    if playdate.buttonIsPressed(playdate.kButtonLeft) then
        MapView.pan(-MapView.panSpeed, 0)
    end
    if playdate.buttonIsPressed(playdate.kButtonRight) then
        MapView.pan(MapView.panSpeed, 0)
    end
end

function MapView.draw()
    gfx.clear(gfx.kColorWhite)

    if MapView.mapImage then
        MapView.mapImage:draw(-MapView.panX, -MapView.panY)
    end

    -- Draw map name indicator at bottom
    local mapName = MapView.mapFiles[MapView.currentMapIndex]:match("maps/(.+)")
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(0, Config.SCREEN_HEIGHT - 22, Config.SCREEN_WIDTH, 22)
    gfx.setColor(gfx.kColorBlack)
    gfx.drawRect(0, Config.SCREEN_HEIGHT - 22, Config.SCREEN_WIDTH, 22)
    gfx.drawTextAligned(mapName .. " (" .. MapView.currentMapIndex .. "/" .. #MapView.mapFiles .. ")",
        Config.SCREEN_WIDTH / 2, Config.SCREEN_HEIGHT - 19, kTextAlignment.center)
end
