Config = {}

-- ============================================================
--  Theme
-- ============================================================
-- Accent color for the admin menu. The whole UI re-themes from this one
-- value (buttons, highlights, focus rings — everything that renders white
-- by default). Hex ('#e11d48', '#fff') or an "r g b" triplet ('225 29 72').
Config.Accent = '#ffffff'

-- ============================================================
--  Language
-- ============================================================
-- Language for all player/admin-facing text (menu UI, notifications, command
-- feedback, Discord log embeds). Must match a file in locales/
-- (en, de, es, fr, it, nl, pl, pt-br - add more by copying en.json).
-- '' = follow ox_lib's global setting instead (`setr ox:locale de` in server.cfg).
Config.Locale = 'en'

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

-- Notification text lives in `locales/<lang>.json` (keys `notify.<reason>.*`;
-- language follows the `ox:locale` convar). To override a specific
-- notification without touching the locale files, uncomment and edit:
--
-- Config.Notifications = {
--     cannotDrop = {
--         title = 'Whitelisted Item',
--         description = 'This item is whitelisted and cannot be dropped.',
--         type = 'error'
--     }
-- }
--
-- Reasons: cannotDrop, cannotVehicle, cannotStash, cannotContainer,
-- cannotTrade, cannotTake, cannotUse, cannotBuy, cannotCraft, attemptNotify.
Config.Notifications = nil

-- ============================================================
--  Enforcement
-- ============================================================
-- ox_inventory's createItem hook cannot block item creation, so when ANOTHER
-- resource (job loadout, admin menu, quest reward...) puts a whitelisted item
-- directly into the inventory of a player who is NOT authorized for it, the
-- item is confiscated immediately afterwards and the attempt is logged.
-- ox_inventory's own flows (shop buys, gives, crafting, drag & drop) are
-- blocked up front by their own hooks regardless of this setting.
-- Set to false to let script-created items through unchecked.
Config.EnforceCreations = true

-- ============================================================
--  Update checker (optional)
-- ============================================================
-- JSON endpoint returning a tag_name / version / latest field. Empty = disabled.
-- e.g. 'https://api.github.com/repos/<you>/<repo>/releases/latest'
Config.UpdateCheck = ''

-- NOTE: Everything Discord-related (role whitelisting bot + webhook logging)
-- lives in `shared/sv_config.lua` (loaded server-side only) and in server.cfg
-- convars (`nexdev_itemwhitelist:botToken` / `nexdev_itemwhitelist:webhook`).
-- This file is a SHARED script - it is sent to every connecting client - so
-- bot tokens / webhook URLs must never go here.

-- NOTE: Whitelisted items / weapons themselves are NOT defined here.
-- They live in the `nexdev_whitelist` MySQL table and are managed in-game
-- via /whitelistmenu (or the chat commands above).
