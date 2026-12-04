extends SceneTree

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const JOYSTICK_SCRIPT := preload("res://scripts/joystick.gd")
const AUDIO_SCRIPT := preload("res://scripts/audio_manager.gd")
const FX_SCRIPT := preload("res://scripts/world_fx.gd")
const MAIN_SCENE := preload("res://scenes/main.tscn")

var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var player := Node2D.new()
	player.set_script(PLAYER_SCRIPT)
	root.add_child(player)
	player.call("play_action", "attack")
	_expect(str(player.get("action_state")) == "attack", "player attack animation state is activated")
	_expect(float(player.get("action_remaining")) > 0.0, "attack animation has a bounded active duration")
	player.call("play_action", "hit")
	_expect(str(player.get("action_state")) == "hit", "player hit reaction state is activated")
	player.set("virtual_direction", Vector2(1.0, 0.0))
	var player_position_before_invalid_delta: Vector2 = player.position
	var player_clock_before_invalid_delta: float = float(player.get("animation_clock"))
	var player_action_before_invalid_delta: float = float(player.get("action_remaining"))
	player.call("_process", NAN)
	player.call("_process", -0.1)
	_expect(player.position == player_position_before_invalid_delta, "invalid player frame deltas do not move the player")
	_expect(is_equal_approx(float(player.get("animation_clock")), player_clock_before_invalid_delta), "invalid player frame deltas do not advance animation time")
	_expect(is_equal_approx(float(player.get("action_remaining")), player_action_before_invalid_delta), "invalid player frame deltas do not consume action animation time")
	player.set("virtual_direction", Vector2(NAN, 0.0))
	player.call("_process", 0.1)
	_expect(player.position == player_position_before_invalid_delta, "non-finite virtual movement input cannot corrupt player position")
	_expect(is_equal_approx(float(player.get("animation_clock")), player_clock_before_invalid_delta), "non-finite virtual movement input is rejected before animation mutation")
	var joystick := Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	root.add_child(joystick)
	joystick.size = Vector2.ZERO
	joystick.call("_update_stick", Vector2.ZERO)
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "zero-sized joystick safely resets without division by zero")
	joystick.size = Vector2(200.0, 200.0)
	joystick.call("_update_stick", Vector2(NAN, 100.0))
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "non-finite pointer coordinates safely reset joystick state")
	joystick.call("_update_stick", Vector2(10000.0, 100.0))
	var joystick_offset: Vector2 = joystick.get("_knob_offset")
	_expect(is_finite(joystick_offset.x) and is_finite(joystick_offset.y), "large finite pointer movement produces finite joystick geometry")
	_expect(is_equal_approx(joystick_offset.length(), 76.0), "joystick knob offset remains clamped to its configured radius")
	joystick.set("_active_touch", 7)
	joystick.set("_mouse_active", true)
	joystick.set("_knob_offset", Vector2(24.0, 0.0))
	joystick.visible = false
	joystick.call("_input", InputEventMouseMotion.new())
	_expect(int(joystick.get("_active_touch")) == -1, "hiding the joystick releases active touch ownership")
	_expect(not bool(joystick.get("_mouse_active")), "hiding the joystick releases active mouse ownership")
	_expect(joystick.get("_knob_offset") == Vector2.ZERO, "hiding the joystick clears stale movement direction")
	joystick.visible = true
	joystick.queue_free()
	await process_frame
	var audio = AUDIO_SCRIPT.new()
	root.add_child(audio)
	await process_frame
	var music = audio.call("_make_music", 0)
	_expect(music is AudioStreamWAV, "procedural regional music is generated offline")
	_expect(music.loop_mode == AudioStreamWAV.LOOP_FORWARD and music.loop_end > 0, "regional music is configured as a seamless loop")
	var effect = audio.call("_make_tone", 440.0, 660.0, 0.1)
	_expect(effect is AudioStreamWAV and effect.data.size() > 0, "sound effect waveform is generated offline")
	var region_hashes: Array[PackedByteArray] = []
	for region in range(5):
		var regional_music: AudioStreamWAV = audio.call("_make_music", region)
		region_hashes.append(regional_music.data)
	_expect(region_hashes[0] != region_hashes[1] and region_hashes[1] != region_hashes[2] and region_hashes[2] != region_hashes[3] and region_hashes[3] != region_hashes[4], "each of the five regions has a distinct original music waveform")
	for kind in ["attack", "hit", "interact", "collect", "portal", "level", "defeat"]:
		audio.call("play_effect", kind)
		_expect(audio.effects_player.stream is AudioStreamWAV, "sound event profile generates a playable waveform: " + kind)
	audio.call("set_region", 2)
	_expect(int(audio.get("current_region")) == 2, "audio manager selects the active regional soundscape")
	audio.call("set_enabled", false)
	_expect(not bool(audio.get("enabled")), "master mute disables audio playback")
	audio.call("set_enabled", true)
	_expect(bool(audio.get("enabled")), "master audio can be restored after mute")
	var main: Node = MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame
	main.call("_toggle_audio")
	var persisted := ConfigFile.new()
	_expect(persisted.load("user://eternia_settings.cfg") == OK, "audio preference settings file is saved")
	_expect(not bool(persisted.get_value("audio", "enabled", true)), "master mute preference persists across launches")
	main.call("_toggle_audio")
	persisted.load("user://eternia_settings.cfg")
	_expect(bool(persisted.get_value("audio", "enabled", false)), "audio preference can be re-enabled and persisted")
	main.queue_free()
	await process_frame
	var fx := Node2D.new()
	fx.set_script(FX_SCRIPT)
	root.add_child(fx)
	await process_frame
	_expect(fx.has_method("_draw"), "animated world art renderer is available")
	_expect(bool(fx.call("guide_is_engaged", Vector2(340, 330), Vector2(340, 330))), "regional guide detects an in-range player")
	_expect(bool(fx.call("guide_is_engaged", Vector2(445, 330), Vector2(340, 330))), "regional guide interaction range includes the boundary")
	_expect(not bool(fx.call("guide_is_engaged", Vector2(446, 330), Vector2(340, 330))), "regional guide interaction prompt clears outside interaction range")
	_expect(bool(fx.call("guide_gesture_active", 0.0, 0)), "regional guide performs a timed idle greeting gesture")
	_expect(not bool(fx.call("guide_gesture_active", 2.0, 0)), "regional guide greeting gesture returns to a calm idle pose")
	_expect(not bool(fx.call("guide_gesture_active", 0.0, 1)), "regional guide greeting cadence varies by region")
	fx.call("trigger_effect", Vector2(120, 140), "hit")
	_expect((fx.get("transient_effects") as Array).size() == 1, "combat impact creates an animated visual effect")
	var fx_elapsed_before: float = float(fx.get("elapsed"))
	fx.call("_process", NAN)
	fx.call("_process", -0.1)
	_expect(is_equal_approx(float(fx.get("elapsed")), fx_elapsed_before), "invalid animation frame deltas do not poison world effect time")
	var fx_effects: Array = fx.get("transient_effects")
	_expect(is_equal_approx(float(fx_effects[0].get("age", 0.0)), 0.0), "invalid animation frame deltas do not age active effects")
	fx.call("trigger_effect", Vector2(INF, 140), "hit")
	fx.call("trigger_effect", Vector2(120, NAN), "hit")
	_expect((fx.get("transient_effects") as Array).size() == 1, "non-finite effect coordinates are rejected")
	fx.call("trigger_effect", Vector2(120, 140), "untrusted-kind")
	_expect((fx.get("transient_effects") as Array).size() == 1, "unsupported effect kinds are rejected")
	fx.call("trigger_effect", Vector2(-500, 9000), "portal")
	var bounded_effects: Array = fx.get("transient_effects")
	var bounded_position: Vector2 = bounded_effects[1].get("position")
	_expect(bounded_position == Vector2(0, 720), "finite effect coordinates are clamped to the world bounds")
	for index in range(40):
		fx.call("trigger_effect", Vector2(index * 10.0, 140), "hit")
	_expect((fx.get("transient_effects") as Array).size() == FX_SCRIPT.MAX_TRANSIENT_EFFECTS, "transient effect storage remains capped under event bursts")
	fx.call("_process", 0.6)
	_expect((fx.get("transient_effects") as Array).is_empty(), "transient visual effects expire and release their state")
	audio.queue_free()
	player.queue_free()
	fx.queue_free()
	await process_frame
	print("ETERNIA original art, animation and audio tests completed.")
	quit(1 if failed else 0)

func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Creative integration test failed: " + description)
