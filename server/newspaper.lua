-- Cooldown tracking
local playerCooldowns = {}
local lastGlobalSale = 0

-- Sell newspaper to NPC
RegisterNetEvent('zweazelnews:server:sellNewspaper', function()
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

    -- Check global cooldown (anti-spam)
    local currentTime = GetGameTimer()
    if currentTime - lastGlobalSale < Config.SellNewspaper.globalCooldown then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = 'Attendez quelques secondes',
            type = 'error'
        })
        return
    end

    -- Check player cooldown
    if playerCooldowns[source] and currentTime - playerCooldowns[source] < Config.SellNewspaper.cooldown then
        local remainingTime = math.ceil((Config.SellNewspaper.cooldown - (currentTime - playerCooldowns[source])) / 1000)
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = string.format('Attendez encore %s secondes', remainingTime),
            type = 'error'
        })
        return
    end

    -- Check if player has newspaper
    local newspaperCount = exports.ox_inventory:GetItemCount(source, Config.SellNewspaper.requiresNewspaper)
    if newspaperCount < 1 then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = _L('no_newspaper'),
            type = 'error'
        })
        return
    end

    -- Random acceptance check
    local accepted = math.random(1, 100) <= Config.SellNewspaper.acceptChance

    if not accepted then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = _L('npc_refused'),
            type = 'error'
        })
        playerCooldowns[source] = currentTime
        return
    end

    -- Calculate price
    local price = math.random(Config.SellNewspaper.price.min, Config.SellNewspaper.price.max)

    -- Remove newspaper
    exports.ox_inventory:RemoveItem(source, Config.SellNewspaper.requiresNewspaper, 1)

    -- Add money
    xPlayer.addMoney(price)

    -- Update cooldowns
    playerCooldowns[source] = currentTime
    lastGlobalSale = currentTime

    TriggerClientEvent('ox_lib:notify', source, {
        title = _L('weazel_news'),
        description = _L('sold_newspaper', price),
        type = 'success'
    })

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s sold a newspaper for $%s', GetPlayerRPName(source), price))
    end
end)

-- Cleanup cooldowns on player disconnect
AddEventHandler('playerDropped', function()
    local source = source
    if playerCooldowns[source] then
        playerCooldowns[source] = nil
    end
end)
