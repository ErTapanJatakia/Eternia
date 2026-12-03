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
		"enemies": [{
			"health": 2,
			"alive": true,
			"x": 500.0,
			"y": 300.0
		}]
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
	print("ETERNIA gameplay-state validation tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Gameplay-state test failed: " + description)
