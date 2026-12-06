extends SceneTree

const SAVE_MANAGER := preload("res://scripts/save_manager.gd")
const GAMEPLAY := preload("res://scripts/gameplay_systems.gd")
const SAVE_PATH := "user://eternia_save.json"
const BACKUP_PATH := SAVE_PATH + ".bak"
const TEMP_PATH := SAVE_PATH + ".tmp"
const BACKUP_TEMP_PATH := SAVE_PATH + ".bak.tmp"
const PRESERVED_PATH := SAVE_PATH + ".preserved"

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_cleanup()
	_expect(not SAVE_MANAGER._is_number(INF), "positive infinity is not a valid save coordinate")
	_expect(not SAVE_MANAGER._is_number(-INF), "negative infinity is not a valid save coordinate")
	_expect(not SAVE_MANAGER._is_number(NAN), "NaN is not a valid save coordinate")
	_expect(SAVE_MANAGER._is_number(12), "integer coordinates remain valid")
	_expect(SAVE_MANAGER._is_number(12.5), "finite floating-point coordinates remain valid")
	var canonical_progression_state := {
		"schema_version": 4,
		"region_index": 0,
		"level": 12,
		"xp": 25,
		"xp_to_next": 650,
		"player_health": 75,
		"quest_stage": 1,
		"defeated_total": 10,
		"weapon_tier": 2,
		"armor_tier": 1,
		"inventory": {"continuum_dust": 55, "field_ration": 3, "shard_fragment": 4},
		"enemies": [
			{"health": 2, "alive": true, "x": 500.0, "y": 300.0},
			{"health": 0, "alive": false, "x": 760.0, "y": 400.0},
			{"health": 2, "alive": true, "x": 980.0, "y": 300.0}
		]
	}
	_expect(SAVE_MANAGER._is_valid_gameplay_state(canonical_progression_state), "canonical level-12 progression and consistent live/defeated enemies remain valid")

	# Cross-module regression: the runtime's terminal level-99 state must be
	# accepted by the save validator after a large XP award.
	var capped_progression = GAMEPLAY.new()
	capped_progression.level = 98
	capped_progression.xp = 0
	capped_progression.xp_to_next = 4950
	capped_progression._add_xp(100000)
	var capped_progression_state: Dictionary = capped_progression.to_dict()
	_expect(capped_progression.level == 99 and capped_progression.xp_to_next == 5000, "large XP award produces the supported terminal level and threshold")
	_expect(capped_progression.xp >= 0 and capped_progression.xp < capped_progression.xp_to_next, "terminal XP remains below the level-99 threshold")
	_expect(SAVE_MANAGER._is_valid_gameplay_state(capped_progression_state), "runtime-generated level-99 state is accepted by semantic save validation")
	capped_progression._add_xp(1000)
	_expect(capped_progression.to_dict() == capped_progression_state, "additional XP cannot mutate the saveable terminal progression state")
	var invalid_terminal_state: Dictionary = capped_progression_state.duplicate(true)
	invalid_terminal_state["xp"] = invalid_terminal_state["xp_to_next"]
	_expect(not SAVE_MANAGER._is_valid_gameplay_state(invalid_terminal_state), "semantic save validation rejects terminal XP at or above the threshold")
	_expect(not SAVE_MANAGER.save_game(Vector2(INF, 200.0), [], {}), "save refuses infinite player coordinates")
	_expect(not FileAccess.file_exists(SAVE_PATH), "rejected non-finite save does not create a primary file")
	_expect(SAVE_MANAGER.save_game(Vector2(100.0, 200.0), ["shard_00"], capped_progression_state), "initial save persists runtime-generated capped progression")
	var first_readback := SAVE_MANAGER.load_game()
	var first_position: Dictionary = first_readback.get("player_position", {})
	var first_gameplay: Dictionary = first_readback.get("gameplay_state", {})
	_expect(int(first_readback.get("schema_version", 0)) == 2, "initial save read-back preserves the envelope schema")
	_expect(is_equal_approx(float(first_position.get("x", -1.0)), 100.0) and is_equal_approx(float(first_position.get("y", -1.0)), 200.0), "initial save read-back preserves player coordinates")
	_expect(first_readback.get("collected_shards", []) == ["shard_00"], "initial save read-back preserves shard identifiers")
	_expect(int(first_gameplay.get("schema_version", 0)) == 4, "initial save read-back preserves gameplay state")
	_expect(_gameplay_snapshots_match(capped_progression_state, first_gameplay), "save/load round-trip preserves runtime-generated level-99 progression, inventory and enemy state")
	_expect(SAVE_MANAGER._is_number(first_readback.get("saved_at_unix")), "initial save read-back preserves a finite timestamp")
	_expect(not FileAccess.file_exists(TEMP_PATH), "successful initial save leaves no temporary file")
	_expect(SAVE_MANAGER.save_game(Vector2(300.0, 400.0), ["shard_00", "shard_01"], {"schema_version": 4}), "second save stages backup")
	_expect(SAVE_MANAGER.save_game(Vector2(500.0, 600.0), ["shard_00", "shard_01", "shard_02"], {"schema_version": 4}), "third save rotates backup")

	var preserved_primary := _read_text(SAVE_PATH)
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_99"], {"schema_version": 4}), "save rejects unknown shard identifiers")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "unknown shard input leaves existing primary save untouched")
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00", "shard_00"], {"schema_version": 4}), "save rejects duplicate shard identifiers")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "duplicate shard input leaves existing primary save untouched")
	var oversized_state := {"schema_version": 4, "padding": "x".repeat(270000)}
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], oversized_state), "save rejects oversized serialized payload before writing")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "oversized gameplay state leaves existing primary save untouched")
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], {"schema_version": "4"}), "save rejects string gameplay schema versions")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "string gameplay schema rejection preserves existing primary")
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], {"schema_version": 4.5}), "save rejects fractional gameplay schema versions")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "fractional gameplay schema rejection preserves existing primary")
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], {"schema_version": 99}), "save rejects unsupported future gameplay schema versions")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "unsupported gameplay schema rejection preserves existing primary")
	var malformed_gameplay_states: Array[Dictionary] = [
		{"schema_version": 4, "level": 1.5},
		{"schema_version": 4, "level": 2, "xp": 0, "xp_to_next": 100},
		{"schema_version": 4, "level": 1, "xp": 100, "xp_to_next": 100},
		{"schema_version": 4, "region_index": "north"},
		{"schema_version": 4, "region_index": ["invalid"]},
		{"schema_version": 4, "xp": -1},
		{"schema_version": 4, "xp_to_next": 99},
		{"schema_version": 4, "player_health": 101},
		{"schema_version": 4, "quest_stage": 3},
		{"schema_version": 4, "weapon_tier": 4},
		{"schema_version": 4, "armor_tier": 1.25},
		{"schema_version": 4, "inventory": {"field_ration": 1.5}},
		{"schema_version": 4, "inventory": "invalid"},
		{"schema_version": 4, "enemies": [{"health": 2.5, "alive": true}]},
		{"schema_version": 4, "enemies": [{"health": 0, "alive": true}]},
		{"schema_version": 4, "enemies": [{"health": 1, "alive": false}]},
		{"schema_version": 4, "enemies": [{"health": 2, "alive": "yes"}]},
		{"schema_version": 4, "enemies": [{"health": 2, "alive": true, "x": 2000.0}]}
	]
	for malformed_state in malformed_gameplay_states:
		_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], malformed_state), "save rejects malformed gameplay field values: " + str(malformed_state))
		_expect(_read_text(SAVE_PATH) == preserved_primary, "malformed gameplay field rejection preserves existing primary")
	_expect(not SAVE_MANAGER.save_game(Vector2(600.0, 650.0), ["shard_00"], {"schema_version": 4, "nested": {"unsafe": NAN}}), "save rejects non-finite values nested in gameplay state")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "non-finite nested gameplay value rejection preserves existing primary")
	_expect(not FileAccess.file_exists(TEMP_PATH), "rejected gameplay payloads do not leave staged primary files")
	_expect(not FileAccess.file_exists(BACKUP_TEMP_PATH), "rejected gameplay payloads do not leave staged backup files")

	# Force backup finalization to fail with a directory occupying the backup path.
	# A rejected rotation must preserve the primary and clean both staged files.
	var preserved_backup := _read_text(BACKUP_PATH)
	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	var backup_blocker_created := DirAccess.make_dir_absolute(ProjectSettings.globalize_path(BACKUP_PATH)) == OK
	_expect(backup_blocker_created, "backup-path blocker directory is created for I/O failure injection")
	_expect(not SAVE_MANAGER.save_game(Vector2(650.0, 675.0), ["shard_00"], {"schema_version": 4}), "save rejects backup finalization when backup path cannot be replaced")
	_expect(_read_text(SAVE_PATH) == preserved_primary, "backup finalization failure leaves existing primary byte-for-byte unchanged")
	_expect(not FileAccess.file_exists(TEMP_PATH), "backup finalization failure removes staged primary temporary file")
	_expect(not FileAccess.file_exists(BACKUP_TEMP_PATH), "backup finalization failure removes staged backup temporary file")
	if backup_blocker_created:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	_expect(_write_text(BACKUP_PATH, preserved_backup), "previous valid backup is restored after the injected failure")
	_expect(_write_text(SAVE_PATH, "{broken"), "corrupt primary fixture written")
	var recovered := SAVE_MANAGER.load_game()
	var recovered_position: Dictionary = recovered.get("player_position", {})
	_expect(not recovered.is_empty(), "valid backup recovers after primary corruption")
	_expect(float(recovered_position.get("x", -1.0)) == 300.0, "rotated backup retains immediately previous player position")
	_expect(recovered.get("collected_shards", []) == ["shard_00", "shard_01"], "rotated backup retains immediately previous shard progress")
	_expect(SAVE_MANAGER.save_game(Vector2(700.0, 800.0), [], {"schema_version": 4}), "valid staged save repairs a corrupt primary when a valid backup exists")
	var repaired_primary := SAVE_MANAGER.load_game()
	_expect(float(repaired_primary.get("player_position", {}).get("x", -1.0)) == 700.0, "repaired primary becomes the active save")
	_expect(float(SAVE_MANAGER._read_valid_payload(BACKUP_PATH).get("player_position", {}).get("x", -1.0)) == 300.0, "primary repair preserves the last known-good backup")
	_expect(not FileAccess.file_exists(TEMP_PATH) and not FileAccess.file_exists(BACKUP_TEMP_PATH), "successful primary repair leaves no staging files")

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

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(77.0, ["shard_04"]))), "valid backup for malformed-coordinate test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": "not-a-number", "y": 66.0},
		"collected_shards": [],
		"gameplay_state": {}
	})), "malformed-coordinate primary fixture written")
	var coordinate_recovery := SAVE_MANAGER.load_game()
	_expect(float(coordinate_recovery.get("player_position", {}).get("x", -1.0)) == 77.0, "nonnumeric coordinates are rejected and valid backup is used")

	# Envelope timestamps are optional for legacy saves, but malformed values must
	# not be silently accepted as trusted save metadata.
	for invalid_timestamp in ["yesterday", -1, true]:
		_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(78.0, ["shard_04"]))), "valid backup for malformed timestamp fixture written")
		var timestamp_payload := _valid_payload(1.0, [])
		timestamp_payload["saved_at_unix"] = invalid_timestamp
		_expect(_write_text(SAVE_PATH, JSON.stringify(timestamp_payload)), "malformed timestamp primary fixture written")
		var timestamp_recovery := SAVE_MANAGER.load_game()
		_expect(float(timestamp_recovery.get("player_position", {}).get("x", -1.0)) == 78.0, "invalid saved_at_unix value is rejected and valid backup is recovered: " + str(invalid_timestamp))
		_expect(SAVE_MANAGER._is_number(SAVE_MANAGER._read_valid_payload(BACKUP_PATH).get("saved_at_unix", 0)), "timestamp recovery leaves the valid backup readable")
	_expect(_write_text(SAVE_PATH, JSON.stringify(_valid_payload(79.0, ["shard_04"]))), "timestamp-absent legacy-compatible primary fixture written")
	_expect(float(SAVE_MANAGER.load_game().get("player_position", {}).get("x", -1.0)) == 79.0, "save envelopes without an optional timestamp remain backward compatible")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(88.0, ["shard_04"]))), "valid backup for malformed-shard test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [42],
		"gameplay_state": {}
	})), "malformed-shard primary fixture written")
	var shard_recovery := SAVE_MANAGER.load_game()
	_expect(float(shard_recovery.get("player_position", {}).get("x", -1.0)) == 88.0, "non-string shard identifiers are rejected and valid backup is used")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(89.0, ["shard_04"]))), "valid backup for unknown-shard test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": ["shard_99"],
		"gameplay_state": {}
	})), "unknown-shard primary fixture written")
	var unknown_shard_recovery := SAVE_MANAGER.load_game()
	_expect(float(unknown_shard_recovery.get("player_position", {}).get("x", -1.0)) == 89.0, "unknown shard identifiers are rejected and valid backup is used")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(90.0, ["shard_04"]))), "valid backup for duplicate-shard test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": ["shard_00", "shard_00"],
		"gameplay_state": {}
	})), "duplicate-shard primary fixture written")
	var duplicate_shard_recovery := SAVE_MANAGER.load_game()
	_expect(float(duplicate_shard_recovery.get("player_position", {}).get("x", -1.0)) == 90.0, "duplicate shard identifiers are rejected and valid backup is used")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(91.0, ["shard_04"]))), "valid backup for oversized-shard test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": ["shard_00", "shard_01", "shard_02", "shard_03", "shard_04", "shard_00"],
		"gameplay_state": {}
	})), "oversized-shard primary fixture written")
	var oversized_shard_recovery := SAVE_MANAGER.load_game()
	_expect(float(oversized_shard_recovery.get("player_position", {}).get("x", -1.0)) == 91.0, "shard list exceeding the five-item game limit is rejected")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(92.0, ["shard_04"]))), "valid backup for oversized-payload test written")
	var oversized_payload := _valid_payload(1.0, [])
	oversized_payload["padding"] = "x".repeat(270000)
	_expect(_write_text(SAVE_PATH, JSON.stringify(oversized_payload)), "oversized primary fixture written")
	var oversized_payload_recovery := SAVE_MANAGER.load_game()
	_expect(float(oversized_payload_recovery.get("player_position", {}).get("x", -1.0)) == 92.0, "oversized save payload is rejected and valid backup is used")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(99.0, ["shard_04"]))), "valid backup for malformed-gameplay test written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": ["invalid"]
	})), "malformed-gameplay primary fixture written")
	var gameplay_recovery := SAVE_MANAGER.load_game()
	_expect(float(gameplay_recovery.get("player_position", {}).get("x", -1.0)) == 99.0, "non-dictionary gameplay payload is rejected and valid backup is used")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(100.0, ["shard_03"]))), "valid backup for unsupported gameplay schema fixture written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": {"schema_version": 99}
	})), "unsupported gameplay schema primary fixture written")
	var unsupported_gameplay_recovery := SAVE_MANAGER.load_game()
	_expect(float(unsupported_gameplay_recovery.get("player_position", {}).get("x", -1.0)) == 100.0, "unsupported gameplay schema primary is rejected and valid backup is recovered")

	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(101.0, ["shard_01"]))), "valid backup for semantically malformed gameplay fixture written")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 2,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": {"schema_version": 4, "level": 1.5}
	})), "fractional gameplay-level primary fixture written")
	var malformed_field_recovery := SAVE_MANAGER.load_game()
	_expect(float(malformed_field_recovery.get("player_position", {}).get("x", -1.0)) == 101.0, "semantically malformed gameplay fields are rejected and valid backup is recovered")

	# Quest-stage and enemy-roster semantics must survive envelope recovery.
	_expect(SAVE_MANAGER._is_valid_gameplay_state(_quest_snapshot(0, 0)), "stage-0 snapshot with all enemies defeated remains valid")
	_expect(SAVE_MANAGER._is_valid_gameplay_state(_quest_snapshot(1, 1)), "stage-1 snapshot with a living enemy remains valid")
	_expect(SAVE_MANAGER._is_valid_gameplay_state(_quest_snapshot(2, 0)), "stage-2 snapshot with all enemies defeated remains valid")

	var malformed_recovery_cases: Array[Dictionary] = [
		{"schema_version": 4, "inventory": ["not", "a", "dictionary"]},
		{"schema_version": 4, "level": 2, "xp": 0, "xp_to_next": 100},
		{"schema_version": 4, "level": 1, "xp": 100, "xp_to_next": 100},
		{"schema_version": 4, "enemies": [{"health": 2, "alive": "true", "x": 500.0, "y": 400.0}]},
		{"schema_version": 4, "enemies": [{"health": 0, "alive": true, "x": 500.0, "y": 400.0}]},
		{"schema_version": 4, "enemies": [{"health": 1, "alive": false, "x": 500.0, "y": 400.0}]},
		{"schema_version": 4, "enemies": [{"health": 3, "alive": true, "x": 500.0, "y": 400.0}]},
		{"schema_version": 4, "enemies": [{"health": 2, "alive": true, "x": 1300.0, "y": 400.0}]},
		_quest_snapshot(1, 0),
		_quest_snapshot(2, 1),
		{"schema_version": 4, "quest_stage": 0, "enemies": [_quest_enemy(true), _quest_enemy(false)]},
		{"schema_version": 4, "quest_stage": 0, "enemies": [_quest_enemy(false), _quest_enemy(false), {"health": 0, "alive": false, "x": 500.0}]}
	]
	var recovery_fixture_x := 102.0
	for malformed_state in malformed_recovery_cases:
		_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(recovery_fixture_x, ["shard_02"]))), "valid backup for malformed gameplay subfield fixture written")
		_expect(_write_text(SAVE_PATH, JSON.stringify({
			"schema_version": 2,
			"player_position": {"x": 1.0, "y": 2.0},
			"collected_shards": [],
			"gameplay_state": malformed_state
		})), "semantically malformed gameplay subfield primary fixture written")
		var subfield_recovery := SAVE_MANAGER.load_game()
		_expect(float(subfield_recovery.get("player_position", {}).get("x", -1.0)) == recovery_fixture_x, "invalid gameplay inventory/enemy field is rejected and valid backup is recovered: " + str(malformed_state))
		recovery_fixture_x += 1.0

	# A missing primary is a distinct recovery case from a corrupt primary:
	# the backup must remain independently loadable after an interrupted deletion.
	_expect(_write_text(BACKUP_PATH, JSON.stringify(_valid_payload(111.0, ["shard_02"]))), "valid backup for missing-primary recovery fixture written")
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	var missing_primary_recovery := SAVE_MANAGER.load_game()
	_expect(float(missing_primary_recovery.get("player_position", {}).get("x", -1.0)) == 111.0, "valid backup is recovered when the primary save is absent")

	_expect(_write_text(SAVE_PATH, "{invalid primary"), "malformed primary fixture written")
	_expect(_write_text(BACKUP_PATH, "{invalid backup"), "malformed backup fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "malformed primary and backup fail closed")
	_expect(not SAVE_MANAGER.save_game(Vector2(700.0, 800.0), [], {"schema_version": 4}), "save refuses primary repair when both primary and backup are invalid")
	_expect(_read_text(SAVE_PATH) == "{invalid primary", "failed repair preserves the invalid primary for forensic recovery")

	_expect(_write_text(BACKUP_PATH, JSON.stringify({
		"schema_version": 99,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": {}
	})), "future-schema backup fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "unsupported future schema backup is rejected")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": "2",
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": [],
		"gameplay_state": {}
	})), "string schema version fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "string schema versions are rejected")
	_expect(_write_text(SAVE_PATH, JSON.stringify({
		"schema_version": 1.5,
		"player_position": {"x": 1.0, "y": 2.0},
		"collected_shards": []
	})), "fractional schema version fixture written")
	_expect(SAVE_MANAGER.load_game().is_empty(), "fractional schema versions are rejected")

	# Simulate failure of the final primary-file rename without destroying the
	# prior save: move it aside, occupy the destination with a directory, and
	# verify the staged replacement is cleaned up.
	_expect(_write_text(SAVE_PATH, JSON.stringify(_valid_payload(123.0, ["shard_02"]))), "valid primary is prepared for finalization failure")
	var preserved_before_finalize := _read_text(SAVE_PATH)
	var moved_primary := DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH), ProjectSettings.globalize_path(PRESERVED_PATH)) == OK
	_expect(moved_primary, "existing primary is safely moved aside for finalization failure injection")
	var primary_blocker_created := DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SAVE_PATH)) == OK
	_expect(primary_blocker_created, "primary destination blocker directory is created")
	_expect(not SAVE_MANAGER.save_game(Vector2(321.0, 432.0), ["shard_02"], {"schema_version": 4}), "save rejects primary finalization when destination is not replaceable")
	_expect(not FileAccess.file_exists(TEMP_PATH), "primary finalization failure removes staged temporary save")
	_expect(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(SAVE_PATH)), "primary destination blocker remains untouched after failed replacement")
	if primary_blocker_created:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	var restored_primary := DirAccess.rename_absolute(ProjectSettings.globalize_path(PRESERVED_PATH), ProjectSettings.globalize_path(SAVE_PATH)) == OK
	_expect(restored_primary, "original primary is restored after finalization failure injection")
	_expect(_read_text(SAVE_PATH) == preserved_before_finalize, "failed finalization preserves original primary bytes")

	_cleanup()
	print("ETERNIA save-manager recovery tests completed.")
	quit(1 if failed else 0)


func _gameplay_snapshots_match(expected: Dictionary, actual: Dictionary) -> bool:
	for key in ["schema_version", "region_index", "level", "xp", "xp_to_next", "player_health", "quest_stage", "defeated_total", "weapon_tier", "armor_tier"]:
		if int(actual.get(key, -1)) != int(expected.get(key, -2)):
			return false
	var expected_inventory: Dictionary = expected.get("inventory", {})
	var actual_inventory: Dictionary = actual.get("inventory", {})
	for item_id in ["continuum_dust", "field_ration", "shard_fragment"]:
		if int(actual_inventory.get(item_id, -1)) != int(expected_inventory.get(item_id, -2)):
			return false
	var expected_enemies: Array = expected.get("enemies", [])
	var actual_enemies: Array = actual.get("enemies", [])
	if actual_enemies.size() != expected_enemies.size():
		return false
	for index in range(expected_enemies.size()):
		var expected_enemy: Dictionary = expected_enemies[index]
		var actual_enemy: Dictionary = actual_enemies[index]
		if int(actual_enemy.get("health", -1)) != int(expected_enemy.get("health", -2)):
			return false
		if bool(actual_enemy.get("alive", false)) != bool(expected_enemy.get("alive", false)):
			return false
		if not is_equal_approx(float(actual_enemy.get("x", NAN)), float(expected_enemy.get("x", NAN))):
			return false
		if not is_equal_approx(float(actual_enemy.get("y", NAN)), float(expected_enemy.get("y", NAN))):
			return false
	return true

func _quest_snapshot(stage: int, living_count: int) -> Dictionary:
	var enemies: Array[Dictionary] = []
	for index in range(3):
		enemies.append(_quest_enemy(index < living_count))
	return {"schema_version": 4, "region_index": 0, "quest_stage": stage, "enemies": enemies}


func _quest_enemy(alive: bool) -> Dictionary:
	return {"health": 2 if alive else 0, "alive": alive, "x": 500.0, "y": 400.0}


func _valid_payload(position_x: float, shards: Array) -> Dictionary:
	return {
		"schema_version": 2,
		"player_position": {"x": position_x, "y": 200.0},
		"collected_shards": shards,
		"gameplay_state": {"schema_version": 4}
	}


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
	var primary_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	if DirAccess.dir_exists_absolute(primary_absolute):
		DirAccess.remove_absolute(primary_absolute)
	for path in [SAVE_PATH, BACKUP_PATH, TEMP_PATH, BACKUP_TEMP_PATH, PRESERVED_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
