fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name        'rde_placeable_items'
author      'Red Dragon Elite | SerpentsByte'
description 'Placeable Items & Wall-Mounted Weapons — RDE Addon Layer for rde_props'
version     '1.0.0-alpha'
repository  'https://github.com/RedDragonElite/rde_placeable_items'

dependencies {
    '/server:7290',
    'oxmysql',
    'ox_lib',
    'ox_core',
    'ox_target',
    'ox_inventory',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@ox_core/lib/init.lua',
    'config.lua',
}

client_scripts {
    'data/items.lua',
    'client/client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua',
}
