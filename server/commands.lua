--[[
    Chat / console commands - the same operations as the UI, restricted to
    the admin group from config.lua. All user-facing text comes from
    locales/<lang>.json.
]]

local function summarize(entries)
    if #entries == 0 then return locale('command.none') end
    local parts = {}
    for _, e in ipairs(entries) do
        parts[#parts + 1] = ('%s[%s=%s]'):format(e.name, e.scope, tostring(e.scopeValue or '?'))
    end
    return table.concat(parts, ', ')
end

local adminGroup = Config.AdminGroup or 'group.admin'
local commands = Config.Commands or {}

lib.addCommand(commands.add or 'addwhitelist', {
    help = locale('command.help_add'),
    params = {
        { name = 'type',  type = 'string', help = locale('command.param_type') },
        { name = 'name',  type = 'string', help = locale('command.param_name') },
        { name = 'scope', type = 'string', help = locale('command.param_scope') },
        { name = 'value', type = 'string', help = locale('command.param_value') }
    },
    restricted = adminGroup
}, function(source, args)
    local addedBy = NEX.GetPlayerIdentifier(source) or NEX.GetPlayerDisplayName(source) or 'console'
    local ok, message = NEX.AddWhitelist(args.type:lower(), args.name, args.scope:lower(), args.value, addedBy)
    NEX.SendCommandNotify(source, locale(ok and 'command.success' or 'command.error'), message, ok and 'success' or 'error')
end)

lib.addCommand(commands.remove or 'removewhitelist', {
    help = locale('command.help_remove'),
    params = {
        { name = 'type', type = 'string', help = locale('command.param_type') },
        { name = 'name', type = 'string', help = locale('command.param_name') }
    },
    restricted = adminGroup
}, function(source, args)
    local ok, message = NEX.RemoveWhitelistByName(args.type:lower(), args.name)
    NEX.SendCommandNotify(source, locale(ok and 'command.success' or 'command.error'), message, ok and 'success' or 'error')
end)

lib.addCommand(commands.list or 'listwhitelist', {
    help = locale('command.help_list'),
    restricted = adminGroup
}, function(source)
    local data = NEX.ListWhitelist()
    NEX.SendCommandNotify(source, locale('command.list_title'),
        locale('command.list_summary', summarize(data.items), summarize(data.weapons)),
        'inform')
end)
