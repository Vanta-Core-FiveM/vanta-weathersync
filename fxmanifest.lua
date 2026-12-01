fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'JustCole'
description 'Syncs the time & weather for all players on the server — supports QBCore, ESX, Qbox & Standalone'
version '1.0.2'

-- No hard dependency — the bridge auto-detects the active framework

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/bridge.lua',
    'locales/*.lua',
    'shared/init.lua',
}

server_scripts {
    'server/bridge.lua',
    'server/server.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/client.lua',
}

escrow_ignore {
    'config.lua',
    'shared/bridge.lua',
    'server/bridge.lua',
    'client/bridge.lua',
}