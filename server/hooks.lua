--[[
    Inventory hooks - the actual transfer / use enforcement.
    Decisions delegated to NEX.ShouldBlockMove and NEX.AuthLevel.
    Notification keys map 1:1 to Config.Notifications.
    Resource name comes from Config.Inventory so a forked inventory works too.
]]

local inv = Config.Inventory or 'ox_inventory'

exports[inv]:registerHook('swapItems', function(payload)
    if not payload then return true end

    local action = payload.action
    local fromInv = tostring(payload.fromInventory)
    local toInv = tostring(payload.toInventory)
    local fromSlot = payload.fromSlot
    local toSlot = payload.toSlot
    local count = payload.count or 1

    local fromItemName = type(fromSlot) == 'table' and fromSlot.name or nil
    local toItemName = type(toSlot) == 'table' and toSlot.name or nil

    if not NEX.IsWhitelisted(fromItemName) and not NEX.IsWhitelisted(toItemName) then
        return true
    end

    local fromIsPlayer = NEX.IsPlayerInventory(fromInv)
    local toIsPlayer = NEX.IsPlayerInventory(toInv)
    local fromPlayerId = fromIsPlayer and tonumber(fromInv) or nil
    local toPlayerId = toIsPlayer and tonumber(toInv) or nil

    -- Item being moved OUT of a player inventory
    if fromItemName and NEX.IsWhitelisted(fromItemName) and fromIsPlayer then
        local block, reason, action_label = NEX.ShouldBlockMove(fromItemName, fromPlayerId, toInv, toPlayerId)
        if block then
            NEX.SendPlayerNotify(fromPlayerId, reason)
            if reason == 'cannotTrade' and toPlayerId then
                NEX.SendPlayerNotify(toPlayerId, 'attemptNotify')
                NEX.SendDiscordLog(fromPlayerId, toPlayerId, fromItemName, count, action_label or 'Player Trade Blocked')
            else
                NEX.SendDiscordLog(fromPlayerId, nil, fromItemName, count, action_label or 'Move Blocked')
            end
            return false
        end
    end

    -- Symmetric check for the item being moved INTO a player inventory (swap case)
    if action == 'swap' and toItemName and NEX.IsWhitelisted(toItemName) and toIsPlayer then
        local block, reason, action_label = NEX.ShouldBlockMove(toItemName, toPlayerId, fromInv, fromPlayerId)
        if block then
            NEX.SendPlayerNotify(toPlayerId, reason)
            if reason == 'cannotTrade' and fromPlayerId then
                NEX.SendPlayerNotify(fromPlayerId, 'attemptNotify')
                local toCount = (type(toSlot) == 'table' and toSlot.count) or 1
                NEX.SendDiscordLog(toPlayerId, fromPlayerId, toItemName, toCount, (action_label or 'Player Trade Blocked') .. ' (Swap)')
            end
            return false
        end
    end

    return true
end)

exports[inv]:registerHook('createItem', function(payload)
    if not payload or not payload.item then return true end

    local itemName = payload.item.name
    if not NEX.IsWhitelisted(itemName) then return true end

    local invId = tostring(payload.inventoryId)
    if not NEX.IsPlayerInventory(invId) then
        -- Item being created directly in a stash / vehicle / drop / shop slot
        if payload.source then
            local sourceId = tonumber(payload.source)
            if sourceId then
                local reason = 'cannotContainer'
                if NEX.IsDropInventory(invId) then reason = 'cannotDrop'
                elseif NEX.IsVehicleInventory(invId) then reason = 'cannotVehicle'
                elseif NEX.IsStashInventory(invId) then reason = 'cannotStash' end
                NEX.SendPlayerNotify(sourceId, reason)
                NEX.SendDiscordLog(sourceId, nil, itemName, payload.item.count or 1, 'Non-Player Creation Blocked')
            end
        end
        return false
    end

    -- Created in a player inventory → enforce scope authorization (silent).
    local playerId = tonumber(invId)
    local level = NEX.AuthLevel(playerId, itemName)
    if level == 'unauthorized' then
        NEX.SendDiscordLog(playerId, nil, itemName, payload.item.count or 1, 'Unauthorized Creation Blocked')
        return false
    end

    return true
end)

exports[inv]:registerHook('buyItem', function(payload)
    if not payload then return true end

    local itemName = payload.itemName
    if not NEX.IsWhitelisted(itemName) then return true end

    local toInv = tostring(payload.toInventory)
    if not NEX.IsPlayerInventory(toInv) then return false end

    local playerId = tonumber(toInv)
    local level = NEX.AuthLevel(playerId, itemName)

    -- Soulbound entries don't block purchase (item starts in player inv, just can't leave it).
    if level ~= 'unauthorized' then return true end

    NEX.SendPlayerNotify(payload.source or playerId, 'cannotBuy')
    NEX.SendDiscordLog(payload.source or playerId, nil, itemName, payload.count or 1, 'Unauthorized Purchase Blocked')
    return false
end)

exports[inv]:registerHook('usingItem', function(payload)
    if not payload or not payload.item then return true end

    local itemName = payload.item.name
    if not NEX.IsWhitelisted(itemName) then return true end

    local source = payload.source
    local level = NEX.AuthLevel(source, itemName)
    if level == 'unauthorized' then
        NEX.SendPlayerNotify(source, 'cannotUse')
        NEX.SendDiscordLog(source, nil, itemName, 1, 'Unauthorized Use Blocked')
        return false
    end

    return true
end)
