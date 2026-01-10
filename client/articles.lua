-- Open article editor
RegisterNetEvent('zweazelnews:client:openArticleEditor', function()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    -- Open NUI for article editor
    SendNUIMessage({
        type = 'openArticleEditor',
        locale = {
            title = _L('article_title'),
            content = _L('article_content'),
            publish = _L('publish'),
            cancel = _L('cancel')
        }
    })

    SetNuiFocus(true, true)
end)

-- Handle article submission from NUI
RegisterNUICallback('publishArticle', function(data, cb)
    SetNuiFocus(false, false)

    if not data.title or not data.content then
        cb({ success = false })
        return
    end

    -- Send to server
    TriggerServerEvent('zweazelnews:server:publishArticle', {
        title = data.title,
        content = data.content
    })

    cb({ success = true })
end)

-- Close article editor
RegisterNUICallback('closeArticleEditor', function(data, cb)
    SetNuiFocus(false, false)
    cb({ success = true })
end)

-- Receive article notification - CUSTOM BREAKING NEWS
RegisterNetEvent('zweazelnews:client:notifyArticle', function(article)
    -- Show BIG custom notification
    SendNUIMessage({
        type = 'showBreakingNews',
        title = article.title,
        author = article.author,
        content = article.content
    })

    -- Play alert sound
    PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', true)
end)

-- Command to test article notification (debug)
if Config.Performance.enableDebug then
    RegisterCommand('testArticle', function()
        TriggerEvent('zweazelnews:client:notifyArticle', {
            title = 'BRAQUAGE EN COURS AU FLEECA',
            content = 'Un braquage est actuellement en cours à la banque Fleeca de Legion Square. Les forces de l\'ordre sont sur place.',
            author = 'Reporter Test'
        })
    end, false)
end
