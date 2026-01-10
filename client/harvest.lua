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
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, r, g, b, a or 200, false, true, 2, false, nil, nil, false)
    DrawMarker(28, coords.x, coords.y, coords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.5, 0.5, 0.5, r, g, b, a or 200, false, true, 2, false, nil, nil, false)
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

                local r, g, b = 255, 255, 255
                if location.item == 'paper' then
                    r, g, b = 255, 255, 255
                elseif location.item == 'ink' then
                    r, g, b = 0, 100, 255
                end

                DrawMarkerAt(location.coords, r, g, b, 150)

                if distance < 10.0 then
                    Draw3DText(location.coords + vector3(0, 0, 1.0), location.label, 1.5)

                    if IsReporter() then
                        Draw3DText(location.coords + vector3(0, 0, 0.7), '~g~[E]~w~ Récolter', 1.0)
                    end
                end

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

        if nearestHarvestZone and IsReporter() then
            sleep = 0
            if IsControlJustReleased(0, 38) then
                StartHarvest(nearestHarvestZone)
            end
        end

        Wait(sleep)
    end
end)

-- Start harvest with custom progress
function StartHarvest(location)
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    if harvestCooldowns[location.name] and GetGameTimer() - harvestCooldowns[location.name] < location.cooldown then
        ShowCustomNotification('Weazel News', 'Attendez avant de récolter', 'error')
        return
    end

    local playerPed = PlayerPedId()

    -- Load animation
    RequestAnimDict(Config.Animations.harvest.dict)
    while not HasAnimDictLoaded(Config.Animations.harvest.dict) do
        Wait(10)
    end

    -- Show custom progress
    SendNUIMessage({
        type = 'showProgress',
        duration = location.duration,
        label = 'Récolte en cours...'
    })

    -- Play animation
    TaskPlayAnim(playerPed, Config.Animations.harvest.dict, Config.Animations.harvest.anim, 8.0, -8.0, location.duration, Config.Animations.harvest.flag, 0, false, false, false)

    Wait(location.duration)

    -- Hide progress
    SendNUIMessage({
        type = 'hideProgress'
    })

    ClearPedTasks(playerPed)

    harvestCooldowns[location.name] = GetGameTimer()
    TriggerServerEvent('zweazelnews:server:harvest', location.name)
end
