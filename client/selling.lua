-- Selling state
local isSelling = false
local nearestNPC = nil

-- Check if NPC is valid for selling
function IsValidNPC(ped)
    if not DoesEntityExist(ped) then return false end
    if IsPedAPlayer(ped) then return false end
    if IsEntityDead(ped) then return false end
    if IsPedInCombat(ped, PlayerPedId()) then return false end
    if IsPedInAnyVehicle(ped, false) then return false end
    
    local model = GetEntityModel(ped)
    if Config.NPCBlacklist[model] then return false end
    return true
end

-- Check if player has newspaper
function HasNewspaper()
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
            DrawMarker(2, pedCoords.x, pedCoords.y, pedCoords.z + 1.2, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3, 0, 255, 100, 200, true, true, 2, false, nil, nil, false)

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

        if nearestNPC and DoesEntityExist(nearestNPC) and IsReporter() and HasNewspaper() then
            sleep = 0
            if IsControlJustReleased(0, 38) then
                SellNewspaper(nearestNPC)
            end
        end
        Wait(sleep)
    end
end)

-- Sell newspaper to NPC with custom progress
function SellNewspaper(ped)
    if isSelling then return end
    if not IsValidNPC(ped) then
        ShowCustomNotification('Weazel News', 'Ce PNJ ne peut pas acheter', 'error')
        return
    end

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local pedCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - pedCoords)

    if distance > Config.SellNewspaper.maxDistance then
        ShowCustomNotification('Weazel News', 'Le PNJ est trop loin', 'error')
        return
    end

    if not HasNewspaper() then
        ShowCustomNotification('Weazel News', 'Vous n\'avez pas de journal', 'error')
        return
    end

    isSelling = true

    -- Make ped look at player
    TaskTurnPedToFaceEntity(ped, playerPed, 2000)
    TaskTurnPedToFaceEntity(playerPed, ped, 2000)

    -- Load animation
    RequestAnimDict('mp_common')
    while not HasAnimDictLoaded('mp_common') do
        Wait(10)
    end

    -- Show custom progress bar
    SendNUIMessage({
        type = 'showProgress',
        duration = 3000,
        label = 'Proposition de vente au PNJ...'
    })

    -- Play animation
    TaskPlayAnim(playerPed, 'mp_common', 'givetake1_a', 8.0, -8.0, 3000, 49, 0, false, false, false)

    Wait(3000)

    -- Hide progress
    SendNUIMessage({
        type = 'hideProgress'
    })

    -- Trigger server event
    TriggerServerEvent('zweazelnews:server:sellNewspaper')

    isSelling = false
end

-- Export
exports('SellNewspaper', SellNewspaper)
