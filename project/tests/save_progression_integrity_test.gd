extends SceneTree

const SAVE_MANAGER := preload("res://scripts/save_manager.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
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
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 2, "enemies": full_living_roster}), "cleared quest stage rejects a roster containing living enemies")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1, "enemies": full_defeated_roster}), "active hunt rejects an encounter with no living enemies")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 2, "enemies": [full_defeated_roster[0]]}), "cleared quest stage rejects a truncated enemy roster")
	_expect(not SAVE_MANAGER._is_valid_gameplay_state({"schema_version": 4, "quest_stage": 1}), "quest stage rejects a missing enemy roster")

	print("ETERNIA save progression integrity tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Save progression integrity test failed: " + description)
