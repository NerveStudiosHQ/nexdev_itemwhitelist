--[[
    Logging for blocked transfer attempts.
    - Discord webhook: URL comes from the `nexdev_itemwhitelist:webhook` convar
      set in server.cfg (falls back to Config.Discord.webhook for configs from
      before v1.0.5). Embed cosmetics (color/title/footer) stay in
      shared/sv_config.lua.
    - ox_lib logger (Config.OxLibLogger): forwards to whatever service ox_lib
      is configured for (datadog / fivemanage / loki). lib.logger is a no-op
      when no service is set up, so this is always safe to call.
    Silently no-ops when Config.LogAttempts is false.
]]

-- Read per call so `set nexdev_itemwhitelist:webhook ...` from the live console
-- applies without a resource restart. Use `set`, NOT `setr` - setr replicates
-- the value to every client and the webhook URL is a secret.
local function webhookUrl()
    local url = GetConvar('nexdev_itemwhitelist:webhook', '')
    if url ~= '' then return url end
    local discord = Config.Discord or {}
    return discord.webhook or ''
end

function NEX.SendDiscordLog(source, target, item, amount, action)
    if not Config.LogAttempts then return end

    if Config.OxLibLogger then
        local message = ('%s x%d - %s'):format(tostring(item), tonumber(amount) or 1, tostring(action))
        if target then
            message = ('%s -> %s (%s)'):format(message,
                GetPlayerName(target) or tostring(target),
                NEX.GetPlayerIdentifier(target) or '?')
        end
        lib.logger(source, 'nexdev_itemwhitelist', message, ('item:%s'):format(item))
    end

    local webhook = webhookUrl()
    if webhook == '' then return end

    local discord = Config.Discord or {}
    local identifier = NEX.GetPlayerIdentifier(source) or locale('log.unknown')
    local targetIdentifier = target and NEX.GetPlayerIdentifier(target) or locale('log.na')
    local sourceName = source and GetPlayerName(source) or locale('log.unknown')
    local targetName = target and GetPlayerName(target) or locale('log.na')

    PerformHttpRequest(webhook, function() end, 'POST', json.encode({
        embeds = {{
            color = discord.color or 16711680,
            title = discord.title or locale('log.embed_title'),
            description = ('**%s:** %s (%s)\n**%s:** %s (%s)\n**%s:** %s\n**%s:** %s\n**%s:** %s\n**%s:** %s'):format(
                locale('log.field_player'), sourceName, identifier,
                locale('log.field_target'), targetName, targetIdentifier,
                locale('log.field_item'), item,
                locale('log.field_amount'), amount,
                locale('log.field_action'), action,
                locale('log.field_time'), os.date('%Y-%m-%d %H:%M:%S')
            ),
            footer = { text = discord.footer or locale('log.embed_footer') },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }}
    }), { ['Content-Type'] = 'application/json' })
end
