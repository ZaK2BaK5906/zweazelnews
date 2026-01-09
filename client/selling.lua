-- Selling state
local isSelling = false
local lastSaleTime = 0

-- Initialize NPC targeting
CreateThread(function()
    -- Add global option for all peds
    exports.ox_target:addGlobalPed({
        {
            name = 'sell_newspaper',
            icon = 'fa-solid fa-newspaper',
            label = _L('sell_newspaper'),
            canInteract = function(entity, distance, coords, name, bone)
                -- Only show if reporter
                if not IsReporter() then
                    return false
                end

                -- Check if player has newspaper
                if not HasNewspaper() then
                    return false
                end

                -- Check if entity is valid
                if not IsValidNPC(entity) then
                    return false
                end

                -- Check distance
                if distance > Config.SellNewspaper.maxDistance then
                    return false
                end

                return true
            end,
            onSelect = function(data)
                SellNewspaper(data.entity)
            end
        }
    })
end)

-- Check if NPC is valid for selling
function IsValidNPC(ped)
    if not DoesEntityExist(ped) then
        return false
    end

    -- Don't target players
    if IsPedAPlayer(ped) then
        return false
    end

    -- Check if ped is dead
    if IsEntityDead(ped) then
        return false
    end

    -- Check if ped is in combat
    if IsPedInCombat(ped, PlayerPedId()) then
        return false
    end

    -- Check if ped is in vehicle
    if IsPedInAnyVehicle(ped, false) then
        return false
    end

    -- Check if ped model is blacklisted
    local model = GetEntityModel(ped)
    if Config.NPCBlacklist[model] then
        return false
    end

    return true
end

-- Check if player has newspaper
function HasNewspaper()
    -- Use ox_inventory export to check
    local hasItem = exports.ox_inventory:Search('count', Config.SellNewspaper.requiresNewspaper)
    return hasItem and hasItem > 0
end

-- Sell newspaper to NPC
function SellNewspaper(ped)
    if isSelling then
        return
    end

    if not IsValidNPC(ped) then
        ShowNotification(_L('weazel_news'), _L('npc_invalid'), 'error')
        return
    end

    -- Check distance again
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local pedCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - pedCoords)

    if distance > Config.SellNewspaper.maxDistance then
        ShowNotification(_L('weazel_news'), _L('too_far'), 'error')
        return
    end

    isSelling = true

    -- Make ped look at player
    TaskTurnPedToFaceEntity(ped, playerPed, 2000)
    TaskTurnPedToFaceEntity(playerPed, ped, 2000)

    -- Progress bar
    if lib.progressBar({
        duration = 3000,
        label = _L('selling'),
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = 'mp_common',
            clip = 'givetake1_a',
            flag = 49
        }
    }) then
        -- Trigger server event
        TriggerServerEvent('zweazelnews:server:sellNewspaper')
    else
        ShowNotification(_L('weazel_news'), _L('canceled'), 'error')
    end

    isSelling = false
end

-- Export
exports('SellNewspaper', SellNewspaper)
