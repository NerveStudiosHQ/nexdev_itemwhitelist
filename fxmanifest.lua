fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'nex_itemwhitelist'
author 'NEX.dev (donk & wreckz)'
description 'Item whitelist for ox_inventory - per-player / per-job / Discord-role scopes, managed in-game'
version '1.0.4'

ui_page 'web/build/index.html'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/init.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config_server.lua',
    'server/framework.lua',
    'server/inventory.lua',
    'server/database.lua',
    'server/notify.lua',
    'server/discord.lua',
    'server/discord_roles.lua',
    'server/auth.lua',
    'server/hooks.lua',
    'server/callbacks.lua',
    'server/commands.lua',
    'server/updater.lua',
    'server/init.lua',
    'server/version_check.lua'
}

client_scripts {
    'client/notify.lua',
    'client/menu.lua',
    'client/callbacks.lua'
}

files {
    'web/build/index.html',
    'web/build/assets/*.js',
    'web/build/assets/*.css',
    'web/build/assets/*.png'
}

dependencies {
    'ox_inventory',
    'ox_lib',
    'oxmysql'
}

escrow_ignore {
    'config.lua',
    'config_server.lua',
    'client/notify.lua',
}
