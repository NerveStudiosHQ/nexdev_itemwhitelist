--[[
    Startup orchestrator - waits for oxmysql, provisions the schema, loads the
    cache, then flips NEX.DbReady so the callbacks start serving requests.
]]

CreateThread(function()
    while GetResourceState('oxmysql') ~= 'started' do Wait(100) end
    NEX.EnsureTable()
    NEX.RebuildCache()
    NEX.DbReady = true

    local entries = 0
    for _, list in pairs(NEX.WhitelistCache) do entries = entries + #list end
    NEX.Print(('DB ready - %d whitelist entries'):format(entries))
end)
