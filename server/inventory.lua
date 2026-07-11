--[[
    ox_inventory identifier helpers - classifies an inventory into
    player / drop / vehicle / stash / container so the hook layer can
    decide what to do with a whitelisted item.

    Hook payloads carry the real inventory type (payload.fromType /
    payload.toType), which is authoritative - custom stash ids don't start
    with 'stash' and gloveboxes are 'glove<PLATE>', so id pattern matching
    alone misclassifies them. The id heuristics remain as a fallback for
    payloads without a type (e.g. createItem).
]]

local TYPE_CLASS = {
    player         = 'player',
    drop           = 'drop',
    trunk          = 'vehicle',
    glovebox       = 'vehicle',
    stash          = 'stash',
    policeevidence = 'stash'
    -- anything else (container, shop, dumpster, crafting, temp...) → container
}

function NEX.ClassifyInventory(invId, invType)
    if invType then
        return TYPE_CLASS[invType] or 'container'
    end

    local s = tostring(invId)
    if s:match('^%d+$') then return 'player' end
    if s == 'newdrop' or s:match('^drop%-') then return 'drop' end
    if s:match('^trunk') or s:match('^glove') then return 'vehicle' end
    if s:match('^stash') or s:match('^evidence%-') then return 'stash' end
    return 'container'
end

function NEX.IsPlayerInventory(invId)
    return tostring(invId):match('^%d+$') ~= nil
end
