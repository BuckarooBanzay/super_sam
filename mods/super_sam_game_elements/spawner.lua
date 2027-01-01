-- shared code for the nodes that periodically spawn a moving entity (platforms, projectiles)

-- default values of the node-meta settings
local default_settings = {
	-- position offset
	xoffset = "0", yoffset = "2", zoffset = "0",
	-- velocity
	xvel = "0.1", yvel = "0", zvel = "0",
	-- size
	xsize = "1", ysize = "1", zsize = "1",
	-- seconds between spawns
	interval = "5"
}

-- lifetime of the spawned entities in seconds
local entity_lifetime = 60

local function update_formspec(meta)
	meta:set_string("formspec", [[
		size[8,7.5;]
		field[0.2,0.5;1,1;xoffset;X Offset;${xoffset}]
		field[1.2,0.5;1,1;yoffset;Y Offset;${yoffset}]
		field[2.2,0.5;1,1;zoffset;Z Offset;${zoffset}]
		field[3.2,0.5;1,1;interval;Interval;${interval}]
		button_exit[6.1,0.2;2,1;save;Save]
		label[4,0.5;Item]
		list[context;main;5,0.2;1,1;]

		field[0.2,1.5;1,1;xvel;X Speed;${xvel}]
		field[1.2,1.5;1,1;yvel;Y Speed;${yvel}]
		field[2.2,1.5;1,1;zvel;Z Speed;${zvel}]

		field[0.2,2.5;1,1;xsize;X Size;${xsize}]
		field[1.2,2.5;1,1;ysize;Y Size;${ysize}]
		field[2.2,2.5;1,1;zsize;Z Size;${zsize}]

		list[current_player;main;0,3.5;8,4;]
		listring[]
	]]);
end

local function activate_spawner(pos)
	local timer = minetest.get_node_timer(pos)
	timer:start(0)
end

local function get_setting(meta, name)
	return tonumber(meta:get_string(name)) or tonumber(default_settings[name])
end

-- reads the x/y/z settings with the given suffix
local function get_vector_setting(meta, suffix)
	return {
		x = get_setting(meta, "x" .. suffix),
		y = get_setting(meta, "y" .. suffix),
		z = get_setting(meta, "z" .. suffix)
	}
end

-- registers the node "super_sam:<name>_spawner" and the entity "super_sam:<name>"
-- def.description, def.tiles: node definition
-- def.copy_last_placed: new nodes copy the settings and item of the player's last saved one
-- def.get_entity_properties(item_name, size): returns the visual properties or nil if the item is not usable
-- def.on_spawn(pos): optional, called after the entity spawned
-- def.entity_properties: optional, initial properties of the entity
-- def.remove_if_stopped: remove the entity if it does not move anymore
function super_sam_game_elements.register_spawner(name, def)
	local nodename = "super_sam:" .. name .. "_spawner"
	local entityname = "super_sam:" .. name

	-- playername -> meta_as_table
	local last_placed = {}

	local function after_place_node(pos, placer)
		local last_meta = last_placed[placer:get_player_name()]
		if last_meta then
			-- copy values from previous node
			local meta = minetest.get_meta(pos)
			meta:from_table(last_meta)
			update_formspec(meta)
		end
	end

	minetest.register_node(":" .. nodename, {
		description = def.description,
		tiles = def.tiles,
		groups = { cracky = 1 },
		on_construct = function(pos)
			local meta = minetest.get_meta(pos)
			for key, value in pairs(default_settings) do
				meta:set_string(key, value)
			end
			meta:get_inventory():set_size("main", 1)
			update_formspec(meta)
		end,
		after_place_node = def.copy_last_placed and after_place_node or nil,
		on_receive_fields = function(pos, _, fields, sender)
			if not super_sam.is_builder(sender) or not fields.save then
				return
			end

			local meta = minetest.get_meta(pos)
			for key, value in pairs(default_settings) do
				meta:set_string(key, fields[key] or value)
			end

			if def.copy_last_placed then
				last_placed[sender:get_player_name()] = meta:to_table()
			end

			activate_spawner(pos)
		end,
		on_timer = function(pos)
			local meta = minetest.get_meta(pos)
			local item_name = meta:get_inventory():get_stack("main", 1):get_name()
			if item_name == "" then
				return
			end

			local size = get_vector_setting(meta, "size")
			local properties = def.get_entity_properties(item_name, size)
			if not properties then
				return
			end

			properties.wield_item = item_name
			properties.collisionbox = {
				-0.5*size.x, -0.5*size.y, -0.5*size.z,
				0.5*size.x, 0.5*size.y, 0.5*size.z
			}
			properties.physical = true
			properties.collide_with_objects = true
			properties.pointable = false
			properties.velocity = get_vector_setting(meta, "vel")

			local spawn_pos = vector.add(pos, get_vector_setting(meta, "offset"))
			minetest.add_entity(spawn_pos, entityname, minetest.serialize(properties))

			if def.on_spawn then
				def.on_spawn(pos)
			end

			minetest.get_node_timer(pos):start(get_setting(meta, "interval"))
		end
	})

	minetest.register_entity(":" .. entityname, {
		initial_properties = def.entity_properties or {},
		static_save = false,
		on_activate = function(self, staticdata)
			self.object:set_armor_groups({punch_operable = 1})
			local data = minetest.deserialize(staticdata)
			self.data = data
			self.object:set_properties(data)
			self.object:set_velocity(data.velocity)
			self.timer = 0
		end,
		on_step = function(self, dtime, moveresult)
			self.timer = self.timer + dtime
			if self.timer > entity_lifetime or (moveresult and moveresult.collides) then
				-- lifetime expired or collided
				self.object:remove()
				return
			end

			if def.remove_if_stopped then
				local v = self.object:get_velocity()
				if not v or (v.x == 0 and v.y == 0 and v.z == 0) then
					-- stopped or is buggy, remove it
					self.object:remove()
				end
			end
		end
	})

	minetest.register_lbm({
		label = def.description .. " trigger",
		name = "super_sam_game_elements:" .. name .. "_spawner",
		nodenames = nodename,
		run_at_every_load = true,
		action = activate_spawner
	})
end
