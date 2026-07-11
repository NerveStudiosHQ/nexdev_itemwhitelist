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
--  Logging (optional)
-- ============================================================
-- Master switch for all blocked-attempt logging (Discord webhook + ox_lib logger).
Config.LogAttempts = true

-- Discord webhook: the URL is a secret, so it lives in server.cfg as a convar
-- rather than in any script file:
--
--   set nex_itemwhitelist:webhook "https://discord.com/api/webhooks/..."
--
-- Use `set`, NOT `setr` - setr would replicate the URL to every client.
-- Leave the convar unset to disable webhook logging.
--
-- Embed cosmetics below. Title/footer default to the `log.embed_title` /
-- `log.embed_footer` strings from locales/<lang>.json; set them to override.
Config.Discord = {
    color = 16711680,
    -- title  = 'Whitelisted Items - Transfer Attempt Log',
    -- footer = 'NEX Whitelisted Items System'
}

-- Also send every blocked attempt through ox_lib's logger (lib.logger), which
-- forwards to the service configured via ox_lib convars in server.cfg
-- (`set ox:logger datadog|fivemanage|loki` + that service's API key convars).
-- Costs nothing when no service is configured - lib.logger is a no-op then.
Config.OxLibLogger = true
