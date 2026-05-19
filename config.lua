Config = {}

-- ============================================================
--  Framework
-- ============================================================
-- 'auto'  = detect from running resources (default)
-- 'Qbox'  = force Qbox (qbx_core)
-- 'QB'    = force QBCore (qb-core)
-- 'ESX'   = force ESX (es_extended)
-- 'none'  = run without any framework integration
Config.Framework = 'auto'

-- Resource names for each supported framework. Rename here if you forked any of them.
Config.FrameworkResources = {
    Qbox = 'qbx_core',
    QB   = 'qb-core',
    ESX  = 'es_extended'
}

-- ============================================================
--  Inventory
-- ============================================================
-- Resource name; the script registers hooks via exports[Config.Inventory]:registerHook(...)
Config.Inventory = 'ox_inventory'

-- ============================================================
--  Chat commands
-- ============================================================
Config.Commands = {
    openMenu = 'whitelistmenu',
    add      = 'addwhitelist',
    remove   = 'removewhitelist',
    list     = 'listwhitelist'
}

-- Default keybind for the menu command (empty = none; players can still bind it
-- themselves via FiveM Settings → Key Bindings → FiveM).
Config.MenuKeybind = ''

-- ACE group required to use any of the commands or open the menu.
Config.AdminGroup = 'group.admin'

-- ============================================================
--  Notifications
-- ============================================================
-- 'ox_lib' | 'esx' | 'qb' | 'okok' | 'wasabi' | 'mythic' | 'native'
Config.NotifySystem = 'ox_lib'

-- Used by ox_lib / okok / wasabi.
-- 'top', 'top-right', 'top-left', 'bottom', 'bottom-right', 'bottom-left', 'center-right', 'center-left'
Config.NotifyPosition = 'top'

-- Master switch.
Config.EnableNotifications = true

-- Resource name for each notify backend. Rename here if you forked any of them.
Config.NotifyResources = {
    ox_lib = 'ox_lib',
    okok   = 'okokNotify',
    wasabi = 'wasabi_notify',
    mythic = 'mythic_notify',
    esx    = 'es_extended',
    qb     = 'qb-core'
}

-- Per-event notification text. The key matches the reason returned by the
-- server hook layer (see server/auth.lua → ShouldBlockMove + the use/buy hooks).
Config.Notifications = {
    cannotDrop = {
        title = 'Whitelisted Item',
        description = 'This item is whitelisted and cannot be dropped.',
        type = 'error'
    },
    cannotVehicle = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in a vehicle.',
        type = 'error'
    },
    cannotStash = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in a stash.',
        type = 'error'
    },
    cannotContainer = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in this container.',
        type = 'error'
    },
    cannotTrade = {
        title = 'Whitelisted Item',
        description = 'You cannot trade this item to that player.',
        type = 'error'
    },
    cannotUse = {
        title = 'Not Authorized',
        description = 'You are not authorized to use this item.',
        type = 'error'
    },
    cannotBuy = {
        title = 'Not Authorized',
        description = 'You cannot purchase this item.',
        type = 'error'
    },
    attemptNotify = {
        title = 'Security Alert',
        description = 'Someone tried to give you a whitelisted item.',
        type = 'inform'
    }
}

-- ============================================================
--  Update checker (optional)
-- ============================================================
-- JSON endpoint returning a tag_name / version / latest field. Empty = disabled.
-- e.g. 'https://api.github.com/repos/<you>/<repo>/releases/latest'
Config.UpdateCheck = ''

-- ============================================================
--  Discord logging (optional)
-- ============================================================
Config.LogAttempts = true

Config.Discord = {
    webhook = '',
    color   = 16711680,
    title   = 'Whitelisted Items - Transfer Attempt Log',
    footer  = 'NEX Whitelisted Items System'
}

-- NOTE: Whitelisted items / weapons themselves are NOT defined here.
-- They live in the `nex_whitelist` MySQL table and are managed in-game
-- via /whitelistmenu (or the chat commands above).
