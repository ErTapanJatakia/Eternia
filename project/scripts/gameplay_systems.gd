extends RefCounted
## Offline RPG state, encounters and progression. All simulation remains local.

const SAVE_VERSION := 4
const MAX_LEVEL := 99
const REGIONS := [
	{"id":"verdant","name_key":"region_verdant","description_key":"region_verdant_desc","npc_key":"npc_lyra","npc_position":Vector2(340, 330),"enemy_positions":[Vector2(560, 280),Vector2(760, 480),Vector2(980, 300)]},
	{"id":"frostveil","name_key":"region_frostveil","description_key":"region_frostveil_desc","npc_key":"npc_kael","npc_position":Vector2(300, 300),"enemy_positions":[Vector2(520, 480),Vector2(760, 260),Vector2(1010, 450)]},
	{"id":"ashen","name_key":"region_ashen","description_key":"region_ashen_desc","npc_key":"npc_sorin","npc_position":Vector2(300, 340),"enemy_positions":[Vector2(560, 260),Vector2(800, 440),Vector2(1020, 280)]},
	{"id":"drowned","name_key":"region_drowned","description_key":"region_drowned_desc","npc_key":"npc_mira","npc_position":Vector2(300, 310),"enemy_positions":[Vector2(520, 420),Vector2(780, 260),Vector2(1010, 460)]},
	{"id":"celestial","name_key":"region_celestial","description_key":"region_celestial_desc","npc_key":"npc_orin","npc_position":Vector2(300, 330),"enemy_positions":[Vector2(560, 450),Vector2(780, 270),Vector2(1030, 400)]}
]

const PLAYER_MAX_HEALTH := 100
const MAX_SIMULATION_DELTA := 0.25
const ENEMY_AGGRO_RANGE := 290.0
const ENEMY_ATTACK_RANGE := 46.0
const PLAYER_ATTACK_RANGE := 96.0
const ENEMY_MIN_POSITION := Vector2(28.0, 155.0)
const ENEMY_MAX_POSITION := Vector2(1252.0, 692.0)

var region_index := 0
var level := 1
var xp := 0
var xp_to_next := 100
var player_health := PLAYER_MAX_HEALTH
var attack_cooldown := 0.0
var inventory: Dictionary = {"continuum_dust": 0, "field_ration": 2, "shard_fragment": 0}
var quest_stage := 0
var enemies: Array[Dictionary] = []
var defeated_total := 0
var weapon_tier := 0
var armor_tier := 0
var current_region: Dictionary:
	get:
		return REGIONS[region_index]


func _init() -> void:
	_spawn_enemies()


func start_new_journey() -> void:
	region_index = 0
	level = 1
	xp = 0
	xp_to_next = 100
	player_health = PLAYER_MAX_HEALTH
	attack_cooldown = 0.0
	inventory = {"continuum_dust": 0, "field_ration": 2, "shard_fragment": 0}
	quest_stage = 0
	defeated_total = 0
	weapon_tier = 0
	armor_tier = 0
	_spawn_enemies()


func _spawn_enemies() -> void:
	enemies.clear()
	var positions: Array = REGIONS[region_index].enemy_positions
	for i in range(positions.size()):
		var health := 2 + region_index
		enemies.append({
			"position": positions[i],
			"health": health,
			"max_health": health,
			"alive": true,
			"kind": "riftling",
			"attack_timer": 0.0
		})


func update_world(player_position: Vector2, delta: float) -> bool:
	# Reject invalid frame input before it can poison cooldowns, enemy timers or
	# positions. A paused/zero-length frame is a no-op, not a simulation tick.
	if not is_finite(delta) or delta <= 0.0 or delta > MAX_SIMULATION_DELTA or not is_finite(player_position.x) or not is_finite(player_position.y) or player_position.x < 28.0 or player_position.x > 1252.0 or player_position.y < 155.0 or player_position.y > 692.0:
		return false
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var defeated_player := false
	for i in range(enemies.size()):
		var enemy: Dictionary = enemies[i]
		if not bool(enemy.get("alive", false)):
			continue
		var enemy_position: Vector2 = enemy.get("position", Vector2.ZERO)
		var distance := enemy_position.distance_to(player_position)
		var attack_timer := maxf(0.0, float(enemy.get("attack_timer", 0.0)) - delta)
		if distance <= ENEMY_AGGRO_RANGE and distance > ENEMY_ATTACK_RANGE:
			var direction := (player_position - enemy_position).normalized()
			enemy_position += direction * (42.0 + region_index * 5.0) * delta
			enemy_position.x = clampf(enemy_position.x, ENEMY_MIN_POSITION.x, ENEMY_MAX_POSITION.x)
			enemy_position.y = clampf(enemy_position.y, ENEMY_MIN_POSITION.y, ENEMY_MAX_POSITION.y)
			enemy["position"] = enemy_position
		elif distance <= ENEMY_ATTACK_RANGE and attack_timer <= 0.0:
			player_health = maxi(0, player_health - maxi(1, 7 + region_index * 2 - armor_tier * 2))
			attack_timer = 1.25
			if player_health <= 0:
				player_health = 40
				_spawn_enemies()
				defeated_player = true
				break
		enemy["attack_timer"] = attack_timer
		enemies[i] = enemy
	return defeated_player


func interact(player_position: Vector2) -> Dictionary:
	if not _is_valid_player_action_position(player_position):
		return {"key":"no_interaction"}
	var npc_position: Vector2 = current_region.npc_position
	if player_position.distance_to(npc_position) <= 105.0:
		if quest_stage == 0:
			quest_stage = 1
			if _living_enemies() == 0:
				quest_stage = 2
				return {"key":"encounter_complete", "quest_changed":true}
			return {"key":"dialogue_intro_" + str(current_region.id), "quest_changed":true}
		if quest_stage == 1:
			return {"key":"dialogue_hunt_" + str(current_region.id)}
		return {"key":"dialogue_thanks_" + str(current_region.id)}
	if player_position.x >= 1120.0 and quest_stage >= 2 and region_index < REGIONS.size() - 1:
		region_index += 1
		quest_stage = 0
		_spawn_enemies()
		return {"region_changed":current_region.name_key}
	if player_position.x >= 1120.0 and region_index == REGIONS.size() - 1 and quest_stage >= 2:
		return {"key":"chronicle_complete"}
	if player_position.x >= 1120.0:
		return {"key":"portal_sealed"}
	return {"key":"no_interaction"}


func attack(player_position: Vector2) -> Dictionary:
	if not _is_valid_player_action_position(player_position):
		return {"key":"attack_miss"}
	if attack_cooldown > 0.0:
		return {"key":"attack_wait"}
	attack_cooldown = 0.38
	var nearest_index := -1
	var nearest_distance := PLAYER_ATTACK_RANGE
	for i in range(enemies.size()):
		if not bool(enemies[i].get("alive", false)):
			continue
		var enemy_position: Vector2 = enemies[i].position
		var distance := player_position.distance_to(enemy_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = i
	if nearest_index < 0:
		return {"key":"attack_miss"}
	enemies[nearest_index].health -= 1 + weapon_tier
	if enemies[nearest_index].health <= 0:
		enemies[nearest_index].alive = false
		defeated_total += 1
		_add_xp(35 + region_index * 10)
		inventory.continuum_dust += 2 + region_index
		inventory.shard_fragment += 1
		if quest_stage == 1 and _living_enemies() == 0:
			quest_stage = 2
			return {"key":"encounter_complete", "defeated":true, "quest_complete":true}
		return {"key":"enemy_defeated", "defeated":true}
	return {"key":"enemy_hit", "health":enemies[nearest_index].health}



func upgrade_weapon() -> Dictionary:
	if weapon_tier >= 3:
		return {"key":"equipment_max"}
	var dust_cost := 10 + weapon_tier * 10
	var fragment_cost := 2 + weapon_tier
	if int(inventory.get("continuum_dust", 0)) < dust_cost or int(inventory.get("shard_fragment", 0)) < fragment_cost:
		return {"key":"upgrade_materials", "dust":dust_cost, "fragments":fragment_cost}
	inventory.continuum_dust -= dust_cost
	inventory.shard_fragment -= fragment_cost
	weapon_tier += 1
	return {"key":"weapon_upgraded", "tier":weapon_tier}


func upgrade_armor() -> Dictionary:
	if armor_tier >= 3:
		return {"key":"equipment_max"}
	var dust_cost := 10 + armor_tier * 10
	var fragment_cost := 2 + armor_tier
	if int(inventory.get("continuum_dust", 0)) < dust_cost or int(inventory.get("shard_fragment", 0)) < fragment_cost:
		return {"key":"upgrade_materials", "dust":dust_cost, "fragments":fragment_cost}
	inventory.continuum_dust -= dust_cost
	inventory.shard_fragment -= fragment_cost
	armor_tier += 1
	return {"key":"armor_upgraded", "tier":armor_tier}


func quest_journal() -> Dictionary:
	var stage_key := "quest_speak" if quest_stage == 0 else "quest_hunt" if quest_stage == 1 else "quest_gate"
	return {
		"region_key":str(current_region.get("name_key", "region_verdant")),
		"objective_key":stage_key,
		"living_enemies":_living_enemies(),
		"defeated_total":defeated_total,
		"region_number":region_index + 1,
		"region_count":REGIONS.size()
	}


func use_field_ration() -> Dictionary:
	if int(inventory.get("field_ration", 0)) <= 0:
		return {"key":"no_rations"}
	if player_health >= PLAYER_MAX_HEALTH:
		return {"key":"health_full"}
	inventory.field_ration -= 1
	player_health = mini(PLAYER_MAX_HEALTH, player_health + 40)
	return {"key":"ration_used", "health":player_health}


func _living_enemies() -> int:
	var count := 0
	for enemy in enemies:
		if bool(enemy.get("alive", false)):
			count += 1
	return count


func _add_xp(amount: int) -> void:
	if amount <= 0 or level >= MAX_LEVEL:
		return
	xp += amount
	while xp >= xp_to_next and level < MAX_LEVEL:
		xp -= xp_to_next
		level += 1
		xp_to_next = 100 + (level - 1) * 50
		inventory.field_ration += 1
	if level >= MAX_LEVEL:
		# Keep the terminal progression state inside the save validator's
		# canonical XP range; excess XP cannot create an unsaveable level 100.
		xp = mini(xp, xp_to_next - 1)


func to_dict() -> Dictionary:
	var enemy_data: Array[Dictionary] = []
	for enemy in enemies:
		var position: Vector2 = enemy.get("position", Vector2.ZERO)
		enemy_data.append({
			"health": int(enemy.health),
			"alive": bool(enemy.alive),
			"x": position.x,
			"y": position.y
		})
	return {
		"schema_version": SAVE_VERSION,
		"region_index": region_index,
		"level": level,
		"xp": xp,
		"xp_to_next": xp_to_next,
		"player_health": player_health,
		"inventory": inventory.duplicate(true),
		"quest_stage": quest_stage,
		"defeated_total": defeated_total,
		"weapon_tier": weapon_tier,
		"armor_tier": armor_tier,
		"enemies": enemy_data
	}


func load_state(data: Dictionary) -> void:
	var version_value: Variant = data.get("schema_version", 0)
	if data.is_empty() or not _is_finite_number(version_value):
		start_new_journey()
		return
	var version_number := float(version_value)
	if version_number != floorf(version_number):
		start_new_journey()
		return
	var saved_version := int(version_number)
	if saved_version < 2 or saved_version > SAVE_VERSION:
		start_new_journey()
		return
	region_index = _bounded_int(data.get("region_index", 0), 0, 0, REGIONS.size() - 1)
	level = _bounded_int(data.get("level", 1), 1, 1, 99)
	xp = _bounded_int(data.get("xp", 0), 0, 0, 100000)
	# The level is authoritative for progression thresholds. Recompute the
	# canonical threshold and cap restored XP so even direct callers cannot
	# create a runtime state that the save validator would later reject.
	xp_to_next = 100 + (level - 1) * 50
	xp = mini(xp, xp_to_next - 1)
	player_health = _bounded_int(data.get("player_health", PLAYER_MAX_HEALTH), PLAYER_MAX_HEALTH, 1, PLAYER_MAX_HEALTH)
	quest_stage = _bounded_int(data.get("quest_stage", 0), 0, 0, 2)
	defeated_total = _bounded_int(data.get("defeated_total", 0), 0, 0, 100000)
	weapon_tier = _bounded_int(data.get("weapon_tier", 0), 0, 0, 3)
	armor_tier = _bounded_int(data.get("armor_tier", 0), 0, 0, 3)
	attack_cooldown = 0.0
	var saved_inventory: Variant = data.get("inventory", {})
	inventory = {"continuum_dust":0, "field_ration":2, "shard_fragment":0}
	if saved_inventory is Dictionary:
		for item_id in inventory.keys():
			inventory[item_id] = _bounded_int(saved_inventory.get(item_id, inventory[item_id]), int(inventory[item_id]), 0, 999999)
	_spawn_enemies()
	var saved_enemies: Variant = data.get("enemies", [])
	# Schema-v4 quest state and its full enemy roster are a single snapshot.
	# Keep this boundary defensive even when callers bypass SaveManager.
	var has_valid_quest_stage := _is_integer_in_range(data.get("quest_stage", null), 0, 2)
	if saved_version >= 4 and data.has("quest_stage") and has_valid_quest_stage:
		if not (saved_enemies is Array) or saved_enemies.size() != enemies.size():
			start_new_journey()
			return
		for saved_enemy_value in saved_enemies:
			if not (saved_enemy_value is Dictionary):
				start_new_journey()
				return
			for required_field in ["health", "alive", "x", "y"]:
				if not saved_enemy_value.has(required_field):
					start_new_journey()
					return
			var saved_health: Variant = saved_enemy_value.health
			if not _is_finite_number(saved_health) or float(saved_health) != floorf(float(saved_health)) or float(saved_health) < 0.0 or float(saved_health) > float(2 + region_index) or typeof(saved_enemy_value.alive) != TYPE_BOOL:
				start_new_journey()
				return
			if (int(saved_health) > 0) != bool(saved_enemy_value.alive):
				start_new_journey()
				return
			if not _is_finite_number(saved_enemy_value.x) or not _is_finite_number(saved_enemy_value.y):
				start_new_journey()
				return
			if float(saved_enemy_value.x) < ENEMY_MIN_POSITION.x or float(saved_enemy_value.x) > ENEMY_MAX_POSITION.x or float(saved_enemy_value.y) < ENEMY_MIN_POSITION.y or float(saved_enemy_value.y) > ENEMY_MAX_POSITION.y:
				start_new_journey()
				return
	if saved_enemies is Array:
		for i in range(mini(saved_enemies.size(), enemies.size())):
			if saved_enemies[i] is Dictionary:
				var saved_enemy: Dictionary = saved_enemies[i]
				var default_health := int(enemies[i].health)
				enemies[i].health = _bounded_int(saved_enemy.get("health", default_health), default_health, 0, int(enemies[i].max_health))
				var alive_value: Variant = saved_enemy.get("alive", enemies[i].alive)
				var is_alive: bool = alive_value if typeof(alive_value) == TYPE_BOOL else bool(enemies[i].alive)
				enemies[i].alive = is_alive and enemies[i].health > 0
				if saved_version >= 3:
					var saved_x := _bounded_float(saved_enemy.get("x", enemies[i].position.x), enemies[i].position.x, 28.0, 1252.0)
					var saved_y := _bounded_float(saved_enemy.get("y", enemies[i].position.y), enemies[i].position.y, 155.0, 692.0)
					enemies[i].position = Vector2(saved_x, saved_y)
	if saved_version >= 4 and data.has("quest_stage") and has_valid_quest_stage:
		var living_enemy_count := _living_enemies()
		if (quest_stage == 1 and living_enemy_count == 0) or (quest_stage == 2 and living_enemy_count > 0):
			start_new_journey()
			return



static func _is_integer_in_range(value: Variant, minimum: int, maximum: int) -> bool:
	if not _is_finite_number(value):
		return false
	var numeric_value := float(value)
	return numeric_value == floorf(numeric_value) and numeric_value >= float(minimum) and numeric_value <= float(maximum)


static func _is_finite_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)

func _is_valid_player_action_position(position: Vector2) -> bool:
	return _is_finite_vector(position) and position.x >= ENEMY_MIN_POSITION.x and position.x <= ENEMY_MAX_POSITION.x and position.y >= ENEMY_MIN_POSITION.y and position.y <= ENEMY_MAX_POSITION.y



static func _is_finite_number(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return is_finite(float(value))


static func _bounded_int(value: Variant, fallback: int, minimum: int, maximum: int) -> int:
	if not _is_finite_number(value):
		return fallback
	var numeric_value := float(value)
	if numeric_value != floorf(numeric_value):
		return fallback
	return clampi(int(numeric_value), minimum, maximum)


static func _bounded_float(value: Variant, fallback: float, minimum: float, maximum: float) -> float:
	if not _is_finite_number(value):
		return fallback
	return clampf(float(value), minimum, maximum)
