--[[
    Startup orchestrator. MySQL.ready fires once oxmysql has its DB connection
    open, so we don't need a polling thread.
]]

MySQL.ready(function()
    NEX.EnsureTable()
    NEX.RebuildCache()
    NEX.DbReady = true

    local entries = 0
    for _, list in pairs(NEX.WhitelistCache) do entries = entries + #list end
    NEX.Print(('DB ready - %d whitelist entries'):format(entries))
end)
