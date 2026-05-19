--[[
    Framework detection + player accessors.
    - Reads Config.Framework + Config.FrameworkResources.
    - Runs synchronously at script load; also re-detects via onResourceStart
      if the framework resource starts after us.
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

-- If a framework resource starts after us, re-detect (only useful when
-- Config.Framework is 'auto' and no framework was running at our start).
AddEventHandler('onResourceStart', function(resource)
    if NEX.Framework then return end
    if resource == resourceFor('Qbox')
        or resource == resourceFor('QB')
        or resource == resourceFor('ESX') then
        detect()
    end
end)

function NEX.GetPlayerIdentifier(source)
    if not source or source == 0 then return nil end
    if NEX.Framework == 'Qbox' then
        local player = exports[NEX.FrameworkResource]:GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'QB' then
        local player = NEX.QBCore and NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = NEX.ESX and NEX.ESX.GetPlayerFromId(source)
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
        local player = NEX.QBCore and NEX.QBCore.Functions.GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    elseif NEX.Framework == 'ESX' then
        local xPlayer = NEX.ESX and NEX.ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.job and xPlayer.job.name or nil
    end
    return nil
end

function NEX.GetPlayerDisplayName(source)
    if not source or source == 0 then return nil end
    return GetPlayerName(source) or ('src:' .. tostring(source))
end
