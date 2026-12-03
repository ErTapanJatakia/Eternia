extends SceneTree

const SAVE_MANAGER := preload("res://scripts/save_manager.gd")
const SAVE_PATH := "user://eternia_save.json"
const BACKUP_PATH := SAVE_PATH + ".bak"
const TEMP_PATH := SAVE_PATH + ".tmp"
const BACKUP_TEMP_PATH := SAVE_PATH + ".bak.tmp"

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_cleanup()
	_expect(SAVE_MANAGER.save_game(Vector2(100.0, 200.0), ["shard_00"], {"schema_version": 4}), "initial save succeeds")
	_expect(SAVE_MANAGER.save_game(Vector2(300.0, 400.0), ["shard_00", "shard_01"], {"schema_version": 4}), "second save succeeds and stages backup")
	_expect(_write_text(SAVE_PATH, "{broken"), "corrupt primary fixture written")
	var recovered := SAVE_MANAGER.load_game()
	var recovered_position: Dictionary = recovered.get("player_position", {})
	_expect(not recovered.is_empty(), "valid backup recovers after primary corruption")
	_expect(float(recovered_position.get("x", -1.0)) == 100.0, "backup retains previous player position")
	_expect(recovered.get("collected_shards", []) == ["shard_00"], "backup retains previous shard progress")
	_expect(not SAVE_MANAGER.save_game(Vector2(500.0, 600.0), [], {"schema_version": 4}), "invalid primary is not rotated into backup")
	_expect(_read_text(SAVE_PATH) == "{broken", "failed save leaves invalid primary untouched")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 1,
		"player_position": {"x": 12.0, "y": 34.0},
		"collected_shards": ["shard_02"]
	})), "legacy envelope fixture written")
	var legacy := SAVE_MANAGER.load_game()
	var legacy_state: Variant = legacy.get("gameplay_state", null)
	_expect(legacy_state is Dictionary, "legacy envelope initializes gameplay state")
	if legacy_state is Dictionary:
		_expect(legacy_state.is_empty(), "legacy gameplay state defaults empty")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 55.0, "y": 66.0},
		"collected_shards": ["shard_03"],
		"gameplay_state": {"schema_version": 4}
	})), "valid primary fixture written")
	_expect(_write_text(BACKUP_PATH, "{invalid backup"), "malformed backup fixture written")
	var primary_preferred := SAVE_MANAGER.load_game()
	var primary_position: Dictionary = primary_preferred.get("player_position", {})
	_expect(float(primary_position.get("x", -1.0)) == 55.0, "valid primary takes precedence over malformed backup")
	_expect(_write_text(SAVE_PATH, "{invalid primary"), "malformed primary fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "malformed primary and backup fail closed")
	_expect(_write_text(BACKUP_PATH, JSON.stringify({
		"schema_version": 99,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": {}
	})), "future-schema backup fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "unsupported future schema backup is rejected")
	_cleanup()
	print("ETERNIA save-manager recovery tests completed.")
	quit(1 if failed else 0)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Save-manager test failed: " + description)


func _write_text(path: String, value: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(value)
	file.flush()
	return true


func _read_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func _cleanup() -> void:
	for path in [SAVE_PATH, BACKUP_PATH, TEMP_PATH, BACKUP_TEMP_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
