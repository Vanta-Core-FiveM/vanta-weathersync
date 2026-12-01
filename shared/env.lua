-- Clock maths, temperature and weather progression shared by the server and the clients. No natives here,
-- so the server and every client work out the same temperature from the same weather and time.
Env = {}

local DAY = 86400

--- Seconds into the day (0-86399) for a clock value in game seconds.
function Env.SecondOfDay(t)
    return math.floor(t) % DAY
end

--- Hour, minute and second for a clock value in game seconds.
function Env.Clock(t)
    local s = Env.SecondOfDay(t)
    return s // 3600, (s // 60) % 60, s % 60
end

--- The clock value for hour:minute, reached from `current` by the shortest way round (so 22:00 -> 21:00
--- goes back an hour rather than forward 23).
function Env.TargetFor(current, hour, minute)
    local diff = (hour * 3600 + minute * 60) - Env.SecondOfDay(current)
    if diff > DAY / 2 then diff = diff - DAY elseif diff < -DAY / 2 then diff = diff + DAY end
    return current + diff
end

--- Is this one of Config.AvailableWeatherTypes? Returns the upper-case name, or nil.
function Env.ValidWeather(name)
    if type(name) ~= 'string' then return nil end
    local wanted = name:upper()
    for _, w in ipairs(Config.AvailableWeatherTypes) do
        if w == wanted then return wanted end
    end
    return nil
end

--- The temperature for a weather type at a clock value, in Config.TemperatureUnit. Warmest at 15:00,
--- coldest at 03:00, with a small wobble (up to 2°F) that changes each game minute.
function Env.Temperature(weather, t)
    local range = Config.TemperatureRanges[weather] or { 60, 80 }
    local low, high = range[1], range[2]
    local hour = Env.SecondOfDay(t) / 3600
    local factor = (1 - math.cos(((hour - 15) / 24) * 2 * math.pi)) / 2 -- 0 at 15:00, 1 at 03:00
    local wobble = (((math.floor(t / 60) * 0.1234) % 1.0) * 4.0) - 2.0
    local f = high - (high - low) * factor + wobble
    if Config.TemperatureUnit == 'C' then
        return math.floor((f - 32) * 5 / 9 + 0.5)
    end
    return math.floor(f + 0.5)
end

--- The next weather for dynamic weather. `roll(a, b)` returns a whole number from a to b (math.random).
--- Nice weather mostly stays nice; bad weather passes through clearing back to clear.
function Env.NextWeather(current, roll)
    roll = roll or math.random
    if current == 'CLEAR' or current == 'CLOUDS' or current == 'EXTRASUNNY' or current == 'NEUTRAL' then
        local r = roll(1, 100)
        if r <= 40 then return 'EXTRASUNNY' end
        if r <= 75 then return 'CLEAR' end
        if r <= 90 then return 'CLOUDS' end
        return roll(1, 2) == 1 and 'OVERCAST' or 'CLEARING'
    elseif current == 'CLEARING' or current == 'OVERCAST' then
        local r = roll(1, 100)
        if r <= 30 then return 'CLOUDS' end
        if r <= 60 then return 'CLEAR' end
        if r <= 80 then return 'EXTRASUNNY' end
        if r <= 90 then return 'RAIN' end
        return 'FOGGY'
    elseif current == 'RAIN' then
        return roll(1, 100) <= 20 and 'THUNDER' or 'CLEARING'
    elseif current == 'THUNDER' then
        return 'CLEARING'
    elseif current == 'SMOG' or current == 'FOGGY' then
        return 'CLEAR'
    elseif current == 'SNOW' or current == 'SNOWLIGHT' then
        return roll(1, 100) <= 25 and 'BLIZZARD' or 'OVERCAST'
    elseif current == 'BLIZZARD' then
        return 'SNOW'
    end
    return 'CLEAR'
end

--- Checks config.lua and fixes values that would break the clock. Returns the warnings.
function Env.CheckConfig()
    local warnings = {}
    local function warn(text) warnings[#warnings + 1] = text end
    if not (tonumber(Config.TimeMultiplier) and Config.TimeMultiplier > 0) then
        warn('TimeMultiplier must be above 0, using 20') Config.TimeMultiplier = 20
    end
    if not (tonumber(Config.BaseTime) and Config.BaseTime >= 0 and Config.BaseTime < 24) then
        warn('BaseTime must be an hour from 0 to 23, using 8') Config.BaseTime = 8
    end
    if not (tonumber(Config.NewWeatherTimer) and Config.NewWeatherTimer > 0) then
        warn('NewWeatherTimer must be above 0, using 30') Config.NewWeatherTimer = 30
    end
    if not (tonumber(Config.AdminTimeTransitionSeconds) and Config.AdminTimeTransitionSeconds > 0) then
        warn('AdminTimeTransitionSeconds must be above 0, using 30') Config.AdminTimeTransitionSeconds = 30
    end
    if Config.TemperatureUnit ~= 'F' and Config.TemperatureUnit ~= 'C' then
        warn('TemperatureUnit must be F or C, using F') Config.TemperatureUnit = 'F'
    end
    local start = Env.ValidWeather(Config.StartWeather)
    if not start then
        warn(('StartWeather %s is not in AvailableWeatherTypes, using EXTRASUNNY'):format(tostring(Config.StartWeather)))
        start = 'EXTRASUNNY'
    end
    Config.StartWeather = start
    return warnings
end
