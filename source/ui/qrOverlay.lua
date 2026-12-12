-- Generic overlay for displaying details with optional QR code

QROverlay = {
    visible = false,
    qrImage = nil,
    abstractScroll = 0,
    abstractHeight = 0,
    -- Current item data
    itemType = nil,
    itemId = nil,
    title = nil,
    subtitle = nil,
    description = nil,
    saveAble = false,
    isSaved = false,
}

local gfx <const> = playdate.graphics

-- Layout constants
local POPUP_X = 10
local POPUP_Y = 10
local POPUP_WIDTH = 380
local POPUP_HEIGHT = 220
local PADDING = 5
local QR_SIZE = 86
local TITLE_HEIGHT = 40
local SUBTITLE_HEIGHT = 20
local BUTTON_HEIGHT = 20

-- Saved items storage
local savedItems = {}

function QROverlay.loadSavedItems()
    local data = playdate.datastore.read("saved_items")
    if data then
        savedItems = data
    else
        savedItems = {}
    end
end

function QROverlay.persistSavedItems()
    playdate.datastore.write(savedItems, "saved_items")
end

function QROverlay.isItemSaved(itemType, itemId)
    local key = itemType .. ":" .. itemId
    return savedItems[key] == true
end

function QROverlay.getSavedItems()
    return savedItems
end

function QROverlay.toggleSave()
    if not QROverlay.saveAble or not QROverlay.itemType or not QROverlay.itemId then
        return
    end
    local key = QROverlay.itemType .. ":" .. QROverlay.itemId
    if savedItems[key] then
        savedItems[key] = nil
        QROverlay.isSaved = false
    else
        savedItems[key] = true
        QROverlay.isSaved = true
    end
    QROverlay.persistSavedItems()
end

-- Show overlay with generic data
-- params: { type, id, title, subtitle (optional), description, saveAble }
function QROverlay.showGeneric(params)
    QROverlay.visible = true
    QROverlay.qrImage = nil
    QROverlay.abstractScroll = 0

    QROverlay.itemType = params.type or "unknown"
    QROverlay.itemId = params.id or ""
    QROverlay.title = params.title or ""
    QROverlay.subtitle = params.subtitle
    QROverlay.description = params.description or ""
    QROverlay.saveAble = params.saveAble or false
    QROverlay.isSaved = QROverlay.isItemSaved(QROverlay.itemType, QROverlay.itemId)

    -- Load QR code image if exists
    local qrPath = "qr/" .. QROverlay.itemId
    QROverlay.qrImage = gfx.image.new(qrPath)

    -- Calculate description height for scrolling
    if QROverlay.description and #QROverlay.description > 0 then
        local descWidth = POPUP_WIDTH - PADDING * 3 - QR_SIZE
        local _, height = gfx.getTextSizeForMaxWidth(QROverlay.description, descWidth)
        QROverlay.abstractHeight = height
    else
        QROverlay.abstractHeight = 0
    end
end

-- Legacy show function for events
function QROverlay.show(event)
    if not event or not event.EVENT_ID then
        print("No event to display")
        return
    end

    local abstract = Abstracts.get(event.EVENT_ID) or ""
    local subtitle = event.LOCATION
    if event.LANGS_TEXT and #event.LANGS_TEXT > 0 then
        subtitle = subtitle .. " [" .. event.LANGS_TEXT .. "]"
    end

    QROverlay.showGeneric({
        type = "event",
        id = event.EVENT_ID,
        title = event.SUMMARY or "Untitled",
        subtitle = subtitle,
        description = abstract,
        saveAble = true,
    })
end

function QROverlay.hide()
    QROverlay.visible = false
    QROverlay.qrImage = nil
    QROverlay.itemType = nil
    QROverlay.itemId = nil
    QROverlay.title = nil
    QROverlay.subtitle = nil
    QROverlay.description = nil
    QROverlay.saveAble = false
    QROverlay.isSaved = false
    QROverlay.abstractScroll = 0
end

function QROverlay.isVisible()
    return QROverlay.visible
end

function QROverlay.scroll(amount)
    local maxScroll = math.max(0, QROverlay.abstractHeight - 80)
    QROverlay.abstractScroll = math.max(0, math.min(maxScroll, QROverlay.abstractScroll + amount))
end

function QROverlay.draw()
    if not QROverlay.visible then return end

    -- Draw white background
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(POPUP_X, POPUP_Y, POPUP_WIDTH, POPUP_HEIGHT)

    -- Draw border
    gfx.setColor(gfx.kColorBlack)
    gfx.setLineWidth(2)
    gfx.drawRect(POPUP_X, POPUP_Y, POPUP_WIDTH, POPUP_HEIGHT)
    gfx.setLineWidth(1)

    local textX = POPUP_X + PADDING
    local textY = POPUP_Y + PADDING

    -- Calculate title and subtitle heights
    local titleHeight = 0
    local subtitleHeight = 0
    local subtitleWidth = 0

    -- Measure subtitle height if present
    if QROverlay.subtitle then
        local _, sh = gfx.getTextSizeForMaxWidth(QROverlay.subtitle, POPUP_WIDTH - PADDING * 2)
        subtitleHeight = sh
    end

    -- Measure title height
    gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
    if QROverlay.title then
        local _, th = gfx.getTextSizeForMaxWidth(QROverlay.title, POPUP_WIDTH - PADDING * 2)
        titleHeight = th
    end
    gfx.setFont(gfx.getSystemFont())

    -- Use max of title and subtitle height
    local headerHeight = math.max(titleHeight, subtitleHeight, 20)

    -- Draw subtitle (top right) - optional
    if QROverlay.subtitle then
        subtitleWidth, _, _ = gfx.drawTextInRect(
            QROverlay.subtitle,
            POPUP_X + PADDING,
            textY,
            POPUP_WIDTH - PADDING * 2,
            headerHeight,
            nil, "...", kTextAlignment.right
        )
    end

    local titleWidth = POPUP_WIDTH - PADDING * 3 - subtitleWidth

    -- Title (bold)
    gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
    if QROverlay.title then
        gfx.drawTextInRect(
            QROverlay.title,
            textX, textY,
            titleWidth, headerHeight,
            nil, "...", kTextAlignment.left
        )
    end
    gfx.setFont(gfx.getSystemFont())

    -- Description area - starts after header, ends near bottom border
    local textWidth = POPUP_WIDTH - PADDING * 3 - QR_SIZE
    local descY = textY + headerHeight + 4
    local descHeight = POPUP_HEIGHT - (descY - POPUP_Y) - PADDING - 4

    if QROverlay.description and #QROverlay.description > 0 then
        -- Set clipping rect for description area
        gfx.setClipRect(textX, descY, textWidth, descHeight)

        -- Draw description with scroll offset
        gfx.drawTextInRect(
            QROverlay.description,
            textX, descY - QROverlay.abstractScroll,
            textWidth, QROverlay.abstractHeight + 100,
            nil, nil, kTextAlignment.left
        )

        -- Clear clip rect
        gfx.clearClipRect()

        -- Draw scroll indicator if content is scrollable
        if QROverlay.abstractHeight > descHeight then
            local scrollBarHeight = 40
            local scrollRange = QROverlay.abstractHeight - descHeight
            local scrollPos = (QROverlay.abstractScroll / scrollRange) * (descHeight - scrollBarHeight)
            gfx.fillRect(textX + textWidth + 2, descY + scrollPos, 3, scrollBarHeight)
        end
    end

    -- QR code area (right side)
    local qrX = POPUP_X + POPUP_WIDTH - PADDING - QR_SIZE
    local qrAreaY = descY

    -- QR code
    if QROverlay.qrImage then
        local qrDrawX = qrX + QR_SIZE / 2
        local qrDrawY = qrAreaY + QR_SIZE / 2
        QROverlay.qrImage:drawCentered(qrDrawX, qrDrawY)
    end

    -- Save button above QR if saveAble
    if QROverlay.saveAble then
        local saveY = POPUP_Y + POPUP_HEIGHT - PADDING - 40
        local saveText = QROverlay.isSaved and "SAVED" or "SAVE"
        local saveTextWidth = gfx.getTextSize(saveText)
        local buttonX = qrX + 30

        -- Draw (B) with black circle background
        local aWidth = gfx.getTextSize("(A)")
        local circleRadius = 10
        gfx.setColor(gfx.kColorBlack)
        gfx.fillCircleAtPoint(buttonX - 20, saveY + 8, circleRadius)
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawText("(A)", buttonX - 20 - aWidth / 2, saveY)
        gfx.setImageDrawMode(gfx.kDrawModeCopy)

        -- Draw BACK text in regular style (black text on white)
        gfx.drawText(saveText, buttonX - 20 + circleRadius + 4, saveY)

        qrAreaY = qrAreaY + 24
    end

    -- Back button at bottom right
    local backY = POPUP_Y + POPUP_HEIGHT - PADDING - 18
    local backX = qrX + 30

    -- Draw (B) with black circle background
    local bWidth = gfx.getTextSize("(B)")
    local circleRadius = 10
    gfx.setColor(gfx.kColorBlack)
    gfx.fillCircleAtPoint(backX - 20, backY + 8, circleRadius)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawText("(B)", backX - 20 - bWidth / 2, backY)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)

    -- Draw BACK text in regular style (black text on white)
    gfx.drawText("BACK", backX - 20 + circleRadius + 4, backY)
end

-- Initialize saved items on load
QROverlay.loadSavedItems()
