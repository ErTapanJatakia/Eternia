extends RefCounted
## Data-driven, fully local RPG state for the five regions of the Shattered Continuum.
## Rendering and input are owned by main.gd; this object owns progression and validation.

const SAVE_VERSION := 2
const REGIONS := [
	{"id":"verdant","name_key":"region_verdant","description_key":"region_verdant_desc","npc_key":"npc_lyra","npc_position":Vector2(340, 330),"enemy_positions":[Vector2(560, 300),Vector2(780, 470),Vector2(930, 280)]},
	{"id":"frostveil","name_key":"region_frostveil","description_key":"region_frostveil_desc","npc_key":"npc_kael","npc_position":Vector2(300, 300),"enemy_positions":[Vector2(520, 270),Vector2(760, 440),Vector2(980, 300)]},
	{"id":"ashen","name_key":"region_ashen","description_key":"region_ashen_desc","npc_key":"npc_sorin","npc_position":Vector2(300, 340),"enemy_positions":[Vector2(530, 300),Vector2(760, 460),Vector2(980, 300)]},
	{"id":"drowned","name_key":"region_drowned","description_key":"region_drowned_desc","npc_key":"npc_mira","npc_position":Vector2(300, 310),"enemy_positions":[Vector2(520, 280),Vector2(770, 450),Vector2(980, 290)]},
	{"id":"celestial","name_key":"region_celestial","description_key":"region_celestial_desc","npc_key":"npc_orin","npc_position":Vector2(300, 330),"enemy_positions":[Vector2(540, 300),Vector2(770, 460),Vector2(980, 300)]}
]

var region_index := 0
var level := 1
var xp := 0
var xp_to_next := 100
var inventory: Dictionary = {"continuum_dust": 0, "field_ration": 2, "shard_fragment": 0}
var quest_stage := 0
var enemies: Array[Dictionary] = []
var defeated_total := 0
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
	inventory = {"continuum_dust": 0, "field_ration": 2, "shard_fragment": 0}
	quest_stage = 0
	defeated_total = 0
	_spawn_enemies()


func _spawn_enemies() -> void:
	enemies.clear()
	var positions: Array = REGIONS[region_index].enemy_positions
	for i in range(positions.size()):
		enemies.append({"position": positions[i], "health": 2 + region_index, "max_health": 2 + region_index, "alive": true, "kind": "riftling"})


func update_world(_player_position: Vector2, _delta: float) -> void:
	# Reserved for deterministic, offline world simulation; no background timers or network calls.
	pass


func interact(player_position: Vector2) -> Dictionary:
	var npc_position: Vector2 = current_region.npc_position
	if player_position.distance_to(npc_position) <= 105.0:
		if quest_stage == 0:
			quest_stage = 1
			if _living_enemies() == 0:
				quest_stage = 2
				return {"key":"encounter_complete", "quest_changed":true}
			return {"key":"dialogue_intro", "quest_changed":true}
		if quest_stage == 1:
			return {"key":"dialogue_hunt"}
		return {"key":"dialogue_thanks"}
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
	var nearest_index := -1
	var nearest_distance := 88.0
	for i in range(enemies.size()):
		if not enemies[i].alive:
			continue
		var distance: float = player_position.distance_to(enemies[i].position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = i
	if nearest_index < 0:
		return {"key":"attack_miss"}
	enemies[nearest_index].health -= 1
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


func _living_enemies() -> int:
	var count := 0
	for enemy in enemies:
		if enemy.alive:
			count += 1
	return count


func _add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = 100 + (level - 1) * 50
		inventory.field_ration += 1


func to_dict() -> Dictionary:
	var enemy_data: Array[Dictionary] = []
	for enemy in enemies:
		enemy_data.append({
			"health": int(enemy.health),
			"alive": bool(enemy.alive)
		})
	return {
		"schema_version": SAVE_VERSION,
		"region_index": region_index,
		"level": level,
		"xp": xp,
		"xp_to_next": xp_to_next,
		"inventory": inventory.duplicate(true),
		"quest_stage": quest_stage,
		"defeated_total": defeated_total,
		"enemies": enemy_data
	}


func load_state(data: Dictionary) -> void:
	if data.is_empty() or int(data.get("schema_version", 0)) != SAVE_VERSION:
		start_new_journey()
		return
	region_index = clampi(int(data.get("region_index", 0)), 0, REGIONS.size() - 1)
	level = clampi(int(data.get("level", 1)), 1, 99)
	xp = clampi(int(data.get("xp", 0)), 0, 100000)
	xp_to_next = clampi(int(data.get("xp_to_next", 100)), 100, 10000)
	quest_stage = clampi(int(data.get("quest_stage", 0)), 0, 2)
	defeated_total = clampi(int(data.get("defeated_total", 0)), 0, 100000)
	var saved_inventory: Variant = data.get("inventory", {})
	if saved_inventory is Dictionary:
		for item_id in inventory.keys():
			inventory[item_id] = clampi(int(saved_inventory.get(item_id, inventory[item_id])), 0, 999999)
	_spawn_enemies()
	var saved_enemies: Variant = data.get("enemies", [])
	if saved_enemies is Array:
		for i in range(mini(saved_enemies.size(), enemies.size())):
			if saved_enemies[i] is Dictionary:
				enemies[i].health = clampi(int(saved_enemies[i].get("health", enemies[i].health)), 0, int(enemies[i].max_health))
				enemies[i].alive = bool(saved_enemies[i].get("alive", enemies[i].alive)) and enemies[i].health > 0
