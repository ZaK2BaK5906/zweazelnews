-- Props state
local activePropId = nil
local propObject = nil
local isHoldingProp = false

-- Load prop model
function LoadPropModel(model)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(10)
    end
    return hash
end

-- Load animation
function LoadAnimation(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
end

-- Attach prop to player
function AttachProp(propConfig, animConfig)
    if isHoldingProp then
        RemoveProp()
        Wait(100)
    end

    local playerPed = PlayerPedId()

    -- Load model
    local propModel = LoadPropModel(propConfig.model)

    -- Create prop
    propObject = CreateObject(propModel, 0.0, 0.0, 0.0, true, true, false)

    -- Attach to bone
    AttachEntityToEntity(
        propObject,
        playerPed,
        GetPedBoneIndex(playerPed, propConfig.bone),
        propConfig.offset.x, propConfig.offset.y, propConfig.offset.z,
        propConfig.rotation.x, propConfig.rotation.y, propConfig.rotation.z,
        true, true, false, true, 1, true
    )

    -- Play animation if provided
    if animConfig then
        LoadAnimation(animConfig.dict)
        TaskPlayAnim(playerPed, animConfig.dict, animConfig.anim, 8.0, -8.0, -1, animConfig.flag, 0, false, false, false)
    end

    isHoldingProp = true
    activePropId = propConfig.id
end

-- Remove prop
function RemoveProp()
    if propObject then
        DeleteObject(propObject)
        propObject = nil
    end

    local playerPed = PlayerPedId()
    ClearPedTasks(playerPed)

    isHoldingProp = false
    activePropId = nil
end

-- Toggle camera
RegisterNetEvent('zweazelnews:client:toggleCamera', function()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    if activePropId == 'camera' then
        RemoveProp()
        ShowCustomNotification('Weazel News', 'Caméra rangée', 'info')
        TriggerEvent('zweazelnews:client:disableCamera')
    else
        AttachProp(Config.Props.camera, Config.Animations.camera)
        ShowCustomNotification('Weazel News', 'Caméra sortie', 'success')
        TriggerEvent('zweazelnews:client:enableCamera')
    end
end)

-- Toggle microphone
RegisterNetEvent('zweazelnews:client:toggleMicrophone', function()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    if activePropId == 'microphone' then
        RemoveProp()
        ShowCustomNotification('Weazel News', 'Microphone rangé', 'info')
    else
        AttachProp(Config.Props.microphone, Config.Animations.microphone)
        ShowCustomNotification('Weazel News', 'Microphone sorti', 'success')
    end
end)

-- Toggle notepad
RegisterNetEvent('zweazelnews:client:toggleNotepad', function()
    if not IsReporter() then
        ShowCustomNotification('Accès Refusé', 'Vous devez être reporter', 'error')
        return
    end

    if activePropId == 'notepad' then
        RemoveProp()
        ShowCustomNotification('Weazel News', 'Carnet rangé', 'info')
    else
        AttachProp(Config.Props.notepad, Config.Animations.notepad)
        ShowCustomNotification('Weazel News', 'Carnet sorti', 'success')
    end
end)

-- Cleanup on death or vehicle enter
CreateThread(function()
    while true do
        Wait(1000)
        if isHoldingProp then
            local playerPed = PlayerPedId()
            if IsEntityDead(playerPed) or IsPedInAnyVehicle(playerPed, false) then
                RemoveProp()
            end
        end
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        RemoveProp()
    end
end)

-- Export
exports('IsHoldingProp', function() return isHoldingProp end)
exports('GetActiveProp', function() return activePropId end)
