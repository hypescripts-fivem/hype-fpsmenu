local Scripts <const> = require 'config.density'

local KINDS <const> = {
    vehicle = 'traffic', randomvehicles = 'traffic', parked = 'traffic',
    peds = 'pedestrians', scenario = 'pedestrians',
}

local percent = { traffic = 100, pedestrians = 100 }
local serverDensity
local amounts
local writesFrames = false
local looping = false

local function findScript()
    for _, script in ipairs(Scripts) do
        if GetResourceState(script.resource) == 'started' then return script end
    end
end

local function isReduced()
    return percent.traffic < 100 or percent.pedestrians < 100
end

local function startLoop()
    if looping then return end

    looping = true
    CreateThread(function()
        while writesFrames do
            SetVehicleDensityMultiplierThisFrame(amounts.vehicle)
            SetRandomVehicleDensityMultiplierThisFrame(amounts.randomvehicles)
            SetParkedVehicleDensityMultiplierThisFrame(amounts.parked)
            SetPedDensityMultiplierThisFrame(amounts.peds)
            SetScenarioPedDensityMultiplierThisFrame(amounts.scenario, amounts.scenario)
            Wait(0)
        end
        looping = false
    end)
end

local function updateDensity()
    amounts = {}
    for kind, setting in pairs(KINDS) do amounts[kind] = serverDensity[kind] * percent[setting] / 100 end

    local script = findScript()
    local handled = false
    if script then
        local ok, err = pcall(script.set, amounts, not isReduced())
        handled = ok and not script.everyFrame
        if not ok then lib.print.warn(('%s: %s'):format(script.resource, err)) end
    end

    writesFrames = isReduced() and not handled
    if writesFrames then startLoop() end
end

local function isDensityReady()
    local script = findScript()
    if not script or not script.isReady then return true end

    local ok, result = pcall(script.isReady)
    if ok then return result == true end

    lib.print.warn(('%s: isReady failed, not waiting for it: %s'):format(script.resource, result))
    return true
end

local function applyDensity(settings)
    if settings.traffic == percent.traffic and settings.pedestrians == percent.pedestrians then return end

    serverDensity = serverDensity or {
        vehicle = GetVehicleDensityMultiplier(),
        randomvehicles = GetRandomVehicleDensityMultiplier(),
        parked = GetParkedVehicleDensityMultiplier(),
        peds = GetPedDensityMultiplier(),
        scenario = GetScenarioPedDensityMultiplier(),
    }
    percent = { traffic = settings.traffic, pedestrians = settings.pedestrians }
    updateDensity()
end

local function resetDensity()
    applyDensity({ traffic = 100, pedestrians = 100 })
end

local function onScriptChanged(resource)
    if not isReduced() then return end

    for _, script in ipairs(Scripts) do
        if script.resource == resource then return updateDensity() end
    end
end

AddEventHandler('onClientResourceStart', onScriptChanged)
AddEventHandler('onClientResourceStop', onScriptChanged)

return {
    IsDensityReady = isDensityReady,
    ApplyDensity = applyDensity,
    ResetDensity = resetDensity,
}
