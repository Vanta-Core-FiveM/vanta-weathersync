# JC-EnvironmentSync

A premium FiveM resource that synchronises time and weather across all players on the server. Features smooth time transitions, dynamic weather progression, blackout mode, a temperature system, and a full in-game admin UI powered by `ox_lib`.

### Supported Frameworks

| Framework | Status |
|---|---|
| [QBCore](https://github.com/qbcore-framework/qb-core) | ✅ Full Support |
| [Qbox](https://github.com/Qbox-project/qbx_core) | ✅ Full Support |
| [ESX](https://github.com/esx-framework/esx_core) | ✅ Full Support |
| Standalone | ✅ Full Support |

The framework is **auto-detected** at startup. No configuration needed — just drop it in and go. You can also force a specific framework via `Config.Framework` if needed.

> [!TIP]
> **Performance First**: This resource uses sub-frame interpolation and native game engine hooks to ensure time and weather transitions are liquid-smooth without causing visual stuttering or UI flickering.

---

## Dependencies

| Resource | Required |
|---|---|
| [ox_lib](https://github.com/overextended/ox_lib) | ✅ Yes |

> **Note:** No framework dependency is required. The bridge auto-detects QBCore, Qbox, ESX, or falls back to Standalone with Ace permissions.

---

## Installation

1. Drop the `JC-EnvironmentSync` folder into your server's `resources` directory.
2. Add `ensure JC-EnvironmentSync` to your `server.cfg` **after** `ox_lib` (and your framework, if applicable).
3. Configure `config.lua` to your liking (see below).
4. Restart your server.

---

## Configuration (`config.lua`)

### Framework & Locale

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Framework` | `string` | `'auto'` | Framework to use. `'auto'` detects automatically. Options: `'qbcore'`, `'esx'`, `'qbox'`, `'standalone'`. |
| `Config.Locale` | `string` | `'en'` | Language for all notifications and command help text. See [Supported Languages](#supported-languages). |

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
| `Config.RealTimeSync` | `boolean` | `false` | Sync in-game time to the server's real-world clock. |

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
| `Config.SYNC_SNAP_THRESHOLD_SECONDS` | `number` | `1800` | Difference in seconds above which the client snaps immediately instead of smoothing. |

### Blackout

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Blackout` | `boolean` | `false` | If `true`, artificial lights (street lights, building lights) are disabled on start. |
| `Config.BlackoutVehicle` | `boolean` | `false` | If `true`, vehicle lights are also affected by blackout mode. |

### Temperature System

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.EnableTemperature` | `boolean` | `true` | Enable temperature calculation, accessible via exports. |
| `Config.TemperatureUnit` | `string` | `'F'` | Temperature unit. `'F'` for Fahrenheit, `'C'` for Celsius. |

Temperature is calculated dynamically based on the current weather type and time of day. It follows a natural curve — coldest around 5 AM, warmest around 3 PM — and varies per weather type (e.g. `BLIZZARD` ranges from -5°F to 20°F, `EXTRASUNNY` from 85°F to 110°F).

### Version Check

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.VersionCheck` | `boolean` | `true` | Automatically check for a newer release on server start. |

---

## Available Weather Types

```
CLEAR  EXTRASUNNY  CLOUDS  OVERCAST  RAIN  CLEARING
THUNDER  SMOG  FOGGY  XMAS  SNOW  SNOWLIGHT  BLIZZARD  NEUTRAL
```

---

## Supported Languages

| Code | Language |
|---|---|
| `en` | English |
| `es` | Spanish |
| `pt` | Portuguese |
| `fr` | French |
| `de` | German |
| `it` | Italian |
| `nl` | Dutch |
| `pl` | Polish |
| `tr` | Turkish |
| `ja` | Japanese |
| `zh` | Chinese (Simplified) |

Set `Config.Locale = 'es'` (or any code above) in your `config.lua` to switch languages.

---

## Admin Commands

All commands require the `admin` permission level. Permission is checked via the active framework (QBCore groups, ESX groups, or Ace permissions for Standalone).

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

### Weather & Environment

```lua
-- Advance weather to the next stage immediately
exports['JC-EnvironmentSync']:nextWeatherStage()

-- Set weather to a specific type (must be in AvailableWeatherTypes)
-- Returns true on success, false if the type is invalid
local ok = exports['JC-EnvironmentSync']:setWeather('RAIN')

-- Toggle or explicitly set blackout (pass nil to toggle, true/false to set)
local isOn = exports['JC-EnvironmentSync']:setBlackout()         -- toggle
local isOn = exports['JC-EnvironmentSync']:setBlackout(true)     -- force on

-- Toggle or explicitly set vehicle blackout
local isOn = exports['JC-EnvironmentSync']:setBlackoutVehicle()

-- Toggle or explicitly set time freeze
local isFrozen = exports['JC-EnvironmentSync']:setTimeFreeze()

-- Toggle or explicitly set dynamic weather
local isEnabled = exports['JC-EnvironmentSync']:setDynamicWeather()
```

### Getters

```lua
local weather  = exports['JC-EnvironmentSync']:getWeatherState()         -- string, e.g. "RAIN"
local blackout = exports['JC-EnvironmentSync']:getBlackoutState()        -- boolean
local vBlkout  = exports['JC-EnvironmentSync']:getBlackoutVehicleState() -- boolean
local frozen   = exports['JC-EnvironmentSync']:getTimeFreezeState()      -- boolean
```

### Temperature

```lua
-- Get the current temperature as a number (in the configured unit)
local temp = exports['JC-EnvironmentSync']:getTemperature()       -- e.g. 72

-- Get the configured unit string
local unit = exports['JC-EnvironmentSync']:getTemperatureUnit()   -- "F" or "C"

-- Get a pre-formatted string
local str = exports['JC-EnvironmentSync']:getTemperatureFormatted() -- "72°F"
```

> **Tip:** Use the temperature exports in your HUD, survival scripts, or clothing systems to create immersive gameplay.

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

## Config Validation

The resource validates your `config.lua` on startup and prints warnings to the server console if any values are invalid. It will auto-correct common mistakes:

- `TimeMultiplier <= 0` → defaults to `20`
- `StartWeather` not in `AvailableWeatherTypes` → prints a warning
- `BaseTime` not a number → defaults to `8`
- `NewWeatherTimer <= 0` → defaults to `30`
- `TemperatureUnit` not `'F'` or `'C'` → defaults to `'F'`
- Invalid `Locale` → defaults to `'en'`

---

## Framework Bridge

The resource uses a modular bridge system that abstracts framework-specific APIs:

| Function | QBCore / Qbox | ESX | Standalone |
|---|---|---|---|
| **Permissions** | `QBCore.Functions.HasPermission` | `xPlayer.getGroup()` | `IsPlayerAceAllowed` |
| **Notifications** | `QBCore:Notify` | `esx:showNotification` | `ox_lib:notify` / chat |
| **Commands** | `QBCore.Commands.Add` | `ESX.RegisterCommand` | Native `RegisterCommand` |
| **Player Loaded** | `QBCore:Client:OnPlayerLoaded` | `esx:playerLoaded` | `onClientResourceStart` |

The bridge files are included in `escrow_ignore` so server owners can customize them if needed.

---

## Author

**JustCole** — `v1.0.0`

---
*Built with ❤️ for the FiveM Community.*
