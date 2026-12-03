

fx_version "cerulean"
game 'gta5'
lua54 'yes'

ui_page_preload "yes"

ui_page 'html/index.html'

client_scripts {
  "@vrp/client/Tunnel.lua",
	"@vrp/client/Proxy.lua",
  'config.lua',
  'client/main.lua',
  'client/chest.lua',
  'client/shop.lua',
  'client/player.lua',
  'client/weapon.lua',
  'client/drops.lua',
  'client/clothing.lua',
  'client/ui_bridge.lua'
}

server_scripts {
  "@vrp/lib/utils.lua",
  'config.lua',
  'server/main.lua',
  'server/chest.lua',
  'server/shop.lua',
  'server/player.lua',
  'server/drops.lua',
  'server/ui_bridge.lua'
}

files {
  'html/**',
}
