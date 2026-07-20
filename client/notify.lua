--[[
    Client notification bridge.
    Receives `nexdev_itemwhitelist:notify` (keyed lookup in Config.Notifications) and
    `nexdev_itemwhitelist:commandNotify` (raw title/message/type), then dispatches to
    whichever notify backend Config.NotifySystem points at.
]]

NEX.ESX = nil
NEX.QBCore = nil

local function resourceFor(key, fallback)
    return (Config.NotifyResources and Config.NotifyResources[key]) or fallback
end

local function setupFrameworkRefs()
    local esxRes = resourceFor('esx', 'es_extended')
    local qbRes  = resourceFor('qb', 'qb-core')
    if not NEX.ESX and GetResourceState(esxRes) == 'started' then
        NEX.ESX = exports[esxRes]:getSharedObject()
    end
    if not NEX.QBCore and GetResourceState(qbRes) == 'started' then
        NEX.QBCore = exports[qbRes]:GetCoreObject()
    end
end

setupFrameworkRefs()

-- Catch frameworks that start after us.
AddEventHandler('onClientResourceStart', function(resource)
    local esxRes = resourceFor('esx', 'es_extended')
    local qbRes  = resourceFor('qb', 'qb-core')
    if resource == esxRes or resource == qbRes then
        setupFrameworkRefs()
    end
end)

function NEX.SendNotify(title, message, notifyType, duration)
    if not Config.EnableNotifications then return end

    duration = duration or 5000
    notifyType = notifyType or 'error'
    local position = Config.NotifyPosition or 'top-right'
    local system = (Config.NotifySystem or 'ox_lib'):lower()

    if system == 'ox_lib' then
        local res = resourceFor('ox_lib', 'ox_lib')
        if GetResourceState(res) == 'started' then
            lib.notify({
                title = title, description = message,
                type = notifyType, duration = duration, position = position
            })
        end
    elseif system == 'okok' then
        local res = resourceFor('okok', 'okokNotify')
        if GetResourceState(res) == 'started' then
            local okokType = notifyType == 'inform' and 'info' or notifyType
            exports[res]:Alert(title, message, duration, okokType, true)
        end
    elseif system == 'wasabi' then
        local res = resourceFor('wasabi', 'wasabi_notify')
        if GetResourceState(res) == 'started' then
            exports[res]:advancedNotify({
                title = title, description = message,
                duration = duration, type = notifyType, position = position
            })
        end
    elseif system == 'mythic' then
        local res = resourceFor('mythic', 'mythic_notify')
        if GetResourceState(res) == 'started' then
            exports[res]:SendAlert(notifyType, message, duration)
        end
    elseif system == 'esx' then
        if NEX.ESX then
            NEX.ESX.ShowNotification(message)
        else
            SetNotificationTextEntry('STRING'); AddTextComponentString(message); DrawNotification(false, true)
        end
    elseif system == 'qb' then
        if NEX.QBCore then
            NEX.QBCore.Functions.Notify(message, notifyType, duration)
        else
            SetNotificationTextEntry('STRING'); AddTextComponentString(message); DrawNotification(false, true)
        end
    elseif system == 'native' then
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(title .. ': ' .. message)
        EndTextCommandThefeedPostTicker(true, true)
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(title .. ': ' .. message)
        EndTextCommandThefeedPostTicker(true, true)
    end
end

RegisterNetEvent('nexdev_itemwhitelist:notify', function(notifyType)
    -- Config.Notifications (optional) overrides the locale strings, so configs
    -- customized before v1.0.5 keep working unchanged.
    local override = (Config.Notifications or {})[notifyType]
    if override then
        NEX.SendNotify(override.title, override.description, override.type, 5000)
        return
    end

    local titleKey = ('notify.%s.title'):format(notifyType)
    local title = locale(titleKey)
    if title == titleKey then return end -- unknown reason / missing locale key

    local severity = notifyType == 'attemptNotify' and 'inform' or 'error'
    NEX.SendNotify(title, locale(('notify.%s.description'):format(notifyType)), severity, 5000)
end)

RegisterNetEvent('nexdev_itemwhitelist:commandNotify', function(title, message, notifyType)
    NEX.SendNotify(title, message, notifyType, 8000)
end)
