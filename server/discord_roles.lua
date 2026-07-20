--[[
    Discord role authorization (scope = 'discord').
    Talks to the Discord REST API with the bot token from the
    `nexdev_itemwhitelist:botToken` convar (set in server.cfg with `set`,
    never `setr` - the token is a secret and must not replicate to clients).

    Design: ox_inventory hooks need synchronous answers, so member roles are
    fetched asynchronously (on join / on TTL expiry) into a per-player cache
    and NEX.HasDiscordRole only ever reads that cache. Unknown = unauthorized
    (fail closed) until the first fetch lands.

    Entries store the role ID; role *names* are resolved through a cached
    guild role map so admins can type either.
]]

local API = 'https://discord.com/api/v10'

local memberCache = {}   -- [source] = { roles = { [roleId]=true }, fetchedAt = os.time() }
local memberPending = {} -- [source] = true while a fetch is in flight
local guildRoles = { byId = {}, byName = {}, fetchedAt = 0, pending = false }

local GUILD_ROLES_TTL = 600

local function cfg()
    return Config.DiscordRoles or {}
end

-- Read per call so `set nexdev_itemwhitelist:botToken ...` from the live
-- console applies without a resource restart.
local function botToken()
    return GetConvar('nexdev_itemwhitelist:botToken', '')
end

function NEX.DiscordRolesEnabled()
    local c = cfg()
    return botToken() ~= ''
        and type(c.guildId) == 'string' and c.guildId ~= ''
end

local function authHeaders()
    return {
        ['Authorization'] = 'Bot ' .. botToken(),
        ['Content-Type'] = 'application/json'
    }
end

function NEX.GetPlayerDiscordId(source)
    if not source or source == 0 then return nil end
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        local identifier = GetPlayerIdentifier(source, i)
        if identifier and identifier:sub(1, 8) == 'discord:' then
            return identifier:sub(9)
        end
    end
    return nil
end

-- ── Guild role map (id ⇄ name) ───────────────────────────────

local function ingestGuildRoles(body)
    local roles = json.decode(body)
    if type(roles) ~= 'table' then return false end
    local byId, byName = {}, {}
    for _, role in ipairs(roles) do
        if role.id and role.name then
            byId[tostring(role.id)] = role.name
            byName[role.name:lower()] = tostring(role.id)
        end
    end
    guildRoles.byId = byId
    guildRoles.byName = byName
    guildRoles.fetchedAt = os.time()
    return true
end

local function refreshGuildRoles()
    if guildRoles.pending or not NEX.DiscordRolesEnabled() then return end
    guildRoles.pending = true
    PerformHttpRequest(('%s/guilds/%s/roles'):format(API, cfg().guildId), function(status, body)
        guildRoles.pending = false
        if status == 200 and body then
            ingestGuildRoles(body)
        else
            NEX.Print(('Discord guild role fetch failed (HTTP %s) - check the `nexdev_itemwhitelist:botToken` convar and guildId in shared/sv_config.lua'):format(tostring(status)))
        end
    end, 'GET', '', authHeaders())
end

-- Blocking variant for add-time validation (safe: only called from
-- command / callback handlers, which run in coroutines).
local function refreshGuildRolesAwait()
    local p = promise.new()
    PerformHttpRequest(('%s/guilds/%s/roles'):format(API, cfg().guildId), function(status, body)
        p:resolve({ status = status, body = body })
    end, 'GET', '', authHeaders())
    local res = Citizen.Await(p)
    if res.status == 200 and res.body then
        return ingestGuildRoles(res.body)
    end
    return false, res.status
end

function NEX.GetDiscordRoleName(roleId)
    if not roleId then return nil end
    return guildRoles.byId[tostring(roleId)]
end

-- Sync resolution against the cached map ('123…' passes through, names look up).
local function resolveRoleIdCached(roleRef)
    if type(roleRef) ~= 'string' or roleRef == '' then return nil end
    if roleRef:match('^%d+$') then return roleRef end
    if os.time() - guildRoles.fetchedAt > GUILD_ROLES_TTL then refreshGuildRoles() end
    return guildRoles.byName[roleRef:lower()]
end

-- Add-time validation: resolves a role ID *or* exact name to a verified role.
-- Returns roleId, roleName on success; nil, error message on failure.
function NEX.ResolveDiscordRole(roleRef)
    if not NEX.DiscordRolesEnabled() then
        return nil, locale('discord.disabled')
    end
    if type(roleRef) ~= 'string' or roleRef == '' then
        return nil, locale('discord.missing_role')
    end

    local fresh = (os.time() - guildRoles.fetchedAt) <= GUILD_ROLES_TTL
    if not fresh then
        fresh = refreshGuildRolesAwait()
    end

    if roleRef:match('^%d+$') then
        local name = guildRoles.byId[roleRef]
        if name then return roleRef, name end
        if fresh then return nil, locale('discord.no_role_id', roleRef) end
        -- API unreachable: accept the raw snowflake rather than blocking the admin.
        return roleRef, nil
    end

    local roleId = guildRoles.byName[roleRef:lower()]
    if roleId then return roleId, guildRoles.byId[roleId] end
    if fresh then
        return nil, locale('discord.no_role_name', roleRef)
    end
    return nil, locale('discord.api_unreachable')
end

-- ── Per-player member roles ──────────────────────────────────

local function refreshMemberRoles(source)
    if not NEX.DiscordRolesEnabled() then return end
    if memberPending[source] then return end

    local discordId = NEX.GetPlayerDiscordId(source)
    if not discordId then
        -- No linked Discord: cache the empty set so we don't re-scan every check.
        memberCache[source] = { roles = {}, fetchedAt = os.time() }
        return
    end

    memberPending[source] = true
    PerformHttpRequest(('%s/guilds/%s/members/%s'):format(API, cfg().guildId, discordId), function(status, body)
        memberPending[source] = nil
        if status == 200 and body then
            local member = json.decode(body)
            local set = {}
            for _, roleId in ipairs(member and member.roles or {}) do
                set[tostring(roleId)] = true
            end
            memberCache[source] = { roles = set, fetchedAt = os.time() }
        elseif status == 404 then
            -- Not a member of the guild.
            memberCache[source] = { roles = {}, fetchedAt = os.time() }
        else
            NEX.Print(('Discord member fetch failed for src %s (HTTP %s)'):format(source, tostring(status)))
            -- Keep serving stale data if we have it; retry on next check.
        end
    end, 'GET', '', authHeaders())
end

-- Synchronous check used by NEX.AuthLevel. Serves (possibly stale) cache and
-- kicks off a background refresh once the TTL lapses.
function NEX.HasDiscordRole(source, roleRef)
    if not source or source == 0 then return false end
    if not NEX.DiscordRolesEnabled() then return false end

    local entry = memberCache[source]
    local ttl = tonumber(cfg().cacheSeconds) or 300
    if not entry or (os.time() - entry.fetchedAt) > ttl then
        refreshMemberRoles(source)
    end
    if not entry then return false end

    local roleId = resolveRoleIdCached(roleRef)
    return roleId ~= nil and entry.roles[roleId] == true
end

-- ── Lifecycle ────────────────────────────────────────────────

AddEventHandler('playerJoining', function()
    local src = source
    refreshMemberRoles(src)
end)

AddEventHandler('playerDropped', function()
    local src = source
    memberCache[src] = nil
    memberPending[src] = nil
end)

-- Warm the caches on start (covers restarts with players already online).
CreateThread(function()
    if not NEX.DiscordRolesEnabled() then return end
    refreshGuildRoles()
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        if src then refreshMemberRoles(src) end
    end
end)
