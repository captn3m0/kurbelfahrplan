-- Configuration constants for FOSDEM Schedule app

Config = {
    -- UI dimensions
    HEADER_HEIGHT = 30,
    SUB_HEADER_HEIGHT = 20,
    CELL_HEIGHT = 24,
    SCREEN_WIDTH = 400,
    SCREEN_HEIGHT = 240,

    -- Timezone
    CET_OFFSET_SECONDS = 3600,  -- 1 hour in seconds for CET

    -- File paths
    ICS_FILE_PATH = "schedule.ics",
    ICS_URL_HOST = "fosdem.org",
    ICS_URL_PATH = "/2026/schedule/ical",

    -- Special categories
    MAIN_TRACK = "Main Track",

    -- Crank sensitivity
    CRANK_THRESHOLD = 30,  -- degrees per category switch
}
