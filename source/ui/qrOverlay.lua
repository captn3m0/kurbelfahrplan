-- QR code overlay for displaying event URLs

QROverlay = {
    visible = false,
    qrImage = nil,
    qrTimer = nil,
}

local gfx <const> = playdate.graphics

function QROverlay.show(url)
    if not url or #url == 0 then
        print("No URL to display")
        return
    end

    QROverlay.visible = true
    QROverlay.qrImage = nil

    -- Generate QR code asynchronously
    QROverlay.qrTimer = gfx.generateQRCode(url, 150, function(image, errorMessage)
        if image then
            QROverlay.qrImage = image
        else
            print("QR generation error: " .. (errorMessage or "unknown"))
        end
    end)
end

function QROverlay.hide()
    QROverlay.visible = false
    QROverlay.qrImage = nil
    if QROverlay.qrTimer then
        QROverlay.qrTimer:remove()
        QROverlay.qrTimer = nil
    end
end

function QROverlay.isVisible()
    return QROverlay.visible
end

function QROverlay.draw()
    if not QROverlay.visible then return end

    -- Draw semi-transparent overlay effect by drawing white background
    gfx.setColor(gfx.kColorWhite)
    gfx.fillRect(40, 20, 320, 200)

    -- Draw border
    gfx.setColor(gfx.kColorBlack)
    gfx.setLineWidth(2)
    gfx.drawRect(40, 20, 320, 200)
    gfx.setLineWidth(1)

    if QROverlay.qrImage then
        -- Draw QR code centered
        QROverlay.qrImage:drawCentered(200, 110)
    else
        gfx.drawTextAligned("Generating QR code...", 200, 110, kTextAlignment.center)
    end

    -- Draw dismiss instruction
    gfx.drawTextAligned("Press B to close", 200, 200, kTextAlignment.center)
end
