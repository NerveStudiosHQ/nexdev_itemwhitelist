--[[
    nex_itemwhitelist - SERVER-ONLY config.
    Loaded as a server_script, so nothing in this file is ever sent to
    clients. Secrets (bot token, webhook URL) belong here - NOT in
    config.lua, which is a shared script.
]]

-- ============================================================
--  Discord role whitelisting (optional)
-- ============================================================
-- Adds a third scope next to job / player: whitelist an item or weapon to a
-- Discord ROLE, and anyone holding that role in your Discord server is
-- authorized. Scopes stack, so e.g. job=police + discord=Donator both work.
--
-- Setup:
--   1. https://discord.com/developers/applications → New Application → Bot →
--      Reset Token → copy it into botToken below. No privileged intents and
--      no bot permissions are needed.
--   2. Invite the bot to your Discord server (OAuth2 → URL Generator →
--      scope "bot" → open the generated URL).
--   3. Enable Developer Mode in Discord, right-click your server icon →
--      Copy Server ID → paste into guildId.
--
-- Players are matched via their FiveM-linked Discord account (the discord:
-- identifier), and their roles are cached for cacheSeconds, so a role change
-- on Discord applies in-game within that window (or on rejoin).
Config.DiscordRoles = {
    botToken     = '',   -- Bot token. Empty = discord scope disabled.
    guildId      = '',   -- Your Discord server (guild) ID.
    cacheSeconds = 300   -- How long a player's roles are cached before re-checking.
}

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
