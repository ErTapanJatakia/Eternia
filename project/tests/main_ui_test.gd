extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAVE_MANAGER := preload("res://scripts/save_manager.gd")
const SAVE_PATH := "user://eternia_save.json"
const BACKUP_PATH := SAVE_PATH + ".bak"
const SETTINGS_PATH := "user://eternia_settings.cfg"
const PRESERVED_PATH := SAVE_PATH + ".preserved"

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_cleanup_save_files()
	var settings_fixture := ConfigFile.new()
	settings_fixture.set_value("localization", "locale", "xx-INVALID")
	settings_fixture.set_value("controls", "joystick_side", "center")
	settings_fixture.set_value("audio", "enabled", "false")
	_expect(settings_fixture.save(SETTINGS_PATH) == OK, "invalid settings fixture is written")
	var main: Node = MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame
	var world_fx: Node = main.get("world_fx")
	_expect(is_instance_valid(world_fx) and world_fx.process_mode == Node.PROCESS_MODE_PAUSABLE, "world ambience and transient effects pause with gameplay simulation")
	var audio_manager: Node = main.get("audio_manager")
	_expect(is_instance_valid(audio_manager) and audio_manager.process_mode == Node.PROCESS_MODE_PAUSABLE, "regional audio manager pauses with gameplay simulation")
	_expect(str(main.get("localization").current_locale) == "en-IN", "unsupported saved locale falls back to English")
	_expect(str(main.get("joystick_side")) == "left", "unsupported saved joystick side falls back to left")
	_expect(bool(main.get("audio_enabled")), "malformed non-boolean saved audio setting safely defaults to enabled")
	# Exercise the real audio manager lifecycle, not only its pause process mode.
	_expect(int(audio_manager.get("current_region")) == -1, "audio manager starts without selecting an arbitrary region")
	audio_manager.call("set_region", 99)
	_expect(int(audio_manager.get("current_region")) == 4, "audio manager clamps an oversized region index to the final region")
	var final_region_music: AudioStreamWAV = audio_manager.get("music_player").stream as AudioStreamWAV
	_expect(final_region_music != null, "selecting a region creates its procedural music stream")
	if final_region_music != null:
		_expect(final_region_music.mix_rate == 22050 and not final_region_music.stereo, "regional music uses the expected 22.05 kHz mono format")
		_expect(final_region_music.loop_mode == AudioStreamWAV.LOOP_FORWARD, "regional music is configured for seamless forward looping")
		_expect(final_region_music.loop_end == final_region_music.data.size() / 2, "regional music loop boundary matches the complete PCM frame count")
	audio_manager.call("set_enabled", false)
	_expect(not bool(audio_manager.get("enabled")) and not audio_manager.get("music_player").playing, "muting audio stops regional music playback")
	audio_manager.call("set_region", 2)
	var selected_region_music: AudioStreamWAV = audio_manager.get("music_player").stream as AudioStreamWAV
	_expect(int(audio_manager.get("current_region")) == 2 and not audio_manager.get("music_player").playing, "changing region while muted updates the stream without starting playback")
	if final_region_music != null and selected_region_music != null:
		_expect(final_region_music.data != selected_region_music.data, "different regions generate distinct procedural music waveforms")
	audio_manager.call("set_enabled", true)
	_expect(bool(audio_manager.get("enabled")) and audio_manager.get("music_player").playing, "unmuting resumes the selected regional music")
	var effect_kinds := ["attack", "hit", "interact", "collect", "portal", "level", "defeat"]
	var previous_effect_data := PackedByteArray()
	for effect_kind in effect_kinds:
		audio_manager.call("play_effect", effect_kind)
		var effect_stream: AudioStreamWAV = audio_manager.get("effects_player").stream as AudioStreamWAV
		_expect(effect_stream != null and effect_stream.data.size() > 0, effect_kind + " sound event generates non-empty procedural PCM audio")
		if effect_stream != null:
			_expect(effect_stream.mix_rate == 22050 and not effect_stream.stereo, effect_kind + " sound effect uses the expected 22.05 kHz mono format")
			if not previous_effect_data.is_empty():
				_expect(previous_effect_data != effect_stream.data, effect_kind + " sound effect has a distinct waveform")
			previous_effect_data = effect_stream.data
	var muted_effect_stream = audio_manager.get("effects_player").stream
	audio_manager.call("set_enabled", false)
	_expect(not audio_manager.get("music_player").playing and not audio_manager.get("effects_player").playing, "muting stops both music and sound effects")
	audio_manager.call("play_effect", "collect")
	_expect(audio_manager.get("effects_player").stream == muted_effect_stream and not audio_manager.get("effects_player").playing, "muted sound events do not replace or restart the effect stream")
	audio_manager.call("set_enabled", true)
	main.call("_change_language")
	_expect(str(main.get("localization").current_locale) == "ru-RU", "language toggle selects the alternate supported locale")
	main.call("_toggle_joystick_side")
	_expect(str(main.get("joystick_side")) == "right", "joystick-side toggle selects the alternate supported side")
	var persisted_settings := ConfigFile.new()
	_expect(persisted_settings.load(SETTINGS_PATH) == OK, "updated local settings remain readable")
	_expect(str(persisted_settings.get_value("localization", "locale", "")) == "ru-RU", "selected language persists to local settings")
	_expect(str(persisted_settings.get_value("controls", "joystick_side", "")) == "right", "selected joystick side persists to local settings")
	_expect(persisted_settings.get_value("audio", "enabled", false) is bool and bool(persisted_settings.get_value("audio", "enabled", false)), "sanitized audio setting persists as a boolean")
	main.set("joystick_side", "right")

	var title_back := InputEventKey.new()
	title_back.keycode = KEY_BACK
	title_back.pressed = true
	main.call("_unhandled_input", title_back)
	_expect(not bool(main.get("world_active")) and not bool(main.get("paused")), "Android Back on title screen does not enter gameplay or pause state")
	_expect(not bool(main.get("overlay_panel").visible), "Android Back on title screen leaves overlays closed")

	_expect(SAVE_MANAGER.save_game(Vector2(321.0, 654.0), ["shard_01"], {"schema_version": 4, "region_index": 2, "level": 7, "xp": 0, "xp_to_next": 400}), "title-screen preservation fixture is written")
	var title_save_before_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var title_save_before := title_save_before_file.get_as_text() if title_save_before_file != null else ""
	if title_save_before_file != null:
		title_save_before_file.close()
	main.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	var title_save_after_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var title_save_after := title_save_after_file.get_as_text() if title_save_after_file != null else ""
	if title_save_after_file != null:
		title_save_after_file.close()
	_expect(not title_save_before.is_empty() and title_save_after == title_save_before, "application pause on title screen preserves the existing journey save byte-for-byte")
	main.call("_process", 30.0)
	main.call("_save_game")
	var title_save_after_idle_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var title_save_after_idle := title_save_after_idle_file.get_as_text() if title_save_after_idle_file != null else ""
	if title_save_after_idle_file != null:
		title_save_after_idle_file.close()
	_expect(title_save_after_idle == title_save_before, "title-screen idle processing and explicit save request preserve the existing journey byte-for-byte")

	main.call("_start_new_game")
	var fresh_journey := SAVE_MANAGER.load_game()
	_expect(bool(main.get("world_active")) and not fresh_journey.is_empty(), "starting a new journey persists its initial state")
	_expect(fresh_journey.get("collected_shards", []) == [], "new journey starts with no collected shards")
	var viewport_size: Vector2 = get_root().get_viewport().get_visible_rect().size
	_expect(SAVE_MANAGER.save_game(Vector2(-1000.0, 10000.0), [], {"schema_version": 4}), "finite out-of-bounds save fixture is prepared")
	main.call("_continue_game")
	var restored_player: Node2D = main.get("player")
	main.set("autosave_elapsed", 4.5)
	var invalid_tick_player_position: Vector2 = restored_player.position
	var invalid_tick_enemy_position: Vector2 = main.get("gameplay").enemies[0].position
	main.call("_process", NAN)
	main.call("_process", -0.1)
	_expect(is_equal_approx(float(main.get("autosave_elapsed")), 4.5), "invalid gameplay frame deltas do not poison the autosave timer")
	_expect(restored_player.position == invalid_tick_player_position, "invalid gameplay frame deltas do not move the player")
	_expect(main.get("gameplay").enemies[0].position == invalid_tick_enemy_position, "invalid gameplay frame deltas do not move enemies")
	_expect(is_equal_approx(restored_player.position.x, 28.0), "continuing a journey immediately clamps the saved player X coordinate")
	_expect(is_equal_approx(restored_player.position.y, viewport_size.y - 28.0), "continuing a journey immediately clamps the saved player Y coordinate")
	restored_player.position = Vector2(640.0, 390.0)
	main.set("joystick_side", "right")
	main.call("_layout_interface")
	viewport_size = get_root().get_viewport().get_visible_rect().size
	var hud_language_button: Button = main.get("hud_language_button")
	var pause_button: Button = main.get("pause_button")
	var progress_label: Label = main.get("progress_label")
	var objective_label: Label = main.get("objective_label")
	_expect(not Rect2(hud_language_button.position, hud_language_button.size).intersects(Rect2(pause_button.position, pause_button.size)), "HUD language and pause controls do not overlap")
	_expect(not Rect2(pause_button.position, pause_button.size).intersects(Rect2(progress_label.position, progress_label.size)), "pause control does not overlap progress information")
	_expect(not Rect2(pause_button.position, pause_button.size).intersects(Rect2(objective_label.position, objective_label.size)), "pause control does not overlap objective information")
	_expect(not Rect2(progress_label.position, progress_label.size).intersects(Rect2(objective_label.position, objective_label.size)), "progress and objective information have separate HUD areas")
	_expect(pause_button.position.x + pause_button.size.x <= viewport_size.x, "pause control remains within the right viewport boundary")
	var joystick: Control = main.get("joystick")
	var attack_button: Button = main.get("attack_button")
	var interact_button: Button = main.get("interact_button")
	var ration_button: Button = main.get("ration_button")
	_expect(attack_button.position.x + attack_button.size.x <= joystick.position.x, "right-side joystick does not overlap attack control")
	_expect(interact_button.position.x + interact_button.size.x <= joystick.position.x, "right-side joystick does not overlap interaction control")
	_expect(ration_button.position.x + ration_button.size.x <= joystick.position.x, "right-side joystick does not overlap ration control")
	var joystick_rect := Rect2(joystick.position, joystick.size)
	_expect(not joystick_rect.intersects(Rect2(attack_button.position, attack_button.size)), "right-side joystick hit area does not intersect attack control")
	_expect(not joystick_rect.intersects(Rect2(interact_button.position, interact_button.size)), "right-side joystick hit area does not intersect interaction control")
	_expect(not joystick_rect.intersects(Rect2(ration_button.position, ration_button.size)), "right-side joystick hit area does not intersect ration control")
	_expect(joystick.position.x + joystick.size.x <= viewport_size.x, "right-side joystick remains within viewport bounds")
	main.call("_change_language")
	main.call("_layout_interface")
	_expect_right_controls_clear(joystick, attack_button, interact_button, ration_button, "English")
	main.call("_change_language")
	main.call("_layout_interface")
	_expect_right_controls_clear(joystick, attack_button, interact_button, ration_button, "Russian")

	main.set("joystick_side", "left")
	main.call("_layout_interface")
	_expect(joystick.position.x >= 0.0, "left-side joystick remains inside the viewport")
	_expect(joystick.position.y >= 0.0 and joystick.position.y + joystick.size.y <= viewport_size.y, "left-side joystick remains within vertical viewport bounds")
	_expect(joystick.position.x + joystick.size.x <= attack_button.position.x, "left-side joystick does not overlap attack control")
	_expect(joystick.position.x + joystick.size.x <= interact_button.position.x, "left-side joystick does not overlap interaction control")
	_expect(joystick.position.x + joystick.size.x <= ration_button.position.x, "left-side joystick does not overlap ration control")

	# Multi-touch ownership: only the initiating pointer may steer or release the joystick.
	var joystick_transform := joystick.get_global_transform_with_canvas()
	var touch_origin := joystick_transform * (joystick.size * 0.5)
	var touch_right := joystick_transform * (joystick.size * 0.5 + Vector2(60.0, 0.0))
	var owner_touch := InputEventScreenTouch.new()
	owner_touch.index = 11
	owner_touch.pressed = true
	owner_touch.position = touch_right
	joystick.call("_input", owner_touch)
	_expect(int(joystick.get("_active_touch")) == 11, "joystick captures the first touch pointer inside its hit area")
	_expect(restored_player.virtual_direction.x > 0.0, "captured touch drives the player to the right")
	var secondary_touch := InputEventScreenTouch.new()
	secondary_touch.index = 12
	secondary_touch.pressed = true
	secondary_touch.position = touch_origin
	joystick.call("_input", secondary_touch)
	_expect(int(joystick.get("_active_touch")) == 11, "secondary touch cannot steal active joystick ownership")
	var secondary_release := InputEventScreenTouch.new()
	secondary_release.index = 12
	secondary_release.pressed = false
	secondary_release.position = touch_origin
	joystick.call("_input", secondary_release)
	_expect(int(joystick.get("_active_touch")) == 11, "releasing a non-owner touch does not reset joystick ownership")
	_expect(restored_player.virtual_direction.x > 0.0, "non-owner touch release does not interrupt player movement")
	var secondary_drag := InputEventScreenDrag.new()
	secondary_drag.index = 12
	secondary_drag.position = touch_origin + Vector2(-40.0, 0.0)
	joystick.call("_input", secondary_drag)
	_expect(restored_player.virtual_direction.x > 0.0, "non-owner drag cannot alter the active joystick direction")
	var owner_release := InputEventScreenTouch.new()
	owner_release.index = 11
	owner_release.pressed = false
	owner_release.position = touch_right
	joystick.call("_input", owner_release)
	_expect(int(joystick.get("_active_touch")) == -1, "releasing the owner touch relinquishes joystick ownership")
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "owner touch release recenters the joystick knob")
	_expect(restored_player.virtual_direction == Vector2.ZERO, "owner touch release stops player movement")

	# Interrupted Android lifecycle/focus transitions must never leave a stuck movement input.
	joystick.call("_input", owner_touch)
	_expect(int(joystick.get("_active_touch")) == 11, "joystick reacquires a fresh touch after normal release")
	joystick.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	_expect(int(joystick.get("_active_touch")) == -1, "application pause clears active touch ownership")
	_expect(restored_player.virtual_direction == Vector2.ZERO, "application pause stops residual player movement")
	joystick.call("_input", owner_touch)
	joystick.call("_notification", Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	_expect(int(joystick.get("_active_touch")) == -1, "window focus loss clears active touch ownership")
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "window focus loss recenters the joystick")
	joystick.call("_input", owner_touch)
	get_root().get_tree().paused = true
	_expect(main.can_process(), "main input controller remains processable while the scene tree is paused")
	_expect(not world_fx.can_process(), "world effects stop processing while the scene tree is paused")
	_expect(not audio_manager.can_process(), "regional audio manager stops processing while the scene tree is paused")
	var music_player: AudioStreamPlayer = audio_manager.get("music_player")
	var effects_player: AudioStreamPlayer = audio_manager.get("effects_player")
	_expect(not music_player.can_process() and not effects_player.can_process(), "regional music and sound effects inherit pause state")
	var paused_drag := InputEventScreenDrag.new()
	paused_drag.index = 11
	paused_drag.position = touch_right + Vector2(20.0, 0.0)
	joystick.call("_input", paused_drag)
	_expect(int(joystick.get("_active_touch")) == -1, "paused scene clears active touch ownership")
	_expect(restored_player.virtual_direction == Vector2.ZERO, "paused scene cannot retain player movement input")
	get_root().get_tree().paused = false

	# A screen-level reset must release stale ownership so a fresh pointer can steer.
	joystick.call("_input", owner_touch)
	_expect(int(joystick.get("_active_touch")) == 11, "joystick captures a pointer before explicit reset")
	joystick.call("reset_stick")
	_expect(int(joystick.get("_active_touch")) == -1, "explicit joystick reset clears stale touch ownership")
	_expect(restored_player.virtual_direction == Vector2.ZERO, "explicit joystick reset clears player movement")
	var replacement_touch := InputEventScreenTouch.new()
	replacement_touch.index = 13
	replacement_touch.pressed = true
	replacement_touch.position = touch_right
	joystick.call("_input", replacement_touch)
	_expect(int(joystick.get("_active_touch")) == 13, "fresh pointer acquires joystick after reset")
	_expect(restored_player.virtual_direction.x > 0.0, "fresh pointer restores directional input after reset")
	var replacement_release := InputEventScreenTouch.new()
	replacement_release.index = 13
	replacement_release.pressed = false
	replacement_release.position = touch_right
	joystick.call("_input", replacement_release)
	# Exercise a common compact landscape phone viewport in an isolated
	# SubViewport. Root-window resizing is not reliable in headless CI.
	var compact_viewport := SubViewport.new()
	compact_viewport.size = Vector2i(915, 412)
	compact_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(compact_viewport)
	var compact_main: Node = MAIN_SCENE.instantiate()
	compact_viewport.add_child(compact_main)
	await process_frame
	var phone_size: Vector2 = compact_viewport.get_visible_rect().size
	_expect(is_equal_approx(phone_size.x, 915.0) and is_equal_approx(phone_size.y, 412.0), "compact landscape fixture applies the exact 915x412 viewport dimensions")
	var compact_world_scale: Vector2 = compact_main.scale
	var expected_fit_scale := 412.0 / 720.0
	_expect(is_equal_approx(compact_world_scale.x, expected_fit_scale), "compact world uses a uniform aspect-preserving scale on X")
	_expect(is_equal_approx(compact_world_scale.y, expected_fit_scale), "compact world uses the same aspect-preserving scale on Y")
	_expect(is_equal_approx(compact_main.position.x, (915.0 - 1280.0 * expected_fit_scale) * 0.5), "compact world is horizontally centered within letterbox space")
	_expect(is_equal_approx(compact_main.position.y, 0.0), "compact world fills compact viewport height without vertical cropping")
	var compact_gate_screen_x: float = compact_main.position.x + 1120.0 * compact_world_scale.x
	_expect(compact_gate_screen_x >= 0.0 and compact_gate_screen_x <= phone_size.x, "eastern progression gate remains visible inside compact viewport letterboxing")
	var compact_world_right_edge: float = compact_main.position.x + 1280.0 * compact_world_scale.x
	_expect(compact_world_right_edge <= phone_size.x, "complete world right edge remains inside compact viewport")
	var compact_player: Node2D = compact_main.get("player")
	compact_player.position = Vector2(5000.0, 5000.0)
	compact_player.call("clamp_to_world_bounds")
	_expect(is_equal_approx(compact_player.position.x, 1252.0), "compact viewport retains canonical world-space player X boundary")
	_expect(is_equal_approx(compact_player.position.y, 692.0), "compact viewport retains canonical world-space player Y boundary")
	var compact_gameplay = compact_main.get("gameplay")
	var enemy_positions_snapshot: Array[Vector2] = []
	for enemy in compact_gameplay.enemies:
		enemy_positions_snapshot.append(enemy.get("position", Vector2.ZERO))
	_expect(not bool(compact_main.call("_enemy_positions_changed", enemy_positions_snapshot)), "static enemy positions do not request a world redraw")
	var original_enemy_position: Vector2 = compact_gameplay.enemies[0].position
	compact_gameplay.enemies[0].position = original_enemy_position + Vector2(1.0, 0.0)
	_expect(bool(compact_main.call("_enemy_positions_changed", enemy_positions_snapshot)), "moving an enemy requests a world redraw")
	compact_gameplay.enemies[0].position = original_enemy_position
	for region_index in range(5):
		compact_gameplay.region_index = region_index
		compact_main.queue_redraw()
		await process_frame
		_expect(int(compact_gameplay.region_index) == region_index, "compact viewport renders regional environment fixture " + str(region_index + 1))
	compact_gameplay.region_index = 0
	compact_main.queue_redraw()
	await process_frame
	compact_main.call("_show_title")
	compact_main.call("_layout_interface")
	var title_buttons: Array[Control] = [
		compact_main.get("new_game_button"),
		compact_main.get("continue_button"),
		compact_main.get("language_button"),
		compact_main.get("joystick_side_button")
	]
	for title_control in title_buttons:
		_expect(title_control.position.y >= 0.0 and title_control.position.y + title_control.size.y <= phone_size.y, "compact landscape title menu controls remain vertically visible")
		_expect(title_control.position.x >= 0.0 and title_control.position.x + title_control.size.x <= phone_size.x, "compact landscape title menu controls remain horizontally visible")
	for i in range(title_buttons.size()):
		for j in range(i + 1, title_buttons.size()):
			_expect(not Rect2(title_buttons[i].position, title_buttons[i].size).intersects(Rect2(title_buttons[j].position, title_buttons[j].size)), "compact landscape title menu controls do not overlap one another")
	var top_controls: Array[Control] = [
		compact_main.get("weapon_upgrade_button"),
		compact_main.get("armor_upgrade_button"),
		compact_main.get("inventory_button"),
		compact_main.get("journal_button")
	]
	var action_controls: Array[Control] = [
		compact_main.get("interact_button"),
		compact_main.get("attack_button"),
		compact_main.get("ration_button")
	]
	var compact_localization = compact_main.get("localization")
	for target_locale in ["en-IN", "ru-RU"]:
		if compact_localization.current_locale != target_locale:
			compact_main.call("_change_language")
		compact_main.call("_layout_interface")
		for title_control in title_buttons:
			_expect(title_control.size.x >= title_control.get_combined_minimum_size().x, target_locale + " compact title label fits its button")
		for utility_control in top_controls:
			_expect(utility_control.size.x >= utility_control.get_combined_minimum_size().x, target_locale + " compact utility label fits its button")
		for action_control in action_controls:
			_expect(action_control.size.x >= action_control.get_combined_minimum_size().x, target_locale + " compact action label fits its button")
		for side in ["left", "right"]:
			compact_main.set("joystick_side", side)
			compact_main.call("_layout_interface")
			var compact_joystick: Control = compact_main.get("joystick")
			var compact_joystick_rect := Rect2(compact_joystick.position, compact_joystick.size)
			for top_control in top_controls:
				_expect(not compact_joystick_rect.intersects(Rect2(top_control.position, top_control.size)), target_locale + " compact " + side + " joystick does not overlap top utility controls")
				_expect(top_control.position.x >= 0.0 and top_control.position.x + top_control.size.x <= phone_size.x, target_locale + " compact " + side + " utility control remains in viewport")
			for action_control in action_controls:
				_expect(not compact_joystick_rect.intersects(Rect2(action_control.position, action_control.size)), target_locale + " compact " + side + " joystick does not overlap action controls")
				_expect(action_control.position.x >= 0.0 and action_control.position.x + action_control.size.x <= phone_size.x, target_locale + " compact " + side + " action control remains in viewport")
		for i in range(top_controls.size()):
			for j in range(i + 1, top_controls.size()):
				_expect(not Rect2(top_controls[i].position, top_controls[i].size).intersects(Rect2(top_controls[j].position, top_controls[j].size)), target_locale + " compact utility controls do not overlap one another")
	compact_main.queue_free()
	compact_viewport.queue_free()
	await process_frame

	var overlay_save_player: Node2D = main.get("player")
	overlay_save_player.position = Vector2(NAN, 427.0)
	main.call("_show_inventory")
	_expect(not bool(main.get("overlay_panel").visible) and not bool(main.get("paused")), "inventory does not pause gameplay when its pre-open save fails")
	_expect(str(main.get("notice_label").text) == str(main.get("localization").text_for("save_failed")), "failed inventory pre-open save displays a visible recovery warning")
	overlay_save_player.position = Vector2(713.0, 427.0)
	_expect(bool(main.call("_save_game")), "valid player state can be saved after a rejected modal open")
	main.call("_show_inventory")
	main.call("_show_inventory")
	var inventory_overlay_save: Dictionary = SAVE_MANAGER.load_game()
	var inventory_overlay_position: Dictionary = inventory_overlay_save.get("player_position", {})
	_expect(is_equal_approx(float(inventory_overlay_position.get("x", -1.0)), 713.0) and is_equal_approx(float(inventory_overlay_position.get("y", -1.0)), 427.0), "opening inventory immediately saves the latest player position before pausing")
	_expect(paused, "inventory overlay pauses gameplay simulation")
	_expect(main.get("player").process_mode == Node.PROCESS_MODE_PAUSABLE, "player simulation remains pausable under the always-processing input controller")
	var blocked_touch := InputEventScreenTouch.new()
	blocked_touch.index = 5
	blocked_touch.pressed = true
	joystick.set("_active_touch", 5)
	joystick.call("_input", blocked_touch)
	_expect(int(joystick.get("_active_touch")) == -1, "paused inventory overlay rejects new joystick touch input")
	var blocked_mouse := InputEventMouseButton.new()
	blocked_mouse.button_index = MOUSE_BUTTON_LEFT
	blocked_mouse.pressed = true
	joystick.set("_mouse_active", true)
	joystick.call("_input", blocked_mouse)
	_expect(not bool(joystick.get("_mouse_active")), "paused inventory overlay clears and rejects mouse joystick input")
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "paused overlay keeps joystick visual centered")
	_expect(get_root().gui_get_focus_owner() == main.get("overlay_close_button"), "inventory overlay moves keyboard focus to its close control")
	overlay_save_player.position = Vector2(NAN, 427.0)
	main.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	_expect(str(main.get("overlay_title").text) == str(main.get("localization").text_for("save_failed")), "failed Android background save displays its warning above the open inventory overlay")
	_expect(str(main.get("notice_label").text) == str(main.get("localization").text_for("save_failed")), "failed modal lifecycle save also retains a HUD warning for after overlay dismissal")
	overlay_save_player.position = Vector2(713.0, 427.0)
	_expect(bool(main.call("_save_game")), "valid save recovers while inventory remains open")
	_expect(str(main.get("overlay_title").text) == str(main.get("localization").text_for("inventory_equipment")), "successful recovery restores the inventory title after lifecycle save warning")
	main.call("_set_joystick_direction", Vector2.RIGHT)
	var player: Node2D = main.get("player")
	_expect(player.get("virtual_direction") == Vector2.ZERO, "joystick input is blocked while inventory overlay is open")
	main.call("_close_overlay")
	_expect(not paused, "closing inventory resumes gameplay")
	_expect(get_root().gui_get_focus_owner() == main.get("inventory_button"), "closing inventory restores focus to its opening HUD control")

	overlay_save_player.position = Vector2(729.0, 439.0)
	main.call("_show_journal")
	var journal_overlay_save: Dictionary = SAVE_MANAGER.load_game()
	var journal_overlay_position: Dictionary = journal_overlay_save.get("player_position", {})
	_expect(is_equal_approx(float(journal_overlay_position.get("x", -1.0)), 729.0) and is_equal_approx(float(journal_overlay_position.get("y", -1.0)), 439.0), "opening quest journal immediately saves the latest player position before pausing")
	_expect(paused, "quest journal overlay pauses gameplay simulation")
	_expect(get_root().gui_get_focus_owner() == main.get("overlay_close_button"), "quest journal moves keyboard focus to its close control")
	main.call("_close_overlay")
	_expect(not paused, "closing quest journal resumes gameplay")
	_expect(get_root().gui_get_focus_owner() == main.get("journal_button"), "closing quest journal restores focus to its opening HUD control")

	main.call("_show_inventory")
	var gameplay_systems = main.get("gameplay")
	var paused_enemy_position: Vector2 = gameplay_systems.enemies[0].position
	main.set("autosave_elapsed", 4.5)
	main.call("_process", 10.0)
	_expect(gameplay_systems.enemies[0].position == paused_enemy_position, "gameplay simulation remains paused while modal input is enabled")
	_expect(is_equal_approx(float(main.get("autosave_elapsed")), 4.5), "modal pause does not advance the active-play autosave timer")
	var overlay_cancel := InputEventKey.new()
	overlay_cancel.keycode = KEY_ESCAPE
	overlay_cancel.pressed = true
	main.call("_unhandled_input", overlay_cancel)
	_expect(not bool(main.get("overlay_panel").visible), "Escape closes the inventory overlay")
	_expect(not paused, "Escape from inventory resumes the game tree")
	_expect(get_root().gui_get_focus_owner() == main.get("inventory_button"), "Escape from inventory restores focus to its opening HUD control")

	main.call("_show_journal")
	main.call("_unhandled_input", overlay_cancel)
	_expect(not bool(main.get("overlay_panel").visible), "Escape closes the quest journal")
	_expect(not paused, "Escape from journal resumes the game tree")
	_expect(get_root().gui_get_focus_owner() == main.get("journal_button"), "Escape from journal restores focus to its opening HUD control")

	var android_back := InputEventKey.new()
	android_back.keycode = KEY_BACK
	android_back.pressed = true
	main.call("_show_inventory")
	main.call("_unhandled_input", android_back)
	_expect(not bool(main.get("overlay_panel").visible), "Android Back closes the inventory overlay")
	_expect(not paused, "Android Back from inventory resumes the game tree")
	_expect(get_root().gui_get_focus_owner() == main.get("inventory_button"), "Android Back from inventory restores focus to its opening HUD control")

	main.call("_show_journal")
	var android_back_release := InputEventKey.new()
	android_back_release.keycode = KEY_BACK
	android_back_release.pressed = false
	main.call("_unhandled_input", android_back_release)
	_expect(bool(main.get("overlay_panel").visible), "Android Back key release does not dismiss the journal")
	var android_back_echo := InputEventKey.new()
	android_back_echo.keycode = KEY_BACK
	android_back_echo.pressed = true
	android_back_echo.echo = true
	main.call("_unhandled_input", android_back_echo)
	_expect(bool(main.get("overlay_panel").visible), "Android Back key echo does not dismiss the journal")
	main.call("_unhandled_input", android_back)
	_expect(not bool(main.get("overlay_panel").visible), "Android Back closes the quest journal")
	_expect(not paused, "Android Back from journal resumes the game tree")
	_expect(get_root().gui_get_focus_owner() == main.get("journal_button"), "Android Back from journal restores focus to its opening HUD control")

	main.call("_unhandled_input", android_back)
	_expect(bool(main.get("paused")) and paused, "Android Back during gameplay opens the pause menu")
	_expect(get_root().gui_get_focus_owner() == main.get("resume_button"), "Android Back pause menu focuses Resume")
	main.call("_unhandled_input", android_back)
	_expect(not bool(main.get("paused")) and not paused, "Android Back resumes gameplay from the pause menu")
	_expect(get_root().gui_get_focus_owner() == main.get("pause_button"), "Android Back resume restores focus to the pause HUD control")

	main.call("_toggle_pause")
	_expect(bool(main.get("paused")) and paused, "pause control pauses the game tree")
	_expect(get_root().gui_get_focus_owner() == main.get("resume_button"), "pause menu moves keyboard focus to Resume")
	main.call("_unhandled_input", overlay_cancel)
	_expect(not bool(main.get("paused")) and not paused, "Escape resumes gameplay from the pause menu")
	_expect(get_root().gui_get_focus_owner() == main.get("pause_button"), "resuming restores focus to the pause HUD control")
	_expect(main.get("process_mode") == Node.PROCESS_MODE_ALWAYS, "main input controller remains responsive while the game tree is paused")

	main.set("autosave_elapsed", 9.9)
	main.call("_process", 0.2)
	var autosaved: Dictionary = SAVE_MANAGER.load_game()
	_expect(not autosaved.is_empty(), "active-play autosave writes a recoverable save at the interval")
	main.call("_set_joystick_direction", Vector2.RIGHT)
	_expect(player.virtual_direction == Vector2.RIGHT, "active joystick direction reaches the player")
	var movement_origin := player.position
	player.virtual_direction = Vector2(1.0, 1.0)
	for _frame in range(4):
		player.call("_process", 0.25)
	_expect(is_equal_approx(player.position.distance_to(movement_origin), 250.0), "diagonal virtual movement is normalized to the configured player speed")
	player.virtual_direction = Vector2.ZERO
	player.position = movement_origin
	joystick.set("_active_touch", 2)
	joystick.set("_mouse_active", true)
	joystick.set("_knob_offset", Vector2(18.0, 6.0))
	player.position = Vector2(777.0, 333.0)
	main.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	joystick.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	_expect(player.virtual_direction == Vector2.ZERO, "application pause clears player movement input")
	_expect(int(joystick.get("_active_touch")) == -1 and not bool(joystick.get("_mouse_active")), "application pause clears stale joystick pointer state")
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "application pause resets the joystick visual position")
	main.call("_notification", NOTIFICATION_APPLICATION_RESUMED)
	_expect(player.virtual_direction == Vector2.ZERO, "application resume does not restore stale movement input")
	var lifecycle_save: Dictionary = SAVE_MANAGER.load_game()
	var lifecycle_position: Dictionary = lifecycle_save.get("player_position", {})
	_expect(float(lifecycle_position.get("x", -1.0)) == 777.0, "application-pause notification saves the latest player position")

	player.virtual_direction = Vector2.ZERO
	player.position = Vector2(-1000.0, 10000.0)
	player.call("_process", 0.016)
	_expect(is_equal_approx(player.position.x, 28.0), "player controller clamps an out-of-bounds X coordinate")
	_expect(is_equal_approx(player.position.y, viewport_size.y - 28.0), "player controller clamps an out-of-bounds Y coordinate")
	player.position = Vector2(viewport_size.x - 29.0, viewport_size.y - 29.0)
	player.virtual_direction = Vector2(1.0, 1.0)
	player.call("_process", 0.1)
	_expect(is_equal_approx(player.position.x, viewport_size.x - 28.0), "player movement cannot cross the right world boundary")
	_expect(is_equal_approx(player.position.y, viewport_size.y - 28.0), "player movement cannot cross the bottom world boundary")
	player.position = Vector2(29.0, 156.0)
	player.virtual_direction = Vector2(-1.0, -1.0)
	player.call("_process", 0.1)
	_expect(is_equal_approx(player.position.x, 28.0), "player movement cannot cross the left world boundary")
	_expect(is_equal_approx(player.position.y, 155.0), "player movement cannot cross the top playable boundary")
	player.virtual_direction = Vector2.ZERO
	player.position = Vector2(640.0, 390.0)

	# Force the final save destination to fail while preserving the previous
	# primary file, then verify Save & Return does not discard the active run.
	var original_primary_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var original_primary_text := original_primary_file.get_as_text() if original_primary_file != null else ""
	if original_primary_file != null:
		original_primary_file.close()
	var primary_moved := DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH), ProjectSettings.globalize_path(PRESERVED_PATH)) == OK
	_expect(primary_moved, "existing primary save is preserved before save-failure injection")
	var blocker_created := DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SAVE_PATH)) == OK
	_expect(blocker_created, "save destination blocker is created")
	_expect(not bool(main.call("_save_game")), "active-play save reports a blocked destination")
	_expect(main.get("notice_label").text == main.get("localization").text_for("save_failed"), "active-play save failure displays a localized notice")
	main.call("_toggle_pause")
	var pause_title: Label = main.get("pause_panel").get_meta("pause_title")
	_expect(bool(main.get("paused")) and get_root().get_tree().paused, "pause menu remains open when automatic pause save fails")
	_expect(pause_title.text == main.get("localization").text_for("save_failed"), "failed pause save displays a localized error")
	main.call("_save_and_return")
	_expect(bool(main.get("world_active")) and bool(main.get("paused")) and get_root().get_tree().paused, "failed Save and Return keeps the active journey paused and open")
	_expect(pause_title.text == main.get("localization").text_for("save_failed"), "failed Save and Return keeps the retry message visible")
	if blocker_created:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	var primary_restored := false
	if primary_moved and FileAccess.file_exists(PRESERVED_PATH):
		primary_restored = DirAccess.rename_absolute(ProjectSettings.globalize_path(PRESERVED_PATH), ProjectSettings.globalize_path(SAVE_PATH)) == OK
	_expect(primary_restored, "original primary save is restored after save-failure injection")
	_expect(_read_file_text(SAVE_PATH) == original_primary_text, "save-failure injection preserves the original primary bytes")
	main.call("_toggle_pause")
	_expect(not get_root().get_tree().paused, "player can resume after a failed save")
	_expect(bool(main.call("_save_game")), "save succeeds after the blocked destination is restored")
	_expect(main.get("notice_label").text != main.get("localization").text_for("save_failed"), "successful retry clears the stale active-play save error")
	main.call("_toggle_pause")
	main.call("_save_and_return")
	_expect(not bool(main.get("world_active")) and not bool(main.get("paused")) and not get_root().get_tree().paused, "successful Save and Return retry returns safely to the title screen")
	_expect(not SAVE_MANAGER.load_game().is_empty(), "successful Save and Return retry leaves a recoverable journey")

	main.call("_show_title")
	main.set("autosave_elapsed", 3.0)
	main.call("_process", 20.0)
	_expect(is_equal_approx(float(main.get("autosave_elapsed")), 3.0), "title screen does not advance the active-play autosave timer")
	main.queue_free()
	await process_frame
	_cleanup_save_files()
	if FileAccess.file_exists(SETTINGS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS_PATH))
	print("ETERNIA main UI layout, modal interaction and autosave tests completed.")
	quit(1 if failed else 0)


func _cleanup_save_files() -> void:
	var primary_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	if DirAccess.dir_exists_absolute(primary_absolute):
		DirAccess.remove_absolute(primary_absolute)
	for path in [SAVE_PATH, BACKUP_PATH, SAVE_PATH + ".tmp", SAVE_PATH + ".bak.tmp", PRESERVED_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _read_file_text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var content := file.get_as_text()
	file.close()
	return content


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Main UI test failed: " + description)


func _expect_right_controls_clear(joystick: Control, attack: Control, interact: Control, ration: Control, locale_name: String) -> void:
	var joystick_rect := Rect2(joystick.position, joystick.size)
	_expect(not joystick_rect.intersects(Rect2(attack.position, attack.size)), locale_name + " right-side joystick does not intersect attack control")
	_expect(not joystick_rect.intersects(Rect2(interact.position, interact.size)), locale_name + " right-side joystick does not intersect interaction control")
	_expect(not joystick_rect.intersects(Rect2(ration.position, ration.size)), locale_name + " right-side joystick does not intersect ration control")
	_expect(attack.size.x >= attack.get_combined_minimum_size().x, locale_name + " attack label fits its control")
	_expect(interact.size.x >= interact.get_combined_minimum_size().x, locale_name + " interaction label fits its control")
	_expect(ration.size.x >= ration.get_combined_minimum_size().x, locale_name + " ration label fits its control")
	_expect(minf(attack.position.x, minf(interact.position.x, ration.position.x)) >= 0.0, locale_name + " right-side controls remain inside the left viewport boundary")
	_expect(joystick.position.x + joystick.size.x <= get_root().get_viewport().get_visible_rect().size.x, locale_name + " right-side joystick remains inside the right viewport boundary")
