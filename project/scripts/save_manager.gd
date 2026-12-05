extends RefCounted

const SAVE_PATH := "user://eternia_save.json"
const SAVE_VERSION := 2
const MAX_SAVE_FILE_BYTES := 262144


static func save_game(player_position: Vector2, collected_shards: Array[String], gameplay_state: Dictionary = {}) -> bool:
	if not _is_number(player_position.x) or not _is_number(player_position.y):
		push_warning("Refusing to save non-finite player coordinates.")
		return false
	if not _is_valid_shard_list(collected_shards):
		push_warning("Refusing to save invalid collected-shard identifiers.")
		return false
	if not _is_valid_gameplay_state(gameplay_state):
		push_warning("Refusing to save malformed or unsupported gameplay state.")
		return false
	var payload := {
		"schema_version": SAVE_VERSION,
		"player_position": {"x": player_position.x, "y": player_position.y},
		"collected_shards": collected_shards,
		"gameplay_state": gameplay_state,
		"saved_at_unix": Time.get_unix_time_from_system()
	}
	var serialized_payload := JSON.stringify(payload)
	if serialized_payload.to_utf8_buffer().size() > MAX_SAVE_FILE_BYTES:
		push_warning("Refusing to write a save payload larger than the supported limit.")
		return false
	var temporary_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_warning("Unable to open temporary save file.")
		return false
	file.store_string(serialized_payload)
	file.flush()
	var write_error := file.get_error()
	file = null
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
		push_warning("Unable to flush the staged save; existing save was not replaced.")
		return false
	var staged_payload := _read_valid_payload(temporary_path)
	var expected_parser := JSON.new()
	var expected_parse_error := expected_parser.parse(serialized_payload)
	var expected_payload: Variant = expected_parser.data
	if staged_payload.is_empty() or expected_parse_error != OK or not (expected_payload is Dictionary) or staged_payload != expected_payload:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
		push_warning("Staged save failed read-back integrity validation; existing save was not replaced.")
		return false
	var absolute_temp := ProjectSettings.globalize_path(temporary_path)
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		var backup_path := SAVE_PATH + ".bak"
		var backup_temp_path := SAVE_PATH + ".bak.tmp"
		var absolute_backup := ProjectSettings.globalize_path(backup_path)
		var absolute_backup_temp := ProjectSettings.globalize_path(backup_temp_path)
		var existing_primary_valid := not _read_valid_payload(SAVE_PATH).is_empty()
		if not existing_primary_valid:
			# A valid backup may have been used to recover this journey. Preserve it
			# while replacing the corrupt primary with the already verified staged save.
			if _read_valid_payload(backup_path).is_empty():
				_remove_file_if_exists(temporary_path)
				push_warning("Invalid primary save has no valid backup; refusing replacement.")
				return false
		else:
			if FileAccess.file_exists(backup_temp_path):
				DirAccess.remove_absolute(absolute_backup_temp)
			var backup_copy_error := DirAccess.copy_absolute(absolute_save, absolute_backup_temp)
			if backup_copy_error != OK:
				_remove_file_if_exists(backup_temp_path)
				_remove_file_if_exists(temporary_path)
				push_warning("Unable to stage a verified backup; existing save was not replaced.")
				return false
			var staged_backup := _read_valid_payload(backup_temp_path)
			if staged_backup.is_empty():
				_remove_file_if_exists(backup_temp_path)
				_remove_file_if_exists(temporary_path)
				push_warning("Staged backup failed validation; existing save was not replaced.")
				return false
			if FileAccess.file_exists(backup_path):
				var backup_remove_error := DirAccess.remove_absolute(absolute_backup)
				if backup_remove_error != OK:
					_remove_file_if_exists(backup_temp_path)
					_remove_file_if_exists(temporary_path)
					push_warning("Unable to rotate the previous backup; existing save was not replaced.")
					return false
			var backup_rename_error := DirAccess.rename_absolute(absolute_backup_temp, absolute_backup)
			if backup_rename_error != OK:
				_remove_file_if_exists(backup_temp_path)
				_remove_file_if_exists(temporary_path)
				push_warning("Unable to finalize the backup; existing save was not replaced.")
				return false
	var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if rename_error != OK:
		_remove_file_if_exists(temporary_path)
		push_warning("Unable to atomically replace save file; staged temporary save removed.")
		return false
	return true


static func load_game() -> Dictionary:
	var payload := _read_valid_payload(SAVE_PATH)
	if not payload.is_empty():
		return payload
	if FileAccess.file_exists(SAVE_PATH):
		push_warning("Primary save is invalid; attempting backup recovery.")
	return _load_backup()


static func _load_backup() -> Dictionary:
	var backup_path := SAVE_PATH + ".bak"
	var payload := _read_valid_payload(backup_path)
	if payload.is_empty() and FileAccess.file_exists(backup_path):
		push_warning("Backup save is invalid and cannot be recovered.")
	return payload


static func _read_valid_payload(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	if file.get_length() > MAX_SAVE_FILE_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	var payload: Dictionary = parser.data
	var version_value: Variant = payload.get("schema_version", 0)
	if not _is_number(version_value):
		return {}
	var version_number := float(version_value)
	if version_number != floorf(version_number):
		return {}
	var version := int(version_number)
	if version < 1 or version > SAVE_VERSION:
		return {}
	# The timestamp is optional for legacy/test fixtures, but if present it must
	# retain the numeric epoch type written by this save manager.
	if payload.has("saved_at_unix"):
		var saved_at_value: Variant = payload.saved_at_unix
		if not _is_number(saved_at_value) or float(saved_at_value) < 0.0:
			return {}
	var position_data: Variant = payload.get("player_position", {})
	var shard_data: Variant = payload.get("collected_shards", [])
	if not (position_data is Dictionary) or not (shard_data is Array):
		return {}
	if not _is_number(position_data.get("x")) or not _is_number(position_data.get("y")):
		return {}
	if not _is_valid_shard_list(shard_data):
		return {}
	var gameplay_data: Variant = payload.get("gameplay_state", {})
	if version == 1:
		payload["gameplay_state"] = {}
	elif not (gameplay_data is Dictionary) or not _is_valid_gameplay_state(gameplay_data):
		return {}
	return payload


static func _remove_file_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func _is_number(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return is_finite(float(value))


static func _is_valid_gameplay_state(state: Dictionary) -> bool:
	if state.is_empty():
		return true
	if not _is_json_safe(state):
		return false
	var version_value: Variant = state.get("schema_version", null)
	if not _is_integer_in_range(version_value, 2, 4):
		return false
	var region_index_value: Variant = state.get("region_index", 0)
	if not _is_integer_in_range(region_index_value, 0, 4):
		return false
	var region_index := int(region_index_value)
	var integer_ranges := {
		"level": Vector2i(1, 99),
		"xp": Vector2i(0, 100000),
		"xp_to_next": Vector2i(100, 10000),
		"player_health": Vector2i(1, 100),
		"quest_stage": Vector2i(0, 2),
		"defeated_total": Vector2i(0, 100000),
		"weapon_tier": Vector2i(0, 3),
		"armor_tier": Vector2i(0, 3)
	}
	for field in integer_ranges:
		if state.has(field):
			var limits: Vector2i = integer_ranges[field]
			if not _is_integer_in_range(state[field], limits.x, limits.y):
				return false
	# Progression fields form one invariant: accepting only a subset can load a
	# mixed snapshot (for example level 12 with the default level-1 XP threshold),
	# which the next normal gameplay save would then reject.
	var has_level := state.has("level")
	var has_xp := state.has("xp")
	var has_xp_threshold := state.has("xp_to_next")
	if (has_level or has_xp or has_xp_threshold) and not (has_level and has_xp and has_xp_threshold):
		return false
	if has_level:
		var expected_xp_threshold := 100 + (int(state.level) - 1) * 50
		if int(state.xp_to_next) != expected_xp_threshold or int(state.xp) >= int(state.xp_to_next):
			return false
	if state.has("inventory"):
		var inventory_value: Variant = state.inventory
		if not (inventory_value is Dictionary):
			return false
		for item_id in ["continuum_dust", "field_ration", "shard_fragment"]:
			if inventory_value.has(item_id) and not _is_integer_in_range(inventory_value[item_id], 0, 999999):
				return false
	var region_enemy_health := 2 + region_index
	if state.has("enemies"):
		var enemies_value: Variant = state.enemies
		if not (enemies_value is Array) or enemies_value.size() > 3:
			return false
		for enemy_value in enemies_value:
			if not (enemy_value is Dictionary):
				return false
			if enemy_value.has("health") and not _is_integer_in_range(enemy_value.health, 0, region_enemy_health):
				return false
			if enemy_value.has("alive") and typeof(enemy_value.alive) != TYPE_BOOL:
				return false
			if enemy_value.has("health") and enemy_value.has("alive"):
				if (int(enemy_value.health) > 0) != bool(enemy_value.alive):
					return false
			if version_value >= 3:
				if enemy_value.has("x") and (not _is_number(enemy_value.x) or float(enemy_value.x) < 28.0 or float(enemy_value.x) > 1252.0):
					return false
				if enemy_value.has("y") and (not _is_number(enemy_value.y) or float(enemy_value.y) < 155.0 or float(enemy_value.y) > 692.0):
					return false
	# Schema-v4 quest stage and enemy roster are one semantic snapshot. A
	# cleared gate must never load with live enemies, and an uncleared objective
	# must not be restored with an already-empty encounter. The runtime always
	# serializes all three regional enemies; reject truncated rosters rather
	# than allowing load_state() to respawn missing enemies behind an open gate.
	if int(version_value) >= 4 and state.has("quest_stage"):
		if not state.has("enemies") or not (state.enemies is Array) or state.enemies.size() != 3:
			return false
		var living_enemy_count := 0
		for quest_enemy in state.enemies:
			# Schema-v4 quest snapshots must persist the complete runtime enemy
			# tuple. Defaults here could otherwise turn truncated data into a
			# plausible but incorrect encounter during load_state().
			if not quest_enemy.has("health") or not quest_enemy.has("alive") or not quest_enemy.has("x") or not quest_enemy.has("y"):
				return false
			var quest_enemy_health := int(quest_enemy.health)
			var quest_enemy_alive := bool(quest_enemy.alive) and quest_enemy_health > 0
			if quest_enemy_alive:
				living_enemy_count += 1
		if int(state.quest_stage) == 2 and living_enemy_count != 0:
			return false
		# Players may defeat the regional enemies before speaking to the guide.
		# Stage 0 still means "speak to the guide", so an empty encounter is
		# legitimate there; stage 1 means an active hunt and must have a target.
		if int(state.quest_stage) == 1 and living_enemy_count == 0:
			return false
	return true


static func _is_integer_in_range(value: Variant, minimum: int, maximum: int) -> bool:
	if not _is_number(value):
		return false
	var numeric_value := float(value)
	return numeric_value == floorf(numeric_value) and numeric_value >= minimum and numeric_value <= maximum


static func _is_json_safe(value: Variant) -> bool:
	match typeof(value):
		TYPE_NIL, TYPE_BOOL, TYPE_STRING, TYPE_INT:
			return true
		TYPE_FLOAT:
			return is_finite(float(value))
		TYPE_ARRAY:
			for item in value:
				if not _is_json_safe(item):
					return false
			return true
		TYPE_DICTIONARY:
			for key in value:
				if not (key is String) or not _is_json_safe(value[key]):
					return false
			return true
		_:
			return false


static func _is_valid_shard_list(shards: Array) -> bool:
	if shards.size() > 5:
		return false
	var allowed_ids := ["shard_00", "shard_01", "shard_02", "shard_03", "shard_04"]
	var seen: Dictionary = {}
	for shard_id in shards:
		if not (shard_id is String) or not allowed_ids.has(shard_id) or seen.has(shard_id):
			return false
		seen[shard_id] = true
	return true
