local Config <const> = require 'config.config'

local KVP <const> = 'hype-fpsmenu:averages'
local HISTORY <const> = 60
local SKIPPED <const> = 5
local NEEDED <const> = 30

local history = {}
local lowSeconds = 0
local preset, samples, total = nil, 0, 0

local ok, averages = pcall(json.decode, GetResourceKvpString(KVP) or '{}')
if not ok or type(averages) ~= 'table' then averages = {} end

local function measurePreset(fps)
    if not preset then return end

    samples = samples + 1
    if samples <= SKIPPED then return end

    total = total + fps
    if samples == SKIPPED + NEEDED then
        averages[preset] = math.floor(total / NEEDED + 0.5)
        SetResourceKvp(KVP, json.encode(averages))
        samples, total = SKIPPED, 0
    end
end

local function addFps(fps)
    history[#history + 1] = fps
    if #history > HISTORY then table.remove(history, 1) end

    lowSeconds = fps < Config.Warning.Fps and lowSeconds + 1 or 0
    measurePreset(fps)
end

local function getSnapshot()
    local count = #history
    if count == 0 then return { now = 0, average = 0, lowest = 0, history = {} } end

    local sum, lowest = 0, history[1]
    for i = 1, count do
        sum = sum + history[i]
        lowest = math.min(lowest, history[i])
    end
    return { now = history[count], average = math.floor(sum / count + 0.5), lowest = lowest, history = history }
end

local function getPresetAverages()
    return averages
end

local function onPresetChanged(id)
    if id == preset then return end
    preset, samples, total = id, 0, 0
end

local function isFpsLow()
    return lowSeconds >= Config.Warning.Seconds
end

return {
    AddFps = addFps,
    GetSnapshot = getSnapshot,
    GetPresetAverages = getPresetAverages,
    OnPresetChanged = onPresetChanged,
    IsFpsLow = isFpsLow,
}
