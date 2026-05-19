--[[
    Client notification bridge.
    Receives `nex_itemwhitelist:notify` (keyed lookup in Config.Notifications) and
    `nex_itemwhitelist:commandNotify` (raw title/message/type), then dispatches to
    whichever notify system Config.NotifySystem points at.
]]

NEX.Framework = nil
NEX.ESX = nil
NEX.QBCore = nil

CreateThread(function()
    Wait(500)
    if GetResourceState('es_extended') == 'started' then
        NEX.ESX = exports['es_extended']:getSharedObject()
    end
    if GetResourceState('qb-core') == 'started' then
        NEX.QBCore = exports['qb-core']:GetCoreObject()
    end
end)

function NEX.SendNotify(title, message, notifyType, duration)
    if not Config.EnableNotifications then return end

    duration = duration or 5000
    notifyType = notifyType or 'error'
    local position = Config.NotifyPosition or 'top-right'
    local system = (Config.NotifySystem or 'ox_lib'):lower()

    if system == 'ox_lib' then
        if GetResourceState('ox_lib') == 'started' then
            lib.notify({
                title = title, description = message,
                type = notifyType, duration = duration, position = position
            })
        end
    elseif system == 'okok' then
        if GetResourceState('okokNotify') == 'started' then
            local okokType = notifyType == 'inform' and 'info' or notifyType
            exports['okokNotify']:Alert(title, message, duration, okokType, true)
        end
    elseif system == 'wasabi' then
        if GetResourceState('wasabi_notify') == 'started' then
            exports['wasabi_notify']:advancedNotify({
                title = title, description = message,
                duration = duration, type = notifyType, position = position
            })
        end
    elseif system == 'mythic' then
        if GetResourceState('mythic_notify') == 'started' then
            exports['mythic_notify']:SendAlert(notifyType, message, duration)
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
        if GetResourceState('ox_lib') == 'started' then
            lib.notify({ title = title, description = message, type = notifyType, duration = duration, position = position })
        else
            BeginTextCommandThefeedPost('STRING')
            AddTextComponentSubstringPlayerName(title .. ': ' .. message)
            EndTextCommandThefeedPostTicker(true, true)
        end
    end
end

RegisterNetEvent('nex_itemwhitelist:notify', function(notifyType)
    local notify = (Config.Notifications or {})[notifyType]
    if notify then
        NEX.SendNotify(notify.title, notify.description, notify.type, 5000)
    end
end)

RegisterNetEvent('nex_itemwhitelist:commandNotify', function(title, message, notifyType)
    NEX.SendNotify(title, message, notifyType, 8000)
end)
