fx_version 'adamant'
game 'gta5'

lua54 'yes'
version '1.7.2'

shared_scripts { 
--	'@es_extended/imports.lua',
--	'@qbx_core/modules/lib.lua', -- Not needed for QBX, uses exports instead
	'config.lua'
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/main.lua',
	'svconfig.lua'
}

client_scripts {
	'client/main.lua',
	'client/nui.lua',
	'client/other.lua'
}

escrow_ignore {
	'config.lua',
	'svconfig.lua',
	'fxmanifest.lua',
	'config.js'
}

dependencies {
	'oxmysql',
	'es_extended',
	'qbx_core'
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