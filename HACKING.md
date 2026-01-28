# Kurbelfahrplan - Developer Documentation

## Overview

Playdate application for browsing FOSDEM 2026 schedule. Pre-processes schedule data via Python scripts, displays events by category/room with QR codes for event URLs.

## Directory Structure

```
source/
  main.lua              Entry point, setup, update loop, system menu
  config.lua            Constants (dimensions, thresholds)
  state.lua             Application state, category navigation, day filtering
  data/
    eventParser.lua     Parses schedule.json into event tables
    eventStore.lua      Organizes events by category, tracks days
    abstracts.lua       Loads abstracts.json for event descriptions
    persistence.lua     Saves/loads settings to datastore
  ui/
    scheduleView.lua    Main gridview, renders event list with day separators
    qrOverlay.lua       Popup showing summary, location, abstract, QR code
    devroomsFilter.lua  Category visibility toggle screen
    warningScreen.lua   Timezone error display
    indiaFossEasterEgg.lua  Shake-triggered easter egg display
    eventCell.lua       Shared event cell/section drawing utilities
  utils/
    dateUtils.lua       Time formatting (0900, 0900a/p)
    timeUtils.lua       Timezone validation, epoch helpers
    shaker.lua          Shake detection using accelerometer
  input/
    inputHandlers.lua   D-pad, crank, button handlers for each view
scripts/
  fetch_schedule.py     Downloads ICS, outputs compact JSON
```

## Data Files (in source/)

- `schedule.json` - Compact event array: [ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND]
- `abstracts.json` - Map of event ID to plain text abstract
- `qr/*.png` - Pre-generated QR codes named by event ID and for the ABOUT page

## Build Pipeline

Run `make`. You will need `pdc` installed. Set the `PLAYDATE_SDK_PATH`.

1. Run `make source/schedule.json` to generate schedule.json
2. Run `source/abstracts.json` to generate abstracts.json (requires fosdem-2026.json)
4. Compile with `pdc source kurbelfahrplan.pdx` or `make`

## Website

The website lives in `site/`. It is published using GitHub pages
with `make docs`. You need write access to the GitHub repo.

## Application Flow

### Startup (main.lua)

1. `setup()` called at load time
2. Validates timezone (must be CET +01:00)
3. Loads abstracts.json via `Abstracts.load()`
4. Loads bothDays setting from persistence
5. Sets up system menu (Both Days checkbox, Devrooms item)
6. Calls `loadSchedule()` which parses schedule.json
7. `EventStore.init()` organizes events by category
8. `State.init()` loads hidden categories
9. `ScheduleView.init()` creates gridview
10. Pushes schedule input handlers

### Update Loop (main.lua)

Dispatches to appropriate draw function based on `State.currentState`:
- `TIMEZONE_ERROR` -> `WarningScreen.draw()`
- `LOADING` -> `drawLoadingScreen()`
- `SCHEDULE_VIEW` -> `ScheduleView.draw()`
- `QR_VIEW` -> `ScheduleView.draw()` + `QROverlay.draw()`
- `DEVROOMS_VIEW` -> `DevroomsFilter.draw()`
- `INDIAFOSS_VIEW` -> `IndiaFossEasterEgg.draw()`

Updates shake detection via `shaker:update()`.
Calls `playdate.timer.updateTimers()` for gridview animations.

## Key Modules

### state.lua

- `State.currentCategoryIndex` - Index into EventStore.categoryNames
- `State.hiddenCategories` - Table of category names to hide
- `State.bothDays` - Show all rooms or filter to today only
- `State.getToday()` - Returns 1 or 2 (defaults to 1 outside FOSDEM dates)
- `State.getVisibleCategories()` - Filters by hidden + day settings
- `State.nextCategory()` / `State.previousCategory()` - Navigate with wraparound
- `State.ensureValidCategory()` - Called after filter changes

### eventStore.lua

- `EventStore.init(events)` - Builds category map, sorts events by time
- `EventStore.categoryDays[cat]` - Tracks {day1=bool, day2=bool} per category
- `EventStore.getEventsForCategory(cat)` - Returns event list
- `EventStore.categoryHasEventsOnDay(cat, day)` - For day filtering
- `EventStore.findFirstActiveEventIndex(cat)` - First event where DTEND > now

### eventParser.lua

- `parseScheduleFile(path)` - Reads JSON, returns event tables
- Event fields: EVENT_ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND, DTSTART_epoch, DTEND_epoch
- DTSTART/DTEND are tables: {year, month, day, hour, minute, second}

### eventCell.lua

Shared utilities for drawing event cells and section headers:
- `EventCell.init()` - Loads fonts
- `EventCell.draw(event, selected, x, y, width, height)` - Draws event cell with time and summary
- `EventCell.drawSectionHeader(events, x, y, width, height)` - Draws "Day 1"/"Day 2" header
- `EventCell.splitByDay(events)` - Returns day1Events, day2Events tables
- `EventCell.configureSections(gridview, day1, day2, filter)` - Sets up gridview sections

### scheduleView.lua

- `ScheduleView.gridview` - playdate.ui.gridview instance
- `updateRowCount()` - Updates sections based on current category and day filter
- `scrollToActiveEvent()` - Scrolls to first non-ended event

### qrOverlay.lua

- `QROverlay.show(event)` - Loads QR image, stores event reference
- `QROverlay.scroll(amount)` - Scrolls abstract text
- `QROverlay.draw()` - Renders popup with summary, location, abstract, QR code
- Layout: Summary top-left, location top-right, scrollable abstract below, QR bottom-right

### inputHandlers.lua

Three handler sets pushed/popped on stack:

- `scheduleHandlers` - Up/down scroll, left/right change category, crank changes category, A shows QR
- `qrHandlers` - B closes overlay, crank scrolls abstract
- `devroomsHandlers` - Up/down navigate, A toggles category, B closes

### persistence.lua

Single datastore key "settings" containing:
- `hidden` - Table of hidden category names
- `bothDays` - Boolean for day filter

## Input Mapping

### Schedule View
- D-pad Up/Down: Select previous/next event
- D-pad Left/Right: Previous/next category (wraps)
- Crank: Change category (30 degree threshold)
- A Button: Show QR overlay for selected event

### QR Overlay
- B Button: Close overlay
- Crank: Scroll abstract text

### Devrooms Filter
- D-pad Up/Down: Navigate category list
- A Button: Toggle category visibility
- B Button: Close and return to schedule

## System Menu

- "Both Days" (checkbox): Toggle day filtering
- "Devrooms": Open category filter view

## Date Handling

FOSDEM 2026 dates:
- Day 1: January 31 (day=31)
- Day 2: February 1 (day=1)

Events use format YYYYMMDDTHHMMSS (e.g., 20260201T090000).
Parsed to table, converted to epoch via `playdate.epochFromTime()`.

## Timezone Requirement

App requires CET (+01:00). Validated by comparing `epochFromTime()` and `epochFromGMTTime()` on same time table. Difference must equal 3600 seconds.

## Easter Eggs

### Shake to Show IndiaFOSS
Shake the Playdate to display the IndiaFOSS 2026 promotional image. Uses `shaker.lua` for accelerometer-based shake detection. Image displays for 10 seconds with all input disabled, then returns to previous state automatically.
