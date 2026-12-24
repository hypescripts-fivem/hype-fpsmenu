local Config <const> = require 'config.config'

local KVP <const> = 'hype-fpsmenu:settings'

local function createRangeRule(max)
    return function(value) return math.type(value) and value >= 0 and value <= max end
end

local function createChoiceRule(...)
    local options = {}
    for _, option in ipairs({ ... }) do options[option] = true end
    return function(value) return value ~= nil and options[value] == true end
end

local function isBoolean(value)
    return type(value) == 'boolean'
end

local RULES <const> = {
    viewDistance = createRangeRule(100),
    lights = createRangeRule(100),
    shadows = createChoiceRule('off', 'low', 'high'),
    traffic = createRangeRule(100),
    pedestrians = createRangeRule(100),
    vehicleDetail = isBoolean,
    characterDetail = isBoolean,
    cleanup = isBoolean,
    marks = isBoolean,
    sunGlare = isBoolean,
    filter = createChoiceRule('none', 'warm', 'cold', 'movie'),
}

local PERSONAL <const> = { marks = true, sunGlare = true, filter = 'none' }

local current = {}
local unsaved = false

local function isValid(key, value)
    local rule = key ~= nil and RULES[key]
    return rule and rule(value) or false
end

local function checkPreset(id, preset)
    for key in pairs(RULES) do
        local isMissing = preset[key] == nil and PERSONAL[key] == nil
        assert(not isMissing, ('config/config.lua: Presets.%s.%s = nil, a value is needed'):format(id, key))
    end

    for key, value in pairs(preset) do
        local isWhole = not math.type(value) or value == math.floor(value)
        assert(isValid(key, value) and isWhole,
            ('config/config.lua: Presets.%s.%s = %s (%s) is not allowed'):format(id, key, value, type(value)))
    end
end

local function checkConfig()
    for id, preset in pairs(Config.Presets) do checkPreset(id, preset) end

    local default = Config.DefaultPreset
    assert(default ~= nil and Config.Presets[default], ('config/config.lua: DefaultPreset = %s is not in Presets'):format(default))
end

local function writeSetting(key, value)
    current[key] = math.type(value) and math.floor(value + 0.5) or value
end

local function writeSettings(values)
    for key, value in pairs(values) do writeSetting(key, value) end
end

local function loadSettings()
    current = {}
    writeSettings(PERSONAL)
    writeSettings(Config.Presets[Config.DefaultPreset])

    local raw = GetResourceKvpString(KVP)
    local ok, saved = pcall(json.decode, raw or '{}')
    if not ok or type(saved) ~= 'table' then return end

    for key, value in pairs(saved) do
        if isValid(key, value) then writeSetting(key, value) end
    end
end

local function getSettings()
    return current
end

local function setSetting(key, value)
    if not isValid(key, value) then return false end

    writeSetting(key, value)
    unsaved = true
    return true
end

local function applyPreset(id)
    local preset = id ~= nil and Config.Presets[id]
    if not preset then return false end

    writeSettings(preset)
    unsaved = true
    return true
end

local function saveSettings()
    if not unsaved then return end

    unsaved = false
    SetResourceKvp(KVP, json.encode(current))
end

local function getPreset()
    for id, preset in pairs(Config.Presets) do
        local matches = true
        for key, value in pairs(preset) do
            if current[key] ~= value then matches = false break end
        end
        if matches then return id end
    end
end

checkConfig()

return {
    LoadSettings = loadSettings,
    GetSettings = getSettings,
    SetSetting = setSetting,
    ApplyPreset = applyPreset,
    SaveSettings = saveSettings,
    GetPreset = getPreset,
}
