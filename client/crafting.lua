-- Create crafting zone
CreateThread(function()
    exports.ox_target:addSphereZone({
        coords = Config.CraftingLocation.coords,
        radius = 2.0,
        options = {
            {
                name = 'craft_newspaper',
                icon = 'fa-solid fa-newspaper',
                label = _L('craft_newspaper'),
                canInteract = function(entity, distance, coords, name, bone)
                    return IsReporter()
                end,
                onSelect = function()
                    OpenCraftingMenu()
                end
            }
        }
    })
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
