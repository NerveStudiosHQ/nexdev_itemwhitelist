--[[
    NUI → server bridge. The React app fetches `https://<resource>/<name>`
    and these handlers forward the payload to the ox_lib server callbacks.
]]

RegisterNUICallback('getList', function(_, cb)
    local result = lib.callback.await('nexdev_itemwhitelist:getList', false)
    cb(result or { items = {}, weapons = {} })
end)

RegisterNUICallback('getCatalog', function(_, cb)
    local result = lib.callback.await('nexdev_itemwhitelist:getCatalog', false)
    cb(result or { items = {} })
end)

RegisterNUICallback('addEntry', function(data, cb)
    local result = lib.callback.await('nexdev_itemwhitelist:add', false, data)
    cb(result or { ok = false, message = locale('ui.no_response') })
end)

RegisterNUICallback('removeEntry', function(data, cb)
    local result = lib.callback.await('nexdev_itemwhitelist:remove', false, data)
    cb(result or { ok = false, message = locale('ui.no_response') })
end)

RegisterNUICallback('close', function(_, cb)
    NEX.CloseMenu()
    cb('ok')
end)
