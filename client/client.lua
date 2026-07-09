-- Greetings
-- If you're here, either something went wrong, or you want to edit your own 
-- If fix is what you want, Config.Debug should spark
-- If edit is the target, the code shall be granted
-- Good luck, and happy hacking in your journey


-- System variables, touched by code
local Markers = {}
local nearbyMarkers = {}
local playerJob = nil
local lastScanCoords = nil
local lastScanTime = 0
local lastJobUpdate = 0


-- Checks if a framework is loaded
if Framework then
    debug("Framework loaded: " .. Framework.Name)

else
    error("No framework was loaded. Check in the config.lua that the Config.Framework value is valid 'qb', 'esx', 'auto', or 'custom'.")
    return
end


-- Draws a marker
local function drawMarker(marker)
    local scale = marker.scale or 1

    DrawMarker(
        marker.texture or 1, -- Texture
        marker.pos_x, marker.pos_y, marker.pos_z, -- Position
        0.0, 0.0, 0.0, -- Direction
        0.0, 0.0, 0.0, -- Rotation
        scale, scale, scale, -- Scale
        marker.color_r or 255, marker.color_g or 255, marker.color_b or 255, marker.transparency, -- Color
        false, true, -- Bob up and down, Face camera
        2, false, nil, nil, false -- ??, rotate, textureDict, textureName, drawOnEnts
    )
end


-- Returns the distance configured in a marker
local function getMarkerMaxDistance(marker)
    if marker.distance and marker.distance >= 0 then
        return marker.distance + 0.0
    end

    return 0.0
end


-- Checks if a player can see a marker
local function isMarkerEligible(marker, playerCoords, job)
    -- distances
    local dx = playerCoords.x - marker.pos_x
    local dy = playerCoords.y - marker.pos_y
    local dz = playerCoords.z - marker.pos_z

    -- checks the distance to the marker (pythagoras)
    if (dx * dx + dy * dy + dz * dz) > marker.maxDistSq then return false end

    -- checks if the marker has a job specified and if the player has it
    local requiredJob = marker.job
    if requiredJob and requiredJob ~= '' then
        return job == requiredJob
    end

    -- if everything is fine, it should see it
    return true
end


-- Casts, normalizes and pre-calculates some values of the marker 
--  so it doesnt have to re-calculate them in loop
local function normalizeMarker(marker)
    -- casts possible ints to floats
    marker.pos_x = marker.pos_x + 0.0
    marker.pos_y = marker.pos_y + 0.0
    marker.pos_z = marker.pos_z + 0.0

    -- precalculates the squared distance (for faster pythagoras calculation)
    local maxDist = getMarkerMaxDistance(marker)
    marker.maxDistSq = maxDist * maxDist

    -- normalizes the size so its always positive (just in case)
    local size = marker.size
    marker.scale = (size and size > 0) and (size + 0.0) or 1
end


-- Reloads all the markers (only once per update)
local function setMarkers(markers)
    Markers = markers or {}

    for i = 1, #Markers do
        normalizeMarker(Markers[i])
    end

    nearbyMarkers = {}
    lastScanCoords = nil
    lastScanTime = 0
end


-- Checks markers that are available to the player (runs on loop)
local function rescanNearby(playerCoords, job)
    local nextNearby = {}
    local count = 0

    -- Checks each marker that exists
    for i = 1, #Markers do
        local marker = Markers[i]

        -- If player can see the marker, add it
        if isMarkerEligible(marker, playerCoords, job) then
            count = count + 1
            nextNearby[count] = marker
        end
    end

    nearbyMarkers = nextNearby
end


-- Commands and events
function openMenu()
    SendNUIMessage({operation = "load_language", params = { Language or {}}})
    SendNUIMessage({operation = "show"})
    SetNuiFocus(true, true)
end

function requestOpenMenu()
    TriggerServerEvent("omi_markers:server:requestOpenMenu")
end

function loadMarkers(markers)
    setMarkers(markers)
    SendNUIMessage({operation = "load_markers", params = { markers }})
end

RegisterNetEvent("omi_markers:client:openMenu")
AddEventHandler("omi_markers:client:openMenu", openMenu)

RegisterNetEvent("omi_markers:client:loadMarkers")
AddEventHandler("omi_markers:client:loadMarkers", loadMarkers)

RegisterNuiCallback("request_markers", function(_, cb)
    TriggerServerEvent("omi_markers:server:loadMarkers")
    if cb then cb('ok') end
end)

RegisterNuiCallback("save_marker", function(data, cb)
    TriggerServerEvent("omi_markers:server:saveMarker", data)
    if cb then cb('ok') end
end)

RegisterNuiCallback("update_marker", function(data, cb)
    TriggerServerEvent("omi_markers:server:updateMarker", data.id, data)
    if cb then cb('ok') end
end)

RegisterNuiCallback("delete_marker", function(data, cb)
    TriggerServerEvent("omi_markers:server:deleteMarker", data.id)
    if cb then cb('ok') end
end)

RegisterNuiCallback("close", function(_, cb)
    SetNuiFocus(false, false)
    if cb then cb('ok') end
end)

RegisterNuiCallback("get_player_coords", function(_, cb)
    local coords = GetEntityCoords(PlayerPedId())
    cb({ x = coords.x, y = coords.y, z = coords.z })
end)


-- Registers the command specified in the config
RegisterCommand(Config.MenuCommand, requestOpenMenu, false)


-- Loop that loads nearby markers
CreateThread(function()
    while true do
        -- If there are no markers, wait idle
        if #Markers == 0 then
            nearbyMarkers = {}
            Wait(Config.IdleWaitInterval)

        else
            local now = GetGameTimer()
            local playerCoords = GetEntityCoords(PlayerPedId())
            local moved = not lastScanCoords or #(playerCoords - lastScanCoords) >= Config.MoveThreshold

            -- Check if any of the two thesholds have been passed (optimization)
            if moved or (now - lastScanTime >= Config.ScanInterval) then
                -- re-scans job after some time (optimization)
                if now - lastJobUpdate >= Config.JobRefreshInterval then
                    playerJob = Framework.GetPlayerJob()
                    lastJobUpdate = now
                end

                -- reloads nearby markers
                rescanNearby(playerCoords, playerJob)
                lastScanCoords = playerCoords
                lastScanTime = now
            end

            -- If there is nearbyMarkers, wait shortly; otherwise, relax
            Wait(#nearbyMarkers > 0 and Config.ActiveWaitInterval or 500)
        end
    end
end)


-- Loop that draws every nearby marker
CreateThread(function()
    while true do
        local count = #nearbyMarkers

        -- if there are no markers nearby, then relax
        if count == 0 then
            Wait(500)

        -- If there are markers nearby, draw them
        else
            for i = 1, count do
                drawMarker(nearbyMarkers[i])
            end

            Wait(0)
        end
    end
end)


-- Once everything before is ready, requests the markers and update the lang
-- CreateThread(function()
    
-- end)

CreateThread(function ()
    TriggerServerEvent("omi_markers:server:loadMarkers")
    
    if not Language then
        error("Language could not be loaded, does it exist? Check if Config.Lang matches any name inside lang/ folder (without .lua extension)")
    end
end)
