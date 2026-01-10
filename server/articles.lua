local articleCooldowns = {}

RegisterNetEvent('zweazelnews:server:publishArticle', function(articleData)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if not HasReporterJob(source) then
        SendCustomNotification(source, 'Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    if not articleData or not articleData.title or not articleData.content then
        return
    end

    if #articleData.title < 5 or #articleData.content < 10 then
        SendCustomNotification(source, 'Weazel News', 'Le titre ou contenu est trop court', 'error')
        return
    end

    if #articleData.title > Config.Articles.maxTitleLength or #articleData.content > Config.Articles.maxContentLength then
        SendCustomNotification(source, 'Weazel News', 'Le titre ou contenu est trop long', 'error')
        return
    end

    local currentTime = GetGameTimer()
    if articleCooldowns[source] and currentTime - articleCooldowns[source] < Config.Articles.cooldown then
        local remainingTime = math.ceil((Config.Articles.cooldown - (currentTime - articleCooldowns[source])) / 1000)
        SendCustomNotification(source, 'Weazel News', 'Attendez encore ' .. remainingTime .. ' secondes', 'error')
        return
    end

    local playerName = GetPlayerRPName(source)
    local sanitizedTitle = articleData.title:gsub('[<>]', '')
    local sanitizedContent = articleData.content:gsub('[<>]', '')

    local article = {
        title = sanitizedTitle,
        content = sanitizedContent,
        author = playerName,
        timestamp = os.time()
    }

    articleCooldowns[source] = currentTime

    if Config.Articles.notifyAllPlayers then
        TriggerClientEvent('zweazelnews:client:notifyArticle', -1, article)
    end

    if Config.Articles.sendToDiscord then
        local discordDescription = string.format(
            '**%s**\n\n%s\n\n*Publié par: %s*',
            sanitizedTitle,
            sanitizedContent:sub(1, 500) .. (#sanitizedContent > 500 and '...' or ''),
            playerName
        )

        SendToDiscord(
            '📰 NOUVELLE NEWS WEAZEL',
            discordDescription,
            'Par ' .. playerName
        )
    end

    SendCustomNotification(source, 'Weazel News', 'Votre article a été publié !', 'success')

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s published article: %s', playerName, sanitizedTitle))
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    if articleCooldowns[source] then
        articleCooldowns[source] = nil
    end
end)
