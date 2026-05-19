--[[
    Framework detection + player accessors.
    Supports Qbox, QBCore and ESX.
]]

NEX.Framework = nil
NEX.ESX = nil
NEX.QBCore = nil

CreateThread(function()
    Wait(100)
    if GetResourceState('qbx_core') == 'started' then
        NEX.Framework = 'Qbox'
    elseif GetResourceState('qb-core') == 'started' then
        NEX.Framework = 'QB'
        NEX.QBCore = exports['qb-core']:GetCoreObject()
    elseif GetResourceState('es_extended') == 'started' then
        NEX.Framework = 'ESX'
        NEX.ESX = exports['es_extended']:getSharedObject()
    end
    NEX.Print('Framework: ' .. (NEX.Framework or 'None'))
end)

function NEX.GetPlayerIdentifier(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports.qbx_core:GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'QB' then
        local player = NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = NEX.ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.identifier or nil
    end
    return nil
end

function NEX.GetPlayerJob(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports.qbx_core:GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    elseif NEX.Framework == 'QB' then
        local player = NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = NEX.ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.job and xPlayer.job.name or nil
    end
    return nil
end

function NEX.GetPlayerDisplayName(source)
    if not source or source == 0 then return nil end
    return GetPlayerName(source) or ('src:' .. tostring(source))
end
