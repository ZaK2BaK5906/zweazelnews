-- Harvest cooldown tracking
local harvestCooldowns = {}
local nearestHarvestZone = nil

-- Draw 3D Text
function Draw3DText(coords, text, scale)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    local camCoords = GetGameplayCamCoords()
    local distance = #(camCoords - coords)

    if onScreen then
        local scale = (1 / distance) * (scale or 1) * 2
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Draw Marker
function DrawMarkerAt(coords, r, g, b, a)
    DrawMarker(
        1, -- Type (cylinder)
        coords.x, coords.y, coords.z - 1.0,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        1.5, 1.5, 1.0,
        r, g, b, a or 200,
        false, true, 2, false, nil, nil, false
    )

    -- Draw circle marker above
    DrawMarker(
        28, -- Type (circle)
        coords.x, coords.y, coords.z + 1.0,
        0.0, 0.0, 0.0,
        0.0, 180.0, 0.0,
        0.5, 0.5, 0.5,
        r, g, b, a or 200,
        false, true, 2, false, nil, nil, false
    )
end

-- Main harvest thread
CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        nearestHarvestZone = nil
        local nearestDist = 999999

        for _, location in ipairs(Config.HarvestLocations) do
            local distance = #(playerCoords - location.coords)

            if distance < 50.0 then
                sleep = 0

                -- Choose color based on item
                local r, g, b = 255, 255, 255
                if location.item == 'paper' then
                    r, g, b = 255, 255, 255 -- White for paper
                elseif location.item == 'ink' then
                    r, g, b = 0, 100, 255 -- Blue for ink
                end

                -- Draw marker
                DrawMarkerAt(location.coords, r, g, b, 150)

                -- Draw 3D text
                if distance < 10.0 then
                    Draw3DText(location.coords + vector3(0, 0, 1.0), location.label, 1.5)

                    if IsReporter() then
                        Draw3DText(location.coords + vector3(0, 0, 0.7), '~g~[E]~w~ Récolter', 1.0)
                    end
                end

                -- Check if nearest
                if distance < nearestDist and distance < 2.0 then
                    nearestDist = distance
                    nearestHarvestZone = location
                end
            end
        end

        Wait(sleep)
    end
end)

-- Interaction thread
CreateThread(function()
    while true do
        local sleep = 500

        if nearestHarvestZone then
            sleep = 0

            -- Show help text
            if IsReporter() then
                lib.showTextUI(string.format('[E] %s', nearestHarvestZone.label), {
                    position = "right-center",
                    icon = 'hand-paper',
                    style = {
                        borderRadius = 5,
                        backgroundColor = '#1a1a1a',
                        color = 'white'
                    }
                })

                if IsControlJustReleased(0, 38) then -- E key
                    StartHarvest(nearestHarvestZone)
                    lib.hideTextUI()
                end
            end
        else
            lib.hideTextUI()
        end

        Wait(sleep)
    end
end)

-- Start harvest
function StartHarvest(location)
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    -- Check cooldown
    if harvestCooldowns[location.name] and GetGameTimer() - harvestCooldowns[location.name] < location.cooldown then
        ShowNotification(_L('weazel_news'), _L('harvest_cooldown'), 'error')
        return
    end

    -- Start progress bar
    if lib.progressBar({
        duration = location.duration,
        label = _L('harvesting'),
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = Config.Animations.harvest.dict,
            clip = Config.Animations.harvest.anim,
            flag = Config.Animations.harvest.flag
        }
    }) then
        -- Success
        harvestCooldowns[location.name] = GetGameTimer()
        TriggerServerEvent('zweazelnews:server:harvest', location.name)
    else
        -- Cancelled
        ShowNotification(_L('weazel_news'), _L('canceled'), 'error')
    end
end

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        lib.hideTextUI()
    end
end)
