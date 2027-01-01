local MP = minetest.get_modpath("super_sam_map")

mapsync.register_backend("default", {
    type = "patch",
    path = MP .. "/map"
})

mapsync.register_data_backend({
    type = "fs",
    path = MP .. "/data"
})

-- only builders can use travelnets
function travelnet.allow_travel(player_name)
    return minetest.check_player_privs(player_name, "super_sam_builder")
end

if minetest.get_modpath("mtt") and mtt.enabled then
    dofile(MP .. "/mtt.lua")
end
