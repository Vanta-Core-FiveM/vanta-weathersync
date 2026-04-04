# 🌦️ JC-EnvironmentSync

A powerful, fully synchronized **time & weather system** for FiveM servers using **QBCore**. Designed for realism, smooth transitions, and full administrative control.

---

## 🎬 Preview

Get a quick look at **JC-EnvironmentSync** in action — showcasing time transitions, dynamic weather, and admin controls:

videoJC-EnvironmentSync Preview (Time & Weather Sync Showcase)[https://www.youtube.com/watch?v=CAV06vFefM0](https://www.youtube.com/watch?v=CAV06vFefM0)

---

## ✨ Features

- ⏱️ Fully synchronized time across all players
- 🌤️ Dynamic weather progression system
- 🌙 Smooth time transitions (no abrupt jumps)
- ⚡ Blackout mode (city-wide & vehicle support)
- 🧠 Smart client-side sync smoothing
- 🎛️ Full admin UI powered by `ox_lib`
- 🔌 Easy exports for developer integration
- 🔒 Permission-based admin controls

---

## 📦 Dependencies

| Resource                                               | Required |
| ------------------------------------------------------ | -------- |
| [qb-core](https://github.com/qbcore-framework/qb-core) | ✅ Yes   |
| [ox_lib](https://github.com/overextended/ox_lib)       | ✅ Yes   |

---

## 🚀 Installation

1. Drop the `JC-EnvironmentSync` folder into your server's `resources` directory.
2. Add this to your `server.cfg`:

   ```cfg
   ensure qb-core
   ensure ox_lib
   ensure JC-EnvironmentSync
   ```

3. Configure `config.lua` to your liking.
4. Restart your server.

---

## ⚙️ Configuration (`config.lua`)

### 🌦️ Weather

| Option                         | Type      | Default        | Description                              |
| ------------------------------ | --------- | -------------- | ---------------------------------------- |
| `Config.DynamicWeather`        | `boolean` | `true`         | Automatically progress weather over time |
| `Config.StartWeather`          | `string`  | `'EXTRASUNNY'` | Default weather on start                 |
| `Config.NewWeatherTimer`       | `number`  | `30`           | Minutes between weather changes          |
| `Config.Disabled`              | `boolean` | `false`        | Disable all syncing                      |
| `Config.AvailableWeatherTypes` | `table`   | See config     | Allowed weather types                    |

### 🕒 Time

| Option                  | Type      | Default | Description                 |
| ----------------------- | --------- | ------- | --------------------------- |
| `Config.BaseTime`       | `number`  | `8`     | Starting hour               |
| `Config.TimeOffset`     | `number`  | `0`     | Offset applied to base time |
| `Config.TimeMultiplier` | `number`  | `20`    | Time speed                  |
| `Config.FreezeTime`     | `boolean` | `false` | Freeze time                 |
| `Config.RealTimeSync`   | `boolean` | `false` | Sync with real-world time   |

### 🎛️ Admin Transitions

| Option                              | Default | Description                |
| ----------------------------------- | ------- | -------------------------- |
| `Config.AdminTimeTransitionSeconds` | `30`    | Smooth transition duration |

### 🔄 Sync Smoothing

| Option                               | Default | Description                   |
| ------------------------------------ | ------- | ----------------------------- |
| `Config.SYNC_SMOOTH_SECONDS_SMALL`   | `5`     | Small drift correction        |
| `Config.SYNC_SMOOTH_SECONDS_LARGE`   | `15`    | Large drift correction        |
| `Config.SYNC_SMOOTH_START_THRESHOLD` | `60`    | Threshold for large smoothing |
| `Config.SYNC_SNAP_THRESHOLD_SECONDS` | `1800`  | Snap threshold                |

### ⚡ Blackout

| Option                   | Default | Description            |
| ------------------------ | ------- | ---------------------- |
| `Config.Blackout`        | `false` | Disable city lights    |
| `Config.BlackoutVehicle` | `false` | Disable vehicle lights |

---

## 🌍 Weather Types

```
CLEAR  EXTRASUNNY  CLOUDS  OVERCAST  RAIN  CLEARING
THUNDER  SMOG  FOGGY  XMAS  SNOW  SNOWLIGHT  BLIZZARD  NEUTRAL
```

---

## 🛠️ Admin Commands

| Command           | Description          |
| ----------------- | -------------------- |
| `/time <h> <m>`   | Set custom time      |
| `/morning`        | 09:00                |
| `/noon`           | 12:00                |
| `/evening`        | 18:00                |
| `/night`          | 23:00                |
| `/freeze`         | Toggle time freeze   |
| `/weather <type>` | Set weather          |
| `/dynamicweather` | Toggle weather cycle |
| `/blackout`       | Toggle blackout      |
| `/envmenu`        | Open admin UI        |

---

## 🎮 Admin UI

Accessible via `/envmenu`, includes:

- Time selector
- Weather picker
- Freeze toggle
- Dynamic weather toggle
- Blackout controls

---

## 🔌 Exports

```lua
exports['JC-environmentsync']:setWeather('RAIN')
exports['JC-environmentsync']:setTimeFreeze(true)
exports['JC-environmentsync']:setDynamicWeather(false)
```

---

## 📡 Events (Advanced)

Supports full client/server event syncing for developers.

---

## 👨‍💻 Author

**JustCole** — v0.03
[https://jc-development-store.tebex.io/category/3277215](https://jc-development-store.tebex.io/category/3277215)

---

## 💡 Why Use JC-EnvironmentSync?

Unlike basic sync scripts, this system focuses on:

- Smooth immersion (no harsh transitions)
- Performance-friendly syncing
- Developer flexibility
- Clean admin experience

---

## 📌 Status

✅ Actively maintained
✅ Production ready
✅ Framework compatible (QBCore)

---

💬 Need help or support? Reach out via your Tebex page or Discord.
