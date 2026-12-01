-- The server owns the weather and the clock and publishes them in GlobalState, which every client (including
-- players who join later) reads. Clients only predict the clock between updates; nothing they send changes
-- the weather or time unless the player is an admin.
--
--   GlobalState.vanta_weather = { weather, blackout, blackoutVehicle, dynamic }
--   GlobalState.vanta_time    = { clock (game seconds), freeze, mult (game seconds per real second) }

Core = exports['vanta-core']:GetCoreObject()

for _, w in ipairs(Env.CheckConfig()) do
    print(('^3[vanta-weathersync] config: %s^0'):format(w))
end

local State = {
    weather = Config.StartWeather,
    blackout = Config.Blackout == true,
    blackoutVehicle = Config.BlackoutVehicle == true,
    dynamic = Config.DynamicWeather ~= false,
    freeze = Config.FreezeTime == true,
    clock = Config.BaseTime * 3600,
}
local transition = nil -- { from, to, elapsed, duration } while an admin's time change glides
local weatherMinutes = Config.NewWeatherTimer

local function realClock()
    local d = os.date('*t')
    return d.hour * 3600 + d.min * 60 + d.sec
end

local function multiplier()
    if Config.RealTimeSync then return 1 end
    return Config.TimeMultiplier
end

if Config.RealTimeSync then State.clock = realClock() end

-- ── Publishing ─────────────────────────────────────────────────────────────

local function publishWeather()
    GlobalState.vanta_weather = {
        weather = State.weather,
        blackout = State.blackout,
        blackoutVehicle = State.blackoutVehicle,
        dynamic = State.dynamic,
    }
end

local function publishTime()
    GlobalState.vanta_time = {
        clock = math.floor(State.clock),
        freeze = State.freeze,
        mult = multiplier(),
    }
end

-- ── Changing things (everything below goes through these) ──────────────────

local Env_ = {}

function Env_.SetWeather(name)
    local weather = Env.ValidWeather(name)
    if not weather then return false end
    State.weather = weather
    weatherMinutes = Config.NewWeatherTimer -- a fresh timer, so a hand-picked weather lasts a while
    publishWeather()
    return true
end

function Env_.NextWeather()
    State.weather = Env.NextWeather(State.weather)
    publishWeather()
    return State.weather
end

--- Glides the clock to hour:minute over `seconds` (the admin transition time by default).
function Env_.SetTime(hour, minute, seconds)
    hour, minute = tonumber(hour), tonumber(minute) or 0
    if not hour or hour < 0 or hour > 23 or hour % 1 ~= 0 then return false end
    if minute < 0 or minute > 59 or minute % 1 ~= 0 then return false end
    if Config.RealTimeSync then return false end -- the real clock decides
    local duration = math.max(1, tonumber(seconds) or Config.AdminTimeTransitionSeconds)
    transition = { from = State.clock, to = Env.TargetFor(State.clock, hour, minute), elapsed = 0, duration = duration }
    TriggerClientEvent('vanta-weathersync:client:Transition', -1, transition.to, duration)
    return true
end

local function toggle(key, value)
    if value == nil then value = not State[key] end
    State[key] = value == true
    return State[key]
end

function Env_.SetBlackout(value)
    local v = toggle('blackout', value) publishWeather() return v
end

function Env_.SetBlackoutVehicle(value)
    local v = toggle('blackoutVehicle', value) publishWeather() return v
end

function Env_.SetDynamic(value)
    local v = toggle('dynamic', value) publishWeather() return v
end

function Env_.SetFreeze(value)
    local v = toggle('freeze', value)
    if v then transition = nil end
    publishTime()
    return v
end

function Env_.Temperature()
    if not Config.EnableTemperature then return nil end
    return Env.Temperature(State.weather, State.clock)
end

--- Everything the admin menu shows.
function Env_.Snapshot()
    local h, m = Env.Clock(State.clock)
    local target = transition and { Env.Clock(transition.to) }
    return {
        weather = State.weather, blackout = State.blackout, blackoutVehicle = State.blackoutVehicle,
        dynamic = State.dynamic, freeze = State.freeze, hour = h, minute = m,
        target = target and ('%02d:%02d'):format(target[1], target[2]) or nil,
        temperature = Env_.Temperature(), unit = Config.TemperatureUnit,
        realTime = Config.RealTimeSync == true, nextChange = State.dynamic and weatherMinutes or nil,
        weathers = Config.AvailableWeatherTypes,
    }
end

-- for tests and the rest of this resource
WeatherSync = { State = State, Env = Env_ }

-- ── Clock and dynamic weather ──────────────────────────────────────────────

--- Moves the clock on by `dt` real seconds (called every second).
function Env_.Tick(dt)
    if Config.RealTimeSync then
        State.clock = realClock()
        transition = nil
    elseif transition then
        transition.elapsed = transition.elapsed + dt
        local t = math.min(1, transition.elapsed / transition.duration)
        State.clock = transition.from + (transition.to - transition.from) * t
        if t >= 1 then
            State.clock = transition.to
            transition = nil
            publishTime()
        end
    elseif not State.freeze then
        State.clock = State.clock + multiplier() * dt
    end
end

--- Counts a real minute towards the next weather change.
function Env_.Minute()
    weatherMinutes = weatherMinutes - 1
    if weatherMinutes > 0 then return end
    weatherMinutes = Config.NewWeatherTimer
    if State.dynamic then Env_.NextWeather() end
end

CreateThread(function()
    publishWeather()
    publishTime()
    local last = GetGameTimer()
    local sincePublish = 0
    while true do
        Wait(1000)
        local now = GetGameTimer()
        local dt = (now - last) / 1000
        last = now
        Env_.Tick(dt)
        sincePublish = sincePublish + dt
        if sincePublish >= 10 then -- clients predict in between; this just keeps them honest
            sincePublish = 0
            publishTime()
        end
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        Env_.Minute()
    end
end)

-- ── Admins ─────────────────────────────────────────────────────────────────

local function isAdmin(src)
    return src == 0 or Core.Functions.HasPermission(src, { 'god', 'admin' })
end

local function notify(src, text, kind)
    if src == 0 then return print('[vanta-weathersync] ' .. text) end
    Core.Functions.Notify(src, text, kind or 'primary')
end

local lastAction = {}
local function slowDown(src)
    local now = GetGameTimer()
    if lastAction[src] and now - lastAction[src] < 250 then return true end
    lastAction[src] = now
    return false
end
AddEventHandler('playerDropped', function() lastAction[source] = nil end)

local function timeText(hour, minute) return ('%02d:%02d'):format(hour, minute) end

-- The admin menu's buttons. Returns the new snapshot (or { error }).
local ACTIONS = {
    weather = function(src, value)
        if not Env_.SetWeather(value) then return 'weather.invalid' end
        notify(src, Lang:t('weather.updated'), 'success')
    end,
    time = function(src, value)
        value = type(value) == 'table' and value or {}
        if Config.RealTimeSync then return 'time.real_time' end
        if not Env_.SetTime(value.hour, value.minute) then return 'time.invalid' end
        notify(src, Lang:t('time.changing', { time = timeText(value.hour, value.minute or 0) }), 'success')
    end,
    freeze = function(src)
        notify(src, Env_.SetFreeze() and Lang:t('time.now_frozen') or Lang:t('time.now_unfrozen'))
    end,
    dynamic = function(src)
        notify(src, Env_.SetDynamic() and Lang:t('dynamic_weather.enabled') or Lang:t('dynamic_weather.disabled'))
    end,
    blackout = function(src)
        notify(src, Env_.SetBlackout() and Lang:t('blackout.enabled') or Lang:t('blackout.disabled'))
    end,
    blackoutVehicle = function(src)
        notify(src, Env_.SetBlackoutVehicle() and Lang:t('blackout.vehicle_enabled') or Lang:t('blackout.vehicle_disabled'))
    end,
}

Core.Functions.CreateCallback('vanta-weathersync:server:Admin', function(source, cb, action, value)
    if not isAdmin(source) then return cb({ error = Lang:t('menu.accessdenied') }) end
    if action == 'state' then return cb(Env_.Snapshot()) end
    local run = ACTIONS[action]
    if not run then return cb({ error = 'unknown' }) end
    if slowDown(source) then return cb(Env_.Snapshot()) end
    local err = run(source, value)
    local snap = Env_.Snapshot()
    if err then snap.error = Lang:t(err) end
    cb(snap)
end)

-- ── Commands ───────────────────────────────────────────────────────────────

local function preset(name, hour)
    Core.Commands.Add(name, Lang:t('help.' .. name .. 'command'), {}, false, function(src)
        if Env_.SetTime(hour, 0) then notify(src, Lang:t('time.' .. name), 'success')
        else notify(src, Lang:t('time.real_time'), 'error') end
    end, 'admin')
end
preset('morning', 9)
preset('noon', 12)
preset('evening', 18)
preset('night', 23)

Core.Commands.Add('time', Lang:t('help.timecommand'), {
    { name = Lang:t('help.timehname'), help = Lang:t('help.timeh') },
    { name = Lang:t('help.timemname'), help = Lang:t('help.timem') },
}, false, function(src, args)
    local err = ACTIONS.time(src, { hour = tonumber(args[1]), minute = tonumber(args[2]) or 0 })
    if err then notify(src, Lang:t(err), 'error') end
end, 'admin')

Core.Commands.Add('weather', Lang:t('help.weathercommand'), {
    { name = Lang:t('help.weathertype'), help = Lang:t('help.availableweather') },
}, false, function(src, args)
    if not args[1] then return notify(src, Lang:t('weather.invalid_syntax'), 'error') end
    local err = ACTIONS.weather(src, args[1])
    if err then notify(src, Lang:t(err), 'error') end
end, 'admin')

Core.Commands.Add('freeze', Lang:t('help.freezecommand'), {}, false, function(src) ACTIONS.freeze(src) end, 'admin')
Core.Commands.Add('dynamicweather', Lang:t('help.freezeweathercommand'), {}, false, function(src) ACTIONS.dynamic(src) end, 'admin')
Core.Commands.Add('blackout', Lang:t('help.blackoutcommand'), {}, false, function(src) ACTIONS.blackout(src) end, 'admin')

Core.Commands.Add('envmenu', Lang:t('help.envmenucommand'), {}, false, function(src)
    if src == 0 then return end
    TriggerClientEvent('vanta-weathersync:client:OpenMenu', src, Env_.Snapshot())
end, 'admin')

-- ── qb-weathersync events (qb-adminmenu and other resources send these) ────

local function adminEvent(name, fn)
    RegisterNetEvent(name, function(...)
        local src = source
        if not isAdmin(src) or slowDown(src) then return end
        fn(src, ...)
    end)
end
adminEvent('qb-weathersync:server:setWeather', function(src, weather) ACTIONS.weather(src, weather) end)
adminEvent('qb-weathersync:server:setTime', function(src, hour, minute) ACTIONS.time(src, { hour = tonumber(hour), minute = tonumber(minute) or 0 }) end)
adminEvent('qb-weathersync:server:toggleBlackout', function(src) ACTIONS.blackout(src) end)
adminEvent('qb-weathersync:server:toggleFreezeTime', function(src) ACTIONS.freeze(src) end)
adminEvent('qb-weathersync:server:toggleDynamicWeather', function(src) ACTIONS.dynamic(src) end)

-- ── Exports (JC-EnvironmentSync and qb-weathersync names) ──────────────────

exports('setWeather', Env_.SetWeather)
exports('setTime', function(hour, minute) return Env_.SetTime(hour, minute) end)
exports('nextWeatherStage', Env_.NextWeather)
exports('setBlackout', Env_.SetBlackout)
exports('setBlackoutVehicle', Env_.SetBlackoutVehicle)
exports('setTimeFreeze', Env_.SetFreeze)
exports('setDynamicWeather', Env_.SetDynamic)

exports('getWeatherState', function() return State.weather end)
exports('getBlackoutState', function() return State.blackout end)
exports('getBlackoutVehicleState', function() return State.blackoutVehicle end)
exports('getTimeFreezeState', function() return State.freeze end)
exports('getDynamicWeatherState', function() return State.dynamic end)
exports('getDynamicWeather', function() return State.dynamic end)
exports('getTime', function() local h, m = Env.Clock(State.clock) return h, m end)

exports('getTemperature', Env_.Temperature)
exports('getTemperatureUnit', function() return Config.TemperatureUnit end)
exports('getTemperatureFormatted', function()
    local t = Env_.Temperature()
    return t and ('%d°%s'):format(t, Config.TemperatureUnit) or 'N/A'
end)
