-- Configuration constants for the 40c3 Schedule app

Config = {
    -- UI dimensions
    HEADER_HEIGHT = 30,
    SUB_HEADER_HEIGHT = 20,
    CELL_HEIGHT = 24,
    SCREEN_WIDTH = 400,
    SCREEN_HEIGHT = 240,

    -- Timezone
    CET_OFFSET_SECONDS = 3600,  -- 1 hour in seconds for CET

    -- Special categories
    MAIN_TRACK = "Chaos Community Creations",

    -- Conference days (40c3, Hamburg); events before rollover belong to the previous day
    DAYS = {
        { month = 12, day = 27 },
        { month = 12, day = 28 },
        { month = 12, day = 29 },
        { month = 12, day = 30 },
    },
    DAY_ROLLOVER_HOUR = 6,

    LANGUAGE_NAMES = { en = "English", de = "German" },

    -- Crank sensitivity
    CRANK_THRESHOLD = 30,  -- degrees per category switch
}
