# 🔌 JC-EnvironmentSync Exports Reference

This document provides detailed information on the exports available for developers to integrate with **JC-EnvironmentSync**.

---

## 🛰️ Server-Side Exports

Call these from any server-side script using `exports['JC-EnvironmentSync']:FunctionName()`.

### Configuration Getters

#### `getWeatherState()`
- **Returns**: `string` (e.g., `"RAIN"`, `"EXTRASUNNY"`)
- **Description**: Returns the current authoritative weather type on the server.

#### `getBlackoutState()`
- **Returns**: `boolean`
- **Description**: Returns `true` if city-wide blackout (artificial lights off) is currently active.

#### `getBlackoutVehicleState()`
- **Returns**: `boolean`
- **Description**: Returns `true` if vehicle-specific blackout is active.

#### `getTimeFreezeState()`
- **Returns**: `boolean`
- **Description**: Returns `true` if in-game time progression is currently frozen.

#### `getTemperature()`
- **Returns**: `number`
- **Description**: Returns the current calculated temperature based on weather and time of day.

#### `getTemperatureUnit()`
- **Returns**: `string` (`"F"` or `"C"`)
- **Description**: Returns the temperature unit configured in `config.lua`.

#### `getTemperatureFormatted()`
- **Returns**: `string` (e.g., `"72°F"`)
- **Description**: Returns the current temperature as a human-readable string.

---

### Administrative Controls

#### `nextWeatherStage()`
- **Description**: Forces the automated weather progression system to immediately roll for the next weather stage.

#### `setWeather(weatherType)`
- **Arguments**: `weatherType` (string)
- **Returns**: `boolean` (success/fail)
- **Description**: Immediately sets the server weather to the specified type. Validates against `Config.AvailableWeatherTypes`.

#### `setBlackout(state)`
- **Arguments**: `state` (boolean, optional)
- **Returns**: `boolean` (new state)
- **Description**: Sets or toggles the city-wide blackout. If `state` is omitted, it toggles the current state.

#### `setBlackoutVehicle(state)`
- **Arguments**: `state` (boolean, optional)
- **Returns**: `boolean` (new state)
- **Description**: Sets or toggles whether vehicles are affected by blackout.

#### `setTimeFreeze(state)`
- **Arguments**: `state` (boolean, optional)
- **Returns**: `boolean` (new state)
- **Description**: Sets or toggles the time freeze status.

#### `setDynamicWeather(state)`
- **Arguments**: `state` (boolean, optional)
- **Returns**: `boolean` (new state)
- **Description**: Sets or toggles whether weather progresses automatically.

---

## 📱 Client-Side Exports

These are optimized for UI elements (HUDs, phones, dashboards). They read from local internal state and do not require a server callback.

#### `getTemperature()`
- **Returns**: `number`
- **Description**: Returns the current synchronized temperature.

#### `getTemperatureUnit()`
- **Returns**: `string` (`"F"` or `"C"`)
- **Description**: Returns the temperature unit from the configuration.

#### `getTemperatureFormatted()`
- **Returns**: `string` (e.g., `"72°F"`)
- **Description**: Returns the current temperature formatted for UI display.

---

## 🛠️ Usage Examples

### Using Temperature in a HUD (Client)
```lua
-- Inside a loop or NUI update
local tempText = exports['JC-EnvironmentSync']:getTemperatureFormatted()
SendNUIMessage({
    action = 'updateTemp',
    temp = tempText
})
```

### Forcing Night Time (Server Admin Script)
```lua
-- Sets time specifically to 11 PM
TriggerEvent('JC-EnvironmentSync:server:setTime', 23, 0)
```
