
super_sam_game_elements.register_spawner("projectile", {
	description = "Projectile spawner",
	tiles = {"super_sam_items.png^[sheet:6x5:3,3"},
	entity_properties = { automatic_rotate = 5 },
	get_entity_properties = function(item_name, size)
		local itemdef = minetest.registered_items[item_name]
		if itemdef and itemdef.liquid_alternative_flowing then
			-- use tiles from liquid alternative node
			itemdef = minetest.registered_items[itemdef.liquid_alternative_flowing]
		end

		if not itemdef or not itemdef.tiles then
			return
		end

		return {
			visual = "mesh",
			mesh = "super_sam_sphere.obj",
			textures = itemdef.tiles,
			visual_size = { x=10*size.x, y=10*size.y, z=10*size.z }
		}
	end,
	on_spawn = function(pos)
		minetest.sound_play("super_sam_projectile_shoot", {
			gain = 5,
			max_hear_distance = 48,
			pos = pos
		}, true)
	end
})

local function check_player(player)
	local pos = vector.add(player:get_pos(), {x=0, y=0.5, z=0})
	local objects = minetest.get_objects_inside_radius(pos, 1.5)

	for _, obj in ipairs(objects) do
		local is_player = obj.is_player and obj:is_player()
		local entity = obj:get_luaentity()

		if not is_player and entity.name == "super_sam:projectile" then
			obj:remove()
			player:set_hp(player:get_hp() - 1, "set_hp")
			-- TODO: boom
		end
	end
end

local function check()
	for _, player in ipairs(minetest.get_connected_players()) do
		check_player(player)
	end
	minetest.after(0.1, check)
end
minetest.after(0.1, check)
