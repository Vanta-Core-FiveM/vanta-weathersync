Config = {}

--------------------------------------------------------------------
-- WEATHER SETTINGS
--------------------------------------------------------------------
Config.DynamicWeather = true
Config.StartWeather = 'EXTRASUNNY'

--------------------------------------------------------------------
-- TIME SETTINGS
--------------------------------------------------------------------
-- If 0–24: treated as HOUR of day
-- If large: treated as UNIX timestamp seconds
Config.BaseTime = 8

-- Small values treated as minutes, large as seconds
Config.TimeOffset = 0

-- 1 = real-time, 60 = 1 real minute = 1 in-game hour
Config.TimeMultiplier = 20

Config.FreezeTime = false
Config.RealTimeSync = false -- not recommended

--------------------------------------------------------------------
-- BLACKOUT SETTINGS
--------------------------------------------------------------------
Config.Blackout = false
Config.BlackoutVehicle = false

--------------------------------------------------------------------
-- WEATHER TIMING
--------------------------------------------------------------------
Config.NewWeatherTimer = 30
Config.Disabled = false

--------------------------------------------------------------------
-- ADMIN CONTROLS
--------------------------------------------------------------------
Config.AdminTimeTransitionSeconds = 30

--------------------------------------------------------------------
-- CLIENT TIME SYNC SMOOTHING
--------------------------------------------------------------------
Config.SYNC_SMOOTH_SECONDS_SMALL = 5
Config.SYNC_SMOOTH_SECONDS_LARGE = 15
Config.SYNC_SMOOTH_START_THRESHOLD = 60
Config.SYNC_SNAP_THRESHOLD_SECONDS = 1800

--------------------------------------------------------------------
-- AVAILABLE WEATHER TYPES (HALLOWEEN REMOVED)
--------------------------------------------------------------------
Config.AvailableWeatherTypes = {
    'CLEAR',
    'EXTRASUNNY',
    'CLOUDS',
    'OVERCAST',
    'RAIN',
    'CLEARING',
    'THUNDER',
    'SMOG',
    'FOGGY',
    'XMAS',
    'SNOW',
    'SNOWLIGHT',
    'BLIZZARD',
    'NEUTRAL',
}