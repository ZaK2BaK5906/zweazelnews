-- Boss Management System
local isTabletOpen = false

-- Check if player is boss
function IsBoss()
    if not IsReporter() then return false end

    local PlayerData = ESX.GetPlayerData()
    return PlayerData.job.grade >= Config.BossGrade
end

-- Open boss tablet
RegisterNetEvent('zweazelnews:client:openBossTablet', function()
    if not IsBoss() then
        ShowCustomNotification('Accès Refusé', 'Réservé au patron', 'error')
        return
    end

    if isTabletOpen then return end

    -- Request employee list from server
    ESX.TriggerServerCallback('zweazelnews:server:getEmployees', function(employees)
        isTabletOpen = true
        SetNuiFocus(true, true)

        SendNUIMessage({
            type = 'openBossTablet',
            employees = employees
        })
    end)
end)

-- Close boss tablet
RegisterNUICallback('closeBossTablet', function(data, cb)
    isTabletOpen = false
    SetNuiFocus(false, false)

    SendNUIMessage({
        type = 'closeBossTablet'
    })

    cb('ok')
end)

-- Fire employee
RegisterNUICallback('fireEmployee', function(data, cb)
    if not IsBoss() then
        cb('error')
        return
    end

    TriggerServerEvent('zweazelnews:server:fireEmployee', data.identifier)

    -- Refresh employee list
    Wait(500)
    TriggerEvent('zweazelnews:client:openBossTablet')

    cb('ok')
end)

-- Promote employee
RegisterNUICallback('promoteEmployee', function(data, cb)
    if not IsBoss() then
        cb('error')
        return
    end

    TriggerServerEvent('zweazelnews:server:setGrade', data.identifier, data.grade + 1)

    -- Refresh employee list
    Wait(500)
    TriggerEvent('zweazelnews:client:openBossTablet')

    cb('ok')
end)

-- Demote employee
RegisterNUICallback('demoteEmployee', function(data, cb)
    if not IsBoss() then
        cb('error')
        return
    end

    TriggerServerEvent('zweazelnews:server:setGrade', data.identifier, data.grade - 1)

    -- Refresh employee list
    Wait(500)
    TriggerEvent('zweazelnews:client:openBossTablet')

    cb('ok')
end)

-- Export
exports('IsBoss', IsBoss)
