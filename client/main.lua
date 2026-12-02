-- Applies the server's weather and clock (GlobalState.vanta_weather / vanta_time) to this client, predicts
-- the clock between updates, and runs the admin menu. Other resources can pause the sync (interiors,
-- character select) with the DisableSync / EnableSync events.

Core = exports['vanta-core']:GetCoreObject()

local enabled = true
local W = { weather = Config.StartWeather, blackout = false, blackoutVehicle = false, dynamic = true }
local T = { clock = Config.BaseTime * 3600, freeze = false, mult = Config.TimeMultiplier, at = GetGameTimer() }
local drift = 0.0              -- game seconds still to correct, faded out over a few seconds
local glide = nil              -- { from, to, elapsed, duration } while an admin's time change plays

-- ── Clock ──────────────────────────────────────────────────────────────────

--- Where the server's clock should be now, from the last update and the time since.
local function predicted()
    if T.freeze then return T.clock end
    return T.clock + math.max(0, (GetGameTimer() - T.at) / 1000) * T.mult
end

local function currentClock()
    if glide then return glide.from + (glide.to - glide.from) * math.min(1, glide.elapsed / glide.duration) end
    return predicted() - drift
end

local function onTime(value)
    if type(value) ~= 'table' or not tonumber(value.clock) then return end
    local before = currentClock()
    T.clock, T.freeze, T.at = value.clock, value.freeze == true, GetGameTimer()
    T.mult = tonumber(value.mult) or Config.TimeMultiplier
    if glide then return end
    local diff = predicted() - before
    -- a small difference fades out; a big one (first update, long pause) just jumps
    drift = math.abs(diff) > Config.Sync.SnapDrift and 0.0 or diff
end

RegisterNetEvent('vanta-weathersync:client:Transition', function(target, seconds)
    target = tonumber(target)
    if not target then return end
    glide = { from = currentClock(), to = target, elapsed = 0.0, duration = math.max(1.0, tonumber(seconds) or Config.AdminTimeTransitionSeconds) }
    drift = 0.0
end)

-- ── Weather ────────────────────────────────────────────────────────────────

local applied = { weather = nil, blackout = nil, blackoutVehicle = nil }
local rain = { now = 0.0, target = 0.0, forced = false }
local weatherJob = 0

local RAIN = { RAIN = 0.30, THUNDER = 0.60 }

local function applyWeather(name)
    applied.weather = name
    weatherJob = weatherJob + 1
    local job = weatherJob
    CreateThread(function()
        SetWeatherTypeOverTime(name, 15.0)
        for _ = 1, 150 do -- 15 seconds, stopping if a newer change came in
            Wait(100)
            if job ~= weatherJob then return end
        end
        ClearOverrideWeather()
        ClearWeatherTypePersist()
        SetWeatherTypePersist(name)
        SetWeatherTypeNowPersist(name)
    end)
    local xmas = name == 'XMAS'
    SetForceVehicleTrails(xmas)
    SetForcePedFootstepsTracks(xmas)
    rain.target = RAIN[name] or 0.0
end

local function onWeather(value)
    if type(value) ~= 'table' then return end
    W.weather = value.weather or W.weather
    W.blackout = value.blackout == true
    W.blackoutVehicle = value.blackoutVehicle == true
    W.dynamic = value.dynamic ~= false
end

AddStateBagChangeHandler('vanta_weather', 'global', function(_, _, value) onWeather(value) end)
AddStateBagChangeHandler('vanta_time', 'global', function(_, _, value) onTime(value) end)

local function readState()
    onWeather(GlobalState.vanta_weather)
    onTime(GlobalState.vanta_time)
    drift = 0.0
end
CreateThread(readState)

-- weather, blackout and rain (twice a second is plenty)
CreateThread(function()
    while true do
        Wait(500)
        if enabled then
            if W.weather ~= applied.weather then applyWeather(W.weather) end
            if W.blackout ~= applied.blackout or W.blackoutVehicle ~= applied.blackoutVehicle then
                applied.blackout, applied.blackoutVehicle = W.blackout, W.blackoutVehicle
                SetArtificialLightsState(W.blackout)
                SetArtificialLightsStateAffectsVehicles(W.blackoutVehicle)
            end
            if math.abs(rain.now - rain.target) > 0.001 then
                rain.now = rain.now < rain.target and math.min(rain.target, rain.now + 0.005) or math.max(rain.target, rain.now - 0.005)
                SetRainLevel(rain.now)
                rain.forced = true
            elseif rain.forced and rain.target == 0.0 then
                SetRainLevel(-1.0) -- hand rain back to the weather once it has faded out
                rain.forced = false
            end
        end
    end
end)

-- the clock: GTA's clock runs on its own at SetMillisecondsPerGameMinute; it's only overridden when it
-- drifts more than a few seconds from where it should be (overriding every frame makes the sun jitter)
CreateThread(function()
    local last = GetGameTimer()
    while true do
        Wait(0)
        local now = GetGameTimer()
        local dt = (now - last) / 1000
        last = now
        if not enabled then
            Wait(500)
            last = GetGameTimer()
        else
            if math.abs(drift) > 0.01 then
                local smooth = math.abs(drift) > Config.Sync.LargeDrift and Config.Sync.SmoothLarge or Config.Sync.SmoothSmall
                drift = drift - drift * math.min(1, (5.0 / smooth) * dt)
            else
                drift = 0.0
            end

            local backwards = false
            local speed = T.mult
            if glide then
                glide.elapsed = glide.elapsed + dt
                backwards = glide.to < glide.from
                speed = math.abs(glide.to - glide.from) / glide.duration
                if glide.elapsed >= glide.duration then
                    -- the server lands on the same time; carry on from there
                    T.clock, T.at = glide.to, now
                    glide = nil
                end
            end

            local h, m, s = Env.Clock(currentClock())
            if T.freeze and not glide then
                PauseClock(true)
                if GetClockHours() ~= h or GetClockMinutes() ~= m then NetworkOverrideClockTime(h, m, s) end
            else
                PauseClock(false)
                SetMillisecondsPerGameMinute(math.max(1, math.floor(60000 / math.max(speed, 0.001))))
                local native = GetClockHours() * 3600 + GetClockMinutes() * 60 + GetClockSeconds()
                local off = math.abs(native - (h * 3600 + m * 60 + s))
                if off > 43200 then off = 86400 - off end
                if off > 3 or backwards then NetworkOverrideClockTime(h, m, s) end
            end
        end
    end
end)

-- ── Pausing the sync (interiors, character select) ─────────────────────────

local function disable() enabled = false end
local function enable()
    if enabled then return end
    enabled = true
    -- the other resource changed the weather and clock while we were paused: put everything back
    applied.weather, applied.blackout, applied.blackoutVehicle = nil, nil, nil
    rain.now, rain.forced = 0.0, true
    glide = nil
    readState()
    local h, m, s = Env.Clock(currentClock())
    NetworkOverrideClockTime(h, m, s)
end

for _, name in ipairs({ 'vanta-weathersync:client:DisableSync', 'qb-weathersync:client:DisableSync', 'JC-environmentsync:client:DisableSync' }) do
    RegisterNetEvent(name, disable)
end
for _, name in ipairs({ 'vanta-weathersync:client:EnableSync', 'qb-weathersync:client:EnableSync', 'JC-environmentsync:client:EnableSync' }) do
    RegisterNetEvent(name, enable)
end

-- Character select pauses the sync and only resumes it for new characters, so (like qb-weathersync) it
-- always resumes once a character is loaded into the world. Interiors that pause it again afterwards
-- (houses, apartments) resume it themselves when the player leaves.
RegisterNetEvent('Vanta:Client:OnPlayerLoaded', enable)

-- ── Admin menu ─────────────────────────────────────────────────────────────

local menuOpen = false

local function sendState(state)
    if type(state) ~= 'table' then return end
    SendNUIMessage({ action = 'state', state = state })
end

RegisterNetEvent('vanta-weathersync:client:OpenMenu', function(state)
    menuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', state = state })
end)

RegisterNUICallback('action', function(data, cb)
    if not menuOpen or type(data) ~= 'table' then return cb({}) end
    Core.Functions.TriggerCallback('vanta-weathersync:server:Admin', function(state)
        if state and state.error then Core.Functions.Notify(state.error, 'error') end
        cb(state or {})
    end, data.action, data.value)
end)

RegisterNUICallback('close', function(_, cb)
    menuOpen = false
    SetNuiFocus(false, false)
    cb({})
end)

RegisterNUICallback('vantaAccent', function(_, cb)
    cb({ accent = exports['vanta-core']:GetUIAccent() })
end)

-- keep the open menu's clock and weather current
CreateThread(function()
    while true do
        Wait(menuOpen and 2000 or 1000)
        if menuOpen then
            Core.Functions.TriggerCallback('vanta-weathersync:server:Admin', sendState, 'state')
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if menuOpen then SetNuiFocus(false, false) end
    SetArtificialLightsState(false)
    SetRainLevel(-1.0)
    PauseClock(false)
end)

-- ── Exports ────────────────────────────────────────────────────────────────

local function temperature()
    if not Config.EnableTemperature then return nil end
    return Env.Temperature(W.weather, currentClock())
end

exports('getTemperature', temperature)
exports('getTemperatureUnit', function() return Config.TemperatureUnit end)
exports('getTemperatureFormatted', function()
    local t = temperature()
    return t and ('%d°%s'):format(t, Config.TemperatureUnit) or 'N/A'
end)
--- The temperature at an hour of the day (0-23) in the current weather: for forecasts.
exports('getTemperatureAt', function(hour)
    if not Config.EnableTemperature or not tonumber(hour) then return nil end
    return Env.Temperature(W.weather, (math.floor(hour) % 24) * 3600)
end)
exports('getWeatherState', function() return W.weather end)
exports('getDynamicWeatherState', function() return W.dynamic end)
exports('getBlackoutState', function() return W.blackout end)
exports('getTime', function() local h, m = Env.Clock(currentClock()) return h, m end)
exports('isSyncEnabled', function() return enabled end)
