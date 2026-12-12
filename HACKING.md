# Kurbelfahrplan - Developer Documentation

## Overview

Playdate application for browsing the 40c3 schedule. Pre-processes the CCC hub API via a Python script, displays events by track with QR codes for event URLs.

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
    birthdayEasterEgg.lua   Shake-triggered birthday invite
    eventCell.lua       Shared event cell/section drawing utilities
  utils/
    dateUtils.lua       Time formatting (0900, 0900a/p)
    timeUtils.lua       Timezone validation, epoch helpers
    shaker.lua          Shake detection using accelerometer
  input/
    inputHandlers.lua   D-pad, crank, button handlers for each view
scripts/
  fetch_schedule.py     Fetches hub schedule.json, writes schedule, abstracts, QR codes
```

## Data Files (in source/)

- `schedule.json` - Compact event array: [ID, SUMMARY, CATEGORY, LOCATION, DTSTART, DTEND, DAY, LANGS]
  - CATEGORY is the track (room name when the event has no track), DAY is the conference day index,
    LANGS is a comma-separated list of language codes ("en", "de,en")
- `abstracts.json` - Map of event ID to plain text abstract
- `qr/*.png` - Pre-generated QR codes named by event ID and for the ABOUT page

## Build Pipeline

Run `make`. You will need `pdc` installed. Set the `PLAYDATE_SDK_PATH`.

1. Run `make source/schedule.json` to generate schedule.json, abstracts.json and qr/ (needs `qrencode`)
2. Compile with `pdc source kurbelfahrplan.pdx` or `make`

Source API: https://api.events.ccc.de/congress/2026/schedule.json

## Website

The website lives in `site/` (40c3 at the root, older editions under
`site/fosdem/2026/`). `make docs` clones the `gh-pages` branch, syncs
`site/` into it and pushes a normal commit. You need write access to
the GitHub repo.

## Application Flow

### Startup (main.lua)

1. `setup()` called at load time
3. Loads abstracts.json via `Abstracts.load()`
4. Loads dayFilter setting from persistence
5. Sets up system menu (Days option: All, Day 1..Day 4)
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
- `BIRTHDAY_VIEW` -> `BirthdayEasterEgg.draw()`

Updates shake detection via `shaker:update()`.
Calls `playdate.timer.updateTimers()` for gridview animations.

## Key Modules

### state.lua

- `State.currentCategoryIndex` - Index into EventStore.categoryNames
- `State.hiddenCategories` - Table of category names to hide
- `State.dayFilter` - "All" or "Day N"; `State.getFilterDay()` returns N or nil
- `State.getToday()` - Returns 1 or 2 (defaults to 1 outside FOSDEM dates)
- `State.getVisibleCategories()` - Filters by hidden + day settings
- `State.nextCategory()` / `State.previousCategory()` - Navigate with wraparound
- `State.ensureValidCategory()` - Called after filter changes

### eventStore.lua

- `EventStore.init(events)` - Builds category map, sorts events by time
- `EventStore.categoryDays[cat]` - Set of day indexes per category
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
- `EventCell.drawSectionHeader(events, x, y, width, height)` - Draws "Day N" header from event.DAY
- `EventCell.splitByDay(events)` - Returns one event list per day
- `EventCell.configureSections(gridview, byDay, filterDay)` - Sets up gridview sections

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
- `dayFilter` - "All" or "Day N" (invalid values reset to "All")
- `languageFilter` - "All" or a language name from `Config.LANGUAGE_NAMES`
- `timeFormat` - "24h" or "12h", only saved once changed in the app

## Input Mapping

### Schedule View
- D-pad Up/Down: Select previous/next event
- D-pad Left/Right: Previous/next category (wraps)
- Crank: Change category (30 degree threshold)
- A Button: Show QR overlay for selected event

### QR Overlay
- B Button: Close overlay
- Crank: Scroll abstract text

### Tracks Filter
- D-pad Up/Down: Navigate category list
- A Button: Toggle category visibility
- B Button: Close and return to schedule

## System Menu

- "Days" (options): All, Day 1..Day 4
- "Language" (options): All plus languages found in the data; bilingual talks match each
- "Time" (options): 24h / 12h; defaults to the Playdate system setting
- Main menu "TRACKS": Open category filter view

## Date Handling

40c3 runs December 27-30, configured in `Config.DAYS`. Day membership comes
from the DAY field, so 00:15 talks stay on the previous day. `State.getToday()`
treats times before `Config.DAY_ROLLOVER_HOUR` (06:00) as the previous day.

Events use format YYYYMMDDTHHMMSS (e.g., 20261227T110000) in Europe/Berlin.
Parsed to table, converted to epoch via `playdate.epochFromTime()`.

## Timezone Requirement

The startup check is disabled on this branch. `isValidTimezone()` remains: comparing `epochFromTime()` and `epochFromGMTTime()` on same time table. Difference must equal 3600 seconds.

## Easter Eggs

### Shake for a Birthday Invite
Shake the Playdate to see an invite to Nemo's birthday (29.12) with a Signal QR code (`images/signal.png`, made with `qrencode -l M -s 4 -m 1`). Uses `shaker.lua` for shake detection. Shows for 20 seconds with input disabled, then returns to the previous state.
