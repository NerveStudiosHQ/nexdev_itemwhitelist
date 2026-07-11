--[[
    Inventory hooks - the actual transfer / use enforcement.
    Decisions delegated to NEX.ShouldBlockMove and NEX.AuthLevel.
    Notification keys map 1:1 to Config.Notifications.
    Resource name comes from Config.Inventory so a forked inventory works too.
]]

local inv = Config.Inventory or 'ox_inventory'

exports[inv]:registerHook('swapItems', function(payload)
    if not payload then return true end

    local actor = tonumber(payload.source)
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

    local fromIsPlayer = NEX.ClassifyInventory(fromInv, payload.fromType) == 'player'
    local toIsPlayer = NEX.ClassifyInventory(toInv, payload.toType) == 'player'
    local fromPlayerId = fromIsPlayer and tonumber(fromInv) or nil
    local toPlayerId = toIsPlayer and tonumber(toInv) or nil

    -- The item in the source slot moves fromInv → toInv. Covers items leaving
    -- a player inventory (drop / storage / trade) AND items entering one from
    -- a stash / trunk / drop (pickup - the receiver must be authorized).
    if fromItemName and NEX.IsWhitelisted(fromItemName) then
        local block, reason, label = NEX.ShouldBlockMove(fromItemName, fromPlayerId, toInv, toPlayerId, payload.toType)
        if block then
            NEX.SendPlayerNotify(actor or fromPlayerId, reason)
            if reason == 'cannotTrade' and toPlayerId then
                NEX.SendPlayerNotify(toPlayerId, 'attemptNotify')
                NEX.SendDiscordLog(fromPlayerId or actor, toPlayerId, fromItemName, count, label or locale('log.trade_blocked_generic'))
            else
                NEX.SendDiscordLog(actor or fromPlayerId, nil, fromItemName, count, label or locale('log.move_blocked'))
            end
            return false
        end
    end

    -- Swap case: the item sitting in the destination slot moves the other way
    -- (toInv → fromInv), so it needs the mirrored check.
    if payload.action == 'swap' and toItemName and NEX.IsWhitelisted(toItemName) then
        local toCount = type(toSlot) == 'table' and toSlot.count or 1
        local block, reason, label = NEX.ShouldBlockMove(toItemName, toPlayerId, fromInv, fromPlayerId, payload.fromType)
        if block then
            NEX.SendPlayerNotify(actor or toPlayerId, reason)
            if reason == 'cannotTrade' and fromPlayerId then
                NEX.SendPlayerNotify(fromPlayerId, 'attemptNotify')
                NEX.SendDiscordLog(toPlayerId or actor, fromPlayerId, toItemName, toCount, (label or locale('log.trade_blocked_generic')) .. ' ' .. locale('log.swap_suffix'))
            else
                NEX.SendDiscordLog(actor or toPlayerId, nil, toItemName, toCount, (label or locale('log.move_blocked')) .. ' ' .. locale('log.swap_suffix'))
            end
            return false
        end
    end

    return true
end)

-- ox_inventory's createItem hook cannot veto creation: a false return is
-- ignored, only metadata-table returns are consumed (modules/hooks/server.lua,
-- verified against v2.47). Enforcement therefore happens right after the item
-- lands: when an EXTERNAL resource (job loadout, admin menu, quest script...)
-- creates a whitelisted item for an unauthorized player, it is confiscated
-- and logged. ox_inventory's own flows (shop buys, gives, crafting) are
-- excluded here because their dedicated hooks above/below block them up front.
exports[inv]:registerHook('createItem', function(payload)
    if Config.EnforceCreations == false then return end
    if not payload or not payload.item then return end

    local itemName = payload.item.name
    if not NEX.IsWhitelisted(itemName) then return end
    if not payload.resource or payload.resource == inv then return end

    local invId = payload.inventoryId
    if NEX.ClassifyInventory(invId) ~= 'player' then return end

    local playerId = tonumber(invId)
    if not playerId or NEX.AuthLevel(playerId, itemName) ~= 'unauthorized' then return end

    local count = payload.count or 1
    local sourceResource = payload.resource

    SetTimeout(0, function()
        -- Creation can still fail after this hook (weight limit), so only
        -- confiscate what the player actually holds.
        local held = exports[inv]:GetItemCount(playerId, itemName) or 0
        if held == 0 then return end

        local confiscate = math.min(count, held)
        exports[inv]:RemoveItem(playerId, itemName, confiscate)
        NEX.SendPlayerNotify(playerId, 'cannotTake')
        NEX.SendDiscordLog(playerId, nil, itemName, confiscate, locale('log.creation_confiscated', sourceResource))
        NEX.Print(('Confiscated %dx %s from src %d - created by "%s" but the player is not authorized for it'):format(confiscate, itemName, playerId, sourceResource))
    end)
end)

exports[inv]:registerHook('buyItem', function(payload)
    if not payload then return true end

    local itemName = payload.itemName
    if not NEX.IsWhitelisted(itemName) then return true end

    local toInv = tostring(payload.toInventory)
    if not NEX.IsPlayerInventory(toInv) then return false end

    local playerId = tonumber(toInv)
    local level = NEX.AuthLevel(playerId, itemName)
    if level ~= 'unauthorized' then return true end

    NEX.SendPlayerNotify(payload.source or playerId, 'cannotBuy')
    NEX.SendDiscordLog(payload.source or playerId, nil, itemName, payload.count or 1, locale('log.purchase_blocked'))
    return false
end)

exports[inv]:registerHook('craftItem', function(payload)
    if not payload or not payload.recipe then return true end

    local itemName = payload.recipe.name
    if not itemName or not NEX.IsWhitelisted(itemName) then return true end

    local source = payload.source
    if NEX.AuthLevel(source, itemName) ~= 'unauthorized' then return true end

    NEX.SendPlayerNotify(source, 'cannotCraft')
    NEX.SendDiscordLog(source, nil, itemName, 1, locale('log.craft_blocked'))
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
        NEX.SendDiscordLog(source, nil, itemName, 1, locale('log.use_blocked'))
        return false
    end

    return true
end)
