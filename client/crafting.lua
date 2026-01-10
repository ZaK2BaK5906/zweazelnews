local nearestCraftZone = false

-- Main crafting thread
CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - Config.CraftingLocation.coords)

        if distance < 50.0 then
            sleep = 0

            -- Draw marker (green for crafting)
            DrawMarker(1, Config.CraftingLocation.coords.x, Config.CraftingLocation.coords.y, Config.CraftingLocation.coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, 0, 255, 100, 150, false, true, 2, false, nil, nil, false)
            DrawMarker(28, Config.CraftingLocation.coords.x, Config.CraftingLocation.coords.y, Config.CraftingLocation.coords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 100, 150, false, true, 2, false, nil, nil, false)

            -- Draw 3D text
            if distance < 10.0 then
                Draw3DText(Config.CraftingLocation.coords + vector3(0, 0, 1.0), 'FABRICATION JOURNAUX', 1.5)

                if IsReporter() then
                    Draw3DText(Config.CraftingLocation.coords + vector3(0, 0, 0.7), '~g~[E]~w~ Fabriquer', 1.0)
                end
            end

            if distance < 2.0 then
                nearestCraftZone = true
            else
                nearestCraftZone = false
            end
        else
            nearestCraftZone = false
        end

        Wait(sleep)
    end
end)

-- Interaction thread
CreateThread(function()
    while true do
        local sleep = 500

        if nearestCraftZone and IsReporter() then
            sleep = 0
            if IsControlJustReleased(0, 38) then
                OpenCraftingMenu()
            end
        end

        Wait(sleep)
    end
end)

-- Open crafting menu
function OpenCraftingMenu()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    local options = {}

    for _, recipe in ipairs(Config.CraftingRecipes) do
        local requirementsText = ''
        for i, req in ipairs(recipe.requires) do
            requirementsText = requirementsText .. req.amount .. 'x ' .. _L(req.item)
            if i < #recipe.requires then
                requirementsText = requirementsText .. ', '
            end
        end

        table.insert(options, {
            title = recipe.label,
            description = _L('requires', requirementsText),
            icon = 'newspaper',
            onSelect = function()
                StartCrafting(recipe)
            end
        })
    end

    lib.registerContext({
        id = 'weazel_crafting',
        title = _L('weazel_news') .. ' - Fabrication',
        options = options
    })

    lib.showContext('weazel_crafting')
end

-- Start crafting with custom progress
function StartCrafting(recipe)
    local playerPed = PlayerPedId()

    -- Load animation
    RequestAnimDict(Config.Animations.crafting.dict)
    while not HasAnimDictLoaded(Config.Animations.crafting.dict) do
        Wait(10)
    end

    -- Show custom progress
    SendNUIMessage({
        type = 'showProgress',
        duration = recipe.duration,
        label = 'Fabrication en cours...'
    })

    -- Play animation
    TaskPlayAnim(playerPed, Config.Animations.crafting.dict, Config.Animations.crafting.anim, 8.0, -8.0, recipe.duration, Config.Animations.crafting.flag, 0, false, false, false)

    Wait(recipe.duration)

    -- Hide progress
    SendNUIMessage({
        type = 'hideProgress'
    })

    ClearPedTasks(playerPed)

    TriggerServerEvent('zweazelnews:server:craft', recipe.name)
end
