fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'nexdev_itemwhitelist'
author 'NEX.dev (donk)'
description 'Item whitelist for ox_inventory - per-player / per-job / Discord-role scopes, managed in-game'
version '1.0.0'

ui_page 'web/build/index.html'

-- Loads locales/<ox:locale>.json (merged over locales/en.json) on both sides;
-- strings resolve via locale('key'). Set the language with `setr ox:locale de`.
ox_lib 'locale'

-- shared/config.lua loads before shared/init.lua so the Config.Locale
-- override can be applied there (in both contexts).
shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/init.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'shared/sv_config.lua',
    'server/framework.lua',
    'server/inventory.lua',
    'server/catalog.lua',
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
    'locales/*.json',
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
    'shared/config.lua',
    'shared/sv_config.lua',
    'client/notify.lua',
}
