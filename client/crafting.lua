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
            DrawMarker(
                1, -- Type (cylinder)
                Config.CraftingLocation.coords.x,
                Config.CraftingLocation.coords.y,
                Config.CraftingLocation.coords.z - 1.0,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                1.5, 1.5, 1.0,
                0, 255, 100, 150,
                false, true, 2, false, nil, nil, false
            )

            -- Draw circle marker above
            DrawMarker(
                28, -- Type (circle)
                Config.CraftingLocation.coords.x,
                Config.CraftingLocation.coords.y,
                Config.CraftingLocation.coords.z + 1.0,
                0.0, 0.0, 0.0,
                0.0, 180.0, 0.0,
                0.5, 0.5, 0.5,
                0, 255, 100, 150,
                false, true, 2, false, nil, nil, false
            )

            -- Draw 3D text
            if distance < 10.0 then
                Draw3DText(Config.CraftingLocation.coords + vector3(0, 0, 1.0), 'FABRICATION JOURNAUX', 1.5)

                if IsReporter() then
                    Draw3DText(Config.CraftingLocation.coords + vector3(0, 0, 0.7), '~g~[E]~w~ Fabriquer', 1.0)
                end
            end

            -- Check if in range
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

        if nearestCraftZone then
            sleep = 0

            -- Show help text
            if IsReporter() then
                lib.showTextUI('[E] Fabriquer des journaux', {
                    position = "right-center",
                    icon = 'newspaper',
                    style = {
                        borderRadius = 5,
                        backgroundColor = '#1a1a1a',
                        color = 'white'
                    }
                })

                if IsControlJustReleased(0, 38) then -- E key
                    OpenCraftingMenu()
                    lib.hideTextUI()
                end
            end
        else
            lib.hideTextUI()
        end

        Wait(sleep)
    end
end)

-- Open crafting menu
function OpenCraftingMenu()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    local options = {}

    for _, recipe in ipairs(Config.CraftingRecipes) do
        -- Build requirements string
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

-- Start crafting
function StartCrafting(recipe)
    -- Start progress bar
    if lib.progressBar({
        duration = recipe.duration,
        label = _L('crafting'),
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = Config.Animations.crafting.dict,
            clip = Config.Animations.crafting.anim,
            flag = Config.Animations.crafting.flag
        }
    }) then
        -- Success
        TriggerServerEvent('zweazelnews:server:craft', recipe.name)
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
