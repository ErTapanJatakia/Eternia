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
	print("ETERNIA save progression integrity tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Save progression integrity test failed: " + description)
