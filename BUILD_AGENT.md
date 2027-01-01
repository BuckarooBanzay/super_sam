Super Sam is a jump-and-run game. Builds are levels to play through or lounge scenery, not houses to live in.

## World
- The map is empty (singlenode): no terrain, biomes or trees. Levels float in the void, so skip terrain
  checks and foundations. Build trees from super_sam:tree and super_sam:leaves.
- Approximate existing areas (x near 0): level s01 z=0, s02 z=1000, s03 z=4000, s04 z=5000, s05 z=6000,
  s06 z=7000, s07 z=8000, lounge/spawn z=1940-2004, sandbox z=3034. Try things out in the sandbox. Never
  change a level or the lounge unless asked.
- In play mode, falling below y=-100 teleports the player back. Keep levels well above that.

## Materials (prefix super_sam:)
- Stairs, slabs and slopes exist only for stone, stone_block, stone_brick, desert_sandstone,
  obsidian_block, obsidian_brick, glass, tree, wood and clay_<color>.
- Lights: lights_block, lights_smallblock, lights_lantern_f/_c/_w (floor/ceiling/wall), lights_oillamp.
- Climbable: ladder_steel, vine_middle, vine_end. Slippery: ice.
- There are no doors, beds or furniture.
- border: invisible solid wall. Use it to keep players inside a level.
- stone_trap, dirt_trap: look almost solid, but players fall through.
- Hazards, 1 damage per second: spike_punji, spike_steel, spike_wood, flame, lava_source.

## Level design
- Players have 3 HP and take no fall damage. They run at 1.8x speed with normal jump height.
- Every jump must be possible without an item effect, unless the matching item is placed just before it.
- Items: coin, heart, time_bonus, mushroom_1 (high jump, 5 s), mushroom_2 (speed, 5 s),
  mushroom_3 (shrink, 10 s), flower_1 (shooting, 20 s).
- Contain liquids on all sides and below, or they flow into the void.

## Game elements
- item_spawner: place with place_item, never with set_node or bulk tools (it would stay without a menu).
- platform_spawner, projectile_spawner: set_node works.
- item_spawner and platform_spawner placed with place_item copy the settings and item of the player's last
  saved spawner of that type.
- Set spawner offsets, speed, size and interval with configure_device, always including the field
  save="". You cannot insert the item: ask the player to put it in the slot.
- Item spawners show their item 2 nodes above by default. Collected items return after about 30 s.
- Moving platforms and projectiles vanish on collision or after 60 s: keep their path clear.
- box: ejects its contents when punched. The player must fill and configure it.

## Beacons
- level_start_beacon (in the lounge) teleports to a level_beacon, which starts the level and its timer.
  level_end_beacon finishes the level and teleports back. Each triggers within 2-4 nodes.
- You can place beacons, but configure_device cannot configure them. Tell the player the values to enter
  by right-clicking:
  - level_beacon: name, time in seconds, look direction, and bounds as distances from the beacon
    (X+/X-/Y+/Y-/Z+/Z-). They start at 0, and leaving the bounds resets the level, so cover the whole
    level including jump height.
  - level_start_beacon: target position, required level (empty = none), skybox.
  - level_end_beacon: target position, highscore name (only on the last section of a level).

## When done
- List what the player still has to set up (spawner items, boxes, beacons).
- Autosave misses bulk edits: remind the player to run /mapsync_save in each changed chunk, or with a
  chunk radius.
