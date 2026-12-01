local CurrentWeather = (Config.StartWeather or "EXTRASUNNY"):upper()

--------------------------------------------------------------------
-- Helpers: init baseTime / offset
--------------------------------------------------------------------
local function initBaseTimeFromConfig()
    local cfg = Config.BaseTime or 8
    local ncfg = tonumber(cfg) or 8

    if ncfg >= 0 and ncfg <= 24 then
        return ncfg * 3600
    end

    return ncfg
end

local function initTimeOffsetFromConfig()
    local to = tonumber(Config.TimeOffset) or 0
    if math.abs(to) < 10000 then
        return to * 60
    end
    return to
end

--------------------------------------------------------------------
-- State
--------------------------------------------------------------------
local baseTime         = initBaseTimeFromConfig()
local timeOffset       = initTimeOffsetFromConfig()
local freezeTime       = Config.FreezeTime or false
local blackout         = Config.Blackout or false
local blackoutVehicle  = Config.BlackoutVehicle or false

local newWeatherTimer  = tonumber(Config.NewWeatherTimer) or 30
local timeMultiplier   = tonumber(Config.TimeMultiplier) or 1.0
local timeAccumulator  = 0.0

local ADMIN_TRANSITION_DEFAULT = tonumber(Config.AdminTimeTransitionSeconds) or 30

--------------------------------------------------------------------
-- Temperature System (#8)
--------------------------------------------------------------------
local WEATHER_TEMP_RANGES = {
    EXTRASUNNY = { min = 85,  max = 110 },
    CLEAR      = { min = 65,  max = 90  },
    CLOUDS     = { min = 55,  max = 75  },
    OVERCAST   = { min = 50,  max = 68  },
    RAIN       = { min = 48,  max = 62  },
    CLEARING   = { min = 55,  max = 72  },
    THUNDER    = { min = 45,  max = 58  },
    SMOG       = { min = 62,  max = 88  },
    FOGGY      = { min = 42,  max = 58  },
    SNOW       = { min = 18,  max = 32  },
    SNOWLIGHT  = { min = 22,  max = 35  },
    BLIZZARD   = { min = -5,  max = 20  },
    XMAS       = { min = 15,  max = 32  },
    NEUTRAL    = { min = 60,  max = 78  },
}

--- Calculate the current temperature in Fahrenheit based on weather + time of day
---@return number temperature in the unit specified by Config.TemperatureUnit
local function calculateTemperature()
    local range = WEATHER_TEMP_RANGES[CurrentWeather] or { min = 60, max = 80 }

    -- Get current hour (0-23) from the time system
    local totalSeconds = baseTime + timeOffset
    local hour = math.floor((totalSeconds / 3600) % 24)

    -- Temperature curve: peak at 15:00 (3 PM), trough at 03:00 (3 AM)
    local radians = ((hour - 15) / 24) * (2 * math.pi)
    local factor = (1 - math.cos(radians)) / 2 

    local tempF = range.max - (range.max - range.min) * factor

    -- Add a small deterministic variance (±2°F) based on the current minute
    local minuteIndex = math.floor(totalSeconds / 60)
    local noise = ( ( ( (minuteIndex * 0.1234) % 1.0 ) * 4.0 ) - 2.0 )
    tempF = tempF + noise

    if Config.TemperatureUnit == 'C' then
        return math.floor((tempF - 32) * 5 / 9 + 0.5)
    end

    return math.floor(tempF + 0.5)
end

--------------------------------------------------------------------
-- Utilities
--------------------------------------------------------------------
local function getSource(src) return (src == '' and 0 or src) end

local function isAllowedToChange(src)
    return src == 0 or Bridge.HasPermission(src, 'admin')
end

local function broadcastWeather()
    GlobalState.JC_weather = {
        weather = CurrentWeather,
        blackout = blackout,
        blackoutVehicle = blackoutVehicle,
        temperature = calculateTemperature(),
        dynamicWeather = Config.DynamicWeather,
    }
    TriggerClientEvent('JC-environmentsync:client:SyncWeather', -1, CurrentWeather, blackout, blackoutVehicle)
end

local function pushTimeState()
    GlobalState.JC_time = {
        baseTime = baseTime,
        timeOffset = timeOffset,
        freezeTime = freezeTime,
    }
end

local function broadcastTime()
    pushTimeState()
    TriggerClientEvent('JC-environmentsync:client:SyncTime', -1, baseTime, timeOffset, freezeTime)
end

--------------------------------------------------------------------
-- Weather progression
--------------------------------------------------------------------
local function nextWeatherStage()
    if CurrentWeather == "CLEAR" or CurrentWeather == "CLOUDS" or CurrentWeather == "EXTRASUNNY" or CurrentWeather == "NEUTRAL" then
        local roll = math.random(1, 100)
        -- Give a much higher chance to stay in nice weather
        if roll <= 40 then
            CurrentWeather = "EXTRASUNNY"
        elseif roll <= 75 then
            CurrentWeather = "CLEAR"
        elseif roll <= 90 then
            CurrentWeather = "CLOUDS"
        else
            -- Only 10% chance to transition to bad weather
            CurrentWeather = (math.random(1, 2) == 1) and "OVERCAST" or "CLEARING"
        end

    elseif CurrentWeather == "CLEARING" or CurrentWeather == "OVERCAST" then
        local new = math.random(1, 100)
        if new <= 30 then
            CurrentWeather = "CLOUDS"
        elseif new <= 60 then
            CurrentWeather = "CLEAR"
        elseif new <= 80 then
            CurrentWeather = "EXTRASUNNY"
        elseif new <= 90 then
            CurrentWeather = "RAIN"
        else
            CurrentWeather = "FOGGY"
        end

    elseif CurrentWeather == "RAIN" then
        CurrentWeather = (math.random() < 0.20) and "THUNDER" or "CLEARING"

    elseif CurrentWeather == "THUNDER" then
        CurrentWeather = "CLEARING"

    elseif CurrentWeather == "SMOG" or CurrentWeather == "FOGGY" then
        CurrentWeather = "CLEAR"

    elseif CurrentWeather == "SNOW" or CurrentWeather == "SNOWLIGHT" then
        CurrentWeather = (math.random() < 0.25) and "BLIZZARD" or "OVERCAST"

    elseif CurrentWeather == "BLIZZARD" then
        CurrentWeather = "SNOW"
    else
        CurrentWeather = "CLEAR"
    end

    broadcastWeather()
end

local function setWeather(weather)
    if not weather then return false end
    local wanted = string.upper(weather)

    local valid = false
    for _, w in pairs(Config.AvailableWeatherTypes or {}) do
        if w == wanted then
            valid = true
            break
        end
    end
    if not valid then return false end

    CurrentWeather = wanted
    newWeatherTimer = tonumber(Config.NewWeatherTimer) or newWeatherTimer
    broadcastWeather()
    return true
end

--------------------------------------------------------------------
-- Smooth time transition
--------------------------------------------------------------------
local transitionActive   = false
local transitionStart    = 0
local transitionTarget   = 0
local transitionDuration = 0
local transitionElapsed  = 0

local function computeTargetBaseForHourMinute(hour, minute)
    local h = tonumber(hour) or 0
    local m = tonumber(minute) or 0
    
    local totalSeconds = baseTime + timeOffset
    local currentHour = math.floor((totalSeconds / 3600) % 24)
    local currentMin  = math.floor((totalSeconds / 60) % 60)
    local currentSec  = math.floor(totalSeconds % 60)
    
    local targetSecInDay = (h * 3600) + (m * 60)
    local currentSecInDay = (currentHour * 3600) + (currentMin * 60) + currentSec
    
    local diff = targetSecInDay - currentSecInDay

    -- Shortest path around the clock (e.g. 22:00 → 21:00 goes back 1 hour, not forward 23)
    if diff > 43200 then
        diff = diff - 86400
    elseif diff < -43200 then
        diff = diff + 86400
    end

    return baseTime + diff
end

local function startTimeTransition(targetBase, durationSeconds)
    transitionActive   = true
    transitionStart    = baseTime
    transitionTarget   = targetBase
    transitionDuration = math.max(1, tonumber(durationSeconds) or ADMIN_TRANSITION_DEFAULT)
    transitionElapsed  = 0

    -- Tell clients to glide (prevents snapping)
    TriggerClientEvent('JC-environmentsync:client:StartTimeTransition', -1, transitionTarget, transitionDuration)
end

local function setPresetTime(hour, minute)
    local h = tonumber(hour)
    local m = tonumber(minute) or 0
    if not h or h < 0 or h > 23 then return false end
    if m < 0 or m > 59 then m = 0 end

    local target = computeTargetBaseForHourMinute(h, m)
    startTimeTransition(target, ADMIN_TRANSITION_DEFAULT)
    return true
end

--------------------------------------------------------------------
-- Toggles
--------------------------------------------------------------------
local function setBlackout(state)
    if state == nil then state = not blackout end
    blackout = not not state
    broadcastWeather()
    return blackout
end

local function setBlackoutVehicle(state)
    if state == nil then state = not blackoutVehicle end
    blackoutVehicle = not not state
    broadcastWeather()
    return blackoutVehicle
end

local function setTimeFreeze(state)
    if state == nil then state = not freezeTime end
    freezeTime = not not state
    broadcastTime()
    return freezeTime
end

local function setDynamicWeather(state)
    if state == nil then state = not Config.DynamicWeather end
    Config.DynamicWeather = not not state
    broadcastWeather()
    return Config.DynamicWeather
end

--------------------------------------------------------------------
-- Events
--------------------------------------------------------------------
RegisterNetEvent('JC-environmentsync:server:RequestStateSync', function()
    local src = getSource(source)
    TriggerClientEvent('JC-environmentsync:client:SyncWeather', src, CurrentWeather, blackout, blackoutVehicle)
    TriggerClientEvent('JC-environmentsync:client:SyncTime', src, baseTime, timeOffset, freezeTime)
end)

-- (#9) Immediate sync on first spawn — push state as soon as a player fully joins
AddEventHandler('playerJoining', function()
    local src = source
    -- Small delay to ensure the client is ready to receive events
    SetTimeout(1000, function()
        TriggerClientEvent('JC-environmentsync:client:SyncWeather', src, CurrentWeather, blackout, blackoutVehicle)
        TriggerClientEvent('JC-environmentsync:client:SyncTime', src, baseTime, timeOffset, freezeTime)
    end)
end)

RegisterNetEvent('JC-environmentsync:server:setWeather', function(weather)
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local ok = setWeather(weather)
    if src > 0 then
        Bridge.Notify(src, ok and Lang:t('weather.updated') or Lang:t('weather.invalid'))
    end
end)

RegisterNetEvent('JC-environmentsync:server:toggleBlackout', function()
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local st = setBlackout()
    if src > 0 then
        Bridge.Notify(src, st and Lang:t('blackout.enabled') or Lang:t('blackout.disabled'))
    end
end)

RegisterNetEvent('JC-environmentsync:server:toggleBlackoutVehicle', function()
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local st = setBlackoutVehicle()
    if src > 0 then
        Bridge.Notify(src, st and Lang:t('blackout.vehicle_enabled') or Lang:t('blackout.vehicle_disabled'))
    end
end)

RegisterNetEvent('JC-environmentsync:server:toggleFreezeTime', function()
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local st = setTimeFreeze()
    if src > 0 then
        Bridge.Notify(src, st and Lang:t('time.now_frozen') or Lang:t('time.now_unfrozen'))
    end
end)

RegisterNetEvent('JC-environmentsync:server:toggleDynamicWeather', function()
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local st = setDynamicWeather()
    if src > 0 then
        Bridge.Notify(src, st and Lang:t('dynamic_weather.enabled') or Lang:t('dynamic_weather.disabled'))
    end
end)

RegisterNetEvent('JC-environmentsync:server:requestOpenUI', function()
    local src = getSource(source)
    if isAllowedToChange(src) then
        TriggerClientEvent('JC-environmentsync:client:openUI', src)
    else
        if src > 0 then
            Bridge.Notify(src, Lang:t('menu.accessdenied'), 'error')
        end
    end
end)

RegisterNetEvent('JC-environmentsync:server:setTime', function(hour, minute)
    local src = getSource(source)
    if not isAllowedToChange(src) then return end
    local h = tonumber(hour) or 0
    local m = tonumber(minute) or 0
    local ok = setPresetTime(h, m)
    if ok and src > 0 then
        Bridge.Notify(src, ('Time set to %02d:%02d (smooth)'):format(h, m))
    end
end)

--------------------------------------------------------------------
-- COMMANDS (via Bridge)
--------------------------------------------------------------------
Bridge.RegisterCommand('morning', Lang:t('help.morningcommand'), {}, function(src)
    setPresetTime(9, 0)
    if src > 0 then Bridge.Notify(src, Lang:t('time.morning')) end
end, 'admin')

Bridge.RegisterCommand('noon', Lang:t('help.nooncommand'), {}, function(src)
    setPresetTime(12, 0)
    if src > 0 then Bridge.Notify(src, Lang:t('time.noon')) end
end, 'admin')

Bridge.RegisterCommand('evening', Lang:t('help.eveningcommand'), {}, function(src)
    setPresetTime(18, 0)
    if src > 0 then Bridge.Notify(src, Lang:t('time.evening')) end
end, 'admin')

Bridge.RegisterCommand('night', Lang:t('help.nightcommand'), {}, function(src)
    setPresetTime(23, 0)
    if src > 0 then Bridge.Notify(src, Lang:t('time.night')) end
end, 'admin')

Bridge.RegisterCommand('time', 'Change the time smoothly. Usage: /time <hour> <minute>', {
    { name = 'hours', help = '0 - 23' },
    { name = 'minutes', help = '0 - 59' },
}, function(source, args)
    local ok, err = pcall(function()
        local h = tonumber(args[1])
        local m = tonumber(args[2]) or 0

        if h == nil or h < 0 or h > 23 then
            if source > 0 then Bridge.Notify(source, 'Invalid hour. Use 0-23.') end
            return
        end

        if m < 0 or m > 59 then
            if source > 0 then Bridge.Notify(source, 'Invalid minute. Use 0-59.') end
            return
        end

        setPresetTime(h, m)

        if source > 0 then
            Bridge.Notify(source, ('Time set to %02d:%02d (smooth)'):format(h, m))
        end
    end)

    if not ok then
        print(('[JC-EnvironmentSync] /time command crashed: %s'):format(err))
        if source > 0 then
            Bridge.Notify(source, 'Time command error. Check server console.')
        end
    end
end, 'admin')

Bridge.RegisterCommand('freeze', Lang:t('help.freezecommand'), {}, function(src)
    local st = setTimeFreeze()
    if src > 0 then Bridge.Notify(src, st and Lang:t('time.now_frozen') or Lang:t('time.now_unfrozen')) end
end, 'admin')

Bridge.RegisterCommand('dynamicweather', Lang:t('help.freezeweathercommand'), {}, function(src)
    local st = setDynamicWeather()
    if src > 0 then Bridge.Notify(src, st and Lang:t('dynamic_weather.enabled') or Lang:t('dynamic_weather.disabled')) end
end, 'admin')

Bridge.RegisterCommand('weather', Lang:t('help.weathercommand'), {
    { name = Lang:t('help.weathertype'), help = Lang:t('help.availableweather') },
}, function(src, args)
    local w = args[1]
    if not w then
        if src > 0 then Bridge.Notify(src, Lang:t('weather.invalid_syntax')) end
        return
    end

    local ok = setWeather(w)
    if src > 0 then Bridge.Notify(src, ok and Lang:t('weather.updated') or Lang:t('weather.invalid')) end
end, 'admin')

Bridge.RegisterCommand('blackout', Lang:t('help.blackoutcommand'), {}, function(src)
    local st = setBlackout()
    if src > 0 then Bridge.Notify(src, st and Lang:t('blackout.enabled') or Lang:t('blackout.disabled')) end
end, 'admin')

--------------------------------------------------------------------
-- Threads
--------------------------------------------------------------------
-- Push authoritative state immediately on resource start
CreateThread(function()
    broadcastWeather()
    broadcastTime()
end)

CreateThread(function()
    local lastTick = GetGameTimer()
    local lastRealTimePush = 0
    while true do
        Wait(1000)
        local now = GetGameTimer()
        local dtReal = (now - lastTick) / 1000.0
        lastTick = now

        if Config.RealTimeSync then
            local date = os.date('*t')
            local totalSeconds = (date.hour * 3600) + (date.min * 60) + date.sec
            baseTime = totalSeconds
            timeOffset = 0
            transitionActive = false

            if (now - lastRealTimePush) >= 1000 then
                pushTimeState()
                lastRealTimePush = now
            end
        elseif transitionActive then
            transitionElapsed = transitionElapsed + dtReal
            local t = math.min(1.0, transitionElapsed / transitionDuration)
            baseTime = math.floor(transitionStart + (transitionTarget - transitionStart) * t + 0.5)

            if transitionElapsed >= transitionDuration then
                transitionActive = false
                baseTime = transitionTarget
                broadcastTime()
            end
        else
            if not freezeTime then
                timeAccumulator = timeAccumulator + (timeMultiplier * dtReal)
                local add = math.floor(timeAccumulator + 0.0001)
                if add > 0 then
                    baseTime = baseTime + add
                    timeAccumulator = timeAccumulator - add
                end
            end
        end
    end
end)

-- time sync (periodic update via state bags to prevent event buffer overflow)
CreateThread(function()
    while true do
        Wait(Config.RealTimeSync and 1000 or 5000)
        pushTimeState()
    end
end)

-- weather sync (periodic update via state bags)
CreateThread(function()
    while true do
        Wait(60000) -- Update temperature state every minute
        GlobalState.JC_weather = {
            weather = CurrentWeather,
            blackout = blackout,
            blackoutVehicle = blackoutVehicle,
            temperature = calculateTemperature(),
            dynamicWeather = Config.DynamicWeather,
        }
    end
end)

-- dynamic weather timer
CreateThread(function()
    while true do
        Wait(60000)
        newWeatherTimer = newWeatherTimer - 1
        if newWeatherTimer <= 0 then
            if Config.DynamicWeather then
                nextWeatherStage()
            end
            newWeatherTimer = tonumber(Config.NewWeatherTimer) or 30
        end
    end
end)

--------------------------------------------------------------------
-- Version Check (#4)
-- Fetches a plain-text URL that returns the latest version string.
-- Host the URL anywhere: GitHub Gist, Pastebin, your own domain, etc.
--------------------------------------------------------------------
CreateThread(function()
    if not Config.VersionCheck then return end

    -- Hardcoded: Not in public config to prevent tampering.
    local OFFICIAL_GIST = 'https://gist.githubusercontent.com/Just-Cole/178d8634394394e400bc4cc6775aeb90/raw'
    local VERSION_URL = OFFICIAL_GIST
    
    local currentVersion = GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '0.0.0'

    PerformHttpRequest(VERSION_URL, function(status, response)
        if status ~= 200 or not response then
            print(('[^3JC-EnvironmentSync^0] Version check failed (HTTP %s)'):format(tostring(status)))
            return
        end

        local latestVersion = response:gsub('%s+', '') -- trim whitespace/newlines

        if latestVersion == '' then
            print('[^3JC-EnvironmentSync^0] Version check failed — empty response.')
            return
        end

        if latestVersion == currentVersion then
            print(('[^2JC-EnvironmentSync^0] You are running the latest version (^2%s^0)'):format(currentVersion))
        else
            print('')
            print('^3╔══════════════════════════════════════════════╗^0')
            print('^3║     JC-EnvironmentSync — Update Available    ║^0')
            print('^3╠══════════════════════════════════════════════╣^0')
            print(( '^3║^0  Current: ^1%s^0'):format(currentVersion))
            print(( '^3║^0  Latest:  ^2%s^0'):format(latestVersion))
            print('^3╚══════════════════════════════════════════════╝^0')
            print('')
        end
    end, 'GET')
end)

--------------------------------------------------------------------
-- Exports
--------------------------------------------------------------------
exports('nextWeatherStage', nextWeatherStage)
exports('setWeather', setWeather)
exports('setBlackout', setBlackout)
exports('setBlackoutVehicle', setBlackoutVehicle)
exports('setTimeFreeze', setTimeFreeze)
exports('setDynamicWeather', setDynamicWeather)

exports('getWeatherState', function() return CurrentWeather end)
exports('getBlackoutState', function() return blackout end)
exports('getBlackoutVehicleState', function() return blackoutVehicle end)
exports('getTimeFreezeState', function() return freezeTime end)
exports('getDynamicWeatherState', function() return Config.DynamicWeather end)

-- Temperature exports (#8)
exports('getTemperature', function()
    if not Config.EnableTemperature then return nil end
    return calculateTemperature()
end)

exports('getTemperatureUnit', function()
    return Config.TemperatureUnit or 'F'
end)

exports('getTemperatureFormatted', function()
    if not Config.EnableTemperature then return 'N/A' end
    local temp = calculateTemperature()
    local unit = Config.TemperatureUnit or 'F'
    return ('%d°%s'):format(temp, unit)
end)