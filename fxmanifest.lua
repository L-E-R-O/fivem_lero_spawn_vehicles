fx_version 'cerulean'
game 'gta5'

author 'LERO'
description 'Spawn Vehicles on specific Parkinglot'
version '1.2.0'

shared_script 'config.lua'

server_script 'server.lua'

-- OneSync required für Server-owned Vehicles
dependency '/onesync'
dependency '/server:5848' -- FiveM artifact version check

