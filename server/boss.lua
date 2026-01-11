-- Boss Management System (Server)

-- Get all employees
ESX.RegisterServerCallback('zweazelnews:server:getEmployees', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer or xPlayer.job.name ~= Config.JobName or xPlayer.job.grade < Config.BossGrade then
        cb({})
        return
    end

    MySQL.Async.fetchAll('SELECT identifier, firstname, lastname, job_grade FROM users WHERE job = @job', {
        ['@job'] = Config.JobName
    }, function(result)
        local employees = {}

        for _, employee in ipairs(result) do
            table.insert(employees, {
                identifier = employee.identifier,
                firstname = employee.firstname,
                lastname = employee.lastname,
                grade = employee.job_grade,
                gradeName = GetGradeName(employee.job_grade)
            })
        end

        cb(employees)
    end)
end)

-- Fire employee
RegisterNetEvent('zweazelnews:server:fireEmployee', function(targetIdentifier)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer or xPlayer.job.name ~= Config.JobName or xPlayer.job.grade < Config.BossGrade then
        return
    end

    MySQL.Async.execute('UPDATE users SET job = @job, job_grade = @grade WHERE identifier = @identifier', {
        ['@job'] = 'unemployed',
        ['@grade'] = 0,
        ['@identifier'] = targetIdentifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            -- Update player if online
            local xTarget = ESX.GetPlayerFromIdentifier(targetIdentifier)
            if xTarget then
                xTarget.setJob('unemployed', 0)
                SendCustomNotification(xTarget.source, 'Weazel News', 'Vous avez été licencié', 'error')
            end

            SendCustomNotification(source, 'Gestion', 'Employé licencié avec succès', 'success')

            if Config.Performance.enableDebug then
                print('^3[Weazel News]^7 Employee fired:', targetIdentifier)
            end
        end
    end)
end)

-- Set employee grade
RegisterNetEvent('zweazelnews:server:setGrade', function(targetIdentifier, newGrade)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer or xPlayer.job.name ~= Config.JobName or xPlayer.job.grade < Config.BossGrade then
        return
    end

    -- Prevent setting grade higher than boss
    if newGrade >= Config.BossGrade then
        SendCustomNotification(source, 'Erreur', 'Grade invalide', 'error')
        return
    end

    -- Prevent setting grade below 0
    if newGrade < 0 then
        SendCustomNotification(source, 'Erreur', 'Grade invalide', 'error')
        return
    end

    MySQL.Async.execute('UPDATE users SET job_grade = @grade WHERE identifier = @identifier AND job = @job', {
        ['@grade'] = newGrade,
        ['@identifier'] = targetIdentifier,
        ['@job'] = Config.JobName
    }, function(rowsChanged)
        if rowsChanged > 0 then
            -- Update player if online
            local xTarget = ESX.GetPlayerFromIdentifier(targetIdentifier)
            if xTarget then
                xTarget.setJob(Config.JobName, newGrade)
                SendCustomNotification(xTarget.source, 'Weazel News', 'Votre grade a été modifié: ' .. GetGradeName(newGrade), 'info')
            end

            SendCustomNotification(source, 'Gestion', 'Grade modifié avec succès', 'success')

            if Config.Performance.enableDebug then
                print('^2[Weazel News]^7 Grade updated:', targetIdentifier, 'to grade', newGrade)
            end
        end
    end)
end)

-- Helper function to get grade name
function GetGradeName(grade)
    local grades = {
        [0] = 'Stagiaire',
        [1] = 'Reporter Junior',
        [2] = 'Reporter',
        [3] = 'Reporter Senior',
        [4] = 'Rédacteur en Chef'
    }

    return grades[grade] or 'Grade ' .. grade
end
