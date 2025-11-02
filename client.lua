local impoundedPlates = {}
local monitoredVehicles = {}

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/impound', 'Impound a vehicle by license plate', {
        { name = 'plate', help = 'Vehicle license plate' },
        { name = 'time', help = 'Impound time in minutes (max 30)' }
    })
end)

CreateThread(function()
    while true do
        Wait(Config.CheckInterval)
        
        for plate, _ in pairs(impoundedPlates) do
            local vehicles = GetGamePool('CVehicle')
            
            for _, vehicle in ipairs(vehicles) do
                if DoesEntityExist(vehicle) then
                    local vehPlate = string.upper(GetVehicleNumberPlateText(vehicle))
                    
                    if vehPlate == plate then
                        SetEntityAsMissionEntity(vehicle, true, true)
                        DeleteVehicle(vehicle)
                        
                        lib.notify({
                            title = 'Vehicle Impounded',
                            description = 'This vehicle is currently impounded',
                            type = 'error'
                        })
                    end
                end
            end
        end
    end
end)

RegisterNetEvent('impound:despawnVehicle')
AddEventHandler('impound:despawnVehicle', function(plate, impoundCoords)
    plate = string.upper(plate)
    impoundedPlates[plate] = true
    
    if impoundCoords then
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - impoundCoords)
        
        if distance <= Config.SoundRadius then
            PlaySoundFrontend(-1, Config.ImpoundSound, Config.ImpoundSoundSet, true)
        end
    end
    
    local vehicles = GetGamePool('CVehicle')
    
    for _, vehicle in ipairs(vehicles) do
        if DoesEntityExist(vehicle) then
            local vehPlate = string.upper(GetVehicleNumberPlateText(vehicle))
            
            if vehPlate == plate then
                SetEntityAsMissionEntity(vehicle, true, true)
                DeleteVehicle(vehicle)
            end
        end
    end
    
    lib.notify({
        title = 'Vehicle Impounded',
        description = 'Vehicle with plate ' .. plate .. ' has been impounded',
        type = 'info'
    })
end)

RegisterNetEvent('impound:executeMe')
AddEventHandler('impound:executeMe', function(plate)
    ExecuteCommand('me Impounds vehicle with plate ' .. plate)
end)

RegisterNetEvent('impound:vehicleStillImpounded')
AddEventHandler('impound:vehicleStillImpounded', function(plate)
    plate = string.upper(plate)
    impoundedPlates[plate] = true
end)

RegisterNetEvent('impound:vehicleReleased')
AddEventHandler('impound:vehicleReleased', function(plate)
    plate = string.upper(plate)
    impoundedPlates[plate] = nil
    
    lib.notify({
        title = 'Vehicle Released',
        description = 'Vehicle with plate ' .. plate .. ' has been released from impound',
        type = 'success'
    })
end)

CreateThread(function()
    while true do
        Wait(0)
        
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsTryingToEnter(ped)
        
        if vehicle ~= 0 and DoesEntityExist(vehicle) then
            local plate = string.upper(GetVehicleNumberPlateText(vehicle))
            
            if impoundedPlates[plate] then
                ClearPedTasksImmediately(ped)
                SetEntityAsMissionEntity(vehicle, true, true)
                DeleteVehicle(vehicle)
                
                lib.notify({
                    title = 'Vehicle Impounded',
                    description = 'This vehicle is currently impounded',
                    type = 'error'
                })
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(30000)
        
        for plate, _ in pairs(impoundedPlates) do
            TriggerServerEvent('impound:checkVehicle', plate)
        end
    end
end)