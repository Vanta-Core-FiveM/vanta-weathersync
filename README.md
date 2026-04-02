# JC-EnvironmentSync

A FiveM resource for **QBCore** that synchronises time and weather across all players on the server. Supports smooth time transitions, dynamic weather progression, blackout mode, and a full in-game admin UI powered by `ox_lib`.

---

## Dependencies

| Resource | Required |
|---|---|
| [qb-core](https://github.com/qbcore-framework/qb-core) | ✅ Yes |
| [ox_lib](https://github.com/overextended/ox_lib) | ✅ Yes |

---

## Installation

1. Drop the `JC-EnvironmentSync` folder into your server's `resources` directory.
2. Add `ensure JC-EnvironmentSync` to your `server.cfg` **after** `qb-core` and `ox_lib`.
3. Configure `config.lua` to your liking (see below).
4. Restart your server.

---

## Configuration (`config.lua`)

### Weather

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.DynamicWeather` | `boolean` | `true` | Automatically progress through weather stages over time. |
| `Config.StartWeather` | `string` | `'EXTRASUNNY'` | The weather type applied when the resource starts. |
| `Config.NewWeatherTimer` | `number` | `30` | Minutes between automatic weather changes (when dynamic weather is on). |
| `Config.Disabled` | `boolean` | `false` | Disables all syncing for all clients. |
| `Config.AvailableWeatherTypes` | `table` | See config | List of weather types that can be selected via command or admin UI. |

### Time

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.BaseTime` | `number` | `8` | Starting time. Values `0–24` are treated as an **hour of the day**. Larger values are treated as raw seconds. |
| `Config.TimeOffset` | `number` | `0` | Added on top of base time. Values under `10000` are treated as **minutes**, larger values as seconds. |
| `Config.TimeMultiplier` | `number` | `20` | How fast in-game time progresses. `1` = real-time. `60` = 1 real minute equals 1 in-game hour. |
| `Config.FreezeTime` | `boolean` | `false` | If `true`, time does not advance. |
| `Config.RealTimeSync` | `boolean` | `false` | Sync in-game time to the real-world clock. Not recommended for most servers. |

### Admin Time Transitions

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.AdminTimeTransitionSeconds` | `number` | `30` | Duration in seconds for smooth time transitions when an admin sets the time. |

### Client Sync Smoothing

These control how the client handles small vs. large differences between its predicted time and the server's authoritative time.

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.SYNC_SMOOTH_SECONDS_SMALL` | `number` | `5` | Drift correction speed for small differences. |
| `Config.SYNC_SMOOTH_SECONDS_LARGE` | `number` | `15` | Drift correction speed for large differences. |
| `Config.SYNC_SMOOTH_START_THRESHOLD` | `number` | `60` | Difference in seconds above which "large" smoothing is used. |
| `Config.SYNC_SNAP_THRESHOLD_SECONDS` | `number` | `1800` | Difference in seconds above which the client snaps immediately instead of smoothing (e.g. after a server restart). |

### Blackout

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Blackout` | `boolean` | `false` | If `true`, artificial lights (street lights, building lights) are disabled on start. |
| `Config.BlackoutVehicle` | `boolean` | `false` | If `true`, vehicle lights are also affected by blackout mode. |

---

## Available Weather Types

```
CLEAR  EXTRASUNNY  CLOUDS  OVERCAST  RAIN  CLEARING
THUNDER  SMOG  FOGGY  XMAS  SNOW  SNOWLIGHT  BLIZZARD  NEUTRAL
```

---

## Admin Commands

All commands require the `admin` permission level (QBCore ACE).

| Command | Arguments | Description |
|---|---|---|
| `/time` | `<hour> <minute>` | Smoothly transition to a specific time. Hour: `0–23`, Minute: `0–59`. |
| `/morning` | — | Smoothly transition to **09:00**. |
| `/noon` | — | Smoothly transition to **12:00**. |
| `/evening` | — | Smoothly transition to **18:00**. |
| `/night` | — | Smoothly transition to **23:00**. |
| `/freeze` | — | Toggle time freeze on/off. |
| `/weather` | `<type>` | Set the weather immediately to any type from the available list. |
| `/dynamicweather` | — | Toggle automatic weather progression on/off. |
| `/blackout` | — | Toggle blackout mode (street/building lights) on/off. |
| `/envmenu` | — | Open the in-game admin UI (requires admin permission). |

---

## Admin UI (`/envmenu`)

Opens a full context menu (powered by `ox_lib`) allowing admins to:

- Set a custom time of day via a number input dialog.
- Select any weather type from a visual list.
- Toggle frozen time.
- Toggle dynamic weather progression.
- Toggle blackout mode.
- Toggle vehicle blackout mode.

---

## Server Exports

These can be called from any other server-side resource.

```lua
-- Advance weather to the next stage immediately
exports['JC-environmentsync']:nextWeatherStage()

-- Set weather to a specific type (must be in AvailableWeatherTypes)
-- Returns true on success, false if the type is invalid
local ok = exports['JC-environmentsync']:setWeather('RAIN')

-- Toggle or explicitly set blackout (pass nil to toggle, true/false to set)
local isOn = exports['JC-environmentsync']:setBlackout()         -- toggle
local isOn = exports['JC-environmentsync']:setBlackout(true)     -- force on
local isOn = exports['JC-environmentsync']:setBlackout(false)    -- force off

-- Toggle or explicitly set vehicle blackout
local isOn = exports['JC-environmentsync']:setBlackoutVehicle()
local isOn = exports['JC-environmentsync']:setBlackoutVehicle(true)

-- Toggle or explicitly set time freeze
local isFrozen = exports['JC-environmentsync']:setTimeFreeze()
local isFrozen = exports['JC-environmentsync']:setTimeFreeze(true)

-- Toggle or explicitly set dynamic weather
local isEnabled = exports['JC-environmentsync']:setDynamicWeather()
local isEnabled = exports['JC-environmentsync']:setDynamicWeather(false)

-- Getters — return the current state of each setting
local weather  = exports['JC-environmentsync']:getWeatherState()        -- string, e.g. "RAIN"
local blackout = exports['JC-environmentsync']:getBlackoutState()       -- boolean
local vBlkout  = exports['JC-environmentsync']:getBlackoutVehicleState() -- boolean
local frozen   = exports['JC-environmentsync']:getTimeFreezeState()     -- boolean
```

---

## Net Events (Advanced)

These are the internal net events used by the resource. You can listen to or trigger them from other resources if needed.

### Client → Server

| Event | Arguments | Description |
|---|---|---|
| `JC-environmentsync:server:RequestStateSync` | — | Request the server to push the current time and weather to the calling client. |
| `JC-environmentsync:server:setWeather` | `weather (string)` | Request a weather change (admin only). |
| `JC-environmentsync:server:setTime` | `hour, minute` | Request a time change with smooth transition (admin only). |
| `JC-environmentsync:server:toggleFreezeTime` | — | Toggle time freeze (admin only). |
| `JC-environmentsync:server:toggleDynamicWeather` | — | Toggle dynamic weather (admin only). |
| `JC-environmentsync:server:toggleBlackout` | — | Toggle blackout (admin only). |
| `JC-environmentsync:server:toggleBlackoutVehicle` | — | Toggle vehicle blackout (admin only). |
| `JC-environmentsync:server:requestOpenUI` | — | Request the server to open the admin UI on the caller's client (admin only). |

### Server → Client

| Event | Arguments | Description |
|---|---|---|
| `JC-environmentsync:client:SyncWeather` | `weather, blackout, blackoutVehicle` | Broadcasts the current weather and blackout state. |
| `JC-environmentsync:client:SyncTime` | `baseTime, timeOffset, freezeTime` | Broadcasts the current authoritative time. Sent every 5 seconds. |
| `JC-environmentsync:client:StartTimeTransition` | `targetBaseTime, durationSeconds` | Tells all clients to smoothly glide to a new time over the given duration. |
| `JC-environmentsync:client:EnableSync` | — | Re-enables syncing on a specific client. |
| `JC-environmentsync:client:DisableSync` | — | Disables syncing on a specific client. |
| `JC-environmentsync:client:openUI` | — | Opens the admin UI on the receiving client. |

---

## Author

**JustCole** — `v0.03`
