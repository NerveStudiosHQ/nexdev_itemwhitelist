--[[
    ox_lib server callbacks consumed by the React UI (via the client NUI bridge),
    plus the `requestOpen` net event the client fires when the admin runs the command.
]]

lib.callback.register('nexdev_itemwhitelist:hasAccess', function(source)
    return NEX.HasMenuPermission(source)
end)

lib.callback.register('nexdev_itemwhitelist:getList', function(source)
    if not NEX.HasMenuPermission(source) then return { error = 'no_access' } end
    if not NEX.DbReady then return { error = 'not_ready' } end
    return NEX.ListWhitelist()
end)

lib.callback.register('nexdev_itemwhitelist:getCatalog', function(source)
    if not NEX.HasMenuPermission(source) then return { error = 'no_access' } end
    return { items = NEX.GetItemCatalog() }
end)

lib.callback.register('nexdev_itemwhitelist:add', function(source, payload)
    if not NEX.HasMenuPermission(source) then return { ok = false, message = locale('command.no_permission') } end
    if not NEX.DbReady then return { ok = false, message = locale('command.db_not_ready') } end
    if type(payload) ~= 'table' then return { ok = false, message = locale('command.invalid_payload') } end

    local addedBy = NEX.GetPlayerIdentifier(source) or NEX.GetPlayerDisplayName(source) or 'console'
    local ok, message = NEX.AddWhitelist(
        payload.type,
        payload.name,
        payload.scope or 'global',
        payload.scopeValue,
        addedBy
    )
    return { ok = ok, message = message }
end)

lib.callback.register('nexdev_itemwhitelist:remove', function(source, payload)
    if not NEX.HasMenuPermission(source) then return { ok = false, message = locale('command.no_permission') } end
    if not NEX.DbReady then return { ok = false, message = locale('command.db_not_ready') } end
    if type(payload) ~= 'table' then return { ok = false, message = locale('command.invalid_payload') } end

    if payload.id then
        local ok, message = NEX.RemoveWhitelistById(payload.id)
        return { ok = ok, message = message }
    elseif payload.type and payload.name then
        local ok, message = NEX.RemoveWhitelistByName(payload.type, payload.name)
        return { ok = ok, message = message }
    end
    return { ok = false, message = locale('command.missing_id_or_name') }
end)

RegisterNetEvent('nexdev_itemwhitelist:requestOpen', function()
    local src = source
    if not NEX.HasMenuPermission(src) then
        NEX.SendCommandNotify(src, locale('menu.no_permission_title'), locale('menu.no_permission'), 'error')
        return
    end
    TriggerClientEvent('nexdev_itemwhitelist:open', src)
end)
