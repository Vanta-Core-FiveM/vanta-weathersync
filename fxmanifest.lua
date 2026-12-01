fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'vanta-weathersync'
author 'JustCole, Vanta Core'
description 'Time and weather sync for Vanta Core: dynamic weather, smooth time changes, blackout, temperature and an admin menu'
version '2.0.0'
repository 'https://github.com/Vanta-Core-FiveM/vanta-weathersync'

-- Lets resources that use qb-weathersync's events and exports (character select, admin menus,
-- housing) work with this one.
provide 'qb-weathersync'

shared_scripts {
    '@vanta-core/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua',
    'shared/env.lua',
}

server_script 'server/main.lua'
client_script 'client/main.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/vanta.css',
    'html/menu.css',
    'html/app.js',
}

dependency 'vanta-core'
