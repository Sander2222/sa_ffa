fx_version 'adamant'
game 'gta5'

lua54 'yes'
version '1.7.3'

shared_scripts { 
	'config.lua'
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'bridge/server.lua',
	'server/main.lua',
	'svconfig.lua'
}

client_scripts {
	'bridge/client.lua',
	'client/main.lua',
	'client/nui.lua',
	'client/other.lua'
}

escrow_ignore {
	'config.lua',
	'svconfig.lua',
	'fxmanifest.lua',
	'config.js',
	'bridge/server.lua',
	'bridge/client.lua'
}

dependencies {
	'oxmysql'
}

ui_page ('html/index.html')

files {
	'config.js',
	'html/images/skull.png',
    'html/index.html',
    'html/style.css',
    'html/script.js',
	'html/images/*.png',
	'html/images/*.jpg',
	'html/images/*.gif',
	'html/images/*.webp'
}