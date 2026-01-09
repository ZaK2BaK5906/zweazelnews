-- Harvest cooldown tracking
local harvestCooldowns = {}

-- Create harvest zones
CreateThread(function()
    for _, location in ipairs(Config.HarvestLocations) do
        -- Create ox_target zone
        exports.ox_target:addSphereZone({
            coords = location.coords,
            radius = 2.0,
            options = {
                {
                    name = 'harvest_' .. location.name,
                    icon = 'fa-solid fa-hand-paper',
                    label = location.label,
                    canInteract = function(entity, distance, coords, name, bone)
                        return IsReporter()
                    end,
                    onSelect = function()
                        StartHarvest(location)
                    end
                }
            }
        })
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
