if Config.Performance.enableDebug then
    print('^2[Weazel News]^7 Server started successfully')
end

-- Initialize locales
function _L(key, ...)
    if Locales[Config.Locale] and Locales[Config.Locale][key] then
        return string.format(Locales[Config.Locale][key], ...)
    end
    return key
end

-- Helper function to check if player has reporter job
function HasReporterJob(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    return xPlayer.job.name == Config.JobName and xPlayer.job.grade >= Config.RequiredJobGrade
end

-- Helper function to get player name
function GetPlayerRPName(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return 'Unknown' end
    return xPlayer.getName()
end

-- Register items with ox_inventory
CreateThread(function()
    if GetResourceState('ox_inventory') == 'started' then
        -- These items should be added to ox_inventory/data/items.lua
        if Config.Performance.enableDebug then
            print('^2[Weazel News]^7 ox_inventory detected - Make sure to add items to ox_inventory/data/items.lua')
        end
    end
end)

-- Harvest event
RegisterNetEvent('zweazelnews:server:harvest', function(harvestType)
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

    local harvestData = nil
    for _, location in ipairs(Config.HarvestLocations) do
        if location.name == harvestType then
            harvestData = location
            break
        end
    end

    if not harvestData then return end

    local amount = math.random(harvestData.amount.min, harvestData.amount.max)
    local canCarry = exports.ox_inventory:CanCarryItem(source, harvestData.item, amount)

    if not canCarry then
        TriggerClientEvent('ox_lib:notify', source, {
            title = _L('weazel_news'),
            description = 'Inventaire plein',
            type = 'error'
        })
        return
    end

    exports.ox_inventory:AddItem(source, harvestData.item, amount)

    TriggerClientEvent('ox_lib:notify', source, {
        title = _L('weazel_news'),
        description = _L('harvested', amount, _L(harvestData.item)),
        type = 'success'
    })

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s harvested %sx %s', GetPlayerRPName(source), amount, harvestData.item))
    end
end)

-- Crafting event
RegisterNetEvent('zweazelnews:server:craft', function(recipeName)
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

    local recipe = nil
    for _, r in ipairs(Config.CraftingRecipes) do
        if r.name == recipeName then
            recipe = r
            break
        end
    end

    if not recipe then return end

    -- Check if player has all required items
    for _, required in ipairs(recipe.requires) do
        local count = exports.ox_inventory:GetItemCount(source, required.item)
        if count < required.amount then
            TriggerClientEvent('ox_lib:notify', source, {
                title = _L('weazel_news'),
                description = _L('missing_items'),
                type = 'error'
            })
            return
        end
    end

    -- Remove required items
    for _, required in ipairs(recipe.requires) do
        exports.ox_inventory:RemoveItem(source, required.item, required.amount)
    end

    -- Add produced item
    exports.ox_inventory:AddItem(source, recipe.produces.item, recipe.produces.amount)

    TriggerClientEvent('ox_lib:notify', source, {
        title = _L('weazel_news'),
        description = _L('crafted', recipe.produces.amount, _L(recipe.produces.item)),
        type = 'success'
    })

    if Config.Performance.enableDebug then
        print(string.format('^2[Weazel News]^7 %s crafted %sx %s', GetPlayerRPName(source), recipe.produces.amount, recipe.produces.item))
    end
end)

-- Get player job
ESX.RegisterServerCallback('zweazelnews:server:hasJob', function(source, cb)
    cb(HasReporterJob(source))
end)

-- Get item count
ESX.RegisterServerCallback('zweazelnews:server:getItemCount', function(source, cb, item)
    local count = exports.ox_inventory:GetItemCount(source, item)
    cb(count)
end)
