-- Open article editor
RegisterNetEvent('zweazelnews:client:openArticleEditor', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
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

-- Receive article notification
RegisterNetEvent('zweazelnews:client:notifyArticle', function(article)
    -- Show custom notification
    ShowNotification(
        _L('new_article_notification'),
        string.format('**%s**\n%s: %s', article.title, _L('article_by'), article.author),
        'info'
    )

    -- Show additional on-screen notification
    SetNotificationTextEntry('STRING')
    AddTextComponentString(string.format('~r~📰 %s~s~\n%s\n~o~%s', _L('breaking_news'), article.title, article.author))
    SetNotificationMessage('CHAR_LIFEINVADER', 'CHAR_LIFEINVADER', true, 1, _L('weazel_news'), article.title)
    DrawNotification(false, true)

    -- Play notification sound
    PlaySoundFrontend(-1, 'DELETE', 'HUD_DEATHMATCH_SOUNDSET', true)
end)

-- Command to test article notification (debug)
if Config.Performance.enableDebug then
    RegisterCommand('testArticle', function()
        TriggerEvent('zweazelnews:client:notifyArticle', {
            title = 'Test Article Title',
            content = 'This is a test article content.',
            author = 'Test Reporter'
        })
    end, false)
end
