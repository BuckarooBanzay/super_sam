
-- playername -> { jumping={ time=0.1 }, ... }
local player_effects = {}

-- playername -> { key = value } player properties saved before an effect overrode them
local saved_player_props = {}

-- ordered list of { name = "...", itemname = "...", options = {...} }
-- the registration order decides which effect wins if two effects override the same key
local registered_effects = {}

function super_sam.get_player_effects(playername)
	local effects = player_effects[playername]
	if not effects then
		effects = {}
		player_effects[playername] = effects
	end
	return effects
end

-- recomputes physics, properties and fov from the base values and all currently active effects
local function apply_effects(player)
	local playername = player:get_player_name()
	local effects = super_sam.get_player_effects(playername)

	local physics = table.copy(super_sam.base_physics)
	local props = {}
	local fov

	for _, effect in ipairs(registered_effects) do
		if effects[effect.name] then
			for key, value in pairs(effect.options.physics or {}) do
				physics[key] = value
			end
			for key, value in pairs(effect.options.player_properties or {}) do
				props[key] = value
			end
			fov = effect.options.fov or fov
		end
	end

	player:set_physics_override(physics)

	-- save the original value of each property the first time an effect overrides it,
	-- restore it once no active effect overrides it anymore
	local saved = saved_player_props[playername] or {}
	local current_props = player:get_properties()
	local new_props = {}
	for key, value in pairs(props) do
		if saved[key] == nil then
			saved[key] = current_props[key]
		end
		new_props[key] = value
	end
	for key, value in pairs(saved) do
		if props[key] == nil then
			new_props[key] = value
			saved[key] = nil
		end
	end
	saved_player_props[playername] = saved
	if next(new_props) then
		player:set_properties(new_props)
	end

	if fov then
		player:set_fov(fov, true, 0.5)
	else
		player:set_fov(0, false, 0.5)
	end
end

-- removes all active effects from the player (used on level abort/reset/finish)
function super_sam.clear_player_effects(player)
	local playername = player:get_player_name()
	if not next(super_sam.get_player_effects(playername)) then
		-- nothing active
		return
	end
	player_effects[playername] = {}
	apply_effects(player)
end

-- decrease time every few ticks
local function effect_time_decrease()
	local dtime = 0.2
	for playername, effects in pairs(player_effects) do
		local expired = false
		for effect_name, ctx in pairs(effects) do
			ctx.time = ctx.time - dtime
			if ctx.time < 0 then
				effects[effect_name] = nil
				expired = true
			end
		end

		if expired then
			local player = minetest.get_player_by_name(playername)
			if player then
				super_sam.sound_play_effect_off(player)
				apply_effects(player)
			end
		end
	end
	minetest.after(dtime, effect_time_decrease)
end
effect_time_decrease()

minetest.register_on_leaveplayer(function(player)
	local playername = player:get_player_name()
	player_effects[playername] = nil
	saved_player_props[playername] = nil
end)

local function register_effect(itemname, name, options)
	table.insert(registered_effects, { name = name, itemname = itemname, options = options })

	super_sam.register_on_item_pickup(itemname, function(player)
		local effects = super_sam.get_player_effects(player:get_player_name())
		if effects[name] then
			-- already active, reset time
			effects[name].time = options.time or 5
			return
		end

		effects[name] = { time = options.time or 5 }
		super_sam.sound_play_effect_on(player)
		apply_effects(player)
	end)
end

register_effect("super_sam:mushroom_1", "jumping", {
	physics = { jump = 2 },
	time = 5
})

register_effect("super_sam:mushroom_2", "speed", {
	physics = {
		speed = 2.5
	},
	fov = 1.2,
	time = 5
})

register_effect("super_sam:mushroom_3", "shrink", {
	player_properties = {
		eye_height = 0.3,
		visual_size = {x = 0.4, y = 0.4, z = 0.4},
		collisionbox = {
			-0.2, 0.0, -0.2,
			0.2, 0.8, 0.2
		}
	},
	physics = {
		jump = 0.7
	},
	time = 10
})

register_effect("super_sam:flower_1", "shoot", {
	time = 20
})
