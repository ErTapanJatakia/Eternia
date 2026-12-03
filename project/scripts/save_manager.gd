extends RefCounted

const SAVE_PATH := "user://eternia_save.json"
const SAVE_VERSION := 2


static func save_game(player_position: Vector2, collected_shards: Array[String], gameplay_state: Dictionary = {}) -> bool:
	var payload := {
		"schema_version": SAVE_VERSION,
		"player_position": {"x": player_position.x, "y": player_position.y},
		"collected_shards": collected_shards,
		"gameplay_state": gameplay_state,
		"saved_at_unix": Time.get_unix_time_from_system()
	}
	var temporary_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_warning("Unable to open temporary save file.")
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	file = null
	var absolute_temp := ProjectSettings.globalize_path(temporary_path)
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		var backup_path := SAVE_PATH + ".bak"
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
		DirAccess.copy_absolute(absolute_save, ProjectSettings.globalize_path(backup_path))
	var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if rename_error != OK:
		push_warning("Unable to atomically replace save file; temporary save retained.")
		return false
	return true


static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Unable to open local save file.")
		return _load_backup()
	var parser := JSON.new()
	var parse_result := parser.parse(file.get_as_text())
	if parse_result != OK or typeof(parser.data) != TYPE_DICTIONARY:
		push_warning("Save file is invalid; attempting backup recovery.")
		return _load_backup()
	var payload: Dictionary = parser.data
	if int(payload.get("schema_version", 0)) < 1 or int(payload.get("schema_version", 0)) > SAVE_VERSION:
		push_warning("Save file version is unsupported.")
		return _load_backup()
	if typeof(payload.get("player_position", {})) != TYPE_DICTIONARY or typeof(payload.get("collected_shards", [])) != TYPE_ARRAY:
		return _load_backup()
	if int(payload.get("schema_version", 1)) == 1:
		payload["gameplay_state"] = {}
	return payload


static func _load_backup() -> Dictionary:
	var backup_path := SAVE_PATH + ".bak"
	if not FileAccess.file_exists(backup_path):
		return {}
	var file := FileAccess.open(backup_path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	var payload: Dictionary = parser.data
	if int(payload.get("schema_version", 0)) < 1 or int(payload.get("schema_version", 0)) > SAVE_VERSION:
		return {}
	return payload
