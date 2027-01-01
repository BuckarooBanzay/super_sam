
super_sam_game_elements.register_spawner("platform", {
	description = "Platform spawner",
	tiles = {"super_sam_items.png^[sheet:6x5:3,4"},
	copy_last_placed = true,
	remove_if_stopped = true,
	get_entity_properties = function(_, size)
		return {
			visual = "wielditem",
			visual_size = { x=0.675*size.x, y=0.675*size.y, z=0.675*size.z },
			makes_footstep_sound = true
		}
	end
})
