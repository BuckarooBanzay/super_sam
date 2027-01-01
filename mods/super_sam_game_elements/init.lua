super_sam_game_elements = {}

local MP = minetest.get_modpath(minetest.get_current_modname())

-- nodes, items, etc
dofile(MP .. "/itemspawner.lua")
dofile(MP .. "/spawner.lua")
dofile(MP .. "/platformspawner.lua")
dofile(MP .. "/projectilespawner.lua")
dofile(MP .. "/box.lua")

-- player actions
dofile(MP .. "/shoot.lua")
