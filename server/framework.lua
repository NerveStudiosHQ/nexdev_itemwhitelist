--[[
    Framework detection + player accessors.
    - Reads Config.Framework + Config.FrameworkResources.
    - Runs synchronously at script load; re-detects / re-binds via
      onResourceStart if the framework resource starts (or restarts) after us,
      and the accessors lazily acquire the core object as a last resort.
]]

NEX.Framework = nil
NEX.FrameworkResource = nil
NEX.ESX = nil
NEX.QBCore = nil

local function resourceFor(key)
    return (Config.FrameworkResources and Config.FrameworkResources[key])
        or ({ Qbox = 'qbx_core', QB = 'qb-core', ESX = 'es_extended' })[key]
end

local function bind(framework)
    NEX.Framework = framework
    if framework == 'Qbox' then
        NEX.FrameworkResource = resourceFor('Qbox')
    elseif framework == 'QB' then
        NEX.FrameworkResource = resourceFor('QB')
        if GetResourceState(NEX.FrameworkResource) == 'started' then
            NEX.QBCore = exports[NEX.FrameworkResource]:GetCoreObject()
        end
    elseif framework == 'ESX' then
        NEX.FrameworkResource = resourceFor('ESX')
        if GetResourceState(NEX.FrameworkResource) == 'started' then
            NEX.ESX = exports[NEX.FrameworkResource]:getSharedObject()
        end
    end
end

local function detect()
    local override = Config.Framework

    if override == 'none' then
        NEX.Framework = nil
    elseif override == 'Qbox' or override == 'QB' or override == 'ESX' then
        bind(override)
    else
        if GetResourceState(resourceFor('Qbox')) == 'started' then
            bind('Qbox')
        elseif GetResourceState(resourceFor('QB')) == 'started' then
            bind('QB')
        elseif GetResourceState(resourceFor('ESX')) == 'started' then
            bind('ESX')
        end
    end

    NEX.Print('Framework: ' .. (NEX.Framework or 'None'))
end

detect()

AddEventHandler('onResourceStart', function(resource)
    if NEX.Framework then
        -- The bound framework resource (re)started: drop any stale core object
        -- and re-bind. Covers forced-mode setups where the framework starts
        -- after us, and qb-core / es_extended restarts mid-session.
        if resource == NEX.FrameworkResource then
            NEX.QBCore = nil
            NEX.ESX = nil
            bind(NEX.Framework)
        end
        return
    end
    -- Auto mode with no framework found at our start: detect once one appears.
    if resource == resourceFor('Qbox')
        or resource == resourceFor('QB')
        or resource == resourceFor('ESX') then
        detect()
    end
end)

local function qbCore()
    if not NEX.QBCore and GetResourceState(NEX.FrameworkResource) == 'started' then
        NEX.QBCore = exports[NEX.FrameworkResource]:GetCoreObject()
    end
    return NEX.QBCore
end

local function esxCore()
    if not NEX.ESX and GetResourceState(NEX.FrameworkResource) == 'started' then
        NEX.ESX = exports[NEX.FrameworkResource]:getSharedObject()
    end
    return NEX.ESX
end

function NEX.GetPlayerIdentifier(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports[NEX.FrameworkResource]:GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'QB' then
        local player = qbCore() and NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = esxCore() and NEX.ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.identifier or nil
    end
    return nil
end

function NEX.GetPlayerJob(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports[NEX.FrameworkResource]:GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    elseif NEX.Framework == 'QB' then
        local player = qbCore() and NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = esxCore() and NEX.ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.job and xPlayer.job.name or nil
    end
    return nil
end

-- QB/Qbox track gangs separately from jobs; ESX has no gang concept.
function NEX.GetPlayerGang(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports[NEX.FrameworkResource]:GetPlayer(source)
        return player and player.PlayerData.gang and player.PlayerData.gang.name or nil
    elseif NEX.Framework == 'QB' then
        local player = qbCore() and NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.gang and player.PlayerData.gang.name or nil
    end
    return nil
end

function NEX.GetPlayerDisplayName(source)
    if not source or source == 0 then return nil end
    return GetPlayerName(source) or ('src:' .. tostring(source))
end
