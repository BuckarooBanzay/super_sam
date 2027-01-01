
super_sam_ambience.show_formspec = super_sam.register_node_formspec("ambience_formspec", {
	get_formspec = function(_, meta)
		return [[
			size[6,4.5;]
			field[0.2,0.5;3,1;theme;Theme;]] .. meta:get_string("theme") .. [[]

			button_exit[0,3.5;6,1;save;Save]
		]] .. super_sam.get_bounds_formspec_fragment(meta)
	end,
	on_receive_fields = function(pos, meta, fields, playername)
		if super_sam.handle_bounds_fields(pos, meta, fields, playername) then
			meta:set_string("theme", fields.theme or "<unknown>")

			-- backward compat: clear formspec field on node-meta
			meta:set_string("formspec", "")
		end

		super_sam_ambience.register_node(pos)
	end
})
