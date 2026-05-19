--[[
    ox_inventory identifier helpers - classifies an inventory id into
    player / drop / vehicle / stash / container so the hook layer can
    decide what to do with a whitelisted item.
]]

function NEX.IsPlayerInventory(invId)
    return tostring(invId):match('^%d+$') ~= nil
end

function NEX.IsDropInventory(invId)
    local s = tostring(invId)
    return s == 'newdrop' or s:match('^drop%-') ~= nil
end

function NEX.IsVehicleInventory(invId)
    local s = tostring(invId)
    return s:match('^glovebox') ~= nil or s:match('^trunk') ~= nil
end

function NEX.IsStashInventory(invId)
    return tostring(invId):match('^stash') ~= nil
end

function NEX.IsContainerInventory(invId)
    return not NEX.IsPlayerInventory(invId) and not NEX.IsDropInventory(invId)
end
