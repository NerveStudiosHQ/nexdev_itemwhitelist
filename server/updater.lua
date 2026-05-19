--[[
    Version log + optional update check.
    Endpoint comes from Config.UpdateCheck; expects JSON with `tag_name`,
    `version` or `latest`. Leave Config.UpdateCheck = '' to disable.
]]

local VERSION = GetResourceMetadata(NEX.Resource, 'version', 0) or '1.0.0'

local function checkUpdate()
    local url = Config and Config.UpdateCheck or ''
    if url == '' then return end

    PerformHttpRequest(url, function(status, body)
        if status ~= 200 or not body then
            NEX.Print(('Update check skipped (HTTP %s)'):format(tostring(status)))
            return
        end

        local ok, data = pcall(json.decode, body)
        if not ok or type(data) ~= 'table' then return end

        local latest = data.tag_name or data.version or data.latest
        if type(latest) ~= 'string' or latest == '' then return end

        if latest ~= VERSION then
            NEX.Print(('Update available: %s (running %s)'):format(latest, VERSION))
        else
            NEX.Print(('Up to date (v%s)'):format(VERSION))
        end
    end, 'GET', '', { ['User-Agent'] = NEX.Resource })
end

NEX.Print(('v%s loaded · ox_inventory · oxmysql · ox_lib'):format(VERSION))
checkUpdate()
