--[[
    NUI menu lifecycle - command, key mapping, focus toggling, message bus,
    and the ESC watcher thread.
]]

NEX.MenuOpen = false

function NEX.CloseMenu()
    if not NEX.MenuOpen then return end
    NEX.MenuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

function NEX.OpenMenu()
    if NEX.MenuOpen then return end
    NEX.MenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end

RegisterNetEvent('nex_itemwhitelist:open', function()
    NEX.OpenMenu()
end)

local menuCommand = (Config.MenuCommand and Config.MenuCommand ~= '') and Config.MenuCommand or 'whitelistmenu'

RegisterCommand(menuCommand, function()
    TriggerServerEvent('nex_itemwhitelist:requestOpen')
end, false)

RegisterKeyMapping(menuCommand, 'Open Whitelist Menu', 'keyboard', Config.MenuKeybind or '')

-- ESC fallback - the React UI also listens for Escape, this is a belt-and-braces
-- safety net so focus is never stuck if NUI ever misses the keydown.
CreateThread(function()
    while true do
        if NEX.MenuOpen then
            if IsControlJustReleased(0, 322) then
                NEX.CloseMenu()
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)
