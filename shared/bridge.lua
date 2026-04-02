--[[
    JC-EnvironmentSync | Framework Bridge (Shared)
    Auto-detects: QBCore, ESX, Qbox, or Standalone
]]

Bridge = {}

---@return string 'qbcore' | 'esx' | 'qbox' | 'standalone'
function Bridge.Detect()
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

print(('[^2JC-EnvironmentSync^0] Framework detected: ^3%s^0'):format(Bridge.Framework))

--------------------------------------------------------------------------------
-- Locale fallback
-- QBCore & Qbox provide Locale:new via @qb-core/shared/locale.lua
-- For ESX / Standalone we create a minimal drop-in replacement so the
-- locales/*.lua files still work without modification.
--------------------------------------------------------------------------------
if not Locale then
    -- Minimal Locale class that is API-compatible with QBCore's version
    Locale = {}
    Locale.__index = Locale

    function Locale:new(data)
        local obj = setmetatable({}, Locale)
        obj.phrases = data.phrases or {}
        obj.warnOnMissing = data.warnOnMissing or false
        return obj
    end

    function Locale:t(key, vars)
        -- key is dot-notated e.g. 'weather.updated'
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

        -- Handle variable substitution  %{varname}
        if vars and type(result) == 'string' then
            for k, v in pairs(vars) do
                result = result:gsub('%%{' .. k .. '}', tostring(v))
            end
        end

        return result
    end
end

-- If Lang doesn't exist yet (it gets created by locales/*.lua after this file),
-- we don't need to do anything here — the locale files will create it.
