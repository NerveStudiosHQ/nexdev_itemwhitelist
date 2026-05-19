--[[
    Discord webhook logger for blocked transfer attempts.
    Reads webhook URL + colors from config.lua; silently no-ops when disabled.
]]

function NEX.SendDiscordLog(source, target, item, amount, action)
    if not Config.LogAttempts then return end
    local discord = Config.Discord or {}
    if not discord.webhook or discord.webhook == '' then return end

    local identifier = NEX.GetPlayerIdentifier(source) or 'Unknown'
    local targetIdentifier = target and NEX.GetPlayerIdentifier(target) or 'N/A'
    local sourceName = source and GetPlayerName(source) or 'Unknown'
    local targetName = target and GetPlayerName(target) or 'N/A'

    PerformHttpRequest(discord.webhook, function() end, 'POST', json.encode({
        embeds = {{
            color = discord.color or 16711680,
            title = discord.title or 'Whitelisted Items - Transfer Attempt Log',
            description = ('**Player:** %s (%s)\n**Target:** %s (%s)\n**Item:** %s\n**Amount:** %s\n**Action:** %s\n**Time:** %s'):format(
                sourceName, identifier, targetName, targetIdentifier, item, amount, action, os.date('%Y-%m-%d %H:%M:%S')
            ),
            footer = { text = discord.footer or 'NEX Whitelisted Items System' },
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }}
    }), { ['Content-Type'] = 'application/json' })
end
