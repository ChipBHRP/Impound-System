local impoundedVehicles = {}

local function hasPermission(source)
    return IsPlayerAceAllowed(source, 'command.impound')
end

RegisterCommand('impound', function(source, args, rawCommand)
    if not hasPermission(source) then
        lib.notify(source, {
            title = 'Access Denied',
            description = 'You do not have permission to impound vehicles',
            type = 'error'
        })
        return
    end

    if #args < 2 then
        lib.notify(source, {
            title = 'Invalid Usage',
            description = 'Usage: /impound [plate] [time]',
            type = 'error'
        })
        return
    end

    local plate = string.upper(args[1])
    local time = tonumber(args[2])

    if not time then
        lib.notify(source, {
            title = 'Invalid Time',
            description = 'Time must be a number',
            type = 'error'
        })
        return
    end

    if time <= 0 or time > Config.MaxImpoundTime then
        lib.notify(source, {
            title = 'Invalid Time',
            description = 'Time must be between 1 and ' .. Config.MaxImpoundTime .. ' minutes',
            type = 'error'
        })
        return
    end

    impoundedVehicles[plate] = {
        endTime = os.time() + (time * 60),
        impoundedBy = GetPlayerName(source),
        time = time
    }

    local playerCoords = GetEntityCoords(GetPlayerPed(source))

    TriggerClientEvent('impound:despawnVehicle', -1, plate, playerCoords)

    TriggerClientEvent('impound:executeMe', source, plate)

    lib.notify(source, {
        title = 'Vehicle Impounded',
        description = 'Vehicle with plate ' .. plate .. ' impounded for ' .. time .. ' minutes',
        type = 'success'
    })

    print(('~y~[IMPOUND] %s impounded vehicle %s for %d minutes'):format(GetPlayerName(source), plate, time))
end, false)

RegisterNetEvent('impound:checkVehicle')
AddEventHandler('impound:checkVehicle', function(plate)
    local source = source
    plate = string.upper(plate)
    
    if impoundedVehicles[plate] then
        local currentTime = os.time()
        local endTime = impoundedVehicles[plate].endTime
        
        if currentTime < endTime then
            TriggerClientEvent('impound:vehicleStillImpounded', source, plate)
        else
            impoundedVehicles[plate] = nil
            TriggerClientEvent('impound:vehicleReleased', source, plate)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        local currentTime = os.time()
        
        for plate, data in pairs(impoundedVehicles) do
            if currentTime >= data.endTime then
                impoundedVehicles[plate] = nil
                print(('[IMPOUND] Vehicle %s has been released from impound'):format(plate))
            end
        end
    end
end)

lib.callback.register('impound:getStatus', function(source, plate)
    plate = string.upper(plate)
    
    if impoundedVehicles[plate] then
        local currentTime = os.time()
        local endTime = impoundedVehicles[plate].endTime
        
        if currentTime < endTime then
            local timeLeft = math.ceil((endTime - currentTime) / 60)
            return true, timeLeft
        else
            impoundedVehicles[plate] = nil
            return false, 0
        end
    end
    
    return false, 0
end)