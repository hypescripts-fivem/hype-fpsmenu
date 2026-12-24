fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Hype Scripts'
description 'Lets players boost their FPS with presets and graphics settings, and see their FPS and ping on screen.'
version '1.0.0'

dependencies {
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
}

server_scripts {
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}

ui_page 'web/dist/index.html'

files {
    'web/dist/*',
    'web/dist/**/*',
    'client/settings.lua',
    'client/monitor.lua',
    'client/effects.lua',
    'client/density.lua',
    'config/*.lua',
    'locales/*.json',
}

escrow_ignore {
    'config/*.lua',
}
