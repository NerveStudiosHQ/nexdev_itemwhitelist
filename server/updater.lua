--[[
    Startup version banner + optional update check.
    Endpoint comes from Config.UpdateCheck; expects JSON with `tag_name`,
    `version` or `latest`. Leave Config.UpdateCheck = '' to disable.
]]

local VERSION = GetResourceMetadata(NEX.Resource, 'version', 0) or '1.0.0'

local function banner()
    print('^7')
    print('^0╔══════════════════════════════════════════════╗^7')
    print(('^0║  ^7NEX · Item Whitelist   ^0v%s%s^0║^7'):format(
        VERSION, string.rep(' ', math.max(1, 18 - #VERSION))
    ))
    print('^0║  ^7ox_inventory · oxmysql · ox_lib             ^0║^7')
    print('^0╚══════════════════════════════════════════════╝^7')
    print('^7')
end

local function checkUpdate()
    local url = Config and Config.UpdateCheck or ''
    if url == '' then return end

    -- PerformHttpRequest is fire-and-forget with a callback - no thread needed.
    PerformHttpRequest(url, function(status, body)
        if status ~= 200 or not body then
            print(('^3[%s] Update check skipped (HTTP %s)^7'):format(NEX.Resource, tostring(status)))
            return
        end

        local ok, data = pcall(json.decode, body)
        if not ok or type(data) ~= 'table' then return end

        local latest = data.tag_name or data.version or data.latest
        if type(latest) ~= 'string' or latest == '' then return end

        if latest ~= VERSION then
            print(('^3[%s] Update available: ^7%s ^3(running ^7%s^3)^7'):format(NEX.Resource, latest, VERSION))
        else
            print(('^2[%s] Up to date (v%s)^7'):format(NEX.Resource, VERSION))
        end
    end, 'GET', '', { ['User-Agent'] = NEX.Resource })
end

banner()
checkUpdate()
