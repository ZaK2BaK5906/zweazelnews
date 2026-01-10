-- 3D Progress Bar around player head
local isProgressActive = false
local progressDuration = 0
local progressStartTime = 0
local progressLabel = ''

-- Draw 3D text helper
function Draw3DText(coords, text, scale)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if onScreen then
        SetTextScale(scale or 0.35, scale or 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(true)
        AddTextComponentString(text)
        DrawText(x, y)
    end
end

-- Start 3D progress (GLOBAL)
_G.Start3DProgress = function(duration, label)
    isProgressActive = true
    progressDuration = duration
    progressStartTime = GetGameTimer()
    progressLabel = label or 'En cours...'
end

-- Stop 3D progress (GLOBAL)
_G.Stop3DProgress = function()
    isProgressActive = false
    progressDuration = 0
    progressStartTime = 0
    progressLabel = ''
end

-- Draw 3D progress bar around head
CreateThread(function()
    while true do
        local sleep = 100

        if isProgressActive then
            sleep = 0
            local playerPed = PlayerPedId()
            local headCoords = GetPedBoneCoords(playerPed, 31086, 0.0, 0.0, 0.0) -- Head bone
            
            local elapsed = GetGameTimer() - progressStartTime
            local progress = math.min(elapsed / progressDuration, 1.0)

            -- Draw circular progress around head
            local segments = 20
            local radius = 0.3
            
            for i = 1, segments do
                local angle1 = ((i - 1) / segments) * 2 * math.pi
                local angle2 = (i / segments) * 2 * math.pi
                
                -- Calculate positions
                local x1 = math.cos(angle1) * radius
                local y1 = math.sin(angle1) * radius
                local x2 = math.cos(angle2) * radius
                local y2 = math.sin(angle2) * radius
                
                -- Color based on progress
                local r, g, b, a = 50, 50, 50, 150
                if (i / segments) <= progress then
                    r, g, b, a = 185, 0, 0, 255 -- Red for completed
                end
                
                -- Draw line segment
                DrawLine(
                    headCoords.x + x1, headCoords.y + y1, headCoords.z + 0.3,
                    headCoords.x + x2, headCoords.y + y2, headCoords.z + 0.3,
                    r, g, b, a
                )
            end
            
            -- Draw text above
            Draw3DText(headCoords + vector3(0, 0, 0.5), progressLabel, 0.8)
            
            -- Auto stop when done
            if progress >= 1.0 then
                Stop3DProgress()
            end
        end

        Wait(sleep)
    end
end)

-- Export
exports('Start3DProgress', Start3DProgress)
exports('Stop3DProgress', Stop3DProgress)
