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


-- Creates the table automatically given the config
if Config.CreateTableAutomatically then
    MySQL.query.await([[
    CREATE TABLE IF NOT EXISTS `omi_markers` (
        `id` int(11) NOT NULL AUTO_INCREMENT,
        `name` varchar(50) NOT NULL,
        `texture` int(11) NOT NULL,
        `size` FLOAT(6) NOT NULL DEFAULT 1,
        `color_r` int(11) NOT NULL,
        `color_g` int(11) NOT NULL,
        `color_b` int(11) NOT NULL,
        `transparency` INT(11) DEFAULT 200,
        `pos_x` FLOAT(6) NOT NULL,
        `pos_y` FLOAT(6) NOT NULL,
        `pos_z` FLOAT(6) NOT NULL,
        `distance` FLOAT(6) DEFAULT 0,
        `job` varchar(50) DEFAULT NULL,
        PRIMARY KEY (`id`) USING BTREE
    ) ENGINE=InnoDB AUTO_INCREMENT=428 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci;
    ]])
end