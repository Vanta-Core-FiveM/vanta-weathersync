--[[
    JC-EnvironmentSync | Framework Bridge (Server)
    Provides: Bridge.Notify, Bridge.HasPermission, Bridge.RegisterCommand
]]

local Core = nil

-- Lazy-load the framework core object on first use
local function getCore()
    if Core then return Core end

    if Bridge.Framework == 'qbcore' then
        Core = exports['qb-core']:GetCoreObject()
    elseif Bridge.Framework == 'qbox' then
        Core = exports['qbx_core']:GetCoreObject()
    elseif Bridge.Framework == 'esx' then
        Core = exports['es_extended']:getSharedObject()
    end

    return Core
end

--------------------------------------------------------------------------------
-- Bridge.HasPermission(src, permission) → boolean
-- Checks whether the given player source has <permission> (e.g. 'admin')
--------------------------------------------------------------------------------
function Bridge.HasPermission(src, permission)
    if src == 0 then return true end -- console always has permission

    local fw = Bridge.Framework

    if fw == 'qbcore' or fw == 'qbox' then
        local core = getCore()
        if core and core.Functions and core.Functions.HasPermission then
            return core.Functions.HasPermission(src, permission)
        end
        -- Fallback to ace
        return IsPlayerAceAllowed(src, 'command')

    elseif fw == 'esx' then
        local core = getCore()
        if core then
            local xPlayer = core.GetPlayerFromId(src)
            if xPlayer then
                local group = xPlayer.getGroup()
                -- ESX groups: user, admin, superadmin
                if permission == 'admin' then
                    return group == 'admin' or group == 'superadmin'
                elseif permission == 'god' then
                    return group == 'superadmin'
                end
                return group == permission
            end
        end
        return IsPlayerAceAllowed(src, 'command')

    else -- standalone
        return IsPlayerAceAllowed(src, 'command')
    end
end

--------------------------------------------------------------------------------
-- Bridge.Notify(src, message, nType)
-- Sends a notification to the player. nType = 'success' | 'error' | 'info' | nil
--------------------------------------------------------------------------------
function Bridge.Notify(src, message, nType)
    if src == 0 then
        print(('[JC-EnvironmentSync] %s'):format(message))
        return
    end

    local fw = Bridge.Framework

    if fw == 'qbcore' or fw == 'qbox' then
        TriggerClientEvent('QBCore:Notify', src, message, nType or 'primary')

    elseif fw == 'esx' then
        TriggerClientEvent('esx:showNotification', src, message, nType or 'info')

    else -- standalone — use ox_lib if available, otherwise basic chat
        if GetResourceState('ox_lib') == 'started' then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Environment Sync',
                description = message,
                type = nType or 'info',
            })
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = {255, 255, 255},
                args = {'[EnvironmentSync]', message}
            })
        end
    end
end

--------------------------------------------------------------------------------
-- Bridge.RegisterCommand(name, help, params, callback, permission)
--
-- Registers a chat command through the framework when available, otherwise
-- falls back to the native RegisterCommand + ACE restriction.
--
-- callback signature: function(source, args)
-- params: { {name='hours', help='0-23'}, ... }
--------------------------------------------------------------------------------
function Bridge.RegisterCommand(name, help, params, callback, permission)
    local fw = Bridge.Framework

    if fw == 'qbcore' or fw == 'qbox' then
        local core = getCore()
        if core and core.Commands and core.Commands.Add then
            core.Commands.Add(name, help, params or {}, false, function(source, args)
                callback(source, args)
            end, permission or 'admin')
            return
        end

    elseif fw == 'esx' then
        local core = getCore()
        if core and core.RegisterCommand then
            core.RegisterCommand(name, permission or 'admin', function(xPlayer, args)
                callback(xPlayer.source, args)
            end, false, {help = help})
            return
        end
    end

    -- Standalone / fallback: native command with ace check
    RegisterCommand(name, function(source, args)
        if source > 0 and not Bridge.HasPermission(source, permission or 'admin') then
            Bridge.Notify(source, 'You do not have permission.', 'error')
            return
        end
        callback(source, args)
    end, false)
end
