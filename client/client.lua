local CurrentWeather = (Config.StartWeather or 'EXTRASUNNY'):upper()
local lastWeather = CurrentWeather
local appliedWeather = nil
local CurrentTemperature = 0

--------------------------------------------------------------------
-- Init: client baseTime
--------------------------------------------------------------------
local function initClientBaseFromConfig()
    local cfg  = Config.BaseTime or 8
    local ncfg = tonumber(cfg) or 8

    -- 0-24 treated as hour-of-day
    if ncfg >= 0 and ncfg <= 24 then
        return ncfg * 3600
    end

    return ncfg
end

local baseTime = initClientBaseFromConfig()

local timeOffset = (Config.TimeOffset or 0)
if math.abs(timeOffset) < 10000 then
    timeOffset = timeOffset * 60
end

local freezeTime      = Config.FreezeTime or false
local blackout        = Config.Blackout or false
local blackoutVehicle = Config.BlackoutVehicle or false
local disable         = Config.Disabled or false
local dynamicWeather  = Config.DynamicWeather ~= false

local timeDrift       = 0.0

local lastBlackoutState = nil
local lastBlackoutVehicleState = nil

--------------------------------------------------------------------
-- Weather helpers
--------------------------------------------------------------------
local function normalizeWeather(w)
    w = (w or ''):upper()
    if w == 'RAIN_HALLOWEEN' then return 'RAIN' end
    if w == 'SNOW_HALLOWEEN' then return 'SNOW' end
    return w
end

local function setXmasTrails(enabled)
    SetForceVehicleTrails(enabled)
    SetForcePedFootstepsTracks(enabled)
end

local currentRain = 0.0
local targetRain  = 0.0

local function setRainTargetForWeather(w)
    w = normalizeWeather(w)
    if w == 'RAIN' then
        targetRain = 0.30
    elseif w == 'THUNDER' then
        targetRain = 0.60
    else
        targetRain = 0.0
    end
end

local weatherThreadId = 0
local function applyWeatherOnce(w)
    appliedWeather = w
    weatherThreadId = weatherThreadId + 1
    local currentThreadId = weatherThreadId

    CreateThread(function()
        SetWeatherTypeOverTime(w, 15.0)
        
        local slept = 0
        while slept < 15000 do
            Wait(100)
            slept = slept + 100
            if currentThreadId ~= weatherThreadId then return end
        end

        ClearOverrideWeather()
        ClearWeatherTypePersist()
        SetWeatherTypePersist(w)
        SetWeatherTypeNowPersist(w)
    end)

    if normalizeWeather(w) == 'XMAS' then
        setXmasTrails(true)
    else
        setXmasTrails(false)
    end

    setRainTargetForWeather(w)
end

--------------------------------------------------------------------
-- Time sync + smoothing
--------------------------------------------------------------------
local lastSyncGameTimer = GetGameTimer()

local function predictedBaseTime()
    local dt = (GetGameTimer() - lastSyncGameTimer) / 1000.0
    if dt < 0 then dt = 0 end
    if freezeTime then
        return baseTime - timeDrift
    end
    local mult = tonumber(Config.TimeMultiplier) or 1.0
    return baseTime + (dt * mult) - timeDrift
end

-- server-driven smooth transition state
local transitionActive  = false
local transitionFrom    = 0.0
local transitionTo      = 0.0
local transitionElapsed = 0.0
local transitionDur     = tonumber(Config.AdminTimeTransitionSeconds) or 30

local function startTransition(targetBaseTime, durationSeconds)
    transitionActive  = true
    transitionFrom    = predictedBaseTime()
    transitionTo      = targetBaseTime
    transitionElapsed = 0.0
    transitionDur     = math.max(1.0, tonumber(durationSeconds) or transitionDur)
end

--------------------------------------------------------------------
-- Events (Framework-agnostic via Bridge)
--------------------------------------------------------------------
Bridge.OnPlayerLoaded(function()
    disable = false
    TriggerServerEvent('JC-environmentsync:server:RequestStateSync')
end)

-- (#9) Backup sync: also request state when the resource starts on the client
-- Covers mid-session resource restarts and standalone mode edge cases
AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Wait(500)
        TriggerServerEvent('JC-environmentsync:server:RequestStateSync')
    end
end)

RegisterNetEvent('JC-environmentsync:client:EnableSync', function()
    disable = false
    TriggerServerEvent('JC-environmentsync:server:RequestStateSync')
end)

RegisterNetEvent('JC-environmentsync:client:DisableSync', function()
    disable = true
end)

local function syncWeather(newWeather, newBlackout, newBlackoutVehicle, newTemp, newDynamicWeather)
    if disable then return end
    if newWeather then CurrentWeather = newWeather end
    if newBlackout ~= nil then blackout = newBlackout end
    if newBlackoutVehicle ~= nil then blackoutVehicle = newBlackoutVehicle end
    if newTemp ~= nil then CurrentTemperature = newTemp end
    if newDynamicWeather ~= nil then dynamicWeather = newDynamicWeather end
end

local function getDriftDecayRate()
    local absDrift = math.abs(timeDrift)
    local threshold = tonumber(Config.SYNC_SMOOTH_START_THRESHOLD) or 60
    local smoothSec = absDrift > threshold
        and (tonumber(Config.SYNC_SMOOTH_SECONDS_LARGE) or 15)
        or (tonumber(Config.SYNC_SMOOTH_SECONDS_SMALL) or 5)
    return 5.0 / math.max(1.0, smoothSec)
end

local function syncTime(serverBaseTime, serverOffset, serverFreeze)
    if disable then return end

    if serverFreeze ~= nil then freezeTime = serverFreeze end
    if serverOffset ~= nil then timeOffset = tonumber(serverOffset) or timeOffset end

    if serverBaseTime ~= nil then
        local targetBaseTime = tonumber(serverBaseTime) or baseTime
        local predicted = predictedBaseTime()
        local diff = targetBaseTime - predicted

        if math.abs(diff) > (tonumber(Config.SYNC_SNAP_THRESHOLD_SECONDS) or 1800) then
            baseTime = targetBaseTime
            lastSyncGameTimer = GetGameTimer()
            timeDrift = 0.0
        else
            baseTime = targetBaseTime
            lastSyncGameTimer = GetGameTimer()
            timeDrift = timeDrift + diff
        end
    end
end

RegisterNetEvent('JC-environmentsync:client:SyncWeather', function(newWeather, newBlackout, newBlackoutVehicle)
    local state = GlobalState.JC_weather
    syncWeather(
        newWeather,
        newBlackout,
        newBlackoutVehicle,
        state and state.temperature,
        state and state.dynamicWeather
    )
end)

RegisterNetEvent('JC-environmentsync:client:SyncTime', function(serverBaseTime, serverOffset, serverFreeze)
    syncTime(serverBaseTime, serverOffset, serverFreeze)
end)

RegisterNetEvent('JC-environmentsync:client:StartTimeTransition', function(targetBaseTime, durationSeconds)
    if disable then return end
    startTransition(tonumber(targetBaseTime) or predictedBaseTime(), durationSeconds)
end)

-- Global State Bag synchronization (prevents network buffer overflow)
AddStateBagChangeHandler('JC_weather', 'global', function(bagName, key, value, _unused, replicated)
    if not value then return end
    syncWeather(value.weather, value.blackout, value.blackoutVehicle, value.temperature, value.dynamicWeather)
end)

AddStateBagChangeHandler('JC_time', 'global', function(bagName, key, value, _unused, replicated)
    if not value then return end
    syncTime(value.baseTime, value.timeOffset, value.freezeTime)
end)

-- State bag handlers do not replay the current value on join — hydrate once at start
CreateThread(function()
    Wait(500)
    local weatherState = GlobalState.JC_weather
    if weatherState then
        syncWeather(
            weatherState.weather,
            weatherState.blackout,
            weatherState.blackoutVehicle,
            weatherState.temperature,
            weatherState.dynamicWeather
        )
    end
    local timeState = GlobalState.JC_time
    if timeState then
        syncTime(timeState.baseTime, timeState.timeOffset, timeState.freezeTime)
    end
end)

--------------------------------------------------------------------
-- NUI & Commands
--------------------------------------------------------------------
local function openAdminMenu()
    local weatherElements = {}
    for _, w in pairs(Config.AvailableWeatherTypes or {}) do
        table.insert(weatherElements, {
            title = w,
            icon = (w == CurrentWeather) and 'check' or 'cloud',
            onSelect = function()
                TriggerServerEvent('JC-environmentsync:server:setWeather', w)
            end
        })
    end

    lib.registerContext({
        id = 'env_weather_menu',
        title = 'Select Weather',
        menu = 'env_menu',
        options = weatherElements
    })

    local totalSeconds = (predictedBaseTime() or 0) + (timeOffset or 0)
    local h = math.floor((totalSeconds / 3600) % 24)
    local m = math.floor((totalSeconds / 60) % 60)

    lib.registerContext({
        id = 'env_menu',
        title = 'Environment Sync',
        options = {
            {
                title = 'Set Time of Day',
                description = ('Current Time: %02d:%02d'):format(h, m),
                icon = 'clock',
                onSelect = function()
                    local input = lib.inputDialog('Set Time', {
                        {type = 'number', label = 'Hour (0-23)', default = h, min = 0, max = 23, required = true},
                        {type = 'number', label = 'Minute (0-59)', default = m, min = 0, max = 59, required = true}
                    })
                    if input then
                        TriggerServerEvent('JC-environmentsync:server:setTime', input[1], input[2])
                    else
                        lib.showContext('env_menu')
                    end
                end
            },
            {
                title = 'Set Weather Condition',
                description = ('Current Weather: %s'):format(CurrentWeather),
                icon = 'cloud-sun',
                menu = 'env_weather_menu'
            },
            {
                title = 'Toggle Frozen Time',
                description = freezeTime and 'Time is currently frozen.' or 'Time is currently progressing.',
                icon = 'snowflake',
                onSelect = function()
                    TriggerServerEvent('JC-environmentsync:server:toggleFreezeTime')
                end
            },
            {
                title = 'Toggle Dynamic Weather',
                description = dynamicWeather and 'Natural progression ON' or 'Natural progression OFF',
                icon = 'cloud-rain',
                onSelect = function()
                    TriggerServerEvent('JC-environmentsync:server:toggleDynamicWeather')
                end
            },
            {
                title = 'Toggle Blackout',
                description = blackout and 'Blackout is currently ON' or 'Blackout is currently OFF',
                icon = 'lightbulb',
                onSelect = function()
                    TriggerServerEvent('JC-environmentsync:server:toggleBlackout')
                end
            },
            {
                title = 'Toggle Blackout Vehicles',
                description = blackoutVehicle and 'Vehicles are affected' or 'Vehicles function normally',
                icon = 'car',
                onSelect = function()
                    TriggerServerEvent('JC-environmentsync:server:toggleBlackoutVehicle')
                end
            }
        }
    })

    lib.showContext('env_menu')
end

RegisterNetEvent('JC-environmentsync:client:openUI', function()
    openAdminMenu()
end)

RegisterCommand('envmenu', function()
    TriggerServerEvent('JC-environmentsync:server:requestOpenUI')
end, false)

--------------------------------------------------------------------
-- Loops
--------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(500)

        if disable then
            Wait(1500)
        else
            -- Weather
            local desired = CurrentWeather
            if desired and desired ~= lastWeather then
                lastWeather = desired
                applyWeatherOnce(desired)
            end

            -- Blackout
            if blackout ~= lastBlackoutState or blackoutVehicle ~= lastBlackoutVehicleState then
                lastBlackoutState = blackout
                lastBlackoutVehicleState = blackoutVehicle

                SetBlackout(blackout)

                if SetArtificialLightsState then
                    SetArtificialLightsState(blackout)
                end
                if SetArtificialLightsStateAffectsVehicles then
                    SetArtificialLightsStateAffectsVehicles(blackoutVehicle)
                end
            end

            -- Rain smoothing
            if math.abs(currentRain - targetRain) > 0.001 then
                local step = 0.005
                if currentRain < targetRain then
                    currentRain = math.min(targetRain, currentRain + step)
                else
                    currentRain = math.max(targetRain, currentRain - step)
                end
                SetRainLevel(currentRain)
            end
        end
    end
end)

--------------------------------------------------------------------
-- Exports
--------------------------------------------------------------------
exports('getTemperature', function()
    if not Config.EnableTemperature then return nil end
    return CurrentTemperature
end)

exports('getTemperatureUnit', function()
    return Config.TemperatureUnit or 'F'
end)

exports('getTemperatureFormatted', function()
    if not Config.EnableTemperature then return 'N/A' end
    local unit = Config.TemperatureUnit or 'F'
    return ('%d°%s'):format(CurrentTemperature, unit)
end)

exports('getDynamicWeatherState', function()
    return dynamicWeather
end)

--------------------------------------------------------------------
-- Time thread
-- NetworkOverrideClockTime is a STATIC setter — it does not auto-advance.
-- It must be called every frame to keep time moving. The Wait(0) rate
-- ensures the clock updates as fast as the renderer, which is the only
-- way to display continuously advancing time without jumps or freezes.
--------------------------------------------------------------------
CreateThread(function()
    local lastTick = GetGameTimer()
    while true do
        Wait(0)
        local now    = GetGameTimer()
        local dtMs   = now - lastTick
        lastTick     = now

        if disable then
            Wait(1000)
            lastTick = GetGameTimer()
        else
            local deltaSec = dtMs / 1000.0

            -- Gradually decay any drift toward zero (rate driven by SYNC_SMOOTH config)
            if math.abs(timeDrift) > 0.01 then
                local decayRate = getDriftDecayRate()
                timeDrift = timeDrift - (timeDrift * decayRate * deltaSec)
            else
                timeDrift = 0.0
            end

            local bt
            local isBackwardTransition = false

            -- Server-driven smooth transition
            if transitionActive then
                transitionElapsed = transitionElapsed + deltaSec
                local t = math.min(1.0, transitionElapsed / transitionDur)
                bt = transitionFrom + (transitionTo - transitionFrom) * t

                if transitionTo < transitionFrom then
                    isBackwardTransition = true
                end

                baseTime          = bt
                lastSyncGameTimer = now
                timeDrift         = 0.0

                if transitionElapsed >= transitionDur then
                    transitionActive  = false
                    baseTime          = transitionTo
                    lastSyncGameTimer = now
                end
            else
                bt = predictedBaseTime()
            end

            local totalSeconds = (bt or 0) + (timeOffset or 0)
            local targetH = math.floor((totalSeconds / 3600) % 24)
            local targetM = math.floor((totalSeconds / 60)   % 60)
            local targetS = math.floor( totalSeconds         % 60)

            if freezeTime then
                PauseClock(true)
                -- Clock is paused, so we only need to snap if the visible time is incorrect
                local nativeH = GetClockHours()
                local nativeM = GetClockMinutes()
                local nativeS = GetClockSeconds()
                if nativeH ~= targetH or nativeM ~= targetM or nativeS ~= targetS then
                    NetworkOverrideClockTime(targetH, targetM, targetS)
                end
            else
                PauseClock(false)

                local mult = tonumber(Config.TimeMultiplier) or 1.0
                if mult <= 0 then mult = 1.0 end
                local msPerMin = math.max(1, math.floor(60000.0 / mult))

                -- During a forward transition, natively speed up GTA's interpolation!
                if transitionActive and not isBackwardTransition then
                    local diffTime = transitionTo - transitionFrom
                    if diffTime > 0 and transitionDur > 0.0 then
                        local gameSecsPerRealSec = diffTime / transitionDur
                        msPerMin = math.max(1, math.floor(60000.0 / gameSecsPerRealSec))
                    end
                end

                -- Setting this tells the native game engine exactly how fast to animate the sun/moon sub-seconds
                SetMillisecondsPerGameMinute(msPerMin)

                local nativeH = GetClockHours()
                local nativeM = GetClockMinutes()
                local nativeS = GetClockSeconds()
                local nativeTotal = nativeH * 3600 + nativeM * 60 + nativeS
                local expectedTotal = targetH * 3600 + targetM * 60 + targetS

                local diff = math.abs(nativeTotal - expectedTotal)
                if diff > 12 * 3600 then
                    diff = 24 * 3600 - diff
                end

                -- Overriding the clock causes the sun/moon jitter you were seeing.
                -- So we ONLY force an override if the native clock has drifted out of sync,
                -- OR if we are doing a backward time transition (which GTA cannot natively animate smoothly).
                if diff > 3 or isBackwardTransition then
                    NetworkOverrideClockTime(targetH, targetM, targetS)
                end
            end
        end
    end
end)