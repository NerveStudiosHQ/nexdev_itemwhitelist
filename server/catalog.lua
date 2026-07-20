--[[
    Item catalog - a slim server-side mirror of ox_inventory's item registry.

    Two jobs:
      1. Feed the UI's "Item Catalog" browser (name + label + type for every
         registered item and weapon).
      2. Validate every AddWhitelist call: an entry can only ever be created
         for a name that actually exists in ox_inventory, no matter where the
         request came from (UI, chat command, console). This closes the
         phantom-entry loophole (typos silently whitelisting nothing).

    Registry keys are authoritative: items are lowercase, weapons UPPERCASE
    (ox uppercases 'weapon_*' lookups itself). Alias keys that point at
    another item's data (e.g. ItemList.cash -> money) resolve for validation
    but are deduped out of the browsable catalog.
]]

local catalog  = nil -- sorted array: { name, label, type }
local byName   = nil -- [lower(name or alias)] = catalog entry

local function build()
    local ok, registry = pcall(function()
        return exports.ox_inventory:Items()
    end)
    if not ok or type(registry) ~= 'table' or not next(registry) then
        return false
    end

    local list, index, seen = {}, {}, {}

    for key, data in pairs(registry) do
        if type(key) == 'string' and type(data) == 'table' then
            local canonicalKey = type(data.name) == 'string' and data.name or key
            local isWeapon = data.weapon == true or canonicalKey:upper():sub(1, 7) == 'WEAPON_'
            local canonical = isWeapon and canonicalKey:upper() or canonicalKey:lower()

            local entry = seen[canonical]
            if not entry then
                entry = {
                    name  = canonical,
                    label = type(data.label) == 'string' and data.label or canonical,
                    type  = isWeapon and 'weapon' or 'item'
                }
                seen[canonical] = entry
                list[#list + 1] = entry
            end

            -- Both the registry key and the canonical name resolve (covers
            -- aliases like 'cash', and lets admins type weapons lowercase).
            index[key:lower()] = entry
            index[canonical:lower()] = entry
        end
    end

    table.sort(list, function(a, b)
        local la, lb = a.label:lower(), b.label:lower()
        if la == lb then return a.name < b.name end
        return la < lb
    end)

    catalog, byName = list, index
    NEX.Print(('Item catalog ready (%d entries)'):format(#list))
    return true
end

--- Full sorted catalog for the UI browser ({} until ox_inventory is up).
function NEX.GetItemCatalog()
    if not catalog then build() end
    return catalog or {}
end

--- Resolve any spelling/casing of an item name to its catalog entry, or nil.
function NEX.FindCatalogItem(name)
    if type(name) ~= 'string' or name == '' then return nil end
    if not byName then build() end
    return byName and byName[name:lower()] or nil
end

-- Warm the mirror once ox_inventory is guaranteed to be running (it is a
-- declared dependency, so it starts before us; the wait is just belt and
-- braces for slow first-time item loads).
CreateThread(function()
    local tries = 0
    while not catalog and tries < 30 do
        if build() then return end
        tries = tries + 1
        Wait(1000)
    end
    if not catalog then
        NEX.Print('WARNING: could not read the ox_inventory item registry - whitelist additions will be rejected until it loads')
    end
end)

-- ox_inventory restarting rebuilds its registry; drop the mirror so the next
-- read rebuilds against fresh data, and warm it shortly after.
AddEventHandler('onResourceStart', function(resource)
    if resource == 'ox_inventory' then
        catalog, byName = nil, nil
        SetTimeout(2000, function()
            if not catalog then build() end
        end)
    end
end)
