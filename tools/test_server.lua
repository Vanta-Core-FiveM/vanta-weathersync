-- Tests for vanta-weathersync's server and shared code, run with stock Lua 5.4 against fake natives, a fake
-- GlobalState and a fake Vanta Core. Usage (from the repo root): lua tools/test_server.lua
local failures, passes = 0, 0
local realPrint = print
local function check(name, cond, detail)
    if cond then passes = passes + 1 else
        failures = failures + 1
        realPrint('FAIL ' .. name .. (detail ~= nil and (': ' .. tostring(detail)) or ''))
    end
end
local printed = {}
print = function(...) printed[#printed + 1] = table.concat({ ... }, ' ') end

local function loadFile(path, env)
    local f = assert(io.open(path, 'rb'))
    local src = f:read('a'):gsub('`([^`\n]*)`', "joaat('%1')"):gsub('([%w_%.%[%]\'"]+)%s*([%+%-%*/])=%s*', '%1 = %1 %2 ')
    f:close()
    assert(load(src, '@' .. path, 't', env or _G))()
end

-- ── natives ──
local now = 0
function GetGameTimer() return now end
local threads = {}
function CreateThread(fn) threads[#threads + 1] = fn end
function Wait() end
function SetTimeout() end
function GetConvar(_, d) return d end
function GetCurrentResourceName() return 'vanta-weathersync' end
function joaat(s) return #s end
GlobalState = {}
local sent = {}
function TriggerClientEvent(name, target, ...) sent[#sent + 1] = { name = name, target = target, args = { ... } } end
local net, handlers = {}, {}
function RegisterNetEvent(name, fn) net[name] = fn end
function AddEventHandler(name, fn) handlers[name] = fn end
local aces = {}
function IsPlayerAceAllowed(src, ace) return aces[src] and aces[src][ace] or false end
local exported = {}
local realDate = os.date
local fakeNow = nil
os.date = function(fmt, ...) if fmt == '*t' and fakeNow then return fakeNow end return realDate(fmt, ...) end

local callbacks, commands, notes = {}, {}, {}
local Core = { Functions = {}, Commands = {} }
function Core.Functions.CreateCallback(name, fn) callbacks[name] = fn end
function Core.Functions.HasPermission(src, perm)
    for _, p in ipairs(type(perm) == 'table' and perm or { perm }) do
        if IsPlayerAceAllowed(src, p) then return true end
    end
    return false
end
function Core.Functions.Notify(src, text, kind) notes[#notes + 1] = { src = src, text = text, kind = kind } end
function Core.Commands.Add(name, _, _, _, fn, perm) commands[name] = { fn = fn, perm = perm } end
exports = setmetatable({}, {
    __call = function(_, name, fn) exported[name] = fn end,
    __index = function(_, name) if name == 'vanta-core' then return { GetCoreObject = function() return Core end } end end,
})

local function from(src, name, ...) _G.source = src net[name](...) _G.source = nil end
local function cb(src, action, value)
    local result
    callbacks['vanta-weathersync:server:Admin'](src, function(r) result = r end, action, value)
    return result
end
local function lastNote(src) for i = #notes, 1, -1 do if notes[i].src == src then return notes[i] end end end

loadFile('../vanta-core/shared/locale.lua')
loadFile('locales/en.lua')
loadFile('config.lua')
loadFile('shared/env.lua')
loadFile('server/main.lua')
local S, E = WeatherSync.State, WeatherSync.Env

-- (the start thread, which publishes and runs the clock, is not run here: the tests call Tick and Minute)
E.SetFreeze(false)
E.SetDynamic(true)

-- ── shared helpers ──
check('clock maths', select(1, Env.Clock(13 * 3600 + 5 * 60 + 9)) == 13 and select(2, Env.Clock(13 * 3600 + 5 * 60 + 9)) == 5)
check('clock wraps past midnight', select(1, Env.Clock(25 * 3600)) == 1)
check('22:00 to 21:00 goes back an hour, not forward 23', Env.TargetFor(22 * 3600, 21, 0) == 21 * 3600)
check('23:00 to 01:00 goes forward 2 hours', Env.TargetFor(23 * 3600, 1, 0) == 25 * 3600)
check('weather names are checked', Env.ValidWeather('rain') == 'RAIN' and Env.ValidWeather('LAVA') == nil and Env.ValidWeather(5) == nil)
check('warmest in the afternoon', Env.Temperature('CLEAR', 15 * 3600) > Env.Temperature('CLEAR', 3 * 3600))
check('blizzards are colder than sun', Env.Temperature('BLIZZARD', 15 * 3600) < Env.Temperature('EXTRASUNNY', 3 * 3600))
local range = Config.TemperatureRanges.CLEAR
local t15 = Env.Temperature('CLEAR', 15 * 3600)
check('temperature stays near its range', t15 <= range[2] + 2 and t15 >= range[2] - 3, t15)
Config.TemperatureUnit = 'C'
check('Celsius', Env.Temperature('CLEAR', 15 * 3600) == math.floor((t15 - 32) * 5 / 9 + 0.5) or math.abs(Env.Temperature('CLEAR', 15 * 3600) - (t15 - 32) * 5 / 9) < 1.5)
Config.TemperatureUnit = 'F'
local seq = function(...) local list, i = { ... }, 0 return function() i = i + 1 return list[i] end end
check('rain can turn to thunder', Env.NextWeather('RAIN', seq(10)) == 'THUNDER')
check('rain usually clears', Env.NextWeather('RAIN', seq(90)) == 'CLEARING')
check('thunder clears', Env.NextWeather('THUNDER') == 'CLEARING')
check('nice weather mostly stays nice', Env.NextWeather('CLEAR', seq(20)) == 'EXTRASUNNY' and Env.NextWeather('CLEAR', seq(60)) == 'CLEAR')
check('blizzards ease to snow', Env.NextWeather('BLIZZARD') == 'SNOW')
check('unknown weather goes back to clear', Env.NextWeather('HALLOWEEN') == 'CLEAR')

-- ── config checks ──
local saved = { Config.TimeMultiplier, Config.StartWeather, Config.TemperatureUnit }
Config.TimeMultiplier, Config.StartWeather, Config.TemperatureUnit = 0, 'LAVA', 'K'
local warnings = Env.CheckConfig()
check('bad config values are fixed', #warnings == 3 and Config.TimeMultiplier == 20 and Config.StartWeather == 'EXTRASUNNY' and Config.TemperatureUnit == 'F')
Config.TimeMultiplier, Config.StartWeather, Config.TemperatureUnit = saved[1], saved[2], saved[3]

-- ── the starting state ──
check('starts at the configured hour', select(1, Env.Clock(S.clock)) == Config.BaseTime)
check('weather is published', GlobalState.vanta_weather and GlobalState.vanta_weather.weather == S.weather)
check('time is published', GlobalState.vanta_time and GlobalState.vanta_time.mult == Config.TimeMultiplier)

-- ── the clock ──
local start = S.clock
E.Tick(10)
check('the clock runs at the multiplier', S.clock == start + 10 * Config.TimeMultiplier)
E.SetFreeze(true)
local frozenAt = S.clock
E.Tick(10)
check('a frozen clock stays put', S.clock == frozenAt and GlobalState.vanta_time.freeze == true)
E.SetFreeze(false)

S.clock = 22 * 3600
sent = {}
check('setting the time', E.SetTime(21, 30) == true)
check('clients are told to glide', sent[1] and sent[1].name == 'vanta-weathersync:client:Transition' and sent[1].target == -1 and sent[1].args[1] == 21 * 3600 + 1800)
E.Tick(Config.AdminTimeTransitionSeconds / 2)
check('halfway through the glide', math.abs(S.clock - (22 * 3600 - 900)) < 1, S.clock)
E.Tick(Config.AdminTimeTransitionSeconds)
check('the glide lands on the time', S.clock == 21 * 3600 + 1800 and select(2, Env.Clock(S.clock)) == 30)
E.Tick(1)
check('and the clock carries on after it', S.clock > 21 * 3600 + 1800)
check('hour 24 is refused', E.SetTime(24, 0) == false)
check('negative hours are refused', E.SetTime(-1, 0) == false)
check('minute 60 is refused', E.SetTime(10, 60) == false)
check('fractions are refused', E.SetTime(10.5, 0) == false)
check('text is refused', E.SetTime('noon', 0) == false)

-- real time
Config.RealTimeSync = true
fakeNow = { hour = 16, min = 20, sec = 5 }
E.Tick(1)
check('real time follows the real clock', S.clock == 16 * 3600 + 20 * 60 + 5)
check('real time ignores /time', E.SetTime(3, 0) == false)
Config.RealTimeSync = false
fakeNow = nil

-- ── weather ──
check('set weather', E.SetWeather('rain') == true and S.weather == 'RAIN' and GlobalState.vanta_weather.weather == 'RAIN')
check('unknown weather is refused', E.SetWeather('LAVA') == false and S.weather == 'RAIN')
check('weather must be text', E.SetWeather({}) == false)
for _ = 1, Config.NewWeatherTimer - 1 do E.Minute() end
check('weather waits for the timer', S.weather == 'RAIN')
E.Minute()
check('then changes on its own', S.weather == 'THUNDER' or S.weather == 'CLEARING')
E.SetDynamic(false)
E.SetWeather('FOGGY')
for _ = 1, Config.NewWeatherTimer * 2 do E.Minute() end
check('without dynamic weather it stays', S.weather == 'FOGGY')
E.SetDynamic(true)
check('blackout', E.SetBlackout() == true and GlobalState.vanta_weather.blackout == true)
check('vehicle blackout', E.SetBlackoutVehicle(true) == true and GlobalState.vanta_weather.blackoutVehicle == true)
E.SetBlackout(false) E.SetBlackoutVehicle(false)

-- ── admins ──
aces[1] = { admin = true }
aces[2] = {}
check('players can\'t open the menu state', cb(2, 'state').error ~= nil)
check('players can\'t change the weather', cb(2, 'weather', 'SNOW').error ~= nil and S.weather ~= 'SNOW')
check('players can\'t change the time', cb(2, 'time', { hour = 3, minute = 0 }).error ~= nil)
check('admins see the state', cb(1, 'state').weather == S.weather)
local snap = cb(1, 'weather', 'SNOW')
check('admins change the weather', S.weather == 'SNOW' and snap.weather == 'SNOW' and lastNote(1).kind == 'success')
now = now + 1000
snap = cb(1, 'time', { hour = 6, minute = 15 })
check('admins change the time', snap.target == '06:15')
now = now + 1000
snap = cb(1, 'time', { hour = 99, minute = 0 })
check('a bad time is reported', snap.error ~= nil)
now = now + 1000
local before = S.blackout
cb(1, 'blackout')
cb(1, 'blackout')
check('clicks are rate limited', S.blackout ~= before)
now = now + 1000
cb(1, 'blackout')
check('then allowed again', S.blackout == before)
check('unknown actions are refused', cb(1, 'explode').error ~= nil)
check('the snapshot lists the weather types', #cb(1, 'state').weathers == #Config.AvailableWeatherTypes)

-- qb-weathersync events (qb-adminmenu)
now = now + 1000
from(2, 'qb-weathersync:server:setWeather', 'XMAS')
check('a player can\'t use the qb events', S.weather ~= 'XMAS')
from(1, 'qb-weathersync:server:setWeather', 'XMAS')
check('an admin can', S.weather == 'XMAS')
now = now + 1000
local frozen = S.freeze
from(2, 'qb-weathersync:server:toggleFreezeTime')
check('players can\'t freeze time', S.freeze == frozen)
from(1, 'qb-weathersync:server:toggleFreezeTime')
check('admins can', S.freeze ~= frozen)
E.SetFreeze(false)

-- ── commands ──
check('commands are admin only', commands['weather'].perm == 'admin' and commands['time'].perm == 'admin' and commands['envmenu'].perm == 'admin' and commands['blackout'].perm == 'admin')
commands['weather'].fn(0, { 'clear' })
check('/weather from the console', S.weather == 'CLEAR')
commands['weather'].fn(1, { 'nope' })
check('/weather with a bad type says so', lastNote(1).kind == 'error')
sent = {}
commands['morning'].fn(1, {})
check('/morning glides to 09:00', sent[1] and sent[1].args[1] % 86400 == 9 * 3600)
sent = {}
commands['envmenu'].fn(1, {})
check('/envmenu opens the menu with the state', sent[1] and sent[1].name == 'vanta-weathersync:client:OpenMenu' and sent[1].target == 1 and sent[1].args[1].weather == 'CLEAR')

-- ── exports ──
check('qb-weathersync exports', exported.setWeather and exported.setTime and exported.getWeatherState and exported.getDynamicWeather and exported.nextWeatherStage)
check('JC-EnvironmentSync exports', exported.getTemperatureFormatted and exported.setBlackoutVehicle and exported.getBlackoutVehicleState)
check('getTemperatureFormatted', exported.getTemperatureFormatted():match('^%-?%d+°F$') ~= nil)
check('export setWeather checks the type', exported.setWeather('LAVA') == false)

-- ── locales: every key the server uses exists in English, and every language file loads ──
local f = assert(io.open('server/main.lua', 'rb'))
local server = f:read('a')
f:close()
for key in server:gmatch("Lang:t%('([%w_%.]+)'") do
    if key:sub(-1) ~= '.' then check('English has ' .. key, Lang:t(key) ~= key) end -- 'help.' .. name is checked below
end
for name in pairs({ morning = 1, noon = 1, evening = 1, night = 1 }) do
    check('English has help.' .. name .. 'command', Lang:t('help.' .. name .. 'command') ~= 'help.' .. name .. 'command')
    check('English has time.' .. name, Lang:t('time.' .. name) ~= 'time.' .. name)
end
for _, code in ipairs({ 'de', 'es', 'fr', 'it', 'ja', 'nl', 'pl', 'pt', 'tr', 'zh' }) do
    local ok, err = pcall(loadFile, 'locales/' .. code .. '.lua')
    check('locales/' .. code .. '.lua loads', ok, err)
end

realPrint(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
