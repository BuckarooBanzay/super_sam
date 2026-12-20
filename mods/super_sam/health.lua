

super_sam.register_on_item_pickup("super_sam:heart", function(player)
	player:set_hp(math.min(super_sam.max_hp, player:get_hp() + 1), "set_hp")
	player:set_breath(minetest.PLAYER_MAX_BREATH_DEFAULT)
	super_sam.sound_health_bonus(player)
end)

-- game over sound
minetest.register_on_dieplayer(super_sam.sound_play_gameover)

minetest.register_on_player_hpchange(function(player, hp_change)
	local playername = player:get_player_name()
	minetest.log("action", "[super_sam] hp_change for player '" .. playername .. "' with change: " .. hp_change)

	if hp_change == (-20 + super_sam.max_hp) then
		-- special case: initial join and set_hp call for default hp, ignore
		return
	elseif hp_change < 0 and player:get_hp() + hp_change > 0 then
		-- damage sound, only for non-fatal damage (fatal damage plays it in on_dieplayer)
		super_sam.sound_play_gameover(player)
	end
end)