-- Initialize radial menu
CreateThread(function()
    Wait(1000) -- Wait for ox_lib to load

    -- Register radial menu for Weazel News
    lib.addRadialItem({
        {
            id = 'weazel_news_menu',
            label = _L('weazel_news'),
            icon = 'video',
            menu = 'weazel_actions',
            onSelect = function()
                if not IsReporter() then
                    ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                end
            end
        }
    })

    -- Register submenu with actions
    lib.registerRadial({
        id = 'weazel_actions',
        items = {
            {
                label = 'Sortir Caméra',
                icon = 'video',
                onSelect = function()
                    TriggerEvent('zweazelnews:client:toggleCamera')
                end
            },
            {
                label = 'Sortir Microphone',
                icon = 'microphone',
                onSelect = function()
                    TriggerEvent('zweazelnews:client:toggleMicrophone')
                end
            },
            {
                label = 'Sortir Carnet',
                icon = 'book',
                onSelect = function()
                    TriggerEvent('zweazelnews:client:toggleNotepad')
                end
            },
            {
                label = 'Publier Article',
                icon = 'newspaper',
                onSelect = function()
                    TriggerEvent('zweazelnews:client:openArticleEditor')
                end
            },
            {
                label = 'Mode Interview',
                icon = 'comments',
                onSelect = function()
                    TriggerEvent('zweazelnews:client:toggleInterviewMode')
                end
            }
        }
    })

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Radial menu registered')
    end
end)

-- Alternative: Keybind to open menu
RegisterKeyMapping('weazelnews', _L('open_menu'), 'keyboard', 'F6')
RegisterCommand('weazelnews', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    lib.showRadialMenu('weazel_actions')
end, false)
