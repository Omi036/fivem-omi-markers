Config = {}


-- General config
Config.Framework = "auto" -- Possible options: 'qb', 'esx', 'custom'
Config.Lang = "en" -- Language of the resource
Config.MenuCommand = "admin_marker" -- Command name that will be shown


-- Auth for opening the admin panel and managing markers
Config.Auth = "ace" -- Which auth system to use 

Config.AuthBypass = { -- Identifiers that will always have permission
    "license:e52ce42518a06e37ecc71a01a4e5024557b179d4",
    "discord:123456789"
}

Config.AllowedGroups = { -- groups perms allowed to use the panel
    "admin"
}


-- Advanced configuration
Config.CreateTableAutomatically = true -- Whether it should create the db table on its own 
Config.JobRefreshInterval = 3000 -- (ms) How much time has to pass to re-update the job

Config.ScanInterval = 400 -- (ms) How much time has to pass to re-scan for markers
Config.MoveThreshold = 3.0 -- (m) How much distance has to travel to re-scan (independent of ScanInterval)

Config.IdleWaitInterval = 1000 -- (ms) How much time has to wait to draw when no markers are nearby
Config.ActiveWaitInterval = 100 -- (ms) How much time has to pass to check for nearby markers if there are already

Config.Debug = true -- Whether it should output feedback to console