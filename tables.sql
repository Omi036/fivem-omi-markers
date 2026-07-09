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