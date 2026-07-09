-- Gathers all the markers loaded in the database 
local function fetchMarkers()
    local response = MySQL.query.await('SELECT * FROM `omi_markers` ORDER BY `name`')
    if not response then return {} end
    return response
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

    MySQL.insert.await(
        'INSERT INTO `omi_markers` (name, texture, size, color_r, color_g, color_b, pos_x, pos_y, pos_z, distance, job, transparency) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        {
            data.name, data.texture, data.size or 1, data.color_r, data.color_g, data.color_b,
            data.pos_x, data.pos_y, data.pos_z, data.distance or 0, data.job or nil, data.transparency or 200
        }
    )

    -- Once the marker is created, re-updates every client
    syncMarkersToAll()
end


-- Updates a marker from the database
function updateMarker(id, data)
    local src = source
    if not playerIsAllowed(src) then return end

    MySQL.update.await(
        'UPDATE `omi_markers` SET name = ?, texture = ?, size = ?, color_r = ?, color_g = ?, color_b = ?, pos_x = ?, pos_y = ?, pos_z = ?, distance = ?, job = ?, transparency = ? WHERE id = ?',
        {
            data.name, data.texture, data.size or 1, data.color_r, data.color_g, data.color_b,
            data.pos_x, data.pos_y, data.pos_z, data.distance or 0, data.job or nil, data.transparency or 200, id,
        }
    )

    -- Once the marker is updated, re-updates every client
    syncMarkersToAll()
end


-- Deletes a marker
function deleteMarker(id)
    local src = source
    if not playerIsAllowed(src) then return end

    MySQL.query.await('DELETE FROM `omi_markers` WHERE id = ?', { id })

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
