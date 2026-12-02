-- Tests for vanta-weathersync's client: clock prediction, glides, and pausing / resuming the sync. Runs
-- client/main.lua with stock Lua 5.4 against fake natives. Usage: lua tools/test_client.lua
local failures, passes = 0, 0
local realPrint = print
local function check(name, cond, detail)
    if cond then passes = passes + 1 else
        failures = failures + 1
        realPrint('FAIL ' .. name .. (detail ~= nil and (': ' .. tostring(detail)) or ''))
    end
end
print = function() end

local function loadFile(path)
    local f = assert(io.open(path, 'rb'))
    local src = f:read('a'):gsub('`([^`\n]*)`', "joaat('%1')"):gsub('([%w_%.%[%]\'"]+)%s*([%+%-%*/])=%s*', '%1 = %1 %2 ')
    f:close()
    assert(load(src, '@' .. path, 't'))()
end

-- ── natives ──
local now = 0
function GetGameTimer() return now end
local threads = {}
function CreateThread(fn) threads[#threads + 1] = fn end
-- a loop runs one pass: the first Wait returns, the next one stops it
local waitsLeft = 0
function Wait() waitsLeft = waitsLeft - 1 if waitsLeft < 0 then error('stop', 0) end end
local function runOnce(thread) waitsLeft = 1 pcall(thread) end
function GetConvar(_, d) return d end
function GetCurrentResourceName() return 'vanta-weathersync' end
function joaat(s) return #s end
GlobalState = {}
local calls = {}
local function record(name) return function(...) calls[#calls + 1] = { name = name, args = { ... } } end end
for _, n in ipairs({ 'SetWeatherTypeOverTime', 'ClearOverrideWeather', 'ClearWeatherTypePersist', 'SetWeatherTypePersist', 'SetWeatherTypeNowPersist',
    'SetForceVehicleTrails', 'SetForcePedFootstepsTracks', 'SetArtificialLightsState', 'SetArtificialLightsStateAffectsVehicles', 'SetRainLevel',
    'PauseClock', 'SetMillisecondsPerGameMinute', 'NetworkOverrideClockTime', 'SetNuiFocus', 'SendNUIMessage' }) do _G[n] = record(n) end
function GetClockHours() return 0 end
function GetClockMinutes() return 0 end
function GetClockSeconds() return 0 end
local function called(name, arg)
    for _, c in ipairs(calls) do if c.name == name and (arg == nil or c.args[1] == arg) then return true end end
    return false
end
local net, bags, nui = {}, {}, {}
function RegisterNetEvent(name, fn) net[name] = fn end
function AddEventHandler() end
function AddStateBagChangeHandler(key, _, fn) bags[key] = fn end
function RegisterNUICallback(name, fn) nui[name] = fn end
local exported = {}
exports = setmetatable({}, {
    __call = function(_, name, fn) exported[name] = fn end,
    __index = function(_, name)
        if name == 'vanta-core' then return { GetCoreObject = function() return { Functions = {} } end, GetUIAccent = function() return '#8b5cf6' end } end
    end,
})

loadFile('../vanta-core/shared/locale.lua')
loadFile('locales/en.lua')
loadFile('config.lua')
loadFile('shared/env.lua')
loadFile('client/main.lua')

local readState, weatherLoop = threads[1], threads[2]
-- threads started later (the weather fade) run until their first Wait
function CreateThread(fn) local saved = waitsLeft waitsLeft = 0 pcall(fn) waitsLeft = saved end
local function setTime(clock, freeze, mult) GlobalState.vanta_time = { clock = clock, freeze = freeze or false, mult = mult or 20 } bags.vanta_time(nil, nil, GlobalState.vanta_time) end
local function setWeather(w) GlobalState.vanta_weather = { weather = w, blackout = false, blackoutVehicle = false, dynamic = true } bags.vanta_weather(nil, nil, GlobalState.vanta_weather) end

-- ── joining: the state is read straight away ──
GlobalState.vanta_weather = { weather = 'RAIN', blackout = true, blackoutVehicle = false, dynamic = true }
GlobalState.vanta_time = { clock = 10 * 3600, freeze = false, mult = 20 }
readState()
check('weather read on join', exported.getWeatherState() == 'RAIN' and exported.getBlackoutState() == true)
local h, m = exported.getTime()
check('time read on join', h == 10 and m == 0)

-- ── the clock is predicted between updates ──
now = now + 60000 -- a real minute at x20 = 20 game minutes
h, m = exported.getTime()
check('the clock runs between updates', h == 10 and m == 20, h .. ':' .. m)
setTime(10 * 3600 + 20 * 60 + 5)
h, m = exported.getTime()
check('a small correction doesn\'t jump the clock', h == 10 and m == 20)
setTime(10 * 3600, true)
now = now + 60000
local fh, fm = exported.getTime()
check('a frozen clock stays put', fh == 10 and fm <= 20)
setTime(20 * 3600)
readState() -- a fresh read (as on resume) has no drift to fade
h = exported.getTime()
check('a big difference snaps', h == 20)
setTime(14 * 3600, false, 1)
now = now + 60000
h, m = exported.getTime()
check('real-time servers run at x1', h == 14 and m == 1, h .. ':' .. m)

-- ── an admin's time change glides ──
setTime(12 * 3600, false, 20)
net['vanta-weathersync:client:Transition'](18 * 3600, 30)
now = now + 1000
h = exported.getTime()
check('mid-glide the clock is between the two', h >= 12 and h < 18)

-- ── weather is applied, and put back after an interior pauses the sync ──
setWeather('EXTRASUNNY')
calls = {}
runOnce(weatherLoop)
check('weather is applied', called('SetWeatherTypeOverTime', 'EXTRASUNNY'))
check('blackout is applied', called('SetArtificialLightsState'))
net['qb-weathersync:client:DisableSync']()
check('the sync can be paused', exported.isSyncEnabled() == false)
setWeather('RAIN')
calls = {}
runOnce(weatherLoop)
check('nothing is applied while paused', not called('SetWeatherTypeOverTime'))
setWeather('EXTRASUNNY')
calls = {}
net['qb-weathersync:client:EnableSync']()
runOnce(weatherLoop)
check('resuming puts the weather back (the old version left the interior\'s weather)', called('SetWeatherTypeOverTime', 'EXTRASUNNY'))
check('resuming puts the clock back', called('NetworkOverrideClockTime'))
check('the JC event names still work', net['JC-environmentsync:client:DisableSync'] ~= nil and net['vanta-weathersync:client:EnableSync'] ~= nil)

-- ── character select pauses it; loading an existing character must resume it ──
net['qb-weathersync:client:DisableSync']() -- vanta-multicharacter, when the character menu opens
setWeather('THUNDER')
calls = {}
runOnce(weatherLoop)
check('nothing applied during character select', not called('SetWeatherTypeOverTime'))
net['Vanta:Client:OnPlayerLoaded']() -- an existing character spawns (no EnableSync from multicharacter)
check('loading a character resumes the sync', exported.isSyncEnabled() == true)
runOnce(weatherLoop)
check('and the weather is applied', called('SetWeatherTypeOverTime', 'THUNDER'))
GlobalState.vanta_weather.blackout = true
bags.vanta_weather(nil, nil, GlobalState.vanta_weather)
calls = {}
runOnce(weatherLoop)
check('and a blackout after that is applied', called('SetArtificialLightsState', true))

-- ── rain fades out and is handed back ──
setWeather('RAIN')
for _ = 1, 80 do runOnce(weatherLoop) end
setWeather('CLEAR')
calls = {}
for _ = 1, 80 do runOnce(weatherLoop) end
check('rain is handed back to the weather once it fades', called('SetRainLevel', -1.0))

-- ── temperature ──
check('temperature export', type(exported.getTemperature()) == 'number' and exported.getTemperatureFormatted():match('°F$') ~= nil)
check('forecast export', exported.getTemperatureAt(15) > exported.getTemperatureAt(3))

-- ── the menu only works when opened by the server ──
local answered
nui.action({ action = 'weather', value = 'SNOW' }, function(r) answered = r end)
check('the menu does nothing until /envmenu opens it', answered and next(answered) == nil)

realPrint(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
