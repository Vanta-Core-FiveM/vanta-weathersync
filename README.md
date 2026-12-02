# vanta-weathersync

Time and weather sync for [Vanta Core](https://github.com/Vanta-Core-FiveM/vanta-core). Converted from
JC-EnvironmentSync by JustCole.

- **Synced time:** every player sees the same clock. It runs at `Config.TimeMultiplier` (20 by default, so an
  in-game day lasts 72 minutes), or follows the server's real clock with `Config.RealTimeSync`.
- **Smooth time changes:** when an admin sets the time, the clock glides there over 30 seconds instead of
  jumping. It takes the shortest way round, so 22:00 → 21:00 goes back an hour.
- **Dynamic weather:** every 30 minutes the weather moves on. Nice weather mostly stays nice; rain can turn to
  thunder; storms and fog clear up. Weather changes fade in over 15 seconds, and rain builds up and dies down.
- **Blackout:** street and building lights off, optionally vehicle lights too.
- **Temperature:** worked out from the weather and the time of day (warmest at 15:00), the same on every
  client. The [vanta-phone](https://github.com/Vanta-Core-FiveM/vanta-phone) Weather app shows it, with an hourly
  forecast and the day's high and low.
- **Admin menu (`/envmenu`):** time presets and a custom time, every weather type, and switches for frozen
  time, dynamic weather and blackout. It uses the Vanta UI.

## Requirements

- [vanta-core](https://github.com/Vanta-Core-FiveM/vanta-core)

No ox_lib needed.

## Installation

Put this folder in your `resources` directory and add, after `vanta-core`:

```cfg
ensure vanta-weathersync
```

It also answers to the `qb-weathersync` name, so character select (vanta-multicharacter), admin menus and
housing resources that use qb-weathersync's events and exports work with it.

Settings are in `config.lua`: start weather, the weather timer, start hour, time speed, real time, blackout,
the temperature unit (°F or °C) and the temperature range for each weather type. The language follows
`setr vanta_locale` (en, de, es, fr, it, ja, nl, pl, pt, tr, zh).

## Commands

All of them are admin only.

| Command | What it does |
|---|---|
| `/envmenu` | Opens the time and weather menu |
| `/time [hour] [minute]` | Glides to that time |
| `/morning`, `/noon`, `/evening`, `/night` | Glide to 09:00, 12:00, 18:00, 23:00 |
| `/freeze` | Stops or starts the clock |
| `/weather [type]` | Sets the weather (it then stays for a full timer before changing on its own) |
| `/dynamicweather` | Turns automatic weather changes on or off |
| `/blackout` | Turns the blackout on or off |

Weather types: `EXTRASUNNY CLEAR NEUTRAL CLOUDS OVERCAST CLEARING RAIN THUNDER SMOG FOGGY SNOWLIGHT SNOW BLIZZARD XMAS`

## For other resources

Pause the sync while a player is somewhere with its own weather and time (an interior, character select),
then resume it. On resume the weather, lights and clock are put back straight away.

```lua
TriggerEvent('vanta-weathersync:client:DisableSync') -- or qb-weathersync:client:DisableSync
TriggerEvent('vanta-weathersync:client:EnableSync')  -- or qb-weathersync:client:EnableSync
```

Server exports (qb-weathersync and JC-EnvironmentSync names both work):

```lua
local ws = exports['vanta-weathersync']
ws:setWeather('RAIN')           -- true if it's a known type
ws:setTime(21, 30)              -- glides there; false for a bad time or with real-time sync
ws:nextWeatherStage()
ws:setBlackout(true)            -- leave the argument out to toggle; returns the new state
ws:setBlackoutVehicle(true)
ws:setTimeFreeze(true)
ws:setDynamicWeather(false)
ws:getWeatherState()            -- 'RAIN'
ws:getTime()                    -- 21, 30
ws:getBlackoutState(), ws:getBlackoutVehicleState(), ws:getTimeFreezeState(), ws:getDynamicWeatherState()
ws:getTemperature()             -- 58 (nil if Config.EnableTemperature is off)
ws:getTemperatureUnit()         -- 'F'
ws:getTemperatureFormatted()    -- '58°F'
```

Client exports: `getTemperature()`, `getTemperatureAt(hour)` (for forecasts), `getTemperatureUnit()`,
`getTemperatureFormatted()`, `getWeatherState()`, `getTime()`, `getBlackoutState()`, `getDynamicWeatherState()`,
`isSyncEnabled()`.

The state is in `GlobalState.vanta_weather` (`weather`, `blackout`, `blackoutVehicle`, `dynamic`) and
`GlobalState.vanta_time` (`clock` in game seconds, `freeze`, `mult`).

## How it works

The server owns the weather and the clock and publishes them in GlobalState, which every player receives,
including players who join later. Clients predict the clock between updates (every 10 seconds) and fade out
any small difference instead of jumping. GTA's own clock runs at the right speed and is only corrected when it
is more than 3 seconds off, which keeps the sun and moon from jittering.

Only admins can change anything: the menu, the commands and qb-weathersync's events all check the player's
permission on the server, and clicks are rate limited.

### Changes from JC-EnvironmentSync

- Made for Vanta Core: the QBCore / ESX / Qbox / standalone bridge is gone, and permissions, commands,
  notifications and languages come from vanta-core. No ox_lib.
- The `/envmenu` menu is a Vanta UI page instead of ox_lib context menus, and opens straight from the
  server (no request event).
- Removed the version check, which contacted a GitHub Gist on every start.
- Fixed: resuming the sync (after an interior or character select) left that place's weather and lights,
  because the client only re-applied weather when it changed.
- Fixed: with real-time sync, clients predicted the clock at the configured multiplier and drifted until the
  next update. The server now tells clients the speed.
- Fixed: after rain faded out, the rain level stayed forced at zero. It's now handed back to the weather.
- Fixed: anyone could ask the server to resend the whole state as often as they liked. GlobalState already
  reaches every player, so that event is gone.
- The temperature is worked out on each client from the synced weather and clock (the same maths as the
  server), instead of being resent every minute.
- `Config.TimeOffset`, `Config.Disabled`, `Config.Locale`, `Config.Framework` and `Config.VersionCheck` are
  gone; `Config.SYNC_*` became `Config.Sync`. The vms-housing integration file is gone (use the
  DisableSync / EnableSync events).

## Testing

```sh
lua tools/test_server.lua
lua tools/test_client.lua
```

They run the code against fake natives (108 server checks: the clock, glides, real time, weather changes,
temperature, config checks, admin permissions, rate limits, commands, qb-weathersync events, exports and
every language file; 23 client checks: clock prediction, glides, pausing and resuming (including after character select), rain, temperature).

## Credits

Converted from JC-EnvironmentSync by JustCole; its history is kept in this repository's git log.


## License

    vanta-weathersync
    Copyright (C) 2026 JustCole and Vanta Core contributors

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>
