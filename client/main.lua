-- Local variables
local PlayerData = {}
local isReporter = false

-- Initialize locales
function _L(key, ...)
    if Locales[Config.Locale] and Locales[Config.Locale][key] then
        return string.format(Locales[Config.Locale][key], ...)
    end
    return key
end

-- Initialize
CreateThread(function()
    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Client started')
    end

    -- Wait for player data
    while not ESX.IsPlayerLoaded() do
        Wait(100)
    end

    PlayerData = ESX.GetPlayerData()
    isReporter = PlayerData.job.name == Config.JobName

    -- Create blips
    CreateBlips()
end)

-- Update job on job change
RegisterNetEvent('esx:setJob', function(job)
    PlayerData.job = job
    isReporter = job.name == Config.JobName

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Job updated:', job.name)
    end
end)

-- Helper function to check if player is reporter
function IsReporter()
    return isReporter
end

-- Create blips
function CreateBlips()
    -- Harvest blips
    for _, location in ipairs(Config.HarvestLocations) do
        if location.blip and location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, location.blip.scale)
            SetBlipColour(blip, location.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(location.blip.label)
            EndTextCommandSetBlipName(blip)
        end
    end

    -- Crafting blip
    if Config.CraftingLocation.blip and Config.CraftingLocation.blip.enabled then
        local blip = AddBlipForCoord(Config.CraftingLocation.coords.x, Config.CraftingLocation.coords.y, Config.CraftingLocation.coords.z)
        SetBlipSprite(blip, Config.CraftingLocation.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.CraftingLocation.blip.scale)
        SetBlipColour(blip, Config.CraftingLocation.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(Config.CraftingLocation.blip.label)
        EndTextCommandSetBlipName(blip)
    end
end

-- Notification helper
function ShowNotification(title, description, type)
    lib.notify({
        title = title,
        description = description,
        type = type or 'info',
        position = Config.NotificationPosition,
        duration = Config.NotificationDuration
    })
end

-- Export functions
exports('IsReporter', IsReporter)
exports('ShowNotification', ShowNotification)

-- Custom notification system (no ox_lib)
function ShowCustomNotification(title, message, type)
    SendNUIMessage({
        type = 'showNotification',
        title = title,
        message = message,
        notifType = type or 'info'
    })
    
    -- Sound
    PlaySoundFrontend(-1, 'DELETE', 'HUD_DEATHMATCH_SOUNDSET', true)
end

-- Export
exports('ShowCustomNotification', ShowCustomNotification)

-- Receive server notifications
RegisterNetEvent('zweazelnews:client:showNotification', function(title, message, type)
    ShowCustomNotification(title, message, type)
end)
