fx_version 'cerulean'
game 'gta5'

ui_page 'html/index.html'

client_scripts {
    'client/main.lua',
    'config/client.lua'
}

server_scripts {
    'server/main.lua',
    'config/server.lua'
}

shared_scripts {
    '@ox_lib/init.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}

dependencies {
    'ox_lib',
    'qbx_core'
}

provide 'qb-scoreboard'
lua54 'yes'
