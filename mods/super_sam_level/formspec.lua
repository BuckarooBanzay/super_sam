
super_sam_level.show_level_formspec = super_sam.register_node_formspec("level_formspec", {
	get_formspec = function(_, meta)
		return [[
			size[6,5.5;]
			field[0.2,0.5;3,1;name;Name;]] .. meta:get_string("name") .. [[]
			field[3.2,0.5;3,1;time;Time;]] .. meta:get_string("time") .. [[]

			field[0.2,3.5;2,1;lookdir;Look dir: +x/-x/+z/-z;]] .. meta:get_string("lookdir") .. [[]

			button_exit[0,4.5;6,1;save;Save]
		]] .. super_sam.get_bounds_formspec_fragment(meta)
	end,
	on_receive_fields = function(pos, meta, fields, playername)
		if super_sam.handle_bounds_fields(pos, meta, fields, playername) then
			meta:set_string("lookdir", fields.lookdir or "")
			meta:set_int("time", tonumber(fields.time) or 120)
			meta:set_string("name", fields.name or "<unknown>")

			-- backward compat: clear formspec field on node-meta
			meta:set_string("formspec", "")
		end
	end
})
