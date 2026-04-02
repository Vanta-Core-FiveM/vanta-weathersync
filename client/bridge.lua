--[[
    JC-EnvironmentSync | Framework Bridge (Client)
    Provides: Bridge.OnPlayerLoaded, Bridge.Notify (client-side)
]]

--------------------------------------------------------------------------------
-- Bridge.OnPlayerLoaded(callback)
-- Registers the appropriate "player loaded" event for each framework so the
-- callback fires once the player is fully spawned/loaded.
--------------------------------------------------------------------------------
function Bridge.OnPlayerLoaded(callback)
    local fw = Bridge.Framework

    if fw == 'qbcore' then
        RegisterNetEvent('QBCore:Client:OnPlayerLoaded', callback)

    elseif fw == 'qbox' then
        -- Qbox fires the same QBCore event for compat, but also has its own
        RegisterNetEvent('QBCore:Client:OnPlayerLoaded', callback)

    elseif fw == 'esx' then
        RegisterNetEvent('esx:playerLoaded', function(xPlayer)
            callback()
        end)

    else -- standalone
        -- No framework event; fire immediately on resource start
        CreateThread(function()
            Wait(2000)
            callback()
        end)
    end
end

--------------------------------------------------------------------------------
-- Bridge.Notify(message, nType) — CLIENT side notification
--------------------------------------------------------------------------------
function Bridge.Notify(message, nType)
    local fw = Bridge.Framework

    if fw == 'qbcore' or fw == 'qbox' then
        TriggerEvent('QBCore:Notify', message, nType or 'primary')

    elseif fw == 'esx' then
        TriggerEvent('esx:showNotification', message, nType or 'info')

    else
        if GetResourceState('ox_lib') == 'started' then
            lib.notify({
                title = 'Environment Sync',
                description = message,
                type = nType or 'info',
            })
        end
    end
end
