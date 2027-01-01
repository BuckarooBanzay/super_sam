-- shared helpers for the node-editing tools (beacons, boxes, boards, etc)

local has_mapsync = minetest.get_modpath("mapsync")
local has_worldedit = minetest.get_modpath("worldedit")

-- returns true if the player (object or name) is allowed to edit nodes
function super_sam.is_builder(player_or_name)
	return (minetest.check_player_privs(player_or_name, "super_sam_builder"))
end

-- marks the node at the position as changed, for the map-autosave
function super_sam.mark_changed(pos)
	if has_mapsync then
		mapsync.mark_changed(pos, pos)
	end
end

-- registers a builder-only formspec that is bound to a node position
-- def.get_formspec(pos, meta) returns the formspec
-- def.on_receive_fields(pos, meta, fields, playername) applies the changes
-- returns a function(pos, playername) that shows the formspec
function super_sam.register_node_formspec(formname, def)
	minetest.register_on_player_receive_fields(function(player, received_formname, fields)
		local parts = received_formname:split(";")
		if parts[1] ~= formname then
			return
		end

		local playername = player:get_player_name()
		local pos = minetest.string_to_pos(parts[2] or "")
		if not pos or not super_sam.is_builder(playername) then
			return
		end

		def.on_receive_fields(pos, minetest.get_meta(pos), fields, playername)
		super_sam.mark_changed(pos)
	end)

	return function(pos, playername)
		if not super_sam.is_builder(playername) then
			return
		end

		minetest.show_formspec(playername,
			formname .. ";" .. minetest.pos_to_string(pos),
			def.get_formspec(pos, minetest.get_meta(pos))
		)
	end
end

-- area bounds, stored in the node-meta as distances from the node

local bounds_fields = { "xplus", "yplus", "zplus", "xminus", "yminus", "zminus" }

function super_sam.init_bounds(meta)
	for _, name in ipairs(bounds_fields) do
		meta:set_int(name, 0)
	end
end

-- returns the absolute bounds: { min = pos, max = pos }
function super_sam.get_bounds(pos, meta)
	return {
		min = {
			x = pos.x - meta:get_int("xminus"),
			y = pos.y - meta:get_int("yminus"),
			z = pos.z - meta:get_int("zminus")
		},
		max = {
			x = pos.x + meta:get_int("xplus"),
			y = pos.y + meta:get_int("yplus"),
			z = pos.z + meta:get_int("zplus")
		}
	}
end

-- formspec rows for the bounds, occupies the area from y=1 to y=3
function super_sam.get_bounds_formspec_fragment(meta)
	local formspec = [[
		field[0.2,1.5;1,1;xplus;X+;]] .. meta:get_int("xplus") .. [[]
		field[1.2,1.5;1,1;yplus;Y+;]] .. meta:get_int("yplus") .. [[]
		field[2.2,1.5;1,1;zplus;Z+;]] .. meta:get_int("zplus") .. [[]

		field[0.2,2.5;1,1;xminus;X-;]] .. meta:get_int("xminus") .. [[]
		field[1.2,2.5;1,1;yminus;Y-;]] .. meta:get_int("yminus") .. [[]
		field[2.2,2.5;1,1;zminus;Z-;]] .. meta:get_int("zminus") .. [[]
	]]

	if has_worldedit then
		-- add WE buttons
		formspec = formspec .. "button_exit[3,1.15;3,1;we_get;From WE-Pos]"
		formspec = formspec .. "button_exit[3,2.15;3,1;we_mark;Mark WE-Pos]"
	end

	return formspec
end

-- applies the fields of the bounds fragment
-- returns true if the other fields of the formspec should be saved too
function super_sam.handle_bounds_fields(pos, meta, fields, playername)
	local save = fields.save

	-- get bounds from WE markers
	if has_worldedit and fields.we_get and worldedit.pos1[playername] and worldedit.pos2[playername] then
		local pos1, pos2 = worldedit.sort_pos(worldedit.pos1[playername], worldedit.pos2[playername])
		fields.xminus = pos.x - pos1.x
		fields.yminus = pos.y - pos1.y
		fields.zminus = pos.z - pos1.z
		fields.xplus = pos2.x - pos.x
		fields.yplus = pos2.y - pos.y
		fields.zplus = pos2.z - pos.z
		save = true
	end

	if save then
		for _, name in ipairs(bounds_fields) do
			meta:set_int(name, tonumber(fields[name]) or 0)
		end
	end

	-- mark bounds with WE markers
	if has_worldedit and fields.we_mark then
		local bounds = super_sam.get_bounds(pos, meta)
		worldedit.pos1[playername] = bounds.min
		worldedit.pos2[playername] = bounds.max
		worldedit.mark_pos1(playername)
		worldedit.mark_pos2(playername)
	end

	return save and true or false
end
