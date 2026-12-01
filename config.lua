Config = {}

-- ── Weather ────────────────────────────────────────────────────────────────
Config.DynamicWeather = true       -- weather changes on its own every NewWeatherTimer minutes
Config.StartWeather = 'EXTRASUNNY'
Config.NewWeatherTimer = 30        -- minutes between automatic changes

-- ── Time ───────────────────────────────────────────────────────────────────
Config.BaseTime = 8                -- the hour the server starts at (0-23)
Config.TimeMultiplier = 20         -- 1 = real time, 20 = an in-game day takes 72 real minutes, 60 = a day per 24 minutes
Config.FreezeTime = false
Config.RealTimeSync = false        -- the in-game clock follows the server machine's real clock (overrides the above)
Config.AdminTimeTransitionSeconds = 30 -- /time, /morning... glide to the new time over this many seconds

-- ── Blackout ───────────────────────────────────────────────────────────────
Config.Blackout = false            -- street and building lights off
Config.BlackoutVehicle = false     -- vehicle lights off too, while blacked out

-- ── Temperature (for the phone's Weather app and other resources) ─────────
Config.EnableTemperature = true
Config.TemperatureUnit = 'F'       -- 'F' or 'C'

-- How far a client's clock may drift before it's corrected smoothly (seconds of game time), and past
-- which it snaps straight to the server's time instead (e.g. after a long freeze on the client)
Config.Sync = {
    SmoothSmall = 5,               -- seconds to correct a small drift
    SmoothLarge = 15,              -- seconds to correct a large one
    LargeDrift = 60,
    SnapDrift = 1800,
}

-- The admin menu (/envmenu) and /weather accept these
Config.AvailableWeatherTypes = {
    'EXTRASUNNY', 'CLEAR', 'NEUTRAL', 'CLOUDS', 'OVERCAST', 'CLEARING', 'RAIN', 'THUNDER',
    'SMOG', 'FOGGY', 'SNOWLIGHT', 'SNOW', 'BLIZZARD', 'XMAS',
}

-- Temperature range (°F) for each weather type; the time of day picks a point in it (warmest at 15:00)
Config.TemperatureRanges = {
    EXTRASUNNY = { 85, 110 }, CLEAR = { 65, 90 }, CLOUDS = { 55, 75 }, OVERCAST = { 50, 68 },
    RAIN = { 48, 62 }, CLEARING = { 55, 72 }, THUNDER = { 45, 58 }, SMOG = { 62, 88 },
    FOGGY = { 42, 58 }, SNOW = { 18, 32 }, SNOWLIGHT = { 22, 35 }, BLIZZARD = { -5, 20 },
    XMAS = { 15, 32 }, NEUTRAL = { 60, 78 },
}
