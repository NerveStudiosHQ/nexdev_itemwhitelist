--[[
    NUI menu lifecycle - command, key mapping, focus toggling.
    No polling threads: ESC is handled by the React UI itself.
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
    -- The UI has English built in; the active locale dict rides along so the
    -- React side can overlay it (see web/src/utils/i18n.js). The accent color
    -- re-themes the whole UI from Config.Accent (white by default).
    SendNUIMessage({
        action = 'open',
        data = {
            locales = lib.getLocales(),
            accent  = Config.Accent
        }
    })
end

RegisterNetEvent('nexdev_itemwhitelist:open', function()
    NEX.OpenMenu()
end)

local menuCommand = (Config.Commands and Config.Commands.openMenu) or 'whitelistmenu'

RegisterCommand(menuCommand, function()
    TriggerServerEvent('nexdev_itemwhitelist:requestOpen')
end, false)

RegisterKeyMapping(menuCommand, locale('menu.keybind_label'), 'keyboard', Config.MenuKeybind or '')
