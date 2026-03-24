-- Block unarmed punching unless aiming (RMB) AND a player/NPC is nearby

-- Enumerate nearby NPC peds using FindFirstPed / FindNextPed
local function GetNearbyPeds(playerPed, radius)
    local peds = {}
    local playerCoords = GetEntityCoords(playerPed)

    local handle, ped = FindFirstPed()
    if handle == -1 then
        return peds
    end

    local success = true
    repeat
        if DoesEntityExist(ped) and not IsPedAPlayer(ped) then
            local pos = GetEntityCoords(ped)
            if #(pos - playerCoords) <= radius then
                peds[#peds + 1] = ped
            end
        end
        success, ped = FindNextPed(handle)
    until not success

    EndFindPed(handle)
    return peds
end

-- Check for nearby peds/players within a radius
local function IsEntityNearby(playerPed)
    local playerCoords = GetEntityCoords(playerPed)

    -- Nearby NPCs
    local nearbyPeds = GetNearbyPeds(playerPed, 3.0)
    for _, ped in ipairs(nearbyPeds) do
        if DoesEntityExist(ped) and not IsPedAPlayer(ped) then
            return true
        end
    end

    -- Nearby players
    local players = GetActivePlayers()
    for i = 1, #players do
        local targetPed = GetPlayerPed(players[i])
        if targetPed ~= playerPed and DoesEntityExist(targetPed) then
            local targetCoords = GetEntityCoords(targetPed)
            if #(playerCoords - targetCoords) <= 3.0 then
                return true
            end
        end
    end

    return false
end

local entityNearby = false

-- Slow thread: check for nearby entities on an interval (performance-friendly)
CreateThread(function()
    while true do
        local playerPed = PlayerPedId()

        if DoesEntityExist(playerPed) then
            entityNearby = IsEntityNearby(playerPed)
        else
            entityNearby = false
        end

        Wait(300)
    end
end)

-- Fast thread: handle controls every frame for responsive input
CreateThread(function()
    while true do
        Wait(0)

        local playerPed = PlayerPedId()
        if not DoesEntityExist(playerPed) then goto continue end

        local weaponHash = GetSelectedPedWeapon(playerPed)

        -- Only affect unarmed punches
        if weaponHash == GetHashKey("WEAPON_UNARMED") then
            local isAiming = IsControlPressed(0, 25) -- Right mouse button / aim

            if isAiming and entityNearby then
                -- Allow punch controls ONLY when aiming at someone nearby
                EnableControlAction(0, 24, true)  -- Attack
                EnableControlAction(0, 257, true) -- Attack 2
                EnableControlAction(0, 140, true) -- Melee Light
                EnableControlAction(0, 141, true) -- Melee Heavy
                EnableControlAction(0, 142, true) -- Melee Alternate
            else
                -- Block unarmed punches in all other cases
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 257, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 142, true)
            end
        end

        ::continue::
    end
end)
