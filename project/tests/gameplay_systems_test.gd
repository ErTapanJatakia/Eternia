extends SceneTree

const GAMEPLAY := preload("res://scripts/gameplay_systems.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var systems = GAMEPLAY.new()
	systems.load_state({
		"schema_version": 4,
		"region_index": "4",
		"level": [],
		"xp": {"unexpected": true},
		"xp_to_next": 0,
		"player_health": -9,
		"quest_stage": 9,
		"defeated_total": -1,
		"weapon_tier": 99,
		"armor_tier": -1,
		"inventory": {
			"continuum_dust": "lots",
			"field_ration": 999999999,
			"shard_fragment": -2
		},
		"enemies": [{
			"health": "invalid",
			"alive": "false",
			"x": "not-a-coordinate",
			"y": 999999999
		}]
	})
	_expect(systems.region_index == 0, "invalid region type falls back to the first region")
	_expect(systems.level == 1, "invalid level type falls back safely")
	_expect(systems.xp == 0, "invalid XP type falls back safely")
	_expect(systems.xp_to_next == 100, "XP threshold is clamped to its minimum")
	_expect(systems.player_health == 1, "player health is clamped to a safe minimum")
	# A direct runtime restore must normalize inconsistent progression tuples,
	# even when it bypasses the save-envelope validator.
	var inconsistent_progression_systems = GAMEPLAY.new()
	inconsistent_progression_systems.load_state({
		"schema_version": 4,
		"level": 12,
		"xp": 100000,
		"xp_to_next": 100
	})
	_expect(inconsistent_progression_systems.level == 12, "direct restore preserves a valid saved level")
	_expect(inconsistent_progression_systems.xp_to_next == 650, "direct restore derives the canonical XP threshold from level")
	_expect(inconsistent_progression_systems.xp == 649, "direct restore caps XP below the canonical threshold")


	var valid_integer_boundaries = GAMEPLAY.new()
	valid_integer_boundaries.load_state({
		"schema_version": 4,
		"region_index": 0,
		"quest_stage": 1,
		"enemies": [
			{"health": 2, "alive": true, "x": 560.0, "y": 280.0},
			{"health": 2, "alive": true, "x": 760.0, "y": 480.0},
			{"health": 2, "alive": true, "x": 980.0, "y": 300.0}
		]
	})
	_expect(valid_integer_boundaries.quest_stage == 1 and valid_integer_boundaries._living_enemies() == 3, "schema-v4 integer quest stage is accepted by direct runtime restore")
	var fractional_quest_stage = GAMEPLAY.new()
	fractional_quest_stage.load_state({
		"schema_version": 4,
		"region_index": 0,
		"quest_stage": 1.5,
		"enemies": []
	})
	_expect(fractional_quest_stage.quest_stage == 0 and fractional_quest_stage._living_enemies() == 3, "fractional quest stage follows bounded legacy normalization")

	var inconsistent_cleared_quest = GAMEPLAY.new()
	inconsistent_cleared_quest.load_state({
		"schema_version": 4,
		"region_index": 2,
		"level": 1,
		"xp": 0,
		"xp_to_next": 100,
		"quest_stage": 2,
		"enemies": [
			{"health": 1, "alive": true, "x": 560.0, "y": 260.0},
			{"health": 0, "alive": false, "x": 800.0, "y": 440.0},
			{"health": 0, "alive": false, "x": 1020.0, "y": 280.0}
		]
	})
	_expect(inconsistent_cleared_quest.quest_stage == 0 and inconsistent_cleared_quest._living_enemies() == 3, "direct restore resets a cleared quest that contains a living enemy")
	var incomplete_quest_roster = GAMEPLAY.new()
	incomplete_quest_roster.load_state({
		"schema_version": 4,
		"region_index": 0,
		"quest_stage": 2,
		"enemies": [{"health": 0, "alive": false, "x": 560.0, "y": 280.0}]
	})
	_expect(incomplete_quest_roster.quest_stage == 0 and incomplete_quest_roster._living_enemies() == 3, "direct restore resets a quest with an incomplete enemy roster")
	var empty_active_quest = GAMEPLAY.new()
	empty_active_quest.load_state({
		"schema_version": 4,
		"region_index": 0,
		"quest_stage": 1,
		"enemies": [
			{"health": 0, "alive": false, "x": 560.0, "y": 280.0},
			{"health": 0, "alive": false, "x": 760.0, "y": 480.0},
			{"health": 0, "alive": false, "x": 980.0, "y": 300.0}
		]
	})
	_expect(empty_active_quest.quest_stage == 0 and empty_active_quest._living_enemies() == 3, "direct restore resets an active hunt without living enemies")


	var valid_enemy_roster: Array = [
		{"health": 2, "alive": true, "x": 560.0, "y": 280.0},
		{"health": 2, "alive": true, "x": 760.0, "y": 480.0},
		{"health": 2, "alive": true, "x": 980.0, "y": 300.0}
	]
	var malformed_runtime_rosters: Array = []
	var positive_health_dead_roster: Array = valid_enemy_roster.duplicate(true)
	positive_health_dead_roster[0]["alive"] = false
	malformed_runtime_rosters.append(positive_health_dead_roster)
	var zero_health_living_roster: Array = valid_enemy_roster.duplicate(true)
	zero_health_living_roster[0]["health"] = 0
	malformed_runtime_rosters.append(zero_health_living_roster)
	var fractional_health_roster: Array = valid_enemy_roster.duplicate(true)
	fractional_health_roster[0]["health"] = 1.5
	malformed_runtime_rosters.append(fractional_health_roster)
	var non_boolean_alive_roster: Array = valid_enemy_roster.duplicate(true)
	non_boolean_alive_roster[0]["alive"] = 1
	malformed_runtime_rosters.append(non_boolean_alive_roster)
	var out_of_bounds_enemy_roster: Array = valid_enemy_roster.duplicate(true)
	out_of_bounds_enemy_roster[0]["x"] = 1300.0
	malformed_runtime_rosters.append(out_of_bounds_enemy_roster)

	var out_of_bounds_y_roster: Array = valid_enemy_roster.duplicate(true)
	out_of_bounds_y_roster[0]["y"] = 900.0
	malformed_runtime_rosters.append(out_of_bounds_y_roster)
	var non_finite_x_roster: Array = valid_enemy_roster.duplicate(true)
	non_finite_x_roster[0]["x"] = INF
	malformed_runtime_rosters.append(non_finite_x_roster)
	var non_finite_y_roster: Array = valid_enemy_roster.duplicate(true)
	non_finite_y_roster[0]["y"] = NAN
	malformed_runtime_rosters.append(non_finite_y_roster)
	var negative_health_roster: Array = valid_enemy_roster.duplicate(true)
	negative_health_roster[0]["health"] = -1
	malformed_runtime_rosters.append(negative_health_roster)
	var excessive_health_roster: Array = valid_enemy_roster.duplicate(true)
	excessive_health_roster[0]["health"] = 3
	malformed_runtime_rosters.append(excessive_health_roster)
	for malformed_index in range(malformed_runtime_rosters.size()):
		var malformed_runtime_systems = GAMEPLAY.new()
		malformed_runtime_systems.load_state({
			"schema_version": 4,
			"region_index": 0,
			"quest_stage": 1,
			"enemies": malformed_runtime_rosters[malformed_index]
		})
		_expect(malformed_runtime_systems.quest_stage == 0 and malformed_runtime_systems._living_enemies() == 3, "direct runtime restore rejects malformed enemy snapshot variant " + str(malformed_index))


	_expect(systems.quest_stage == 2, "quest stage is clamped to the supported range")
	_expect(systems.defeated_total == 0, "negative defeat count is clamped")
	_expect(systems.weapon_tier == 3 and systems.armor_tier == 0, "equipment tiers are clamped to supported bounds")
	_expect(systems.inventory.continuum_dust == 0, "invalid resource type uses safe default")
	_expect(systems.inventory.field_ration == 999999, "resource count is capped")
	_expect(systems.inventory.shard_fragment == 0, "negative resource count is clamped")
	var invalid_enemy: Dictionary = systems.enemies[0]
	_expect(int(invalid_enemy.health) == 2, "invalid enemy health uses region default")
	_expect(bool(invalid_enemy.alive), "invalid enemy alive flag uses region default")
	_expect(float(invalid_enemy.position.x) == 560.0, "invalid enemy X coordinate uses region default")
	_expect(float(invalid_enemy.position.y) == 692.0, "enemy Y coordinate is bounded")

	systems.load_state({
		"schema_version": 4,
		"level": 2.75,
		"xp": 4.5,
		"xp_to_next": 150.25,
		"weapon_tier": 1.5,
		"inventory": {"continuum_dust": 9.5, "field_ration": 2.25},
		"enemies": [{"health": 1.5, "x": 500.0, "y": 300.0}]
	})
	_expect(systems.level == 1, "fractional level is rejected instead of truncated")
	_expect(systems.xp == 0, "fractional XP is rejected instead of truncated")
	_expect(systems.xp_to_next == 100, "fractional XP threshold uses safe default")
	_expect(systems.weapon_tier == 0, "fractional equipment tier is rejected")
	_expect(systems.inventory.continuum_dust == 0, "fractional resource count is rejected")
	_expect(systems.inventory.field_ration == 2, "fractional ration count uses safe default")
	_expect(int(systems.enemies[0].health) == 2, "fractional enemy health uses region default")

	systems.load_state({
		"schema_version": 4,
		"region_index": 4,
		"level": 12,
		"xp": 25,
		"xp_to_next": 200,
		"player_health": 75,
		"quest_stage": 1,
		"defeated_total": 12,
		"weapon_tier": 2,
		"armor_tier": 1,
		"inventory": {
			"continuum_dust": 55,
			"field_ration": 3,
			"shard_fragment": 4
		},
		"enemies": [
			{"health": 2, "alive": true, "x": 500.0, "y": 300.0},
			{"health": 6, "alive": true, "x": 800.0, "y": 440.0},
			{"health": 6, "alive": true, "x": 1020.0, "y": 280.0}
		]
	})
	_expect(systems.region_index == 4, "valid region is preserved")
	_expect(systems.level == 12 and systems.xp == 25, "valid progression values are preserved")
	_expect(systems.player_health == 75 and systems.quest_stage == 1, "valid health and quest state are preserved")
	_expect(systems.weapon_tier == 2 and systems.armor_tier == 1, "valid equipment tiers are preserved")
	_expect(systems.inventory.continuum_dust == 55 and systems.inventory.field_ration == 3, "valid inventory values are preserved")
	var valid_enemy: Dictionary = systems.enemies[0]
	_expect(int(valid_enemy.health) == 2 and bool(valid_enemy.alive), "valid enemy state is preserved")
	_expect(float(valid_enemy.position.x) == 500.0 and float(valid_enemy.position.y) == 300.0, "valid enemy coordinates are preserved")

	systems.load_state({"schema_version": "4", "region_index": 4})
	_expect(systems.region_index == 0 and systems.level == 1, "string schema version resets to a safe new journey")
	systems.load_state({"schema_version": 4.5, "region_index": 4})
	_expect(systems.region_index == 0 and systems.level == 1, "fractional schema version resets to a safe new journey")

	# Exercise the complete guide -> hunt -> clear -> guide -> portal loop in every region.
	var expected_npcs := ["npc_lyra", "npc_kael", "npc_sorin", "npc_mira", "npc_orin"]
	var expected_regions := ["verdant", "frostveil", "ashen", "drowned", "celestial"]
	for region_index in range(GAMEPLAY.REGIONS.size()):
		var regional_systems = GAMEPLAY.new()
		regional_systems.region_index = region_index
		regional_systems.quest_stage = 0
		regional_systems._spawn_enemies()
		var region: Dictionary = regional_systems.current_region
		_expect(str(region.id) == expected_regions[region_index], "region catalog order and identity remain stable")
		_expect(str(region.npc_key) == expected_npcs[region_index], "each region retains its distinct guide identity")
		_expect(regional_systems.enemies.size() == 3, "each region spawns its expected three-enemy encounter")
		var guide_position: Vector2 = region.npc_position
		var intro: Dictionary = regional_systems.interact(guide_position)
		_expect(str(intro.get("key", "")) == "dialogue_intro_" + expected_regions[region_index], "regional first-contact dialogue is selected")
		var hunt: Dictionary = regional_systems.interact(guide_position)
		_expect(str(hunt.get("key", "")) == "dialogue_hunt_" + expected_regions[region_index], "regional hunt reminder dialogue is selected")
		for enemy_index in range(regional_systems.enemies.size()):
			var enemy_position: Vector2 = regional_systems.enemies[enemy_index].position
			regional_systems.enemies[enemy_index].health = 1
			regional_systems.attack_cooldown = 0.0
			regional_systems.attack(enemy_position)
		_expect(regional_systems.quest_stage == 2, "defeating all regional enemies unlocks the gate")
		var thanks: Dictionary = regional_systems.interact(guide_position)
		_expect(str(thanks.get("key", "")) == "dialogue_thanks_" + expected_regions[region_index], "regional post-hunt dialogue is selected")
		var portal: Dictionary = regional_systems.interact(Vector2(1200.0, 390.0))
		if region_index < GAMEPLAY.REGIONS.size() - 1:
			_expect(bool(portal.has("region_changed")), "cleared regional portal advances to the next region")
			_expect(regional_systems.region_index == region_index + 1, "regional transition increments the region index")
			_expect(regional_systems.quest_stage == 0, "new region starts with a fresh guide objective")
		else:
			_expect(str(portal.get("key", "")) == "chronicle_complete", "final region portal completes the chronicle")


	# Regression checks for pursuit, contact-damage cooldown, armour and recovery.
	# Invalid frame inputs must not mutate simulation state or poison timers.
	var invalid_delta_systems = GAMEPLAY.new()
	invalid_delta_systems.attack_cooldown = 0.2
	var invalid_delta_enemy_position: Vector2 = invalid_delta_systems.enemies[0].position
	_expect(not invalid_delta_systems.update_world(Vector2(400.0, 300.0), -1.0), "negative frame delta is rejected")
	_expect(not invalid_delta_systems.update_world(Vector2(400.0, 300.0), NAN), "non-finite frame delta is rejected")
	_expect(not invalid_delta_systems.update_world(Vector2(NAN, 300.0), 0.1), "non-finite player coordinate is rejected")
	_expect(is_equal_approx(invalid_delta_systems.attack_cooldown, 0.2), "invalid frame input leaves attack cooldown unchanged")
	_expect(invalid_delta_systems.enemies[0].position == invalid_delta_enemy_position, "invalid frame input leaves enemy positions unchanged")

	_expect(not invalid_delta_systems.update_world(Vector2(400.0, 300.0), 0.0), "zero-length frame is a no-op")

	# Public action entry points must reject malformed coordinates before changing state.
	var invalid_action_systems = GAMEPLAY.new()
	invalid_action_systems.attack_cooldown = 0.0
	var invalid_action_enemy_health: int = invalid_action_systems.enemies[0].health
	var invalid_action_attack: Dictionary = invalid_action_systems.attack(Vector2(INF, 300.0))
	_expect(str(invalid_action_attack.get("key", "")) == "attack_miss", "attack rejects non-finite player coordinates")
	_expect(invalid_action_systems.attack_cooldown == 0.0, "invalid attack coordinates do not start the cooldown")
	_expect(int(invalid_action_systems.enemies[0].health) == invalid_action_enemy_health, "invalid attack coordinates do not damage enemies")
	var invalid_interaction: Dictionary = invalid_action_systems.interact(Vector2(1200.0, NAN))
	_expect(str(invalid_interaction.get("key", "")) == "no_interaction", "interaction rejects non-finite player coordinates")
	_expect(invalid_action_systems.region_index == 0 and invalid_action_systems.quest_stage == 0, "invalid interaction coordinates cannot advance quest or region state")
	for invalid_position in [Vector2(27.99, 390.0), Vector2(1252.01, 390.0), Vector2(640.0, 154.99), Vector2(640.0, 692.01)]:
		var cooldown_before: float = invalid_action_systems.attack_cooldown
		var enemy_health_before: int = int(invalid_action_systems.enemies[0].health)
		var invalid_attack_result: Dictionary = invalid_action_systems.attack(invalid_position)
		_expect(str(invalid_attack_result.get("key", "")) == "attack_miss", "attack rejects finite coordinates outside canonical player bounds")
		_expect(is_equal_approx(invalid_action_systems.attack_cooldown, cooldown_before), "out-of-bounds attack coordinates do not start or alter cooldown")
		_expect(int(invalid_action_systems.enemies[0].health) == enemy_health_before, "out-of-bounds attack coordinates cannot damage enemies")
		var invalid_interact_result: Dictionary = invalid_action_systems.interact(invalid_position)
		_expect(str(invalid_interact_result.get("key", "")) == "no_interaction", "interaction rejects finite coordinates outside canonical player bounds")
		_expect(invalid_action_systems.region_index == 0 and invalid_action_systems.quest_stage == 0, "out-of-bounds interaction coordinates cannot change progression")
	var boundary_systems = GAMEPLAY.new()
	boundary_systems.enemies[0].position = Vector2(40.0, 155.0)
	var boundary_attack: Dictionary = boundary_systems.attack(Vector2(28.0, 155.0))
	_expect(str(boundary_attack.get("key", "")) == "enemy_hit", "canonical minimum player coordinate remains valid for combat")

	var pursuit_systems = GAMEPLAY.new()
	var pursuit_player := Vector2(400.0, 300.0)
	pursuit_systems.enemies[0].position = Vector2(200.0, 300.0)
	var initial_distance: float = pursuit_systems.enemies[0].position.distance_to(pursuit_player)
	_advance_world(pursuit_systems, pursuit_player, 1.0)
	_expect(pursuit_systems.enemies[0].position.distance_to(pursuit_player) < initial_distance, "aggroed enemies pursue the player")

	var damage_systems = GAMEPLAY.new()
	var damage_player := Vector2(500.0, 300.0)
	damage_systems.enemies[0].position = damage_player + Vector2(20.0, 0.0)
	damage_systems.update_world(damage_player, 0.1)
	_expect(damage_systems.player_health == 93, "enemy contact applies the expected base damage")
	damage_systems.update_world(damage_player, 0.1)
	_expect(damage_systems.player_health == 93, "enemy attack cooldown prevents immediate repeated damage")

	var armor_systems = GAMEPLAY.new()
	armor_systems.armor_tier = 2
	armor_systems.enemies[0].position = damage_player + Vector2(20.0, 0.0)
	armor_systems.update_world(damage_player, 0.1)
	_expect(armor_systems.player_health == 97, "armour tier reduces incoming contact damage")

	var recovery_systems = GAMEPLAY.new()
	recovery_systems.player_health = 1
	recovery_systems.enemies[0].position = damage_player + Vector2(20.0, 0.0)
	var recovered_from_defeat: bool = recovery_systems.update_world(damage_player, 0.1)
	_expect(recovered_from_defeat, "lethal enemy contact reports player defeat recovery")
	_expect(recovery_systems.player_health == 40, "player returns with the documented recovery health")
	_expect(recovery_systems.enemies.size() == 3 and recovery_systems.enemies[0].alive, "defeat recovery respawns the regional encounter")

	var cooldown_systems = GAMEPLAY.new()
	var attack_player := Vector2(600.0, 300.0)
	cooldown_systems.enemies[0].position = attack_player + Vector2(10.0, 0.0)
	cooldown_systems.enemies[0].health = 3
	var first_attack: Dictionary = cooldown_systems.attack(attack_player)
	var blocked_attack: Dictionary = cooldown_systems.attack(attack_player)
	_expect(str(first_attack.get("key", "")) == "enemy_hit", "valid melee attack damages an in-range enemy")
	_expect(str(blocked_attack.get("key", "")) == "attack_wait", "melee attack cooldown blocks repeated attacks")
	_expect(int(cooldown_systems.enemies[0].health) == 2, "blocked attack does not apply additional damage")

	# Level 99 is the supported save-schema ceiling; overflow XP must not
	# produce a level-100 state or allow further progression past the cap.
	var level_cap_systems = GAMEPLAY.new()
	level_cap_systems.level = 98
	level_cap_systems.xp = 0
	level_cap_systems.xp_to_next = 4950
	level_cap_systems._add_xp(100000)
	_expect(level_cap_systems.level == 99, "large XP awards stop progression at the supported level cap")
	_expect(level_cap_systems.xp_to_next == 5000 and level_cap_systems.xp < level_cap_systems.xp_to_next, "level-cap XP remains below the canonical save threshold")
	var capped_xp_before: int = int(level_cap_systems.xp)
	level_cap_systems._add_xp(1000)
	_expect(level_cap_systems.level == 99 and level_cap_systems.xp == capped_xp_before, "additional XP cannot overflow the level cap")

	# Regression checks for progression rewards, crafting costs and healing limits.
	var progression_systems = GAMEPLAY.new()
	progression_systems._add_xp(100)
	_expect(progression_systems.level == 2, "reaching the XP threshold advances the player level")
	_expect(progression_systems.xp == 0 and progression_systems.xp_to_next == 150, "level-up carries the next progression threshold correctly")
	_expect(progression_systems.inventory.field_ration == 3, "level-up grants one field ration")

	var weapon_systems = GAMEPLAY.new()
	weapon_systems.inventory.continuum_dust = 10
	weapon_systems.inventory.shard_fragment = 2
	var weapon_upgrade: Dictionary = weapon_systems.upgrade_weapon()
	_expect(str(weapon_upgrade.get("key", "")) == "weapon_upgraded", "weapon upgrade succeeds when materials meet the cost")
	_expect(weapon_systems.weapon_tier == 1, "successful weapon upgrade advances its tier")
	_expect(weapon_systems.inventory.continuum_dust == 0 and weapon_systems.inventory.shard_fragment == 0, "weapon upgrade deducts the exact material cost")
	var blocked_weapon_upgrade: Dictionary = weapon_systems.upgrade_weapon()
	_expect(str(blocked_weapon_upgrade.get("key", "")) == "upgrade_materials", "weapon upgrade is blocked when materials are insufficient")

	var crafting_armor_systems = GAMEPLAY.new()
	crafting_armor_systems.inventory.continuum_dust = 10
	crafting_armor_systems.inventory.shard_fragment = 2
	var armor_upgrade: Dictionary = crafting_armor_systems.upgrade_armor()
	_expect(str(armor_upgrade.get("key", "")) == "armor_upgraded", "armour upgrade succeeds when materials meet the cost")
	_expect(crafting_armor_systems.armor_tier == 1, "successful armour upgrade advances its tier")

	var sealed_portal_systems = GAMEPLAY.new()
	_expect(str(sealed_portal_systems.interact(Vector2(1200.0, 390.0)).get("key", "")) == "portal_sealed", "portal remains sealed before the guide encounter begins")
	sealed_portal_systems.quest_stage = 1
	_expect(str(sealed_portal_systems.interact(Vector2(1200.0, 390.0)).get("key", "")) == "portal_sealed", "portal remains sealed while regional enemies remain")

	var frost_reward_systems = GAMEPLAY.new()
	frost_reward_systems.region_index = 1
	frost_reward_systems._spawn_enemies()
	frost_reward_systems.enemies[0].health = 1
	var frost_reward: Dictionary = frost_reward_systems.attack(frost_reward_systems.enemies[0].position)
	_expect(str(frost_reward.get("key", "")) == "enemy_defeated", "regional enemy defeat reports the expected event")
	_expect(frost_reward_systems.xp == 45, "regional enemy defeat scales XP reward with region")
	_expect(frost_reward_systems.inventory.continuum_dust == 3, "regional enemy defeat scales Continuum Dust reward")
	_expect(frost_reward_systems.inventory.shard_fragment == 1, "regional enemy defeat grants a Shard Fragment")

	var maximum_armor_systems = GAMEPLAY.new()
	maximum_armor_systems.region_index = 0
	maximum_armor_systems.armor_tier = 3
	maximum_armor_systems.enemies[0].position = Vector2(500.0, 300.0)
	maximum_armor_systems.update_world(Vector2(500.0, 300.0), 0.1)
	_expect(maximum_armor_systems.player_health == 99, "maximum armour tier still preserves the minimum one-point contact damage")

	var max_weapon_systems = GAMEPLAY.new()
	max_weapon_systems.weapon_tier = 3
	_expect(str(max_weapon_systems.upgrade_weapon().get("key", "")) == "equipment_max", "weapon upgrade is blocked at the maximum tier")
	_expect(max_weapon_systems.weapon_tier == 3, "maximum weapon tier remains unchanged")

	var max_armor_systems = GAMEPLAY.new()
	max_armor_systems.armor_tier = 3
	_expect(str(max_armor_systems.upgrade_armor().get("key", "")) == "equipment_max", "armour upgrade is blocked at the maximum tier")
	_expect(max_armor_systems.armor_tier == 3, "maximum armour tier remains unchanged")

	var armor_cost_systems = GAMEPLAY.new()
	armor_cost_systems.inventory.continuum_dust = 10
	armor_cost_systems.inventory.shard_fragment = 2
	armor_cost_systems.upgrade_armor()
	_expect(armor_cost_systems.inventory.continuum_dust == 0 and armor_cost_systems.inventory.shard_fragment == 0, "armour upgrade deducts the exact material cost")

	var multi_level_systems = GAMEPLAY.new()
	multi_level_systems._add_xp(250)
	_expect(multi_level_systems.level == 3, "large XP reward processes multiple level thresholds")
	_expect(multi_level_systems.xp == 0 and multi_level_systems.xp_to_next == 200, "multiple level-ups preserve the remaining XP and next threshold")
	_expect(multi_level_systems.inventory.field_ration == 4, "each level-up grants exactly one field ration")

	var reward_systems = GAMEPLAY.new()
	reward_systems.enemies[0].position = Vector2(500.0, 300.0)
	reward_systems.enemies[0].health = 2
	reward_systems.attack(Vector2(500.0, 300.0))
	reward_systems.attack_cooldown = 0.0
	var kill_reward: Dictionary = reward_systems.attack(Vector2(500.0, 300.0))
	_expect(str(kill_reward.get("key", "")) == "enemy_defeated", "defeating an enemy returns the defeat event")
	_expect(reward_systems.defeated_total == 1, "enemy defeat increments the total defeat count")
	_expect(reward_systems.xp == 35, "enemy defeat grants the expected XP reward")
	_expect(reward_systems.inventory.continuum_dust == 2 and reward_systems.inventory.shard_fragment == 1, "enemy defeat grants the expected crafting materials")

	var ration_systems = GAMEPLAY.new()
	ration_systems.player_health = 60
	ration_systems.inventory.field_ration = 1
	var ration_result: Dictionary = ration_systems.use_field_ration()
	_expect(str(ration_result.get("key", "")) == "ration_used", "field ration can be consumed when health is below maximum")
	_expect(ration_systems.player_health == 100 and ration_systems.inventory.field_ration == 0, "field ration restores up to maximum health and consumes one item")
	ration_systems.inventory.field_ration = 1
	var full_health_result: Dictionary = ration_systems.use_field_ration()
	_expect(str(full_health_result.get("key", "")) == "health_full", "field ration is not wasted at maximum health")
	_expect(ration_systems.inventory.field_ration == 1, "full-health use preserves the ration")
	ration_systems.player_health = 70
	ration_systems.inventory.field_ration = 0
	var empty_ration_result: Dictionary = ration_systems.use_field_ration()
	_expect(str(empty_ration_result.get("key", "")) == "no_rations", "healing is blocked when no field rations remain")
	_expect(ration_systems.player_health == 70, "failed healing does not alter player health")


	# Contact damage cadence: a nearby enemy must respect its cooldown and then
	# become capable of attacking again after the cooldown has fully elapsed.
	var cadence_systems = GAMEPLAY.new()
	var cadence_player := Vector2(500.0, 300.0)
	cadence_systems.enemies[0].position = cadence_player + Vector2(18.0, 0.0)
	cadence_systems.update_world(cadence_player, 0.1)
	_expect(cadence_systems.player_health == 93, "enemy applies its first contact hit")
	_advance_world(cadence_systems, cadence_player, 1.0)
	_expect(cadence_systems.player_health == 93, "enemy does not attack before its cooldown expires")
	_advance_world(cadence_systems, cadence_player, 0.3)
	_expect(cadence_systems.player_health == 86, "enemy can apply a new hit after its cooldown expires")

	# Enemies outside aggro range must remain stationary and deal no damage.
	var idle_systems = GAMEPLAY.new()
	var idle_player := Vector2(500.0, 300.0)
	idle_systems.enemies[0].position = idle_player + Vector2(GAMEPLAY.ENEMY_AGGRO_RANGE + 50.0, 0.0)
	var idle_start: Vector2 = idle_systems.enemies[0].position
	_advance_world(idle_systems, idle_player, 2.0)
	_expect(idle_systems.enemies[0].position == idle_start, "enemy outside aggro range remains idle")
	_expect(idle_systems.player_health == GAMEPLAY.PLAYER_MAX_HEALTH, "enemy outside aggro range causes no damage")

	# Pursuit must never move enemies beyond the same world limits used by save validation.
	var upper_bound_systems = GAMEPLAY.new()
	# Seed an out-of-range enemy just beyond the edge. A player positioned at
	# the valid edge keeps it in pursuit range so the movement clamp is exercised.
	upper_bound_systems.enemies[0].position = Vector2(1300.0, 700.0)
	upper_bound_systems.update_world(Vector2(1252.0, 692.0), 0.25)
	_expect(upper_bound_systems.enemies[0].position.x == GAMEPLAY.ENEMY_MAX_POSITION.x, "enemy pursuit clamps the right world boundary")
	_expect(upper_bound_systems.enemies[0].position.y == GAMEPLAY.ENEMY_MAX_POSITION.y, "enemy pursuit clamps the bottom world boundary")

	var lower_bound_systems = GAMEPLAY.new()
	lower_bound_systems.enemies[0].position = Vector2(-20.0, 147.0)
	lower_bound_systems.update_world(Vector2(28.0, 155.0), 0.25)
	_expect(lower_bound_systems.enemies[0].position.x == GAMEPLAY.ENEMY_MIN_POSITION.x, "enemy pursuit clamps the left world boundary")
	_expect(lower_bound_systems.enemies[0].position.y == GAMEPLAY.ENEMY_MIN_POSITION.y, "enemy pursuit clamps the top world boundary")

	# Every authored regional spawn point must fit inside the simulation/save bounds.
	var spawn_bounds_systems = GAMEPLAY.new()
	for region_index in range(GAMEPLAY.REGIONS.size()):
		spawn_bounds_systems.region_index = region_index
		spawn_bounds_systems._spawn_enemies()
		for enemy_index in range(spawn_bounds_systems.enemies.size()):
			var spawn_position: Vector2 = spawn_bounds_systems.enemies[enemy_index].position
			_expect(spawn_position.x >= GAMEPLAY.ENEMY_MIN_POSITION.x and spawn_position.x <= GAMEPLAY.ENEMY_MAX_POSITION.x, "regional enemy spawn X coordinate stays within world bounds: region " + str(region_index))
			_expect(spawn_position.y >= GAMEPLAY.ENEMY_MIN_POSITION.y and spawn_position.y <= GAMEPLAY.ENEMY_MAX_POSITION.y, "regional enemy spawn Y coordinate stays within world bounds: region " + str(region_index))

	print("ETERNIA gameplay-state validation tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Gameplay-state test failed: " + description)


func _advance_world(systems, player_position: Vector2, total_delta: float) -> void:
	# Exercise elapsed gameplay time using valid simulation frames. Production
	# updates intentionally reject any single frame above 250 ms.
	var remaining := total_delta
	while remaining > 0.0:
		var frame_delta := minf(remaining, GAMEPLAY.MAX_SIMULATION_DELTA)
		systems.update_world(player_position, frame_delta)
		remaining -= frame_delta
