--[[
    nex_itemwhitelist - shared bootstrap
    Defines the NEX namespace used by every module on both sides.
]]

NEX = NEX or {}
NEX.Resource = GetCurrentResourceName()

function NEX.Print(message)
    print(('[%s] %s'):format(NEX.Resource, tostring(message)))
end
