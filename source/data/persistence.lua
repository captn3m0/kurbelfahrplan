-- Persistence for saving and loading user preferences

Persistence = {}

local HIDDEN_CATEGORIES_KEY = "hiddenCategories"

function Persistence.saveHiddenCategories(hiddenCategories)
    local data = { hidden = hiddenCategories or {} }
    playdate.datastore.write(data, HIDDEN_CATEGORIES_KEY)
    print("Saved hidden categories")
end

function Persistence.loadHiddenCategories()
    local data = playdate.datastore.read(HIDDEN_CATEGORIES_KEY)
    if data and data.hidden then
        -- Ensure "Main Track" is never hidden
        data.hidden[Config.MAIN_TRACK] = nil
        return data.hidden
    end
    return {}
end
