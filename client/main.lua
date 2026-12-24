lib.locale()

local Config <const> = require 'config.config'
local Settings <const> = require 'client.settings'
local Monitor <const> = require 'client.monitor'
local Effects <const> = require 'client.effects'
local Density <const> = require 'client.density'

local COUNTER_KVP <const> = 'hype-fpsmenu:counter'
local PING_MS <const> = 3000
local WARNING_SECONDS <const> = 15
local SERVER_VALUES_MS <const> = 3000
local LIGHT_PRESETS <const> = { most = true, potato = true }

local isReady = false
local canApply = false
local isOpen = false
local counterVisible = false
local pinging = false
local ping = 0
local warned = false
local warningLeft = 0
local acceptKey, dismissKey

local function sendNuiMessage(action, data)
    SendNUIMessage({ action = action, data = data })
end

local function getState()
    return {
        settings = Settings.GetSettings(),
        preset = Settings.GetPreset(),
        averages = Monitor.GetPresetAverages(),
        supported = Effects.GetSupportedEffects(),
        cleanupMinutes = Config.CleanupMinutes,
        counter = counterVisible,
    }
end

local function applySettings()
    if not canApply then return end

    Monitor.OnPresetChanged(Settings.GetPreset())
    Effects.ApplyEffects(Settings.GetSettings())
    Density.ApplyDensity(Settings.GetSettings())
end

local function sendCounter()
    sendNuiMessage('counter', { visible = counterVisible, ping = ping })
end

local function startPing()
    if pinging then return end

    pinging = true
    CreateThread(function()
        while counterVisible do
            local ok, result = pcall(lib.callback.await, 'hype-fpsmenu:ping', false)
            if ok and result and result ~= ping then
                ping = result
                sendCounter()
            end
            Wait(PING_MS)
        end
        pinging = false
    end)
end

local function setCounter(visible)
    counterVisible = visible
    sendCounter()
    if visible then startPing() end
end

local function saveCounter(visible)
    setCounter(visible)
    SetResourceKvp(COUNTER_KVP, visible and 'on' or 'off')
end

local function hideWarning()
    if warningLeft <= 0 then return end

    warningLeft = 0
    sendNuiMessage('warning', { visible = false })
end

local function updateWarning()
    if warningLeft > 0 then
        warningLeft = warningLeft - 1
        if warningLeft == 0 then sendNuiMessage('warning', { visible = false }) end
        return
    end

    if warned or isOpen or not Config.Warning.Enabled then return end
    if LIGHT_PRESETS[Settings.GetPreset()] or not Monitor.IsFpsLow() then return end

    warned = true
    warningLeft = WARNING_SECONDS
    sendNuiMessage('warning', { visible = true, acceptKey = acceptKey:getCurrentKey(), dismissKey = dismissKey:getCurrentKey() })
end

local function openMenu()
    if not isReady or isOpen or IsPauseMenuActive() or IsNuiFocused() then return end

    isOpen = true
    hideWarning()
    SetNuiFocus(true, true)
    sendNuiMessage('open', { state = getState(), fps = Monitor.GetSnapshot() })
end

local function closeMenu()
    if not isOpen then return end

    isOpen = false
    Settings.SaveSettings()
    SetNuiFocus(false, false)
    sendNuiMessage('close')
end

local function getUiLocales()
    local raw = LoadResourceFile(cache.resource, ('locales/%s.json'):format(lib.getLocaleKey()))
        or LoadResourceFile(cache.resource, 'locales/en.json')
    return json.decode(raw).ui
end

RegisterNUICallback('ready', function(_, cb)
    isReady = true
    sendNuiMessage('init', {
        primaryColor = Config.PrimaryColor,
        lowFps = Config.Warning.Fps,
        lang = lib.getLocaleKey(),
        locales = getUiLocales(),
    })
    sendCounter()
    cb({})
end)

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb({})
end)

RegisterNUICallback('set', function(data, cb)
    if Settings.SetSetting(data.key, data.value) then applySettings() end
    cb(getState())
end)

RegisterNUICallback('preset', function(data, cb)
    if Settings.ApplyPreset(data.id) then applySettings() end
    cb(getState())
end)

RegisterNUICallback('counter', function(data, cb)
    saveCounter(data.visible == true)
    cb(getState())
end)

RegisterNetEvent('hype-fpsmenu:client:usedMenuCommand', function()
    if GetInvokingResource() then return end
    openMenu()
end)

RegisterNetEvent('hype-fpsmenu:client:usedCounterCommand', function()
    if GetInvokingResource() then return end
    saveCounter(not counterVisible)
end)

if Config.Commands.Menu.Key ~= '' then
    lib.addKeybind({
        name = 'hype_fpsmenu_open',
        description = locale('keymap.open'),
        defaultKey = Config.Commands.Menu.Key,
        onPressed = openMenu,
    })
end

if Config.Warning.Enabled then
    acceptKey = lib.addKeybind({
        name = 'hype_fpsmenu_accept',
        description = locale('keymap.accept'),
        defaultKey = Config.Warning.AcceptKey,
        onPressed = function()
            if warningLeft <= 0 then return end
            hideWarning()
            if Settings.ApplyPreset('most') then applySettings() end
        end,
    })

    dismissKey = lib.addKeybind({
        name = 'hype_fpsmenu_dismiss',
        description = locale('keymap.dismiss'),
        defaultKey = Config.Warning.DismissKey,
        onPressed = hideWarning,
    })
end

local function isGameHidden()
    return IsPauseMenuActive() or IsScreenFadedOut() or GetIsLoadingScreenActive()
end

local function measureFps()
    local frames, time = GetFrameCount(), GetGameTimer()
    local skip = true

    while true do
        Wait(1000)
        local newFrames, newTime = GetFrameCount(), GetGameTimer()
        local fps = math.floor((newFrames - frames) * 1000 / math.max(newTime - time, 1) + 0.5)
        frames, time = newFrames, newTime

        Effects.UpdateEffects()
        Settings.SaveSettings()

        local hidden = isGameHidden()
        if not hidden and not skip then
            Monitor.AddFps(fps)
            updateWarning()
            if isOpen then
                sendNuiMessage('fps', { fps = Monitor.GetSnapshot() })
            elseif counterVisible then
                sendNuiMessage('fps', { fps = { now = fps } })
            end
        end
        skip = hidden
    end
end

Settings.LoadSettings()

CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(100) end

    local saved = GetResourceKvpString(COUNTER_KVP)
    if saved then setCounter(saved == 'on') else setCounter(Config.CounterDefault) end

    while not Density.IsDensityReady() do Wait(500) end
    Wait(SERVER_VALUES_MS)
    canApply = true
    applySettings()
    measureFps()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    Settings.SaveSettings()
    Effects.ResetEffects()
    Density.ResetDensity()
    closeMenu()
end)
