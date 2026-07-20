--[[
    nexdev_itemwhitelist - shared bootstrap
    Defines the NEX namespace used by every module on both sides.
]]

NEX = NEX or {}
NEX.Resource = GetCurrentResourceName()

function NEX.Print(message)
    print(('[%s] %s'):format(NEX.Resource, tostring(message)))
end

-- The fxmanifest `ox_lib 'locale'` directive already initialized locales from
-- the ox:locale convar; a non-empty Config.Locale forces a specific language
-- for this resource (config.lua loads before this file on both sides).
if Config.Locale and Config.Locale ~= '' then
    lib.locale(Config.Locale)
end
