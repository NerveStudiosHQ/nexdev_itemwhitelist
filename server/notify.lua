--[[
    Server-side notification dispatch. Sends ev. types to the client which
    looks up the title / body / severity in Config.Notifications.
]]

function NEX.SendPlayerNotify(source, notifyType)
    if not Config.EnableNotifications then return end
    if not source then return end
    TriggerClientEvent('nexdev_itemwhitelist:notify', source, notifyType)
end

function NEX.SendCommandNotify(source, title, message, type)
    if source == 0 then
        print(('[%s][%s] %s'):format(NEX.Resource, tostring(title), tostring(message)))
        return
    end
    TriggerClientEvent('nexdev_itemwhitelist:commandNotify', source, title, message, type)
end
