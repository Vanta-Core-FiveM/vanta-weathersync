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
-- Utilities
--------------------------------------------------------------------
local function getSource(src) return (src == '' and 0 or src) end

local function isAllowedToChange(src)
    return src == 0 or Bridge.HasPermission(src, 'admin')
end

local function broadcastWeather()
    TriggerClientEvent('JC-environmentsync:client:SyncWeather', -1, CurrentWeather, blackout, blackoutVehicle)
end

local function broadcastTime()
    TriggerClientEvent('JC-environmentsync:client:SyncTime', -1, baseTime, timeOffset, freezeTime)
end

--------------------------------------------------------------------
-- Weather progression
--------------------------------------------------------------------
local function nextWeatherStage()
    if CurrentWeather == "CLEAR" or CurrentWeather == "CLOUDS" or CurrentWeather == "EXTRASUNNY" or CurrentWeather == "NEUTRAL" then
        CurrentWeather = (math.random(1, 5) > 2) and "CLEARING" or "OVERCAST"

    elseif CurrentWeather == "CLEARING" or CurrentWeather == "OVERCAST" then
        local new = math.random(1, 7)
        if new == 1 then
            CurrentWeather = "FOGGY"
        elseif new == 2 then
            CurrentWeather = "RAIN"
        elseif new == 3 then
            CurrentWeather = "CLOUDS"
        elseif new == 4 then
            CurrentWeather = "CLEAR"
        elseif new == 5 then
            CurrentWeather = "EXTRASUNNY"
        elseif new == 6 then
            CurrentWeather = "SMOG"
        else
            CurrentWeather = "NEUTRAL"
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
    
    if diff <= 0 then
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
            Bridge.Notify(src, "Not authorized", "error")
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
CreateThread(function()
    local lastTick = GetGameTimer()
    while true do
        Wait(1000)
        local now = GetGameTimer()
        local dtReal = (now - lastTick) / 1000.0
        lastTick = now

        if transitionActive then
            transitionElapsed = transitionElapsed + dtReal
            local t = math.min(1.0, transitionElapsed / transitionDuration)
            baseTime = math.floor(transitionStart + (transitionTarget - transitionStart) * t + 0.5)

            if transitionElapsed >= transitionDuration then
                transitionActive = false
                baseTime = transitionTarget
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

-- time sync (clients predict between syncs)
CreateThread(function()
    while true do
        Wait(5000)
        broadcastTime()
    end
end)

-- weather sync
CreateThread(function()
    while true do
        Wait(300000)
        broadcastWeather()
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