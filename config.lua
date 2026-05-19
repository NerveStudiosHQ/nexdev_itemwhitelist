Config = {}

-- ============================================================
--  Notifications
-- ============================================================
-- Supported systems: 'ox_lib', 'esx', 'qb', 'okok', 'wasabi', 'mythic', 'native'
Config.NotifySystem = 'ox_lib'

-- Used by ox_lib / okok / wasabi.
-- Options: 'top', 'top-right', 'top-left', 'bottom', 'bottom-right',
--          'bottom-left', 'center-right', 'center-left'
Config.NotifyPosition = 'top'

Config.EnableNotifications = true

Config.Notifications = {
    -- Dropping a whitelisted item on the ground
    cannotDrop = {
        title = 'Whitelisted Item',
        description = 'This item is whitelisted and cannot be dropped.',
        type = 'error'
    },
    -- Putting it into a trunk / glovebox
    cannotVehicle = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in a vehicle.',
        type = 'error'
    },
    -- Putting it into a stash (personal/shared)
    cannotStash = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in a stash.',
        type = 'error'
    },
    -- Any other non-player container (lockers, shops, etc.)
    cannotContainer = {
        title = 'Whitelisted Item',
        description = 'This item cannot be stored in this container.',
        type = 'error'
    },
    -- Trying to give / trade it to another player who isn't authorized
    cannotTrade = {
        title = 'Whitelisted Item',
        description = 'You cannot trade this item to that player.',
        type = 'error'
    },
    -- A non-authorized player tried to use a job/player-locked usable item
    cannotUse = {
        title = 'Not Authorized',
        description = 'You are not authorized to use this item.',
        type = 'error'
    },
    -- A non-authorized player tried to buy a job/player-locked item from a shop
    cannotBuy = {
        title = 'Not Authorized',
        description = 'You cannot purchase this item.',
        type = 'error'
    },
    -- Sent to the *receiver* when someone tried to trade them a whitelisted item
    attemptNotify = {
        title = 'Security Alert',
        description = 'Someone tried to give you a whitelisted item.',
        type = 'inform'
    }
}

-- ============================================================
--  Menu / permissions
-- ============================================================
Config.MenuCommand = 'whitelistmenu'   -- chat command that opens the UI
Config.MenuKeybind = ''                  -- optional default keybind (e.g. 'F7'); empty = none
Config.AdminGroup  = 'group.admin'       -- ACE group required to use the menu / commands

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

-- NOTE: Protected items and weapons are NOT defined here. They are managed
-- entirely from the in-game menu (/whitelistmenu) and stored in oxmysql.
