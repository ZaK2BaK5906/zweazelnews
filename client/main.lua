-- Local variables
local PlayerData = {}
local isReporter = false
local harvestBlips = {}
local craftingBlip = nil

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

    -- Create blips (office blip always visible, job blips only for reporters)
    CreateOfficeBlip()
    if isReporter then
        CreateJobBlips()
    end
end)

-- Update job on job change
RegisterNetEvent('esx:setJob', function(job)
    PlayerData.job = job
    local wasReporter = isReporter
    isReporter = job.name == Config.JobName

    -- Add or remove job blips based on job change
    if isReporter and not wasReporter then
        -- Player became reporter, add job blips
        CreateJobBlips()
        if Config.Performance.enableDebug then
            print('^2[Weazel News]^7 Job blips added for reporter')
        end
    elseif not isReporter and wasReporter then
        -- Player is no longer reporter, remove job blips
        RemoveJobBlips()
        if Config.Performance.enableDebug then
            print('^3[Weazel News]^7 Job blips removed (no longer reporter)')
        end
    end

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Job updated:', job.name)
    end
end)

-- Helper function to check if player is reporter
function IsReporter()
    return isReporter
end

-- Create office blip (visible to everyone)
function CreateOfficeBlip()
    if Config.WeazelOffice and Config.WeazelOffice.blip and Config.WeazelOffice.blip.enabled then
        local blip = AddBlipForCoord(Config.WeazelOffice.coords.x, Config.WeazelOffice.coords.y, Config.WeazelOffice.coords.z)
        SetBlipSprite(blip, Config.WeazelOffice.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.WeazelOffice.blip.scale)
        SetBlipColour(blip, Config.WeazelOffice.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(Config.WeazelOffice.blip.label)
        EndTextCommandSetBlipName(blip)

        if Config.Performance.enableDebug then
            print('^2[Weazel News]^7 Office blip created (visible to all)')
        end
    end
end

-- Create job blips (only for reporters)
function CreateJobBlips()
    -- Remove existing job blips first
    RemoveJobBlips()

    -- Harvest blips
    for i, location in ipairs(Config.HarvestLocations) do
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

            harvestBlips[i] = blip
        end
    end

    -- Crafting blip
    if Config.CraftingLocation.blip and Config.CraftingLocation.blip.enabled then
        craftingBlip = AddBlipForCoord(Config.CraftingLocation.coords.x, Config.CraftingLocation.coords.y, Config.CraftingLocation.coords.z)
        SetBlipSprite(craftingBlip, Config.CraftingLocation.blip.sprite)
        SetBlipDisplay(craftingBlip, 4)
        SetBlipScale(craftingBlip, Config.CraftingLocation.blip.scale)
        SetBlipColour(craftingBlip, Config.CraftingLocation.blip.color)
        SetBlipAsShortRange(craftingBlip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(Config.CraftingLocation.blip.label)
        EndTextCommandSetBlipName(craftingBlip)
    end

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Job blips created (reporter only)')
    end
end

-- Remove job blips
function RemoveJobBlips()
    -- Remove harvest blips
    for _, blip in pairs(harvestBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    harvestBlips = {}

    -- Remove crafting blip
    if craftingBlip and DoesBlipExist(craftingBlip) then
        RemoveBlip(craftingBlip)
        craftingBlip = nil
    end

    if Config.Performance.enableDebug then
        print('^3[Weazel News]^7 Job blips removed')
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
