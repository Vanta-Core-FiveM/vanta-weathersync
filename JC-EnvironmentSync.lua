if Config.Weather ~= 'JC-environmentsync' then
    return
end

function ToggleWeather(toggle, isIPL)
    if toggle then
        -- When the player enters the house
        if not isIPL then
            TriggerEvent('JC-environmentsync:client:DisableSync')

            Wait(100)
            
            SetRainLevel(0.0)
            NetworkOverrideClockTime(23, 30, 0)
            ClearOverrideWeather()
            ClearWeatherTypePersist()
            SetWeatherTypePersist('EXTRASUNNY')
            SetWeatherTypeNow('EXTRASUNNY')
            SetWeatherTypeNowPersist('EXTRASUNNY')
        end
    else
        -- When the player leaves the house
        TriggerEvent('JC-environmentsync:client:EnableSync')
        SetArtificialLightsState(false)
    end
end
