local Config <const> = require 'config.config'
local Visuals <const> = require 'config.visuals'

local MODIFIER <const> = 'hype_fpsmenu'
local SHADOW_SCALE <const> = { off = 0.0, low = 0.5 }

local NORMAL <const> = {
    viewDistance = 100, lights = 100, shadows = 'high', vehicleDetail = true, characterDetail = true,
    cleanup = false, marks = true, sunGlare = true, filter = 'none',
}

local LIGHT_KEYS <const> = {
    'lodlight.small.range', 'lodlight.medium.range', 'lodlight.large.range',
    'lodlight.small.fade', 'lodlight.medium.fade', 'lodlight.large.fade',
}

local active = {}
local looping = false
local lastCleanup = 0
local modifierVars = {}
local modifierIndex
local gameVars
local gameLights

for key, value in pairs(NORMAL) do active[key] = value end

local function needsLoop()
    return active.viewDistance < 100 or not active.marks
end

local function startLoop()
    if looping or not needsLoop() then return end

    looping = true
    CreateThread(function()
        while needsLoop() do
            if active.viewDistance < 100 then
                OverrideLodscaleThisFrame(0.2 + 0.8 * active.viewDistance / 100)
            end
            if not active.marks then SetDisableDecalRenderingThisFrame() end
            Wait(0)
        end
        looping = false
    end)
end

local function hasVars(vars)
    if not gameVars then
        gameVars = {}
        for i = 0, GetTimecycleVarCount() - 1 do gameVars[GetTimecycleVarNameByIndex(i)] = true end
    end
    for name in pairs(vars) do
        if not gameVars[name] then return false end
    end
    return true
end

local function getSupportedEffects()
    local filters = true
    for _, vars in pairs(Visuals.filter) do filters = filters and hasVars(vars) end

    return {
        sunGlare = hasVars(Visuals.sunGlare),
        filter = filters,
    }
end

local function collectVars()
    local result = {}

    local function add(vars)
        if not vars or not hasVars(vars) then return end
        for name, value in pairs(vars) do result[name] = value end
    end

    add(Visuals.filter[active.filter])
    if not active.sunGlare then add(Visuals.sunGlare) end
    return result
end

local function attachModifier()
    local current = GetExtraTimecycleModifierIndex()
    if current ~= -1 and current ~= modifierIndex then return end

    SetExtraTimecycleModifier(MODIFIER)
    modifierIndex = GetExtraTimecycleModifierIndex()
end

local function updateModifier()
    local vars = collectVars()
    local hadVars = next(modifierVars) ~= nil
    if not hadVars and not next(vars) then return end

    CreateTimecycleModifier(MODIFIER)
    for name in pairs(modifierVars) do
        if vars[name] == nil then RemoveTimecycleModifierVar(MODIFIER, name) end
    end
    for name, value in pairs(vars) do SetTimecycleModifierVar(MODIFIER, name, value, 0.0) end
    modifierVars = vars

    if next(vars) then
        attachModifier()
    elseif GetExtraTimecycleModifierIndex() == modifierIndex then
        ClearExtraTimecycleModifier()
    end
end

local function applyShadows(level)
    local scale = SHADOW_SCALE[level]
    if not scale then return CascadeShadowsInitSession() end

    CascadeShadowsEnableEntityTracker(true)
    CascadeShadowsSetCascadeBoundsScale(scale)
    CascadeShadowsSetEntityTrackerScale(scale)
    CascadeShadowsSetDynamicDepthMode(false)
    CascadeShadowsSetDynamicDepthValue(scale)
end

local function applyLights(percent)
    if not gameLights then
        gameLights = {}
        for _, key in ipairs(LIGHT_KEYS) do gameLights[key] = GetVisualSettingFloat(key) end
    end
    for key, value in pairs(gameLights) do SetVisualSettingFloat(key, value * percent / 100) end

    SetLightsCutoffDistanceTweak(percent < 100 and 50.0 + 2.0 * percent or 0.0)
    DisableVehicleDistantlights(percent < 50)
end

local function applyEffects(settings)
    local before = active
    active = {}
    for key, value in pairs(settings) do active[key] = value end

    local function hasChanged(key) return before[key] ~= active[key] end

    if hasChanged('shadows') then applyShadows(active.shadows) end
    if hasChanged('lights') then applyLights(active.lights) end
    if hasChanged('vehicleDetail') then SetReduceVehicleModelBudget(not active.vehicleDetail) end
    if hasChanged('characterDetail') then SetReducePedModelBudget(not active.characterDetail) end
    if hasChanged('cleanup') then lastCleanup = GetGameTimer() end
    if hasChanged('filter') or hasChanged('sunGlare') then updateModifier() end
    startLoop()
end

local function updateEffects()
    if next(modifierVars) and GetExtraTimecycleModifierIndex() == -1 then attachModifier() end

    if active.cleanup and GetGameTimer() - lastCleanup >= Config.CleanupMinutes * 60000 then
        lastCleanup = GetGameTimer()
        ClearAllBrokenGlass()
    end
end

local function resetEffects()
    applyEffects(NORMAL)
end

return {
    GetSupportedEffects = getSupportedEffects,
    ApplyEffects = applyEffects,
    UpdateEffects = updateEffects,
    ResetEffects = resetEffects,
}
