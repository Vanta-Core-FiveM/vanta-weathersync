--[[
    JC-EnvironmentSync | Shared Init
    Runs AFTER bridge.lua and locales/*.lua
    Handles: locale selection
]]

--------------------------------------------------------------------
-- Locale Selection (#1)
--------------------------------------------------------------------
local chosen = Config.Locale or 'en'
local phrases = Locales[chosen]

if not phrases then
    print(('[^1JC-EnvironmentSync^0] Locale "^3%s^0" not found — falling back to ^3en^0'):format(chosen))
    phrases = Locales['en']
end

if not phrases then
    -- Last resort: pick whatever is available
    for code, data in pairs(Locales) do
        print(('[^1JC-EnvironmentSync^0] No "en" locale found either — using ^3%s^0'):format(code))
        phrases = data
        break
    end
end

Lang = Locale:new({
    phrases = phrases or {},
    warnOnMissing = true,
})

print(('[^2JC-EnvironmentSync^0] Locale: ^3%s^0'):format(chosen))
