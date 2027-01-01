
## Events

```lua
super_sam.on_event(name, fn)
super_sam.emit_event(name, ...)
```

* `mode_change` player switched to edit mode (player, "edit"), not emitted for play mode
* `timeout` Level-timeout (player)
* `player_start` Player started a level (player, levelname)
* `player_finished` Player finished a level with a highscore (player, levelname, highscore_name, score, rank)
* `player_aborted` Player aborted a level (player)
* `update_highscore` Highscore updated (levelname, highscore, playername, score)

## Node editing

Helpers for nodes that are configured by builders, see `mods/super_sam/editor.lua`

```lua
super_sam.is_builder(player_or_name)
super_sam.mark_changed(pos)

local show_formspec = super_sam.register_node_formspec(formname, {
	get_formspec = function(pos, meta) end,
	on_receive_fields = function(pos, meta, fields, playername) end
})
show_formspec(pos, playername)

-- area bounds in the node-meta
super_sam.init_bounds(meta)
super_sam.get_bounds(pos, meta)
super_sam.get_bounds_formspec_fragment(meta)
super_sam.handle_bounds_fields(pos, meta, fields, playername)
```

`register_node_formspec` checks the `super_sam_builder` privilege and marks the node as changed for the map-autosave
