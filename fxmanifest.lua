fx_version 'cerulean'
game 'gta5'

author 'Omi036 <omible@protonmail.com>'
description 'System for creating markers ingame'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'lang/**/*',
    'client/utils.lua',
    
    -- Bridges
    'client/bridges/qb.lua',
    'client/bridges/esx.lua',
    -- Insert your custom bridges here

    -- Custom should load last
    'client/bridges/custom.lua',

    'client/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/db.lua',
    'server/auth.lua',
    'server/server.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/styles/**/*',
    'web/scripts/**/*',
    'web/assets/**/*'
}

dependencies {
    'oxmysql'
}