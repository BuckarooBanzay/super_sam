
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
