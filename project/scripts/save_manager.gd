extends RefCounted

const SAVE_PATH := "user://eternia_save.json"
const SAVE_VERSION := 1


static func save_game(player_position: Vector2, collected_shards: Array[String]) -> bool:
	var payload := {
		"schema_version": SAVE_VERSION,
		"player_position": {
			"x": player_position.x,
			"y": player_position.y
		},
		"collected_shards": collected_shards,
		"saved_at_unix": Time.get_unix_time_from_system()
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Unable to open local save file for writing.")
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	return true


static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Unable to open local save file.")
		return {}
	var parser := JSON.new()
	var parse_result := parser.parse(file.get_as_text())
	if parse_result != OK or typeof(parser.data) != TYPE_DICTIONARY:
		push_warning("Save file is invalid; starting a fresh journey.")
		return {}
	var payload: Dictionary = parser.data
	if int(payload.get("schema_version", 0)) != SAVE_VERSION:
		push_warning("Save file version is unsupported; starting a fresh journey.")
		return {}
	if typeof(payload.get("player_position", {})) != TYPE_DICTIONARY:
		return {}
	if typeof(payload.get("collected_shards", [])) != TYPE_ARRAY:
		return {}
	return payload
