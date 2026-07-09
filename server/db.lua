DB = {}


-- Inserts a marker into the database
function DB.InsertMarker(markerData)
    MySQL.insert.await(
        'INSERT INTO `omi_markers` (name, texture, size, color_r, color_g, color_b, pos_x, pos_y, pos_z, distance, job, transparency) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        {
            markerData.name, markerData.texture, markerData.size or 1, 
            markerData.color_r, markerData.color_g, markerData.color_b,
            markerData.pos_x, markerData.pos_y, markerData.pos_z, 
            markerData.distance or 0, markerData.job or nil, markerData.transparency or 200
        }
    )
end


-- Updates the marker that matched id in the databse
function DB.UpdateMarker(id, markerData)
    MySQL.update.await(
        'UPDATE `omi_markers` SET name = ?, texture = ?, size = ?, color_r = ?, color_g = ?, color_b = ?, pos_x = ?, pos_y = ?, pos_z = ?, distance = ?, job = ?, transparency = ? WHERE id = ?',
        {
            markerData.name, markerData.texture, markerData.size or 1, 
            markerData.color_r, markerData.color_g, markerData.color_b,
            markerData.pos_x, markerData.pos_y, markerData.pos_z, 
            markerData.distance or 0, markerData.job or nil, markerData.transparency or 200, id,
        }
    )
end


-- Removes a marker given its id
function DB.RemoveMarker(markerId)
    MySQL.query.await('DELETE FROM `omi_markers` WHERE id = ?', { markerId })
end


-- Retrieves every marker
function DB.GetMarkers()
    return MySQL.query.await('SELECT * FROM `omi_markers` ORDER BY `name`') or {}
end