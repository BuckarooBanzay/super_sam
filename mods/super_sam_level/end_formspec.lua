
super_sam_level.show_level_end_formspec = super_sam.register_node_formspec("level_end_formspec", {
	get_formspec = function(_, meta)
		return [[
			size[6,3.5;]

			field[0.2,0.5;6,1;highscore_name;Highscore name;]] .. meta:get_string("highscore_name") .. [[]

			field[0.2,1.5;1,1;tpx;Teleport;]] .. meta:get_int("tpx") .. [[]
			field[1.2,1.5;1,1;tpy;;]] .. meta:get_int("tpy") .. [[]
			field[2.2,1.5;1,1;tpz;;]] .. meta:get_int("tpz") .. [[]

			button_exit[0,2.5;6,1;save;Save]
		]]
	end,
	on_receive_fields = function(_, meta, fields)
		if fields.save then
			meta:set_int("tpx", tonumber(fields.tpx) or 0)
			meta:set_int("tpy", tonumber(fields.tpy) or 0)
			meta:set_int("tpz", tonumber(fields.tpz) or 0)
			meta:set_string("highscore_name", fields.highscore_name or "")
		end
	end
})
