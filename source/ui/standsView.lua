-- Stands view for FOSDEM exhibitor booths

StandsView = {
    gridview = nil,
    currentLocationIndex = 1,
}

local gfx <const> = playdate.graphics

-- Stands data organized by location
local locations = {
    {
        name = "AW level 1 (group A)",
        stands = {
            { category = "Hardware", items = {
                "1  OpenFlexure Microscope",
                "2  KiCAD + FreeCAD",
                "3  Framework Computer",
                "4  RISC-V International",
                "5  OpenPrinting",
            }},
            { category = "IoT", items = {
                "6  Dronecode + Zephyr Project",
                "7  openHAB",
                "8  OpenRemote",
                "9  TinyGo, Mechanoid & WasmVision",
                "10 wolfSSL",
            }},
            { category = "Developer environment", items = {
                "11 GNU Radio",
            }},
            { category = "HAM Radio", items = {
                "12 Infostand on amateur radio",
            }},
        }
    },
    {
        name = "AW level 1 (group AW1124)",
        stands = {
            { category = "Instant Messaging", items = {
                "1  Delta Chat (Sunday)",
                "2  Linphone",
                "3  Matrix.org Foundation",
                "4  XMPP & Realtime Lounge",
            }},
        }
    },
    {
        name = "F level 1 (group A)",
        stands = {
            { category = "Office suites", items = {
                "1  CiviCRM",
                "2  Dolibar ERP + Odoo (OCA)",
                "3  LibreOffice",
            }},
            { category = "Community advocacy", items = {
                "4  Mastodon",
            }},
            { category = "Office suites", items = {
                "5  Nextcloud",
                "6  Mozilla",
                "7  Thunderbird",
                "8  SOGo Webmail",
                "9  Joplin",
                "10 Weblate",
            }},
            { category = "World wide web", items = {
                "11 ISRG (Let's Encrypt, Prossimo)",
            }},
        }
    },
    {
        name = "H level 1 (group A)",
        stands = {
            { category = "Operating Systems", items = {
                "1  BSD + FreeBSD Project",
                "2  Debian",
                "3  Ubuntu Community booth",
                "4  OpenMandriva",
                "5  Rocky Linux",
                "6  Fedora Project",
                "7  Nix and NixOS",
                "8  Gentoo Linux",
                "9  openSUSE Project",
                "10 Qubes OS + Genode OS",
                "11 T2 SDE Linux",
                "12 XCP-ng and Xen Orchestra",
                "13 Xen Project",
            }},
            { category = "World wide web", items = {
                "14 Digital Public Goods",
            }},
        }
    },
    {
        name = "K level 1 (group A)",
        stands = {
            { category = "Education", items = {
                "1  Open Source at CERN",
            }},
            { category = "Developer environment", items = {
                "2  Homebrew",
                "3  Jenkins",
                "4  GitLab",
                "5  Codeberg and Forgejo",
            }},
            { category = "Monitoring", items = {
                "6  Grafana",
                "7  Checkmk",
            }},
            { category = "Programming languages", items = {
                "8  Python & Django",
                "9  Perl & Raku Foundation",
                "10 Kotlin Community Stand",
                "11 Kiwi TCMS (SAT)",
            }},
            { category = "Hardware", items = {
                "12 PINE64 Community (SUN)",
            }},
        }
    },
    {
        name = "K level 1 (group B)",
        stands = {
            { category = "Database engines", items = {
                "1  MariaDB Server",
                "2  Percona",
                "3  MySQL",
                "4  PostgreSQL",
            }},
            { category = "World wide web", items = {
                "5  MapLibre",
                "6  Tor, Tails, NoScript",
            }},
            { category = "System administration", items = {
                "7  Proxmox VE",
                "8  metal-stack",
            }},
        }
    },
    {
        name = "K level 1 (group C)",
        stands = {
            { category = "Multimedia", items = {
                "1  VideoLAN",
            }},
            { category = "System administration", items = {
                "2  Keycloak, FreeIPA, SSSD (SAT)",
                "3  Sovereign Tech Agency (SUN)",
                "4  privacyIDEA",
                "5  BIRD, KNOT and Turris",
                "6  Wireshark",
                "7  OpenTofu & OpenBao",
                "8  OpenNebula",
                "9  Foreman",
            }},
        }
    },
    {
        name = "K level 2 (group A)",
        stands = {
            { category = "Community advocacy", items = {
                "1  ASF Community",
                "2  CNCF + OpenInfra + Linux Fdn",
                "3  LF Europe + OpenSSF",
                "4  Eclipse Foundation",
                "5  KAIYUANSHE (China OSS)",
                "6  FOSSASIA",
                "7  Open Culture Fdn + Taiwan OSS",
                "8  +*FOSS United + funding.json + FLOSS/fund*",
                "9  Free Software Fdn Europe",
                "10 Software Freedom Conservancy",
                "+* - This app made here*"
            }},
            { category = "World wide web", items = {
                "11 Internet Archive Europe (SAT)",
            }},
            { category = "Community advocacy", items = {
                "12 Software Heritage (SUN)",
                "13 Google Summer of Code",
                "14 Open-Source Firmware Fdn",
                "15 OpenSSL Foundation",
                "16 OpenAgri Software Services",
                "17 Hex sticker booth by NLnet",
            }},
        }
    },
    {
        name = "K level 2 (group B)",
        stands = {
            { category = "Desktop environments", items = {
                "1  GNOME",
                "2  KDE",
            }},
            { category = "Gaming", items = {
                "3  Firefly Zero",
                "4  Luanti (formerly Minetest)",
            }},
        }
    },
    {
        name = "UD level 1 (group A)",
        stands = {
            { category = "Mobile Operating System", items = {
                "1  F-Droid and /e/OS + OW2/Murena",
                "2  BlissLabs, IzzyOnDroid, SHIFT",
                "3  postmarketOS",
                "4  Linux on Mobile",
                "5  Furi Labs",
            }},
        }
    },
}

-- Build flat list of rows for current location
local currentRows = {}  -- { type = "category" | "stand", text = "..." }

local function buildRowsForLocation(locationIndex)
    currentRows = {}
    local loc = locations[locationIndex]
    if not loc then return end

    for _, group in ipairs(loc.stands) do
        -- Add category header
        table.insert(currentRows, { type = "category", text = group.category })
        -- Add stands
        for _, item in ipairs(group.items) do
            table.insert(currentRows, { type = "stand", text = item })
        end
    end
end

function StandsView.init()
    StandsView.gridview = playdate.ui.gridview.new(0, 20)
    StandsView.gridview:setContentInset(4, 4, 4, 4)

    function StandsView.gridview:drawCell(section, row, column, selected, x, y, width, height)
        local rowData = currentRows[row]
        if not rowData then return end

        if rowData.type == "category" then
            -- Category header - bold, no selection highlight
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(x, y, width, height)
            gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
            gfx.drawText("*" .. rowData.text .. "*", x + 4, y + 2)
            gfx.setImageDrawMode(gfx.kDrawModeCopy)
        else
            -- Stand item
            if selected then
                gfx.setColor(gfx.kColorBlack)
                gfx.fillRect(x, y, width, height)
                gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
            else
                gfx.setImageDrawMode(gfx.kDrawModeFillBlack)
            end
            gfx.drawTextInRect(rowData.text, x + 8, y + 2, width - 12, height, nil, "...", kTextAlignment.left)
            gfx.setImageDrawMode(gfx.kDrawModeCopy)
        end
    end

    StandsView.loadLocation(1)
end

-- Find the first stand row (skip categories)
local function findFirstStandRow()
    for i = 1, #currentRows do
        if currentRows[i].type == "stand" then
            return i
        end
    end
    return 1
end

-- Find next stand row from current position
local function findNextStandRow(currentRow)
    for i = currentRow + 1, #currentRows do
        if currentRows[i].type == "stand" then
            return i
        end
    end
    -- Wrap to beginning
    for i = 1, currentRow do
        if currentRows[i].type == "stand" then
            return i
        end
    end
    return currentRow
end

-- Find previous stand row from current position
local function findPreviousStandRow(currentRow)
    for i = currentRow - 1, 1, -1 do
        if currentRows[i].type == "stand" then
            return i
        end
    end
    -- Wrap to end
    for i = #currentRows, currentRow, -1 do
        if currentRows[i].type == "stand" then
            return i
        end
    end
    return currentRow
end

function StandsView.loadLocation(index)
    StandsView.currentLocationIndex = index
    buildRowsForLocation(index)
    StandsView.gridview:setNumberOfRows(#currentRows)
    -- Select first stand, not category
    local firstStand = findFirstStandRow()
    StandsView.gridview:setSelectedRow(firstStand)
    StandsView.gridview:setScrollPosition(0, 0)
end

function StandsView.selectNextStand()
    local currentRow = StandsView.gridview:getSelectedRow()
    local nextRow = findNextStandRow(currentRow)
    StandsView.gridview:setSelectedRow(nextRow)
    StandsView.gridview:scrollToRow(nextRow)
end

function StandsView.selectPreviousStand()
    local currentRow = StandsView.gridview:getSelectedRow()
    local prevRow = findPreviousStandRow(currentRow)
    StandsView.gridview:setSelectedRow(prevRow)
    StandsView.gridview:scrollToRow(prevRow)
end

function StandsView.nextLocation()
    local next = StandsView.currentLocationIndex + 1
    if next > #locations then next = 1 end
    StandsView.loadLocation(next)
end

function StandsView.previousLocation()
    local prev = StandsView.currentLocationIndex - 1
    if prev < 1 then prev = #locations end
    StandsView.loadLocation(prev)
end

function StandsView.draw()
    gfx.clear(gfx.kColorWhite)

    -- Draw header with location name
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(0, 0, Config.SCREEN_WIDTH, 24)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    local loc = locations[StandsView.currentLocationIndex]
    local headerText = loc and loc.name or "Stands"
    gfx.drawTextAligned(headerText, Config.SCREEN_WIDTH / 2, 4, kTextAlignment.center)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)

    -- Draw navigation hint
    gfx.setColor(gfx.kColorWhite)
    gfx.drawText("<", 4, 4)
    gfx.drawText(">", Config.SCREEN_WIDTH - 12, 4)

    -- Draw gridview
    StandsView.gridview:drawInRect(0, 26, Config.SCREEN_WIDTH, Config.SCREEN_HEIGHT - 26)
end
