-- Props state
local activeProp = nil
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
    activeProp = propConfig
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
    activeProp = nil
end

-- Toggle camera
RegisterNetEvent('zweazelnews:client:toggleCamera', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    if activeProp and activeProp == Config.Props.camera then
        RemoveProp()
        ShowNotification(_L('weazel_news'), _L('camera_away'), 'info')
        TriggerEvent('zweazelnews:client:disableCamera')
    else
        AttachProp(Config.Props.camera, Config.Animations.camera)
        ShowNotification(_L('weazel_news'), _L('camera_out'), 'success')
        TriggerEvent('zweazelnews:client:enableCamera')
    end
end)

-- Toggle microphone
RegisterNetEvent('zweazelnews:client:toggleMicrophone', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    if activeProp and activeProp == Config.Props.microphone then
        RemoveProp()
        ShowNotification(_L('weazel_news'), _L('microphone_away'), 'info')
    else
        AttachProp(Config.Props.microphone, Config.Animations.microphone)
        ShowNotification(_L('weazel_news'), _L('microphone_out'), 'success')
    end
end)

-- Toggle notepad
RegisterNetEvent('zweazelnews:client:toggleNotepad', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    if activeProp and activeProp == Config.Props.notepad then
        RemoveProp()
        ShowNotification(_L('weazel_news'), _L('notepad_away'), 'info')
    else
        AttachProp(Config.Props.notepad, Config.Animations.notepad)
        ShowNotification(_L('weazel_news'), _L('notepad_out'), 'success')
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
exports('GetActiveProp', function() return activeProp end)
