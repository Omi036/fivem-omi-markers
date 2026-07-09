-- Gathers all the markers loaded in the database 
local function fetchMarkers()
    return DB.GetMarkers();
end


-- Updates the markers to all clients
local function syncMarkersToAll()
    TriggerClientEvent("omi_markers:client:loadMarkers", -1, fetchMarkers())
end


-- Updates the markers to a client
local function syncMarkersToSource()
    local src = source
    TriggerClientEvent("omi_markers:client:loadMarkers", src, fetchMarkers())
end


-- Stores a marker in the database
function saveMarker(data)
    local src = source
    if not playerIsAllowed(src) then return end

    DB.InsertMarker(data)

    -- Once the marker is created, re-updates every client
    syncMarkersToAll()
end


-- Updates a marker from the database
function updateMarker(id, data)
    local src = source
    if not playerIsAllowed(src) then return end

    DB.UpdateMarker(id, data)

    -- Once the marker is updated, re-updates every client
    syncMarkersToAll()
end


-- Deletes a marker
function deleteMarker(id)
    local src = source
    if not playerIsAllowed(src) then return end

    DB.RemoveMarker(id)

    -- Once the marker is deleted, notify every client
    syncMarkersToAll()
end


-- Triggered when a player wants to open the menu
function requestOpenMenu()
    local src = source
    if not playerIsAllowed(src) then return end

    TriggerClientEvent("omi_markers:client:openMenu", src)
end


-- Events
RegisterNetEvent("omi_markers:server:loadMarkers")
AddEventHandler("omi_markers:server:loadMarkers", syncMarkersToSource)

RegisterNetEvent("omi_markers:server:saveMarker")
AddEventHandler("omi_markers:server:saveMarker", saveMarker)

RegisterNetEvent("omi_markers:server:updateMarker")
AddEventHandler("omi_markers:server:updateMarker", updateMarker)

RegisterNetEvent("omi_markers:server:deleteMarker")
AddEventHandler("omi_markers:server:deleteMarker", deleteMarker)

RegisterNetEvent("omi_markers:server:requestOpenMenu")
AddEventHandler("omi_markers:server:requestOpenMenu", requestOpenMenu)


-- On resource start, sync to all users
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    syncMarkersToAll()
end)
