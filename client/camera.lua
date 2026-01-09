-- Camera state
local cameraActive = false
local cameraScaleform = nil
local duiObject = nil
local duiTexture = nil

-- Initialize scaleform for camera overlay
function InitializeCameraScaleform()
    cameraScaleform = RequestScaleformMovie('breaking_news')
    while not HasScaleformMovieLoaded(cameraScaleform) do
        Wait(0)
    end
    return cameraScaleform
end

-- Enable camera mode
RegisterNetEvent('zweazelnews:client:enableCamera', function()
    if cameraActive then return end

    cameraActive = true

    -- Initialize scaleform
    if not cameraScaleform then
        cameraScaleform = InitializeCameraScaleform()
    end

    -- Send NUI message to show overlay
    SendNUIMessage({
        type = 'showCamera',
        enabled = true
    })

    -- Start camera thread
    CreateThread(CameraThread)

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Camera enabled')
    end
end)

-- Disable camera mode
RegisterNetEvent('zweazelnews:client:disableCamera', function()
    if not cameraActive then return end

    cameraActive = false

    -- Hide NUI overlay
    SendNUIMessage({
        type = 'showCamera',
        enabled = false
    })

    if Config.Performance.enableDebug then
        print('^2[Weazel News]^7 Camera disabled')
    end
end)

-- Camera rendering thread
function CameraThread()
    while cameraActive do
        Wait(0)

        -- Draw scaleform (breaking news banner)
        if cameraScaleform then
            DrawScaleformMovieFullscreen(cameraScaleform, 255, 255, 255, 255, 0)
        end

        -- Optional: Add recording indicator
        SetTextFont(4)
        SetTextProportional(1)
        SetTextScale(0.5, 0.5)
        SetTextColour(255, 0, 0, 255)
        SetTextDropShadow(0, 0, 0, 0, 255)
        SetTextEdge(1, 0, 0, 0, 255)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry('STRING')
        AddTextComponentString(_L('camera_recording'))
        DrawText(0.015, 0.01)

        -- Draw a small red dot
        DrawRect(0.008, 0.021, 0.008, 0.015, 255, 0, 0, 255)
    end
end

-- Create DUI elements around player head
local headDuiObjects = {}

function CreateHeadDUI()
    if not cameraActive then return end

    local playerPed = PlayerPedId()
    local headBone = GetPedBoneIndex(playerPed, 31086) -- Head bone

    -- Create multiple DUI planes around head (halo effect)
    for i = 1, 4 do
        local angle = (i - 1) * 90 -- 0, 90, 180, 270 degrees

        -- Create DUI
        local dui = CreateDui('https://i.imgur.com/YourOverlayImage.png', 256, 256)
        local duiHandle = GetDuiHandle(dui)

        -- Create runtime texture
        local txd = CreateRuntimeTxd('weazelDui' .. i)
        local txt = CreateRuntimeTextureFromDuiHandle(txd, 'weazelTex' .. i, duiHandle)

        -- This is a simplified example - actual implementation would require
        -- creating a 3D plane object and attaching it to the head bone
        -- with proper rotation based on the angle

        table.insert(headDuiObjects, {
            dui = dui,
            txd = txd,
            txt = txt,
            angle = angle
        })
    end
end

function RemoveHeadDUI()
    for _, duiObj in ipairs(headDuiObjects) do
        if duiObj.dui then
            DestroyDui(duiObj.dui)
        end
    end
    headDuiObjects = {}
end

-- Toggle interview mode (shows DUI elements around head)
local interviewMode = false

RegisterNetEvent('zweazelnews:client:toggleInterviewMode', function()
    if not IsReporter() then
        ShowNotification(_L('weazel_news'), _L('access_denied'), 'error')
        return
    end

    interviewMode = not interviewMode

    if interviewMode then
        ShowNotification(_L('weazel_news'), _L('interview_mode_on'), 'success')
        CreateHeadDUI()
    else
        ShowNotification(_L('weazel_news'), _L('interview_mode_off'), 'info')
        RemoveHeadDUI()
    end
end)

-- Cleanup
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        cameraActive = false
        RemoveHeadDUI()

        if cameraScaleform then
            SetScaleformMovieAsNoLongerNeeded(cameraScaleform)
        end
    end
end)
