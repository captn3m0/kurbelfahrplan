# Specification: FOSDEM 2026 Playdate Schedule Reader

## 1. Application Lifecycle & Setup

* **App Title:** FOSDEM Schedule
* **Libraries:** `CoreLibs/ui` (specifically `gridview`), `CoreLibs/graphics`, `CoreLibs/timer`, `CoreLibs/nineslice`.
* **Timezone Validation:**
* On `pd.update` (or init), calculate offset: `(playdate.getTime() - playdate.getGMTTime())`.
* **Constraint:** If offset is NOT `3600` (seconds) or `~1` (hour) -> Clear screen, draw warning "Timezone must be set to CET (+01:00)", and halt further execution.



## 2. Data Layer

### 2.1 File Management

* **Target File:** `schedule.ics` in Data Disk.
* **Sync Logic:**
* Check `playdate.file.exists("schedule.ics")`.
* **If missing:** Display "Downloading..." and fetch from `https://fosdem.org/2026/schedule/ical` using `playdate.network`. Save response to disk.
* **If exists:** Load directly. Do not overwrite.
* **Refresh:** Via System Menu "Refresh Schedule". Forces download and overwrite.



### 2.2 Parsing (ICS Format)

* **Input:** Text content of `schedule.ics`.
* **Object Structure:**
* Events must be converted from ICS string to Lua Table.
* **Fields:** `DTSTART`, `DTEND`, `SUMMARY`, `CATEGORIES`, `URL`, `LOCATION`.


* **Date Parsing:**
* Format: `YYYYMMDDTHHMMSS` (e.g., `20260201T090000`).
* Convert `DTSTART` and `DTEND` to **Epoch Seconds** for easy sorting and comparison against `playdate.getTime()`.


* **Data Organization:**
* **Global List:** `allEvents` (flat list).
* **Category Map:** `eventsByCategory = { ["CategoryName"] = { event1, event2... } }`.
* *Note:* If `CATEGORIES` field is comma-separated (e.g., "Local-First, sync engines"), add the event to *both* keys in the map.


* **Category List:** `categoryNames` (Array of strings, sorted alphabetically).


* **Sorting:** All category lists must be sorted by `DTSTART` ascending.

## 3. Logic & State

* **Filters:**
* Maintain a table `hiddenCategories` (saved to `playdate.datastore` if possible, otherwise runtime only).
* "Main Track" should never be hidden.


* **Current State:**
* `currentCategoryIndex`: Integer (Pointer to `categoryNames`).
* `currentScrollPosition`: Integer (Row index in GridView).


* **Initial Load:**
* Set `currentCategoryIndex` to the index of "Main Track".
* Iterate through "Main Track" events. Find the first event where `DTEND > CurrentEpochTime`. Set GridView scroll to this index.



## 4. UI Architecture

### 4.1 Main Schedule View (`playdate.ui.gridview`)

* **Layout:**
* **Header (Top 30px):** White text on black rect. Displays `< Category Name >`.
* **Sub-Header (Below Header):** Displays `Location` of the *currently selected* row.
* **Body:** `gridview` takes remaining space.


* **Cell Rendering:**
* **Font:** Use system fonts (e.g., `font-korean` or `Asheville`).
* **Format:** `[HH:MM] Summary`.
* **Time:** Check `playdate.shouldDisplay24HourTime()`.
* True: `09:00`
* False: `9:00 am`




* **Selection:** The highlighted row updates the Sub-Header location text.

### 4.2 QR Code Overlay

* **Trigger:** User presses `A` on a list item.
* **Action:**
* Pause updates.
* Generate QR code from `event.URL` using `playdate.graphics.generateQRCode`.
* Draw white background rect, draw QR code in center.
* Draw "Press B to Close" text.



### 4.3 Devrooms Filter (System Menu)

* **Trigger:** System Menu -> "Devrooms".
* **UI:** A new Scene/View.
* **Component:** `gridview` listing all keys from `categoryNames`.
* **Cell:** `[x] Category Name` or `[ ] Category Name`.
* **Action:** Toggling removes/adds them to the allowable rotation in Main View.

## 5. Input Mapping

* **Main View:**
* **Up/Down:** `gridview:selectPreviousRow()`, `gridview:selectNextRow()`.
* **Left:** Previous Category (decrement `currentCategoryIndex`, wrap around). Resets scroll to active talk.
* **Right:** Next Category (increment `currentCategoryIndex`, wrap around). Resets scroll to active talk.
* **Crank:** Maps to Category switching (not scrolling).
* **A Button:** Show QR Code.


* **QR View:**
* **B Button:** Dismiss overlay.



## 6. Implementation Notes for Agent

* Use `playdate.graphics.getTextSize` to handle wrapping for long summaries in the GridView.
* Ensure string matching for parsing ICS is robust (handle newlines inside VEVENTs if necessary, though simple line-by-line is usually sufficient for FOSDEM files).
* Mock the specific `20260201T090000` date parsing manually, do not rely on `os.time` parsing custom strings.
