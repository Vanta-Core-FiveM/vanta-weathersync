# 🌤️ JC-EnvironmentSync

A premium FiveM resource that synchronizes time and weather across all players on the server. Originally built for **QBCore**, it now features a universal bridge supporting **ESX, Qbox, and Standalone** frameworks.

---

## 📺 Showcase / Preview

> [!TIP]
> Paste your YouTube video link below to showcase the resource to your users!

[![JC-EnvironmentSync Showcase](https://img.youtube.com/vi/YOUR_VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=YOUR_VIDEO_ID)

*(Replace `YOUR_VIDEO_ID` with your actual YouTube video ID in the section above)*

---

## ✨ Features

- ⏱️ **Universal Sync**: Fully synchronized time across all players.
- 🌤️ **Dynamic Weather**: Automated weather progression system.
- 🌙 **Smooth Transitions**: No abrupt jumps; time glides to its destination.
- ⚡ **Blackout Mode**: City-wide and vehicle-specific blackout support.
- 🧠 **Smart Smoothing**: Client-side drift correction for lag-free visuals.
- 🎛️ **Modern Admin UI**: Full context menu powered by `ox_lib`.
- 🔌 **Developer Friendly**: Comprehensive server-side exports and net events.

---

## 📦 Dependencies

| Resource | Required |
|---|---|
| [qb-core](https://github.com/qbcore-framework/qb-core) / [ESX](https://github.com/esx-framework/esx_core) / [Qbox](https://github.com/Qbox-project/qbx_core) | ✅ Yes |
| [ox_lib](https://github.com/overextended/ox_lib) | ✅ Yes |

---

## 🚀 Installation

1. Drop the `JC-EnvironmentSync` folder into your server's `resources` directory.
2. Add `ensure JC-EnvironmentSync` to your `server.cfg` **after** your framework and `ox_lib`.
3. Configure `config.lua` to your liking (see below).
4. Restart your server.

---

## ⚙️ Configuration (`config.lua`)

### 🌦️ Weather

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.DynamicWeather` | `boolean` | `true` | Automatically progress through weather stages over time. |
| `Config.StartWeather` | `string` | `'EXTRASUNNY'` | The weather type applied when the resource starts. |
| `Config.NewWeatherTimer` | `number` | `30` | Minutes between automatic weather changes (when dynamic weather is on). |
| `Config.Disabled` | `boolean` | `false` | Disables all syncing for all clients. |
| `Config.AvailableWeatherTypes` | `table` | See config | List of weather types that can be selected via command or admin UI. |

### 🕒 Time

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.BaseTime` | `number` | `8` | Starting time. Values `0–24` are treated as an **hour of the day**. Larger values are treated as raw seconds. |
| `Config.TimeOffset` | `number` | `0` | Added on top of base time. Values under `10000` are treated as **minutes**, larger values as seconds. |
| `Config.TimeMultiplier` | `number` | `20` | How fast in-game time progresses. `1` = real-time. `60` = 1 real minute equals 1 in-game hour. |
| `Config.FreezeTime` | `boolean` | `false` | If `true`, time does not advance. |
| `Config.RealTimeSync` | `boolean` | `false` | Sync in-game time to the real-world clock. Not recommended for most servers. |

### 🔨 Admin Time Transitions

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.AdminTimeTransitionSeconds` | `number` | `30` | Duration in seconds for smooth time transitions when an admin sets the time. |

### 🔄 Client Sync Smoothing

These control how the client handles small vs. large differences between its predicted time and the server's authoritative time.

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.SYNC_SMOOTH_SECONDS_SMALL` | `number` | `5` | Drift correction speed for small differences. |
| `Config.SYNC_SMOOTH_SECONDS_LARGE` | `number` | `15` | Drift correction speed for large differences. |
| `Config.SYNC_SMOOTH_START_THRESHOLD` | `number` | `60` | Difference in seconds above which "large" smoothing is used. |
| `Config.SYNC_SNAP_THRESHOLD_SECONDS` | `number` | `1800` | Difference in seconds above which the client snaps immediately instead of smoothing (e.g. after a server restart). |

### 🌑 Blackout

| Option | Type | Default | Description |
|---|---|---|---|
| `Config.Blackout` | `boolean` | `false` | If `true`, artificial lights (street lights, building lights) are disabled on start. |
| `Config.BlackoutVehicle` | `boolean` | `false` | If `true`, vehicle lights are also affected by blackout mode. |

---

## 🌍 Available Weather Types

```text
CLEAR  EXTRASUNNY  CLOUDS  OVERCAST  RAIN  CLEARING
THUNDER  SMOG  FOGGY  XMAS  SNOW  SNOWLIGHT  BLIZZARD  NEUTRAL
```

---

## 🛠️ Admin Commands

All commands require `admin` permissions.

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

## 🖱️ Admin UI (`/envmenu`)

Opens a full context menu (powered by `ox_lib`) allowing admins to:

- Set a custom time of day via a number input dialog.
- Select any weather type from a visual list.
- Toggle frozen time.
- Toggle dynamic weather progression.
- Toggle blackout mode.
- Toggle vehicle blackout mode.

---

## 🔌 Server Exports

These can be called from any other server-side resource.

```lua
-- Advance weather to the next stage immediately
exports['JC-EnvironmentSync']:nextWeatherStage()

-- Set weather to a specific type (must be in AvailableWeatherTypes)
-- Returns true on success, false if the type is invalid
local ok = exports['JC-EnvironmentSync']:setWeather('RAIN')

-- Toggle or explicitly set blackout (pass nil to toggle, true/false to set)
local isOn = exports['JC-EnvironmentSync']:setBlackout()         -- toggle
local isOn = exports['JC-EnvironmentSync']:setBlackout(true)     -- force on
local isOn = exports['JC-EnvironmentSync']:setBlackout(false)    -- force off

-- Toggle or explicitly set vehicle blackout
local isOn = exports['JC-EnvironmentSync']:setBlackoutVehicle()
local isOn = exports['JC-EnvironmentSync']:setBlackoutVehicle(true)

-- Toggle or explicitly set time freeze
local isFrozen = exports['JC-EnvironmentSync']:setTimeFreeze()
local isFrozen = exports['JC-EnvironmentSync']:setTimeFreeze(true)

-- Toggle or explicitly set dynamic weather
local isEnabled = exports['JC-EnvironmentSync']:setDynamicWeather()
local isEnabled = exports['JC-EnvironmentSync']:setDynamicWeather(false)

-- Getters — return the current state of each setting
local weather  = exports['JC-EnvironmentSync']:getWeatherState()        -- string, e.g. "RAIN"
local blackout = exports['JC-EnvironmentSync']:getBlackoutState()       -- boolean
local vBlkout  = exports['JC-EnvironmentSync']:getBlackoutVehicleState() -- boolean
local frozen   = exports['JC-EnvironmentSync']:getTimeFreezeState()     -- boolean
```

---

## 📡 Net Events (Advanced)

Internal net events for deep integration.

### ⬆️ Client → Server

| Event | Arguments | Description |
|---|---|---|
| `JC-EnvironmentSync:server:RequestStateSync` | — | Request the server to push the current state. |
| `JC-EnvironmentSync:server:setWeather` | `weather (string)` | Set weather (admin only). |
| `JC-EnvironmentSync:server:setTime` | `hour, minute` | Set time (admin only). |
| `JC-EnvironmentSync:server:toggleFreezeTime` | — | Toggle time freeze (admin only). |
| `JC-EnvironmentSync:server:toggleDynamicWeather` | — | Toggle dynamic weather (admin only). |
| `JC-EnvironmentSync:server:toggleBlackout` | — | Toggle blackout (admin only). |
| `JC-EnvironmentSync:server:toggleBlackoutVehicle` | — | Toggle vehicle blackout (admin only). |
| `JC-EnvironmentSync:server:requestOpenUI` | — | Open admin UI (admin only). |

### ⬇️ Server → Client

| Event | Arguments | Description |
|---|---|---|
| `JC-EnvironmentSync:client:SyncWeather` | `weather, blackout, blackoutVehicle` | Broadcasts current state. |
| `JC-EnvironmentSync:client:SyncTime` | `baseTime, timeOffset, freezeTime` | Broadcasts authoritative time. |
| `JC-EnvironmentSync:client:StartTimeTransition` | `targetBaseTime, durationSeconds` | Smooth glide to new time. |
| `JC-EnvironmentSync:client:EnableSync` | — | Enable client syncing. |
| `JC-EnvironmentSync:client:DisableSync` | — | Disable client syncing. |
| `JC-EnvironmentSync:client:openUI` | — | Open UI on client. |

---

## 👨‍🎨 Author

**JustCole** — `v1.0.1`
[Visit Store](https://jc-development-store.tebex.io/category/3277215)
