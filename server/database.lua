--[[
    oxmysql-backed whitelist storage.
    - Schema is auto-created + migrated on first start.
    - Cache: NEX.WhitelistCache[name:lower()] = { {id, type, name, scope, scopeValue} , ... }
]]

NEX.WhitelistCache = {}
NEX.DbReady = false

function NEX.EnsureTable()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `nex_whitelist` (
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
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'nex_whitelist'
    ]]) or {}
    local have = {}
    for _, c in ipairs(cols) do have[c.COLUMN_NAME] = true end

    if not have.scope then
        MySQL.query.await("ALTER TABLE `nex_whitelist` ADD COLUMN `scope` ENUM('job','identifier') NULL")
    end
    if not have.scope_value then
        MySQL.query.await("ALTER TABLE `nex_whitelist` ADD COLUMN `scope_value` VARCHAR(128) DEFAULT NULL")
    end

    -- Migrate legacy 'global' rows (drop them) and bring the ENUM up to date
    -- ('discord' scope added in v1.0.4).
    local colInfo = MySQL.single.await([[
        SELECT COLUMN_TYPE FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'nex_whitelist' AND COLUMN_NAME = 'scope'
    ]])
    local colType = colInfo and colInfo.COLUMN_TYPE or ''
    if colType:find('global') then
        local victims = MySQL.scalar.await("SELECT COUNT(*) FROM nex_whitelist WHERE scope = 'global'") or 0
        if victims > 0 then
            NEX.Print(('Dropping %d legacy "global" whitelist rows during migration'):format(victims))
            MySQL.query.await("DELETE FROM nex_whitelist WHERE scope = 'global'")
        end
    end
    if colType ~= '' and (colType:find('global') or not colType:find('discord')) then
        MySQL.query.await("ALTER TABLE `nex_whitelist` MODIFY COLUMN `scope` ENUM('job','identifier','discord') NOT NULL")
    end
end

function NEX.RebuildCache()
    NEX.WhitelistCache = {}
    local rows = MySQL.query.await('SELECT id, `type`, `name`, `scope`, `scope_value` FROM nex_whitelist') or {}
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
        FROM nex_whitelist
        ORDER BY `type`, `name`, `scope`
    ]]) or {}
    for _, row in ipairs(rows) do
        local entry = {
            id = row.id,
            name = row.name,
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
    if type(input) ~= 'string' or input == '' then return nil, 'Missing player reference' end

    local asNumber = tonumber(input)
    if asNumber then
        local target = math.floor(asNumber)
        if not GetPlayerName(target) then
            return nil, ('Player %d is not online'):format(target)
        end
        local id = NEX.GetPlayerIdentifier(target)
        if not id then
            return nil, 'Could not resolve identifier for that player'
        end
        return id, nil
    end

    return input, nil
end

function NEX.AddWhitelist(entryType, name, scope, scopeRef, addedBy)
    if entryType ~= 'item' and entryType ~= 'weapon' then return false, 'Invalid type' end
    if not name or name == '' then return false, 'Missing name' end

    local normalized = entryType == 'weapon' and name:upper() or name
    local resolvedValue

    local discordRoleName

    if scope == 'job' then
        if type(scopeRef) ~= 'string' or scopeRef == '' then return false, 'Missing job name' end
        resolvedValue = scopeRef
    elseif scope == 'identifier' then
        local id, err = NEX.ResolveIdentifier(scopeRef)
        if not id then return false, err or 'Could not resolve player' end
        resolvedValue = id
    elseif scope == 'discord' then
        local roleId, resolved = NEX.ResolveDiscordRole(scopeRef)
        if not roleId then return false, resolved or 'Could not resolve Discord role' end
        resolvedValue = roleId
        discordRoleName = resolved
    else
        return false, 'Invalid scope (must be job, identifier or discord)'
    end

    local existing = MySQL.scalar.await(
        'SELECT id FROM nex_whitelist WHERE `type` = ? AND `name` = ? AND `scope` = ? AND `scope_value` = ? LIMIT 1',
        { entryType, normalized, scope, resolvedValue }
    )
    if existing then
        return false, normalized .. ' already whitelisted for that scope'
    end

    MySQL.insert.await(
        'INSERT INTO nex_whitelist (`type`, `name`, `scope`, `scope_value`, `added_by`) VALUES (?, ?, ?, ?, ?)',
        { entryType, normalized, scope, resolvedValue, addedBy or 'console' }
    )
    NEX.RebuildCache()

    if scope == 'discord' then
        return true, ('%s added (discord role: %s)'):format(normalized, discordRoleName or resolvedValue)
    end
    local prefix = scope == 'job' and 'job' or 'player'
    return true, ('%s added (%s: %s)'):format(normalized, prefix, resolvedValue)
end

function NEX.RemoveWhitelistById(id)
    id = tonumber(id)
    if not id then return false, 'Invalid id' end
    local affected = MySQL.update.await('DELETE FROM nex_whitelist WHERE id = ?', { id })
    if not affected or affected == 0 then return false, 'Entry not found' end
    NEX.RebuildCache()
    return true, 'Removed'
end

function NEX.RemoveWhitelistByName(entryType, name)
    if entryType ~= 'item' and entryType ~= 'weapon' then return false, 'Invalid type' end
    local normalized = entryType == 'weapon' and name:upper() or name
    local affected = MySQL.update.await(
        'DELETE FROM nex_whitelist WHERE `type` = ? AND `name` = ?',
        { entryType, normalized }
    )
    if not affected or affected == 0 then return false, normalized .. ' was not whitelisted' end
    NEX.RebuildCache()
    return true, normalized .. ' removed'
end
