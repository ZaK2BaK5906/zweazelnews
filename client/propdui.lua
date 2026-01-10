-- DUI/Particles around props
local propParticles = {
    camera = {
        dict = 'scr_rcbarry1',
        name = 'scr_alien_disintegrate',
        scale = 0.5,
        color = {r = 255, g = 0, b = 0}
    },
    microphone = {
        dict = 'scr_rcbarry1',
        name = 'scr_alien_teleport',
        scale = 0.3,
        color = {r = 0, g = 255, b = 100}
    },
    notepad = {
        dict = 'scr_rcbarry1',
        name = 'scr_alien_impact_burst',
        scale = 0.2,
        color = {r = 255, g = 255, b = 0}
    }
}

-- Load particle dictionary
function LoadParticleDict(dict)
    if not HasNamedPtfxAssetLoaded(dict) then
        RequestNamedPtfxAsset(dict)
        while not HasNamedPtfxAssetLoaded(dict) do
            Wait(10)
        end
    end
end

-- Draw DUI around prop
function DrawPropDUI(propType, propObject)
    if not propParticles[propType] then return end
    
    local particleData = propParticles[propType]
    
    -- Load particle dict
    LoadParticleDict(particleData.dict)
    
    -- Get prop coords
    local propCoords = GetEntityCoords(propObject)
    
    -- Draw light around prop
    DrawSpotLight(
        propCoords.x, propCoords.y, propCoords.z,
        0.0, 0.0, -1.0,
        particleData.color.r, particleData.color.g, particleData.color.b,
        10.0, -- Distance
        5.0, -- Brightness
        1.0, -- Hardness
        3.0, -- Radius
        1.0  -- Falloff
    )
    
    -- Draw subtle glow
    local alpha = math.floor(math.abs(math.sin(GetGameTimer() / 500.0)) * 100) + 50
    DrawMarker(
        28, -- Halo marker
        propCoords.x, propCoords.y, propCoords.z,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        0.1, 0.1, 0.1,
        particleData.color.r, particleData.color.g, particleData.color.b, alpha,
        false, false, 2, false, nil, nil, false
    )
end

-- Export
exports('DrawPropDUI', DrawPropDUI)
