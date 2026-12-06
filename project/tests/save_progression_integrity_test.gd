extends SceneTree

const SAVE_MANAGER := preload("res://scripts/save_manager.gd")
const GAMEPLAY := preload("res://scripts/gameplay_systems.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_cleanup_save_files()
	_expect(SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4}), "schema-only legacy-compatible gameplay snapshot remains accepted")
	_expect(SAVE_MANAGER._is_valid_gameplay_state({
		"schema_version": 4,
		"level": 2,
		"xp": 0,
		"xp_to_next": 150
	}), "complete canonical progression tuple remains accepted")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "level": 12}), "level without XP and threshold is rejected")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "xp": 25}), "XP without level and threshold is rejected")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "xp_to_next": 650}), "threshold without level and XP is rejected")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "level": 12, "xp": 25}), "partial progression tuple is rejected")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "level": 12, "xp": 25, "xp_to_next": 100}), "inconsistent complete progression tuple is rejected")
	var full_living_roster := [
		{"health": 2, "alive": true, "x": 560.0, "y": 280.0},
		{"health": 2, "alive": true, "x": 760.0, "y": 480.0},
		{"health": 2, "alive": true, "x": 980.0, "y": 300.0}
	]
	var full_defeated_roster := [
		{"health": 0, "alive": false, "x": 560.0, "y": 280.0},
		{"health": 0, "alive": false, "x": 760.0, "y": 480.0},
		{"health": 0, "alive": false, "x": 980.0, "y": 300.0}
	]
	_expect(SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 0, "enemies": full_living_roster}), "new regional objective accepts its complete living encounter roster")
	_expect(SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": full_living_roster}), "active hunt accepts its complete living encounter roster")
	_expect(SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 2, "enemies": full_defeated_roster}), "cleared regional gate accepts a complete defeated encounter roster")
	_expect(SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 0, "enemies": full_defeated_roster}), "unaccepted regional objective permits enemies defeated before speaking to guide")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 2, "enemies": full_living_roster}), "cleared quest stage rejects a roster containing living enemies")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": full_defeated_roster}), "active hunt rejects an encounter with no living enemies")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 2, "enemies": [full_defeated_roster[0]]}), "cleared quest stage rejects a truncated enemy roster")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1}), "quest stage rejects a missing enemy roster")
	var missing_enemy_health := full_living_roster.duplicate(true)
	missing_enemy_health[0].erase("health")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": missing_enemy_health}), "schema-v4 quest snapshot rejects an enemy without persisted health")
	var missing_enemy_alive := full_living_roster.duplicate(true)
	missing_enemy_alive[1].erase("alive")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": missing_enemy_alive}), "schema-v4 quest snapshot rejects an enemy without persisted alive state")
	var missing_enemy_x := full_living_roster.duplicate(true)
	missing_enemy_x[2].erase("x")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": missing_enemy_x}), "schema-v4 quest snapshot rejects an enemy without persisted x coordinate")
	var missing_enemy_y := full_living_roster.duplicate(true)
	missing_enemy_y[0].erase("y")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": missing_enemy_y}), "schema-v4 quest snapshot rejects an enemy without persisted y coordinate")

	# Verify the runtime serializer and save validator agree for every region.
	for region in range(5):
		var runtime_systems = GAMEPLAY.new()
		runtime_systems.load_state({"schema_version": 4, "region_index": region, "quest_stage": 0})
		var fresh_snapshot: Dictionary = runtime_systems.to_dict()
		_expect(SAVE_MANAGER._is_valid_gameplay_state(fresh_snapshot), "runtime-generated fresh encounter snapshot is valid in region %d" % region)
		runtime_systems.quest_stage = 1
		var active_snapshot: Dictionary = runtime_systems.to_dict()
		_expect(SAVE_MANAGER._is_valid_gameplay_state(active_snapshot), "runtime-generated active hunt snapshot is valid in region %d" % region)
		runtime_systems.quest_stage = 2
		for enemy in runtime_systems.enemies:
			enemy.health = 0
			enemy.alive = false
		var cleared_snapshot: Dictionary = runtime_systems.to_dict()
		_expect(SAVE_MANAGER._is_valid_gameplay_state(cleared_snapshot), "runtime-generated cleared encounter snapshot is valid in region %d" % region)

	# Exercise an actual runtime restore of the pre-dialogue defeated state,
	# not only the validator's acceptance of a hand-built dictionary.
	for region in range(5):
		var pre_dialogue_state := {
			"schema_version": 4,
			"region_index": region,
			"quest_stage": 0,
			"enemies": full_defeated_roster.duplicate(true)
		}
		_expect(SAVE_MANAGER.save_game(Vector2(300.0, 330.0), [], pre_dialogue_state), "pre-dialogue defeated encounter is written to disk in region %d" % region)
		var disk_payload: Dictionary = SAVE_MANAGER.load_game()
		_expect(not disk_payload.is_empty(), "pre-dialogue defeated encounter is read back from disk in region %d" % region)
		var disk_gameplay: Variant = disk_payload.get("gameplay_state", {})
		_expect(disk_gameplay is Dictionary and SAVE_MANAGER._is_valid_gameplay_state(disk_gameplay), "disk-restored pre-dialogue snapshot passes semantic validation in region %d" % region)
		var restored_systems = GAMEPLAY.new()
		restored_systems.load_state(disk_gameplay if disk_gameplay is Dictionary else {})
		var restored_snapshot: Dictionary = restored_systems.to_dict()
		_expect(restored_systems.region_index == region, "regional identity survives disk and runtime restore in region %d" % region)
		_expect(restored_systems.quest_stage == 0, "pre-dialogue quest stage survives disk and runtime restore in region %d" % region)
		_expect(SAVE_MANAGER._is_valid_gameplay_state(restored_snapshot), "restored pre-dialogue defeated snapshot remains valid in region %d" % region)
		var restored_living_enemies := 0
		for restored_enemy in restored_systems.enemies:
			if restored_enemy.alive:
				restored_living_enemies += 1
		_expect(restored_living_enemies == 0, "pre-dialogue defeated enemies remain defeated after disk/runtime restore in region %d" % region)
		var guide_result: Dictionary = restored_systems.interact(restored_systems.current_region.npc_position)
		_expect(str(guide_result.get("key", "")) == "encounter_complete", "guide acknowledges pre-dialogue cleared encounter after disk/runtime restore in region %d" % region)
		_expect(restored_systems.quest_stage == 2, "guide interaction unlocks cleared gate after disk/runtime restore in region %d" % region)
		_expect(SAVE_MANAGER._is_valid_gameplay_state(restored_systems.to_dict()), "post-dialogue cleared snapshot remains valid in region %d" % region)

	_cleanup_save_files()
	print("ETERNIA save progression integrity tests completed.")
	quit(1 if failed else 0)


func _cleanup_save_files() -> void:
	for path in [
		SAVE_MANAGER.SAVE_PATH,
		SAVE_MANAGER.SAVE_PATH + ".bak",
		SAVE_MANAGER.SAVE_PATH + ".tmp",
		SAVE_MANAGER.SAVE_PATH + ".bak.tmp"
	]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Save progression integrity test failed: " + description)
