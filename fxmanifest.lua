fx_version 'cerulean'
game 'gta5'

author 'ZweazelNews Development Team'
description 'Weazel News Reporter Job - Full RP System'
version '2.0.0'

lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua',
    'locales/*.lua'
}

client_scripts {
    'client/main.lua',
    'client/progress3d.lua',
    'client/propdui.lua',
    'client/harvest.lua',
    'client/crafting.lua',
    'client/selling.lua',
    'client/camera.lua',
    'client/props.lua',
    'client/articles.lua',
    'client/boss.lua',
    'client/radial.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/newspaper.lua',
    'server/discord.lua',
    'server/articles.lua',
    'server/boss.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js',
    'ui/script_boss.js',
    'ui/logo.png',
    'ui/breaking.gif'
}

dependencies {
    'es_extended',
    'ox_lib',
    'ox_inventory'
}
