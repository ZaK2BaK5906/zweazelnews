-- Article publishing cooldowns
local articleCooldowns = {}

-- Publish article
RegisterNetEvent('zweazelnews:server:publishArticle', function(articleData)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if not HasReporterJob(source) then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = _L('access_denied'),
            type = 'error'
        })
        return
    end

    -- Validate data
    if not articleData or not articleData.title or not articleData.content then
        return
    end

    -- Check length
    if #articleData.title < 5 or #articleData.content < 10 then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = _L('article_too_short'),
            type = 'error'
        })
        return
    end

    if #articleData.title > Config.Articles.maxTitleLength or #articleData.content > Config.Articles.maxContentLength then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = _L('article_too_long'),
            type = 'error'
        })
        return
    end

    -- Check cooldown
    local currentTime = GetGameTimer()
    if articleCooldowns[source] and currentTime - articleCooldowns[source] < Config.Articles.cooldown then
        local remainingTime = math.ceil((Config.Articles.cooldown - (currentTime - articleCooldowns[source])) / 1000)
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = string.format('Attendez encore %s secondes', remainingTime),
            type = 'error'
        })
        return
    end

    -- Get player info
    local playerName = GetPlayerRPName(source)

    -- Sanitize content (basic XSS prevention)
    local sanitizedTitle = articleData.title:gsub('[<>]', '')
    local sanitizedContent = articleData.content:gsub('[<>]', '')

    -- Create article object
    local article = {
        title = sanitizedTitle,
        content = sanitizedContent,
        author = playerName,
        timestamp = os.time()
    }

    -- Update cooldown
    articleCooldowns[source] = currentTime

    -- Notify all players
    if Config.Articles.notifyAllPlayers then
        TriggerClientEvent('zweazelnews:client:notifyArticle', -1, article)
    end

    -- Send to Discord
    if Config.Articles.sendToDiscord then
        local discordDescription = string.format(
            '**%s**\n\n%s\n\n*%s*',
            sanitizedTitle,
            sanitizedContent:sub(1, 500) .. (#sanitizedContent > 500 and '...' or ''),
            _L('discord_read_more')
        )

        SendToDiscord(
            _L('discord_new_article'),
            discordDescription,
            string.format('%s: %s', _L('discord_published_by'), playerName)
        )
    end

    -- Notify publisher
    TriggerClientEvent('ox_lib:notify', source, {
        title = _L('weazel_news'),
        description = _L('article_success'),
        type = 'success',
        duration = 5000
    })

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s published article: %s', playerName, sanitizedTitle))
    end
end)

-- Cleanup on disconnect
AddEventHandler('playerDropped', function()
    local source = source
    if articleCooldowns[source] then
        articleCooldowns[source] = nil
    end
end)
