local playerCooldowns = {}
local lastGlobalSale = 0

RegisterNetEvent('zweazelnews:server:sellNewspaper', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then return end
    if not HasReporterJob(source) then
        SendCustomNotification(source, 'Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    local currentTime = GetGameTimer()
    if currentTime - lastGlobalSale < Config.SellNewspaper.globalCooldown then
        SendCustomNotification(source, 'Weazel News', 'Attendez quelques secondes', 'error')
        return
    end

    if playerCooldowns[source] and currentTime - playerCooldowns[source] < Config.SellNewspaper.cooldown then
        local remainingTime = math.ceil((Config.SellNewspaper.cooldown - (currentTime - playerCooldowns[source])) / 1000)
        SendCustomNotification(source, 'Weazel News', 'Attendez encore ' .. remainingTime .. ' secondes', 'error')
        return
    end

    local newspaperCount = exports.ox_inventory:GetItemCount(source, Config.SellNewspaper.requiresNewspaper)
    if newspaperCount < 1 then
        SendCustomNotification(source, 'Weazel News', 'Vous n\'avez pas de journal', 'error')
        return
    end

    local accepted = math.random(1, 100) <= Config.SellNewspaper.acceptChance

    if not accepted then
        SendCustomNotification(source, 'Weazel News', 'Le PNJ n\'est pas intéressé', 'error')
        playerCooldowns[source] = currentTime
        return
    end

    local price = math.random(Config.SellNewspaper.price.min, Config.SellNewspaper.price.max)
    exports.ox_inventory:RemoveItem(source, Config.SellNewspaper.requiresNewspaper, 1)
    xPlayer.addMoney(price)

    playerCooldowns[source] = currentTime
    lastGlobalSale = currentTime

    SendCustomNotification(source, 'Weazel News', 'Journal vendu pour $' .. price, 'success')

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s sold a newspaper for $%s', GetPlayerRPName(source), price))
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    if playerCooldowns[source] then
        playerCooldowns[source] = nil
    end
end)
