local config = require 'qbx_handsup.config'
local handsup = false
local kneeling = false

local function EnsureDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Wait(100)
        end
    end
end

local function PlayAnimation(dict, anim, flag)
    EnsureDict(dict)
    TaskPlayAnim(PlayerPedId(), dict, anim, 8.0, 8.0, -1, flag, 0, false, false, false)
end


local function ToggleHands()
    local playerPed = PlayerPedId()
    if not Config.EnableInVehicles and IsPedInAnyVehicle(playerPed, false) then return end

    -- Ensure player is not entering any vehicle or reloading
    if GetVehiclePedIsEntering(playerPed) == 0 and not IsPedReloading(playerPed) then
        kneeling = false
        handsup = not handsup
    end
end


local function ToggleKneel()
    if Config.SurrenderNeedsHandsUp and handsup == false then return end
    local playerPed = PlayerPedId()

    -- Ensure player is not in any vehicle or reloading
    if not IsPedInAnyVehicle(playerPed, true) and not IsPedReloading(playerPed) then
        handsup = false
        kneeling = not kneeling
    end
end


local function BlockActions(ped, status)
    DisablePlayerFiring(ped, status)
    DisableControlAction(0, 24, status)  -- Attacking
    DisableControlAction(0, 25, status)  -- Aiming
    DisableControlAction(0, 140, status) -- Melee Attack 1
    DisableControlAction(0, 141, status) -- Melee Attack 2
    DisableControlAction(0, 142, status) -- Melee Attack 3
    DisableControlAction(0, 37, status)  -- Weapon Wheel
    DisableControlAction(0, 45, status)  -- Reloading
    --ADD HERE OTHER ACTIONS YOU WANT TO BLOCK--
end

RegisterKeyMapping('handsup', Config.HandsupSetting, 'keyboard', Config.HandsupKeybind)
RegisterCommand('handsup', function() ToggleHands() end)

if Config.EnableSurrender then
    RegisterKeyMapping('surrender', Config.SurrenderSetting, 'keyboard', Config.SurrenderKeybind)
    RegisterCommand('surrender', function() ToggleKneel() end)
end


-- Main Thread --
CreateThread(function()
    while true do
        local dynDelay = 25 -- fixed: was a global leak

        local playerPed = PlayerPedId()

        -- Ragdoll Fixing (lower hands if player goes into ragdoll)
        if IsPedRagdoll(playerPed) or GetEntityHealth(playerPed) <= 0 then
            handsup = false
            kneeling = false
        end

        if handsup then
            dynDelay = 0
            BlockActions(playerPed, true)

            -- if vehicles are disabled, disable entering when hands are up
            if not Config.EnableInVehicles then DisableControlAction(0, 23, true) end

            -- if player is in a vehicle with hands up, disable steering
            if IsPedInAnyVehicle(playerPed, false) then DisableControlAction(0, 59, true) end

            if not IsEntityPlayingAnim(playerPed, Config.HandsupDict, Config.HandsupAnim, 3) then
                PlayAnimation(Config.HandsupDict, Config.HandsupAnim, 50)
            end
        else
            if IsEntityPlayingAnim(playerPed, Config.HandsupDict, Config.HandsupAnim, 3) then
                BlockActions(playerPed, false)
                ClearPedTasks(playerPed)
            end
        end

        if kneeling then
            if not IsEntityPlayingAnim(playerPed, Config.SurrenderDict, Config.SurrenderAnim, 3) then
                PlayAnimation(Config.SurrenderDict, Config.SurrenderAnim, 0)
            end
        else
            if IsEntityPlayingAnim(playerPed, Config.SurrenderDict, Config.SurrenderAnim, 3) then
                ClearPedTasks(playerPed)
            end
        end

        Wait(dynDelay)
    end
end)


-- Exports --
exports('toggleHands', function()
    ToggleHands()
end)

exports('toggleKneel', function()
    ToggleKneel()
end)

exports('checkHands', function()
    return handsup
end)

exports('checkKneel', function()
    return kneeling
end)
