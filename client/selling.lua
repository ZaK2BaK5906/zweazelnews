-- Selling state
local isSelling = false
local nearestNPC = nil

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

-- Main selling thread - Find nearest NPC
CreateThread(function()
    while true do
        local sleep = 1000

        if IsReporter() and HasNewspaper() then
            sleep = 500

            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local closestPed = nil
            local closestDist = Config.SellNewspaper.maxDistance

            -- Get all peds nearby
            local peds = GetGamePool('CPed')

            for _, ped in ipairs(peds) do
                if ped ~= playerPed and IsValidNPC(ped) then
                    local pedCoords = GetEntityCoords(ped)
                    local distance = #(playerCoords - pedCoords)

                    if distance < closestDist then
                        closestDist = distance
                        closestPed = ped
                    end
                end
            end

            nearestNPC = closestPed
        else
            nearestNPC = nil
        end

        Wait(sleep)
    end
end)

-- Drawing thread - Show marker on nearest NPC
CreateThread(function()
    while true do
        local sleep = 1000

        if nearestNPC and DoesEntityExist(nearestNPC) then
            sleep = 0

            local pedCoords = GetEntityCoords(nearestNPC)

            -- Draw marker above NPC head
            DrawMarker(
                2, -- Arrow marker
                pedCoords.x, pedCoords.y, pedCoords.z + 1.2,
                0.0, 0.0, 0.0,
                180.0, 0.0, 0.0,
                0.3, 0.3, 0.3,
                0, 255, 100, 200,
                true, true, 2, false, nil, nil, false
            )

            -- Draw 3D text
            Draw3DText(pedCoords + vector3(0, 0, 1.5), '~g~[E]~w~ Vendre Journal', 1.0)
        end

        Wait(sleep)
    end
end)

-- Interaction thread
CreateThread(function()
    while true do
        local sleep = 500

        if nearestNPC and DoesEntityExist(nearestNPC) then
            sleep = 0

            if IsReporter() and HasNewspaper() then
                lib.showTextUI('[E] Vendre journal au PNJ', {
                    position = "right-center",
                    icon = 'newspaper',
                    style = {
                        borderRadius = 5,
                        backgroundColor = '#1a1a1a',
                        color = 'white'
                    }
                })

                if IsControlJustReleased(0, 38) then -- E key
                    SellNewspaper(nearestNPC)
                    lib.hideTextUI()
                end
            end
        else
            lib.hideTextUI()
        end

        Wait(sleep)
    end
end)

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

    if not HasNewspaper() then
        ShowNotification(_L('weazel_news'), _L('no_newspaper'), 'error')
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

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        lib.hideTextUI()
    end
end)

-- Export
exports('SellNewspaper', SellNewspaper)
