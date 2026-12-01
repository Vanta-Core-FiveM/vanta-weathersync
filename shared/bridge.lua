--[[
    JC-EnvironmentSync | Framework Bridge (Shared)
    Auto-detects: QBCore, ESX, Qbox, or Standalone
    Supports Config.Framework override
]]

Bridge = {}
Locales = {}  -- Populated by locales/*.lua, then selected by shared/init.lua

--------------------------------------------------------------------
-- Framework Detection
--------------------------------------------------------------------
---@return string 'qbcore' | 'esx' | 'qbox' | 'standalone'
function Bridge.Detect()
    -- Allow manual override via config
    local override = Config.Framework
    if override and override ~= 'auto' then
        local valid = { qbcore = true, esx = true, qbox = true, standalone = true }
        if valid[override] then
            return override
        else
            print(('[^1JC-EnvironmentSync^0] Invalid Config.Framework value: ^3%s^0 — falling back to auto-detect'):format(tostring(override)))
        end
    end

    -- Auto-detect
    if GetResourceState('qb-core') == 'started' then
        return 'qbcore'
    elseif GetResourceState('qbx_core') == 'started' then
        return 'qbox'
    elseif GetResourceState('es_extended') == 'started' then
        return 'esx'
    end
    return 'standalone'
end

Bridge.Framework = Bridge.Detect()

print(('[^2JC-EnvironmentSync^0] Framework: ^3%s^0'):format(Bridge.Framework))

--------------------------------------------------------------------
-- Locale Fallback
-- QBCore & Qbox provide Locale:new via @qb-core/shared/locale.lua
-- For ESX / Standalone we create a minimal drop-in replacement.
--------------------------------------------------------------------
if not Locale then
    Locale = {}
    Locale.__index = Locale

    function Locale:new(data)
        local obj = setmetatable({}, Locale)
        obj.phrases = data.phrases or {}
        obj.warnOnMissing = data.warnOnMissing or false
        return obj
    end

    function Locale:t(key, vars)
        local parts = {}
        for part in key:gmatch('[^%.]+') do
            parts[#parts + 1] = part
        end

        local result = self.phrases
        for _, part in ipairs(parts) do
            if type(result) == 'table' then
                result = result[part]
            else
                result = nil
                break
            end
        end

        if result == nil then
            if self.warnOnMissing then
                print(('[^1JC-EnvironmentSync^0] Missing locale key: ^3%s^0'):format(key))
            end
            return key
        end

        if vars and type(result) == 'string' then
            for k, v in pairs(vars) do
                result = result:gsub('%%{' .. k .. '}', tostring(v))
            end
        end

        return result
    end
end

--------------------------------------------------------------------
-- Config Validation (#3)
--------------------------------------------------------------------
function Bridge.ValidateConfig()
    local warnings = {}

    -- Time multiplier
    local tm = tonumber(Config.TimeMultiplier)
    if not tm or tm <= 0 then
        warnings[#warnings + 1] = ('TimeMultiplier is %s — must be > 0. Defaulting to 20.'):format(tostring(Config.TimeMultiplier))
        Config.TimeMultiplier = 20
    end

    -- Start weather
    local sw = (Config.StartWeather or ''):upper()
    if sw == '' then
        warnings[#warnings + 1] = 'StartWeather is empty — defaulting to EXTRASUNNY.'
        Config.StartWeather = 'EXTRASUNNY'
    else
        local found = false
        for _, w in ipairs(Config.AvailableWeatherTypes or {}) do
            if w == sw then found = true break end
        end
        if not found then
            warnings[#warnings + 1] = ('StartWeather "%s" is not in AvailableWeatherTypes — it may not work as expected.'):format(sw)
        end
        Config.StartWeather = sw
    end

    -- BaseTime
    local bt = tonumber(Config.BaseTime)
    if not bt then
        warnings[#warnings + 1] = ('BaseTime is "%s" — must be a number. Defaulting to 8.'):format(tostring(Config.BaseTime))
        Config.BaseTime = 8
    end

    -- NewWeatherTimer
    local nwt = tonumber(Config.NewWeatherTimer)
    if not nwt or nwt <= 0 then
        warnings[#warnings + 1] = ('NewWeatherTimer is %s — must be > 0. Defaulting to 30.'):format(tostring(Config.NewWeatherTimer))
        Config.NewWeatherTimer = 30
    end

    -- AdminTimeTransitionSeconds
    local atts = tonumber(Config.AdminTimeTransitionSeconds)
    if not atts or atts <= 0 then
        warnings[#warnings + 1] = ('AdminTimeTransitionSeconds is %s — must be > 0. Defaulting to 30.'):format(tostring(Config.AdminTimeTransitionSeconds))
        Config.AdminTimeTransitionSeconds = 30
    end

    -- Temperature unit
    local tu = Config.TemperatureUnit
    if tu ~= 'F' and tu ~= 'C' then
        warnings[#warnings + 1] = ('TemperatureUnit is "%s" — must be "F" or "C". Defaulting to "F".'):format(tostring(tu))
        Config.TemperatureUnit = 'F'
    end

    -- Locale
    local loc = Config.Locale
    if type(loc) ~= 'string' or loc == '' then
        warnings[#warnings + 1] = 'Locale is empty — defaulting to "en".'
        Config.Locale = 'en'
    end

    -- RealTimeSync
    if type(Config.RealTimeSync) ~= 'boolean' then
        warnings[#warnings + 1] = 'RealTimeSync must be a boolean. Defaulting to false.'
        Config.RealTimeSync = false
    end


    -- Print warnings
    if #warnings > 0 then
        print('[^3JC-EnvironmentSync^0] Config validation warnings:')
        for _, w in ipairs(warnings) do
            print(('  ^1⚠^0 %s'):format(w))
        end
    end
end

Bridge.ValidateConfig()
