-- CONFIG
local toggleKey = 303 -- U key (https://docs.fivem.net/docs/game-references/controls/)
local engineStates = {} -- Stores engine state per vehicle

-- MAIN THREAD
CreateThread(function()
    while true do
        Wait(0)

        local ped = PlayerPedId()

        -- Check if player is in a vehicle AND is the driver
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)

            if GetPedInVehicleSeat(vehicle, -1) == ped then
                -- Key press detected
                if IsControlJustPressed(0, toggleKey) then
                    local engineOn = GetIsVehicleEngineRunning(vehicle)

                    -- Toggle engine
                    SetVehicleEngineOn(vehicle, not engineOn, false, true)

                    -- Save engine state
                    engineStates[VehToNet(vehicle)] = not engineOn
                end
            end
        end
    end
end)

-- SAVE ENGINE STATE WHEN EXITING VEHICLE
CreateThread(function()
    while true do
        Wait(1000)

        local ped = PlayerPedId()

        if not IsPedInAnyVehicle(ped, false) then
            -- Loop through stored vehicles
            for netId, state in pairs(engineStates) do
                local vehicle = NetToVeh(netId)

                if DoesEntityExist(vehicle) then
                    SetVehicleEngineOn(vehicle, state, false, true)
                end
            end
        end
    end
end)