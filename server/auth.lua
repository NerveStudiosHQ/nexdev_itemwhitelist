--[[
    Authorization layer.
    - AuthLevel(source, itemName) returns 'unrestricted' | 'soulbound' | 'authorized' | 'unauthorized'
    - HasMenuPermission gates the admin UI
    - ShouldBlockMove is the single decision used by all ox_inventory hooks
]]

function NEX.AuthLevel(source, itemName)
    local entries = NEX.GetEntries(itemName)
    if #entries == 0 then return 'unrestricted' end

    local job = NEX.GetPlayerJob(source)
    local identifier = NEX.GetPlayerIdentifier(source)

    for _, e in ipairs(entries) do
        if e.scope == 'job' and job and e.scopeValue == job then return 'authorized' end
        if e.scope == 'identifier' and identifier and e.scopeValue == identifier then return 'authorized' end
        if e.scope == 'discord' and NEX.HasDiscordRole(source, e.scopeValue) then return 'authorized' end
    end
    return 'unauthorized'
end

function NEX.HasMenuPermission(source)
    if not source or source == 0 then return true end
    local group = Config.AdminGroup or 'group.admin'
    return IsPlayerAceAllowed(source, group) or IsPlayerAceAllowed(source, 'command')
end

-- Returns true (block) + a Config.Notifications key + a label for Discord logs,
-- or false otherwise.
function NEX.ShouldBlockMove(itemName, fromPlayerId, toInv, toPlayerId)
    if not itemName or not NEX.IsWhitelisted(itemName) then return false end

    -- Whitelisted items can only live in player inventories.
    if not NEX.IsPlayerInventory(toInv) then
        if NEX.IsDropInventory(toInv) then     return true, 'cannotDrop',      'Drop Blocked'            end
        if NEX.IsVehicleInventory(toInv) then  return true, 'cannotVehicle',   'Vehicle Storage Blocked' end
        if NEX.IsStashInventory(toInv) then    return true, 'cannotStash',     'Stash Storage Blocked'   end
        return true, 'cannotContainer', 'Container Storage Blocked'
    end

    -- Same-player move (slot reorganization, hot-bar, etc.) is fine.
    if fromPlayerId and toPlayerId and fromPlayerId == toPlayerId then
        return false
    end

    -- Player-to-player: receiver must be authorized for the item.
    local toLevel = toPlayerId and NEX.AuthLevel(toPlayerId, itemName) or 'unrestricted'
    if toLevel ~= 'authorized' then
        return true, 'cannotTrade', 'Player Trade Blocked (Unauthorized Receiver)'
    end

    return false
end
