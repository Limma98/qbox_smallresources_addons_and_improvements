local inMenuMode = false
local playerProps = {}

-- Pre-load assets on resource start to avoid hitches
Citizen.CreateThread(function()
    LoadAnim("amb@code_human_wander_texting_fat@male@base")
    LoadProp("ch_prop_ch_phone_ing_01a")
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 1000  -- Long sleep when idle
        
        if IsPauseMenuActive() then
            if not inMenuMode then
                PlayAnimationWithProp()
                inMenuMode = true
            end
            sleep = 500  -- Shorter check while animating
        else
            if inMenuMode then
                ClearPedTasks(PlayerPedId())
                DestroyAllProps()
                inMenuMode = false
            end
        end
        
        Wait(sleep)
    end
end)

function PlayAnimationWithProp()
    local player = PlayerPedId()
    if IsPedInAnyVehicle(player) then return end

    local animDict = "amb@code_human_wander_texting_fat@male@base"
    local anim = "static"
    local propName = "ch_prop_ch_phone_ing_01a"

    -- Loads are now instant after pre-load
    LoadAnim(animDict)
    LoadProp(propName)

    local propBone = 28422
    AddPropToPlayer(propName, propBone, 0.0, -0.02, 0.0, 0.0, 0.0, 0.0)
    TaskPlayAnim(player, animDict, anim, 2.0, 8.0, -1, 53, 0, false, false, false)
end

function LoadAnim(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do 
            Wait(10) 
        end
    end
end

function LoadProp(model)
    local modelHash = GetHashKey(model)
    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do 
            Wait(10) 
        end
    end
end

function AddPropToPlayer(prop, bone, off1, off2, off3, rot1, rot2, rot3)
    local player = PlayerPedId()
    local x, y, z = table.unpack(GetEntityCoords(player))

    local propEntity = CreateObject(GetHashKey(prop), x, y, z + 0.2, true, true, true)
    AttachEntityToEntity(propEntity, player, GetPedBoneIndex(player, bone), off1, off2, off3, rot1, rot2, rot3, true, true, false, true, 1, true)

    table.insert(playerProps, propEntity)
    SetModelAsNoLongerNeeded(GetHashKey(prop))
end

function DestroyAllProps()
    for _, prop in pairs(playerProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
    playerProps = {}
end


-- local inMenuMode = false
-- local isAnimating = false
-- local playerProps = {}

-- Citizen.CreateThread(function()
--     while true do
--         local waitTime = 500 -- Default wait time

--         if IsPauseMenuActive() then
--             if not inMenuMode then
--                 PlayAnimationWithProp("amb@code_human_wander_texting_fat@male@base", "static", "ch_prop_ch_phone_ing_01a")
--                 inMenuMode = true
--             end
--         else
--             if isAnimating then
--                 ClearPedTasks(PlayerPedId())
--                 isAnimating = false
--                 DestroyAllProps()
--             end
--             inMenuMode = false
--         end

--         Wait(waitTime)
--     end
-- end)

-- function PlayAnimationWithProp(animDict, anim, propName)
--     if IsPedInAnyVehicle(PlayerPedId()) then return end

--     local player = PlayerPedId()
--     LoadAnim(animDict)
--     LoadProp(propName)

--     local propBone = 28422
--     AddPropToPlayer(propName, propBone, 0.0, -0.02, 0.0, 0.0, 0.0, 0.0)
--     TaskPlayAnim(player, animDict, anim, 2.0, 8.0, -1, 53, 0, false, false, false)

--     isAnimating = true
-- end

-- function LoadAnim(dict)
--     if not HasAnimDictLoaded(dict) then
--         RequestAnimDict(dict)
--         while not HasAnimDictLoaded(dict) do Wait(10) end
--     end
-- end

-- function LoadProp(model)
--     if not HasModelLoaded(GetHashKey(model)) then
--         RequestModel(GetHashKey(model))
--         while not HasModelLoaded(GetHashKey(model)) do Wait(10) end
--     end
-- end

-- function AddPropToPlayer(prop, bone, off1, off2, off3, rot1, rot2, rot3)
--     local player = PlayerPedId()
--     local x, y, z = table.unpack(GetEntityCoords(player))

--     local propEntity = CreateObject(GetHashKey(prop), x, y, z + 0.2, true, true, true)
--     AttachEntityToEntity(propEntity, player, GetPedBoneIndex(player, bone), off1, off2, off3, rot1, rot2, rot3, true, true, false, true, 1, true)

--     table.insert(playerProps, propEntity)
--     SetModelAsNoLongerNeeded(prop)
-- end

-- function DestroyAllProps()
--     for _, prop in pairs(playerProps) do
--         if DoesEntityExist(prop) then
--             DeleteEntity(prop)
--         end
--     end
--     playerProps = {}
-- end
