--[[
    Chat / console commands - the same operations as the UI, restricted to
    the admin group from config.lua.
]]

local function summarize(entries)
    if #entries == 0 then return 'None' end
    local parts = {}
    for _, e in ipairs(entries) do
        local scope = e.scope == 'global' and 'global'
            or (e.scope .. '=' .. tostring(e.scopeValue or '?'))
        parts[#parts + 1] = e.name .. '[' .. scope .. ']'
    end
    return table.concat(parts, ', ')
end

lib.addCommand('addwhitelist', {
    help = 'Add item/weapon to whitelist',
    params = {
        { name = 'type',  type = 'string', help = 'item or weapon' },
        { name = 'name',  type = 'string', help = 'Item/weapon name' },
        { name = 'scope', type = 'string', help = 'job | identifier' },
        { name = 'value', type = 'string', help = 'Job name or player server ID (or raw identifier)' }
    },
    restricted = Config.AdminGroup or 'group.admin'
}, function(source, args)
    local addedBy = NEX.GetPlayerIdentifier(source) or NEX.GetPlayerDisplayName(source) or 'console'
    local ok, message = NEX.AddWhitelist(args.type:lower(), args.name, args.scope:lower(), args.value, addedBy)
    NEX.SendCommandNotify(source, ok and 'Success' or 'Error', message, ok and 'success' or 'error')
end)

lib.addCommand('removewhitelist', {
    help = 'Remove all whitelist entries for an item/weapon',
    params = {
        { name = 'type', type = 'string', help = 'item or weapon' },
        { name = 'name', type = 'string', help = 'Item/weapon name' }
    },
    restricted = Config.AdminGroup or 'group.admin'
}, function(source, args)
    local ok, message = NEX.RemoveWhitelistByName(args.type:lower(), args.name)
    NEX.SendCommandNotify(source, ok and 'Success' or 'Error', message, ok and 'success' or 'error')
end)

lib.addCommand('listwhitelist', {
    help = 'List all whitelisted items and weapons',
    restricted = Config.AdminGroup or 'group.admin'
}, function(source)
    local data = NEX.ListWhitelist()
    NEX.SendCommandNotify(source, 'Whitelisted Items',
        'Items: ' .. summarize(data.items) .. ' | Weapons: ' .. summarize(data.weapons),
        'inform')
end)
