-- Send message to Discord webhook
function SendToDiscord(title, description, author, color)
    if not Config.DiscordWebhook or Config.DiscordWebhook == '' then
        if Config.Performance.enableDebug then
            print('^3[Weazel News]^7 Discord webhook not configured')
        end
        return
    end

    local embed = {
        {
            ['title'] = title,
            ['description'] = description,
            ['type'] = 'rich',
            ['color'] = color or Config.DiscordColor,
            ['footer'] = {
                ['text'] = Config.DiscordFooter,
            },
            ['timestamp'] = os.date('!%Y-%m-%dT%H:%M:%S'),
        }
    }

    if author then
        embed[1]['author'] = {
            ['name'] = author,
            ['icon_url'] = Config.DiscordLogo
        }
    end

    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers)
        if Config.Performance.enableDebug then
            if err == 200 or err == 204 then
                print('^2[Weazel News]^7 Discord message sent successfully')
            else
                print('^1[Weazel News]^7 Discord webhook error: ' .. tostring(err))
            end
        end
    end, 'POST', json.encode({
        username = 'Weazel News',
        avatar_url = Config.DiscordLogo,
        embeds = embed
    }), {
        ['Content-Type'] = 'application/json'
    })
end

-- Export for use in other scripts
exports('SendToDiscord', SendToDiscord)
