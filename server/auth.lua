--[[
    Authorization layer.
    - AuthLevel(source, itemName) returns 'unrestricted' | 'authorized' | 'unauthorized'
    - HasMenuPermission gates the admin UI
    - ShouldBlockMove is the single decision used by all ox_inventory hooks
]]

-- Job names are lowercase identifiers in every supported framework, but
-- legacy DB rows (and hand-typed commands) may carry different casing.
local function sameGroup(scopeValue, group)
    return scopeValue ~= nil and group ~= nil and scopeValue:lower() == group:lower()
end

function NEX.AuthLevel(source, itemName)
    local entries = NEX.GetEntries(itemName)
    if #entries == 0 then return 'unrestricted' end

    local job = NEX.GetPlayerJob(source)
    local gang = NEX.GetPlayerGang(source)
    local identifier = NEX.GetPlayerIdentifier(source)

    for _, e in ipairs(entries) do
        -- QB/Qbox keep gangs separate from jobs; a 'job' entry matches either,
        -- so gang-locked items behave the way server owners expect.
        if e.scope == 'job' and (sameGroup(e.scopeValue, job) or sameGroup(e.scopeValue, gang)) then return 'authorized' end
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

local CLASS_BLOCK = {
    drop      = { 'cannotDrop',      'log.drop_blocked'      },
    vehicle   = { 'cannotVehicle',   'log.vehicle_blocked'   },
    stash     = { 'cannotStash',     'log.stash_blocked'     },
    container = { 'cannotContainer', 'log.container_blocked' }
}

-- Returns true (block) + a notification reason key + a localized label for
-- Discord logs, or false otherwise.
function NEX.ShouldBlockMove(itemName, fromPlayerId, toInv, toPlayerId, toType)
    if not itemName or not NEX.IsWhitelisted(itemName) then return false end

    -- Whitelisted items can only live in player inventories.
    local class = NEX.ClassifyInventory(toInv, toType)
    if class ~= 'player' then
        local blocked = CLASS_BLOCK[class] or CLASS_BLOCK.container
        return true, blocked[1], locale(blocked[2])
    end

    -- Same-player move (slot reorganization, hot-bar, etc.) is fine.
    if fromPlayerId and toPlayerId and fromPlayerId == toPlayerId then
        return false
    end

    -- Item entering a player inventory - from another player (trade) or from
    -- a stash/trunk/drop that held it before the entry was added (pickup).
    -- Either way the receiver must be authorized for the item.
    local toLevel = toPlayerId and NEX.AuthLevel(toPlayerId, itemName) or 'unrestricted'
    if toLevel ~= 'authorized' then
        if fromPlayerId then
            return true, 'cannotTrade', locale('log.trade_blocked')
        end
        return true, 'cannotTake', locale('log.pickup_blocked')
    end

    return false
end
