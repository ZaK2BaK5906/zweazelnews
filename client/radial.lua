-- Initialize radial menu
CreateThread(function()
    Wait(2000) -- Wait for ox_lib and ESX to load

    -- Register submenu FIRST
    lib.registerRadial({
        id = 'weazel_actions',
        items = {
            {
                label = 'Sortir Caméra',
                icon = 'video',
                onSelect = function()
                    if not IsReporter() then
                        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:toggleCamera')
                end
            },
            {
                label = 'Sortir Microphone',
                icon = 'microphone',
                onSelect = function()
                    if not IsReporter() then
                        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:toggleMicrophone')
                end
            },
            {
                label = 'Sortir Carnet',
                icon = 'book',
                onSelect = function()
                    if not IsReporter() then
                        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:toggleNotepad')
                end
            },
            {
                label = 'Publier Article',
                icon = 'newspaper',
                onSelect = function()
                    if not IsReporter() then
                        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:openArticleEditor')
                end
            },
            {
                label = 'Mode Interview',
                icon = 'comments',
                onSelect = function()
                    if not IsReporter() then
                        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:toggleInterviewMode')
                end
            }
        }
    })

    -- THEN add the radial item
    lib.addRadialItem({
        id = 'weazel_news_menu',
        label = 'Weazel News',
        icon = 'video',
        menu = 'weazel_actions'
    })

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Radial menu registered')
    end
end)

-- Update on job change
RegisterNetEvent('esx:setJob', function(job)
    -- Refresh radial menu visibility when job changes
    if job.name == Config.JobName then
        -- Remove and re-add to ensure it shows
        lib.removeRadialItem('weazel_news_menu')
        Wait(100)
        lib.addRadialItem({
            id = 'weazel_news_menu',
            label = 'Weazel News',
            icon = 'video',
            menu = 'weazel_actions'
        })
    else
        lib.removeRadialItem('weazel_news_menu')
    end
end)

-- Alternative: Keybind to open menu directly
RegisterKeyMapping('weazelnews', 'Menu Weazel News', 'keyboard', 'F6')
RegisterCommand('weazelnews', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    -- Open the submenu directly
    lib.showRadialMenu('weazel_actions')
end, false)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        lib.removeRadialItem('weazel_news_menu')
    end
end)
