-- Initialize radial menu
CreateThread(function()
    -- Wait for ESX to load
    while not ESX.IsPlayerLoaded() do
        Wait(100)
    end

    Wait(1000)

    -- Register the submenu
    lib.registerRadial({
        id = 'weazel_actions',
        items = {
            {
                label = 'Sortir Caméra',
                icon = 'video',
                onSelect = function()
                    if not IsReporter() then
                        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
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
                        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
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
                        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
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
                        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:openArticleEditor')
                end
            },
            {
                label = 'Tablette Patron',
                icon = 'user-tie',
                onSelect = function()
                    local IsBoss = exports.zweazelnews:IsBoss()
                    if not IsBoss then
                        ShowCustomNotification('Accès Refusé', 'Réservé au patron', 'error')
                        return
                    end
                    TriggerEvent('zweazelnews:client:openBossTablet')
                end
            }
        }
    })

    -- Only add the menu if player is reporter
    if IsReporter() then
        lib.addRadialItem({
            id = 'weazel_news_menu',
            label = 'Weazel News',
            icon = 'video',
            menu = 'weazel_actions'
        })

        if Config.Performance.enableDebug then
            print('^2[Weazel News]^7 Radial menu registered for reporter')
        end
    else
        if Config.Performance.enableDebug then
            print('^3[Weazel News]^7 Player is not reporter, menu not added')
        end
    end
end)

RegisterNetEvent('esx:setJob', function(job)
    if job.name == Config.JobName then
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

RegisterKeyMapping('weazelnews', 'Menu Weazel News', 'keyboard', 'F6')
RegisterCommand('weazelnews', function()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end
    lib.showRadialMenu('weazel_actions')
end, false)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        lib.removeRadialItem('weazel_news_menu')
    end
end)
