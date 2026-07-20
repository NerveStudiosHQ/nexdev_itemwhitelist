--[[
    oxmysql-backed whitelist storage.
    - Schema is auto-created + migrated on first start.
    - Cache: NEX.WhitelistCache[name:lower()] = { {id, type, name, scope, scopeValue} , ... }
]]

NEX.WhitelistCache = {}
NEX.DbReady = false

function NEX.EnsureTable()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `nexdev_whitelist` (
            `id`           INT(11)     NOT NULL AUTO_INCREMENT,
            `type`         ENUM('item','weapon') NOT NULL,
            `name`         VARCHAR(64) NOT NULL,
            `scope`        ENUM('job','identifier','discord') NOT NULL,
            `scope_value`  VARCHAR(128) NOT NULL,
            `added_by`     VARCHAR(64) DEFAULT NULL,
            `added_at`     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `unique_entry` (`type`, `name`, `scope`, `scope_value`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    -- Migrate older installs (pre-scope columns).
    local cols = MySQL.query.await([[
        SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'nexdev_whitelist'
    ]]) or {}
    local have = {}
    for _, c in ipairs(cols) do have[c.COLUMN_NAME] = true end

    if not have.scope then
        MySQL.query.await("ALTER TABLE `nexdev_whitelist` ADD COLUMN `scope` ENUM('job','identifier') NULL")
    end
    if not have.scope_value then
        MySQL.query.await("ALTER TABLE `nexdev_whitelist` ADD COLUMN `scope_value` VARCHAR(128) DEFAULT NULL")
    end

    -- Migrate legacy 'global' rows (drop them) and bring the ENUM up to date
    -- ('discord' scope added in v1.0.4).
    local colInfo = MySQL.single.await([[
        SELECT COLUMN_TYPE FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'nexdev_whitelist' AND COLUMN_NAME = 'scope'
    ]])
    local colType = colInfo and colInfo.COLUMN_TYPE or ''
    if colType:find('global') then
        local victims = MySQL.scalar.await("SELECT COUNT(*) FROM nexdev_whitelist WHERE scope = 'global'") or 0
        if victims > 0 then
            NEX.Print(('Dropping %d legacy "global" whitelist rows during migration'):format(victims))
            MySQL.query.await("DELETE FROM nexdev_whitelist WHERE scope = 'global'")
        end
    end
    -- Pre-scope installs got the column added as NULL with no backfill; such
    -- rows would fail the NOT NULL migration below and authorize nobody at
    -- runtime. They carry the same legacy whole-server semantics as 'global'.
    local nullRows = MySQL.scalar.await('SELECT COUNT(*) FROM nexdev_whitelist WHERE scope IS NULL') or 0
    if nullRows > 0 then
        NEX.Print(('Dropping %d legacy whitelist rows with no scope during migration'):format(nullRows))
        MySQL.query.await('DELETE FROM nexdev_whitelist WHERE scope IS NULL')
    end
    if colType ~= '' and (colType:find('global') or not colType:find('discord')) then
        MySQL.query.await("ALTER TABLE `nexdev_whitelist` MODIFY COLUMN `scope` ENUM('job','identifier','discord') NOT NULL")
    end
end

function NEX.RebuildCache()
    NEX.WhitelistCache = {}
    local rows = MySQL.query.await('SELECT id, `type`, `name`, `scope`, `scope_value` FROM nexdev_whitelist') or {}
    for _, row in ipairs(rows) do
        local key = row.name:lower()
        NEX.WhitelistCache[key] = NEX.WhitelistCache[key] or {}
        NEX.WhitelistCache[key][#NEX.WhitelistCache[key] + 1] = {
            id = row.id,
            type = row.type,
            name = row.name,
            scope = row.scope or 'global',
            scopeValue = row.scope_value
        }
    end
end

function NEX.GetEntries(name)
    if not name then return {} end
    return NEX.WhitelistCache[name:lower()] or {}
end

function NEX.IsWhitelisted(name)
    return #NEX.GetEntries(name) > 0
end

function NEX.ListWhitelist()
    local items, weapons = {}, {}
    local rows = MySQL.query.await([[
        SELECT id, `type`, `name`, `scope`, `scope_value`, `added_by`, UNIX_TIMESTAMP(`added_at`) AS added_at
        FROM nexdev_whitelist
        ORDER BY `type`, `name`, `scope`
    ]]) or {}
    for _, row in ipairs(rows) do
        local catalogEntry = NEX.FindCatalogItem(row.name)
        local entry = {
            id = row.id,
            name = row.name,
            -- Display label from ox_inventory's registry (nil when the item
            -- no longer exists there — the UI then shows the spawncode only).
            label = catalogEntry and catalogEntry.label or nil,
            scope = row.scope or 'global',
            scopeValue = row.scope_value,
            -- Discord entries store the role ID; show the human-readable role
            -- name in the UI when the guild role cache knows it.
            scopeDisplay = row.scope == 'discord' and NEX.GetDiscordRoleName(row.scope_value) or nil,
            addedBy = row.added_by,
            addedAt = row.added_at
        }
        if row.type == 'item' then
            items[#items + 1] = entry
        else
            weapons[#weapons + 1] = entry
        end
    end
    return { items = items, weapons = weapons }
end

-- Numeric input → resolves to identifier of that online player.
-- Anything else is treated as a raw identifier (citizenid / license).
function NEX.ResolveIdentifier(input)
    if type(input) ~= 'string' or input == '' then return nil, locale('db.missing_player_ref') end

    local asNumber = tonumber(input)
    if asNumber then
        local target = math.floor(asNumber)
        if not GetPlayerName(target) then
            return nil, locale('db.player_not_online', target)
        end
        local id = NEX.GetPlayerIdentifier(target)
        if not id then
            return nil, locale('db.identifier_unresolved')
        end
        return id, nil
    end

    return input, nil
end

local function trim(s)
    return type(s) == 'string' and s:gsub('^%s+', ''):gsub('%s+$', '') or s
end

function NEX.AddWhitelist(entryType, name, scope, scopeRef, addedBy)
    if entryType ~= 'item' and entryType ~= 'weapon' then return false, locale('db.invalid_type') end
    name = trim(name)
    if type(name) ~= 'string' or name == '' then return false, locale('db.missing_name') end

    -- The item must exist in ox_inventory's registry. The catalog entry is
    -- authoritative for both the stored name (canonical casing) and the type,
    -- so a spoofed/typo'd payload can never create a phantom entry or store a
    -- weapon as an item.
    local catalogEntry = NEX.FindCatalogItem(name)
    if not catalogEntry then
        return false, locale('db.unknown_item', name)
    end
    local normalized = catalogEntry.name
    entryType = catalogEntry.type
    local resolvedValue

    local discordRoleName

    scopeRef = trim(scopeRef)
    if scope == 'job' then
        if type(scopeRef) ~= 'string' or scopeRef == '' then return false, locale('db.missing_job') end
        -- Framework job/gang names are lowercase identifiers; normalize so
        -- 'Police' and 'police' can't become two half-matching entries.
        resolvedValue = scopeRef:lower()
    elseif scope == 'identifier' then
        local id, err = NEX.ResolveIdentifier(scopeRef)
        if not id then return false, err or locale('db.could_not_resolve_player') end
        resolvedValue = id
    elseif scope == 'discord' then
        local roleId, resolved = NEX.ResolveDiscordRole(scopeRef)
        if not roleId then return false, resolved or locale('db.could_not_resolve_role') end
        resolvedValue = roleId
        discordRoleName = resolved
    else
        return false, locale('db.invalid_scope')
    end

    -- Column is VARCHAR(128); reject instead of letting MySQL truncate into a
    -- value that would never match a real job/identifier/role at runtime.
    if type(resolvedValue) ~= 'string' or #resolvedValue > 128 then
        return false, locale('db.value_too_long')
    end

    local existing = MySQL.scalar.await(
        'SELECT id FROM nexdev_whitelist WHERE `type` = ? AND `name` = ? AND `scope` = ? AND `scope_value` = ? LIMIT 1',
        { entryType, normalized, scope, resolvedValue }
    )
    if existing then
        return false, locale('db.already_whitelisted', normalized)
    end

    MySQL.insert.await(
        'INSERT INTO nexdev_whitelist (`type`, `name`, `scope`, `scope_value`, `added_by`) VALUES (?, ?, ?, ?, ?)',
        { entryType, normalized, scope, resolvedValue, addedBy or 'console' }
    )
    NEX.RebuildCache()

    if scope == 'discord' then
        return true, locale('db.added_discord', normalized, discordRoleName or resolvedValue)
    end
    if scope == 'job' then
        return true, locale('db.added_job', normalized, resolvedValue)
    end
    return true, locale('db.added_player', normalized, resolvedValue)
end

function NEX.RemoveWhitelistById(id)
    id = tonumber(id)
    if not id then return false, locale('db.invalid_id') end
    local affected = MySQL.update.await('DELETE FROM nexdev_whitelist WHERE id = ?', { id })
    if not affected or affected == 0 then return false, locale('db.entry_not_found') end
    NEX.RebuildCache()
    return true, locale('db.removed')
end

function NEX.RemoveWhitelistByName(entryType, name)
    if entryType ~= 'item' and entryType ~= 'weapon' then return false, locale('db.invalid_type') end
    local normalized = entryType == 'weapon' and name:upper() or name
    local affected = MySQL.update.await(
        'DELETE FROM nexdev_whitelist WHERE `type` = ? AND `name` = ?',
        { entryType, normalized }
    )
    if not affected or affected == 0 then return false, locale('db.not_whitelisted', normalized) end
    NEX.RebuildCache()
    return true, locale('db.name_removed', normalized)
end
