extends Node2D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const LOCALIZATION_SCRIPT := preload("res://scripts/localization.gd")
const SAVE_MANAGER := preload("res://scripts/save_manager.gd")
const JOYSTICK_SCRIPT := preload("res://scripts/joystick.gd")
const GAMEPLAY_SCRIPT := preload("res://scripts/gameplay_systems.gd")
const AUDIO_SCRIPT := preload("res://scripts/audio_manager.gd")
const WORLD_FX_SCRIPT := preload("res://scripts/world_fx.gd")
const SETTINGS_PATH := "user://eternia_settings.cfg"
const SHARD_POSITIONS := [
	Vector2(280, 265),
	Vector2(510, 520),
	Vector2(850, 255),
	Vector2(1030, 485),
	Vector2(690, 365)
]
const AUTOSAVE_INTERVAL_SECONDS := 10.0
const MAX_SIMULATION_DELTA := 0.25

var localization
var player: Node2D
var collected_shards: Array[String] = []
var world_active := false
var paused := false
var ui: CanvasLayer
var title_label: Label
var subtitle_label: Label
var progress_label: Label
var objective_label: Label
var notice_label: Label
var title_panel: Control
var game_hud: Control
var pause_panel: Control
var new_game_button: Button
var continue_button: Button
var language_button: Button
var pause_button: Button
var resume_button: Button
var save_return_button: Button
var joystick: Control
var joystick_direction := Vector2.ZERO
var joystick_side := "left"
var joystick_side_button: Button
var hud_language_button: Button
var gameplay
var systems_label: Label
var interact_button: Button
var attack_button: Button
var ration_button: Button
var weapon_upgrade_button: Button
var armor_upgrade_button: Button
var inventory_button: Button
var journal_button: Button
var overlay_panel: Control
var overlay_card: Panel
var overlay_title: Label
var overlay_body: Label
var overlay_close_button: Button
var overlay_mode := ""
var audio_manager
var world_fx: Node2D
var audio_enabled := true
var sound_button: Button
var hud_sound_button: Button
var last_health := 100
var autosave_elapsed := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	localization = LOCALIZATION_SCRIPT.new()
	gameplay = GAMEPLAY_SCRIPT.new()
	_load_settings()
	audio_manager = AUDIO_SCRIPT.new()
	audio_manager.name = "OfflineAudioManager"
	audio_manager.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(audio_manager)
	audio_manager.set_enabled(audio_enabled)
	localization.load_locale(localization.current_locale)
	_register_input_actions()
	_build_world()
	_build_interface()
	_refresh_text()
	_show_title()
	_layout_world()
	get_viewport().size_changed.connect(_layout_world)
	get_viewport().size_changed.connect(_layout_interface)
	queue_redraw()


func _register_input_actions() -> void:
	var bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN]
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)


func _build_world() -> void:
	world_fx = Node2D.new()
	world_fx.name = "AnimatedWorldFX"
	world_fx.set_script(WORLD_FX_SCRIPT)
	# Keep ambient animation and transient effects synchronized with the
	# pause state; the main scene itself must remain ALWAYS for pause UI.
	world_fx.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world_fx)
	player = Node2D.new()
	player.name = "Wayfarer"
	player.set_script(PLAYER_SCRIPT)
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.position = Vector2(640.0, 390.0)
	add_child(player)


func _build_interface() -> void:
	ui = CanvasLayer.new()
	ui.name = "Interface"
	add_child(ui)

	title_panel = Control.new()
	title_panel.name = "TitleScreen"
	title_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(title_panel)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 48)
	title_label.add_theme_color_override("font_color", Color(0.91, 0.83, 0.62))
	title_label.size = Vector2(620, 70)
	title_panel.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.add_theme_font_size_override("font_size", 21)
	subtitle_label.add_theme_color_override("font_color", Color(0.72, 0.79, 0.86))
	subtitle_label.size = Vector2(760, 48)
	title_panel.add_child(subtitle_label)

	new_game_button = _make_button(title_panel)
	new_game_button.pressed.connect(_start_new_game)
	continue_button = _make_button(title_panel)
	continue_button.pressed.connect(_continue_game)
	language_button = _make_button(title_panel)
	language_button.pressed.connect(_change_language)
	joystick_side_button = _make_button(title_panel)
	joystick_side_button.pressed.connect(_toggle_joystick_side)
	sound_button = _make_button(title_panel)
	sound_button.pressed.connect(_toggle_audio)
	sound_button.tooltip_text = "Toggle music and sound effects"

	game_hud = Control.new()
	game_hud.name = "GameHUD"
	game_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(game_hud)

	progress_label = Label.new()
	progress_label.add_theme_font_size_override("font_size", 22)
	progress_label.add_theme_color_override("font_color", Color(0.91, 0.83, 0.62))
	progress_label.size = Vector2(300, 40)
	game_hud.add_child(progress_label)

	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 18)
	objective_label.add_theme_color_override("font_color", Color(0.77, 0.84, 0.8))
	objective_label.size = Vector2(350, 72)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_hud.add_child(objective_label)

	notice_label = Label.new()
	notice_label.add_theme_font_size_override("font_size", 18)
	notice_label.add_theme_color_override("font_color", Color(0.96, 0.83, 0.52))
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.size = Vector2(440, 40)
	game_hud.add_child(notice_label)

	hud_language_button = _make_button(game_hud)
	hud_language_button.custom_minimum_size = Vector2(170, 44)
	hud_language_button.size = hud_language_button.custom_minimum_size
	hud_language_button.pressed.connect(_change_language)
	pause_button = _make_button(game_hud)
	pause_button.custom_minimum_size = Vector2(150, 44)
	pause_button.size = pause_button.custom_minimum_size
	pause_button.pressed.connect(_toggle_pause)
	hud_sound_button = _make_button(game_hud)
	hud_sound_button.custom_minimum_size = Vector2(112, 44)
	hud_sound_button.size = hud_sound_button.custom_minimum_size
	hud_sound_button.pressed.connect(_toggle_audio)
	hud_sound_button.tooltip_text = "Toggle music and sound effects"
	interact_button = _make_button(game_hud)
	interact_button.custom_minimum_size = Vector2(170, 48)
	interact_button.size = interact_button.custom_minimum_size
	interact_button.pressed.connect(_interact)
	attack_button = _make_button(game_hud)
	attack_button.custom_minimum_size = Vector2(150, 48)
	attack_button.size = attack_button.custom_minimum_size
	attack_button.pressed.connect(_attack)
	ration_button = _make_button(game_hud)
	ration_button.custom_minimum_size = Vector2(170, 48)
	ration_button.size = ration_button.custom_minimum_size
	ration_button.pressed.connect(_use_ration)
	weapon_upgrade_button = _make_button(game_hud)
	weapon_upgrade_button.custom_minimum_size = Vector2(196, 44)
	weapon_upgrade_button.size = weapon_upgrade_button.custom_minimum_size
	weapon_upgrade_button.pressed.connect(_upgrade_weapon)
	armor_upgrade_button = _make_button(game_hud)
	armor_upgrade_button.custom_minimum_size = Vector2(196, 44)
	armor_upgrade_button.size = armor_upgrade_button.custom_minimum_size
	armor_upgrade_button.pressed.connect(_upgrade_armor)
	inventory_button = _make_button(game_hud)
	inventory_button.custom_minimum_size = Vector2(174, 42)
	inventory_button.size = inventory_button.custom_minimum_size
	inventory_button.pressed.connect(_show_inventory)
	journal_button = _make_button(game_hud)
	journal_button.custom_minimum_size = Vector2(174, 42)
	journal_button.size = journal_button.custom_minimum_size
	journal_button.pressed.connect(_show_journal)
	systems_label = Label.new()
	systems_label.add_theme_font_size_override("font_size", 16)
	systems_label.add_theme_color_override("font_color", Color(0.82, 0.88, 0.83))
	systems_label.size = Vector2(500, 72)
	systems_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_hud.add_child(systems_label)

	joystick = Control.new()
	joystick.name = "VirtualJoystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.custom_minimum_size = Vector2(176, 176)
	joystick.size = joystick.custom_minimum_size
	joystick.connect("direction_changed", Callable(self, "_set_joystick_direction"))
	game_hud.add_child(joystick)

	pause_panel = Control.new()
	pause_panel.name = "PausePanel"
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(pause_panel)
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.04, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.add_child(shade)
	var pause_title := Label.new()
	pause_title.name = "PauseTitle"
	pause_title.add_theme_font_size_override("font_size", 34)
	pause_title.add_theme_color_override("font_color", Color(0.91, 0.83, 0.62))
	pause_title.size = Vector2(420, 52)
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_panel.add_child(pause_title)
	resume_button = _make_button(pause_panel)
	resume_button.pressed.connect(_toggle_pause)
	save_return_button = _make_button(pause_panel)
	save_return_button.pressed.connect(_save_and_return)
	pause_panel.set_meta("pause_title", pause_title)
	pause_panel.visible = false

	overlay_panel = Control.new()
	overlay_panel.name = "InventoryJournalOverlay"
	overlay_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(overlay_panel)
	var overlay_shade := ColorRect.new()
	overlay_shade.color = Color(0.01, 0.02, 0.04, 0.84)
	overlay_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_panel.add_child(overlay_shade)
	overlay_card = Panel.new()
	overlay_card.add_theme_stylebox_override("panel", _make_overlay_style())
	overlay_panel.add_child(overlay_card)
	overlay_title = Label.new()
	overlay_title.add_theme_font_size_override("font_size", 30)
	overlay_title.add_theme_color_override("font_color", Color(0.91, 0.83, 0.62))
	overlay_title.size = Vector2(680, 48)
	overlay_card.add_child(overlay_title)
	overlay_body = Label.new()
	overlay_body.add_theme_font_size_override("font_size", 20)
	overlay_body.add_theme_color_override("font_color", Color(0.84, 0.89, 0.86))
	overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	overlay_card.add_child(overlay_body)
	overlay_close_button = _make_button(overlay_card)
	overlay_close_button.custom_minimum_size = Vector2(176, 48)
	overlay_close_button.size = overlay_close_button.custom_minimum_size
	overlay_close_button.pressed.connect(_close_overlay)
	overlay_panel.visible = false


func _make_overlay_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.085, 0.12, 0.98)
	style.border_color = Color(0.48, 0.61, 0.55, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 28.0
	style.content_margin_top = 22.0
	style.content_margin_right = 28.0
	style.content_margin_bottom = 22.0
	return style


func _make_button(parent: Node) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(210, 54)
	button.size = button.custom_minimum_size
	button.add_theme_font_size_override("font_size", 18)
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	return button


func _set_joystick_direction(direction: Vector2) -> void:
	var input_blocked := not world_active or paused or (is_instance_valid(overlay_panel) and overlay_panel.visible)
	joystick_direction = Vector2.ZERO if input_blocked else direction
	if is_instance_valid(player):
		player.set("virtual_direction", joystick_direction)


func _load_settings() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		localization.current_locale = str(settings.get_value("localization", "locale", "en-IN"))
		joystick_side = str(settings.get_value("controls", "joystick_side", "left"))
		var saved_audio_enabled: Variant = settings.get_value("audio", "enabled", true)
		audio_enabled = saved_audio_enabled if typeof(saved_audio_enabled) == TYPE_BOOL else true
	else:
		localization.current_locale = ""
	if joystick_side != "right":
		joystick_side = "left"


func _save_settings() -> void:
	var settings := ConfigFile.new()
	settings.set_value("localization", "locale", localization.current_locale)
	settings.set_value("controls", "joystick_side", joystick_side)
	settings.set_value("audio", "enabled", audio_enabled)
	var result := settings.save(SETTINGS_PATH)
	if result != OK:
		push_warning("Unable to save local ETERNIA settings.")


func _toggle_joystick_side() -> void:
	joystick_side = "right" if joystick_side == "left" else "left"
	_save_settings()
	_refresh_text()
	_layout_interface()


func _toggle_audio() -> void:
	audio_enabled = not audio_enabled
	if is_instance_valid(audio_manager):
		audio_manager.set_enabled(audio_enabled)
	_save_settings()
	if is_instance_valid(sound_button):
		sound_button.text = "♫ ON" if audio_enabled else "♫ OFF"
	if is_instance_valid(hud_sound_button):
		hud_sound_button.text = sound_button.text


func _refresh_text() -> void:
	title_label.text = localization.text_for("game_title")
	subtitle_label.text = localization.text_for("game_subtitle")
	new_game_button.text = localization.text_for("menu_new")
	continue_button.text = localization.text_for("menu_continue")
	language_button.text = "%s: %s" % [localization.text_for("menu_language"), localization.current_locale]
	hud_language_button.text = "%s: %s" % [localization.text_for("menu_language"), localization.current_locale]
	joystick_side_button.text = "%s: %s" % [localization.text_for("control_side"), localization.text_for("control_side_" + joystick_side)]
	sound_button.text = "♫ ON" if audio_enabled else "♫ OFF"
	hud_sound_button.text = sound_button.text
	pause_button.text = localization.text_for("pause")
	interact_button.text = localization.text_for("interact")
	attack_button.text = localization.text_for("attack")
	ration_button.text = localization.text_for("use_ration")
	weapon_upgrade_button.text = localization.text_for("upgrade_weapon")
	armor_upgrade_button.text = localization.text_for("upgrade_armor")
	inventory_button.text = localization.text_for("inventory")
	journal_button.text = localization.text_for("quest_journal")
	overlay_close_button.text = localization.text_for("close")
	_refresh_systems_text()
	resume_button.text = localization.text_for("resume")
	save_return_button.text = localization.text_for("save_return")
	pause_panel.get_meta("pause_title").text = localization.text_for("pause")
	objective_label.text = localization.text_for("objective")
	_update_progress()


func _layout_interface() -> void:
	if not is_instance_valid(ui):
		return
	var size := get_viewport_rect().size
	title_label.position = Vector2(48, 54)
	subtitle_label.position = Vector2(54, 116)
	for title_button in [new_game_button, continue_button, language_button, joystick_side_button, sound_button]:
		title_button.size.x = maxf(title_button.custom_minimum_size.x, title_button.get_combined_minimum_size().x)
	var title_menu_start_y := clampf(size.y * 0.43, 176.0, 220.0)
	var title_menu_spacing := 66.0 if size.y >= 560.0 else 58.0
	new_game_button.position = Vector2(54, title_menu_start_y)
	continue_button.position = Vector2(54, title_menu_start_y + title_menu_spacing)
	language_button.position = Vector2(54, title_menu_start_y + title_menu_spacing * 2.0)
	joystick_side_button.position = Vector2(54, title_menu_start_y + title_menu_spacing * 3.0)
	sound_button.position = Vector2(54.0 + joystick_side_button.get_combined_minimum_size().x + 14.0, title_menu_start_y + title_menu_spacing * 3.0)
	hud_language_button.position = Vector2(34, 34)
	progress_label.position = Vector2(size.x - 300, 34)
	objective_label.position = Vector2(size.x - 360, 82)
	notice_label.position = Vector2(size.x * 0.5 - 220, 128)
	# Keep Pause beside the language control; the right edge is reserved for
	# progress and objective information on both phone and tablet layouts.
	pause_button.position = Vector2(220, 34)
	hud_sound_button.position = Vector2(390, 34)
	# Measure localized action labels on both joystick sides. The controls
	# share a measured column when the joystick is right; with a left joystick,
	# the action row is anchored to the right edge with explicit separation.
	var ration_width := maxf(ration_button.custom_minimum_size.x, ration_button.get_combined_minimum_size().x)
	var attack_width := maxf(attack_button.custom_minimum_size.x, attack_button.get_combined_minimum_size().x)
	var interact_width := maxf(interact_button.custom_minimum_size.x, interact_button.get_combined_minimum_size().x)
	ration_button.size.x = ration_width
	attack_button.size.x = attack_width
	interact_button.size.x = interact_width
	if joystick_side == "right":
		ration_button.position = Vector2(0.0, size.y - 202.0)
		attack_button.position = Vector2(0.0, size.y - 142.0)
		interact_button.position = Vector2(0.0, size.y - 82.0)
		var right_control_width := maxf(attack_width, maxf(interact_width, ration_width))
		var right_control_x := size.x - 210.0 - right_control_width - 18.0
		ration_button.position.x = right_control_x
		attack_button.position.x = right_control_x
		interact_button.position.x = right_control_x
	else:
		attack_button.position = Vector2(size.x - 34.0 - attack_width, size.y - 82.0)
		interact_button.position = Vector2(attack_button.position.x - 18.0 - interact_width, size.y - 82.0)
		ration_button.position = Vector2(interact_button.position.x, size.y - 142.0)
	# Keep the top utility controls clear of the joystick on short landscape
	# screens. When the joystick is on the left, move this two-column group
	# right; when it is on the right, retain the left-side utility cluster.
	var utility_controls_x := 34.0 if joystick_side == "right" else 220.0
	var weapon_width := maxf(weapon_upgrade_button.custom_minimum_size.x, weapon_upgrade_button.get_combined_minimum_size().x)
	var armor_width := maxf(armor_upgrade_button.custom_minimum_size.x, armor_upgrade_button.get_combined_minimum_size().x)
	var inventory_width := maxf(inventory_button.custom_minimum_size.x, inventory_button.get_combined_minimum_size().x)
	var journal_width := maxf(journal_button.custom_minimum_size.x, journal_button.get_combined_minimum_size().x)
	weapon_upgrade_button.size.x = weapon_width
	armor_upgrade_button.size.x = armor_width
	inventory_button.size.x = inventory_width
	journal_button.size.x = journal_width
	var utility_second_column_x := utility_controls_x + maxf(weapon_width, inventory_width) + 10.0
	weapon_upgrade_button.position = Vector2(utility_controls_x, 166)
	armor_upgrade_button.position = Vector2(utility_second_column_x, 166)
	inventory_button.position = Vector2(utility_controls_x, 220)
	journal_button.position = Vector2(utility_second_column_x, 220)
	systems_label.position = Vector2(34, 88)
	if is_instance_valid(overlay_card):
		var card_width := clampf(size.x - 48.0, 360.0, 820.0)
		var card_height := clampf(size.y - 72.0, 360.0, 560.0)
		overlay_card.size = Vector2(card_width, card_height)
		overlay_card.position = (size - overlay_card.size) * 0.5
		overlay_title.position = Vector2(28, 22)
		overlay_title.size = Vector2(card_width - 56, 48)
		overlay_body.position = Vector2(30, 88)
		overlay_body.size = Vector2(card_width - 60, card_height - 166)
		overlay_close_button.position = Vector2(card_width - 206, card_height - 70)
	joystick.position = Vector2(34, size.y - 210) if joystick_side == "left" else Vector2(size.x - 210, size.y - 210)
	pause_panel.get_meta("pause_title").position = Vector2(size.x * 0.5 - 90, size.y * 0.5 - 120)
	resume_button.position = Vector2(size.x * 0.5 - 105, size.y * 0.5 - 48)
	save_return_button.position = Vector2(size.x * 0.5 - 105, size.y * 0.5 + 18)


func _show_title() -> void:
	world_active = false
	paused = false
	joystick_direction = Vector2.ZERO
	if is_instance_valid(joystick):
		joystick.call("reset_stick")
	title_panel.visible = true
	game_hud.visible = false
	pause_panel.visible = false
	overlay_panel.visible = false
	player.visible = false
	player.set_process(false)
	continue_button.disabled = SAVE_MANAGER.load_game().is_empty()
	_layout_interface()
	if new_game_button.visible and not new_game_button.disabled:
		new_game_button.grab_focus()


func _show_game() -> void:
	world_active = true
	paused = false
	autosave_elapsed = 0.0
	joystick_direction = Vector2.ZERO
	player.set("virtual_direction", Vector2.ZERO)
	title_panel.visible = false
	game_hud.visible = true
	pause_panel.visible = false
	overlay_panel.visible = false
	player.visible = true
	player.set_process(true)
	notice_label.text = ""
	_refresh_systems_text()
	_update_progress()
	_layout_interface()


func _start_new_game() -> void:
	collected_shards.clear()
	gameplay.start_new_journey()
	last_health = gameplay.player_health
	player.position = Vector2(640.0, 390.0)
	queue_redraw()
	audio_manager.set_region(int(gameplay.region_index))
	_show_game()
	_save_game()


func _continue_game() -> void:
	var data := SAVE_MANAGER.load_game()
	if data.is_empty():
		_start_new_game()
		return
	gameplay.load_state(data.get("gameplay_state", {}))
	last_health = gameplay.player_health
	var position_data: Dictionary = data.get("player_position", {})
	player.position = Vector2(
		float(position_data.get("x", 640.0)),
		float(position_data.get("y", 390.0))
	)
	player.call("clamp_to_world_bounds")
	collected_shards.clear()
	var saved_shards: Array = data.get("collected_shards", [])
	for index in range(SHARD_POSITIONS.size()):
		var shard_id := "shard_%02d" % index
		if saved_shards.has(shard_id):
			collected_shards.append(shard_id)
	queue_redraw()
	audio_manager.set_region(int(gameplay.region_index))
	_show_game()


func _change_language() -> void:
	localization.toggle_locale()
	_save_settings()
	_refresh_text()
	_layout_interface()


func _toggle_pause() -> void:
	if not world_active:
		return
	paused = not paused
	pause_panel.visible = paused
	var pause_title: Label = pause_panel.get_meta("pause_title")
	pause_title.text = localization.text_for("pause")
	pause_title.add_theme_font_size_override("font_size", 34)
	if paused:
		_save_game()
		joystick_direction = Vector2.ZERO
		player.virtual_direction = Vector2.ZERO
		joystick.reset_stick()
		resume_button.grab_focus()
	else:
		pause_button.grab_focus()
	get_tree().paused = paused
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS


func _save_and_return() -> void:
	if not _save_game():
		return
	get_tree().paused = false
	_show_title()


func _show_save_failure() -> void:
	var pause_title: Label = pause_panel.get_meta("pause_title")
	pause_title.text = localization.text_for("save_failed")
	pause_title.add_theme_font_size_override("font_size", 18)


func _save_game() -> bool:
	if not world_active or not is_instance_valid(player):
		return false
	var saved := SAVE_MANAGER.save_game(player.position, collected_shards, gameplay.to_dict())
	if not saved:
		if is_instance_valid(overlay_panel) and overlay_panel.visible:
			# Android can background the app while a modal is open. Keep a failed
			# lifecycle save visible above the modal instead of behind its shade.
			if is_instance_valid(overlay_title):
				overlay_title.text = localization.text_for("save_failed")
			if is_instance_valid(notice_label):
				notice_label.text = localization.text_for("save_failed")
		elif paused:
			_show_save_failure()
		elif is_instance_valid(notice_label):
			notice_label.text = localization.text_for("save_failed")
	else:
		if is_instance_valid(notice_label) and notice_label.text == localization.text_for("save_failed"):
			notice_label.text = ""
		if is_instance_valid(overlay_panel) and overlay_panel.visible:
			_refresh_overlay_content()
	return saved


func _interact() -> void:
	if not world_active or paused:
		return
	var result: Dictionary = gameplay.interact(player.position)
	if result.has("region_changed"):
		world_fx.call("trigger_effect", player.position, "portal")
		audio_manager.play_effect("portal")
		audio_manager.set_region(int(gameplay.region_index))
		player.call("play_action", "interact")
	else:
		audio_manager.play_effect("interact")
		player.play_action("interact")
	if result.has("region_changed"):
		notice_label.text = localization.text_for("region_arrival") % localization.text_for(str(result.region_changed))
	else:
		notice_label.text = localization.text_for(str(result.get("key", "no_interaction")))
	_refresh_systems_text()
	_refresh_overlay_content()
	_save_game()
	queue_redraw()


func _attack() -> void:
	if not world_active or paused:
		return
	var level_before: int = int(gameplay.level)
	var nearest_enemy_position := Vector2.ZERO
	var nearest_enemy_distance: float = float(gameplay.PLAYER_ATTACK_RANGE)
	for enemy in gameplay.enemies:
		if bool(enemy.get("alive", false)):
			var enemy_position: Vector2 = enemy.get("position", Vector2.ZERO)
			var distance := player.position.distance_to(enemy_position)
			if distance < nearest_enemy_distance:
				nearest_enemy_distance = distance
				nearest_enemy_position = enemy_position
	var result: Dictionary = gameplay.attack(player.position)
	player.call("play_action", "attack")
	if str(result.get("key", "")) == "enemy_hit" or bool(result.get("defeated", false)):
		world_fx.call("trigger_effect", nearest_enemy_position, "hit")
	audio_manager.play_effect("attack")
	if str(result.get("key", "")) == "enemy_hit" or bool(result.get("defeated", false)):
		audio_manager.play_effect("hit")
	if gameplay.level > level_before:
		audio_manager.play_effect("level")
	notice_label.text = localization.text_for(str(result.get("key", "attack_miss")))
	_refresh_systems_text()
	_refresh_overlay_content()
	_save_game()
	queue_redraw()


func _upgrade_weapon() -> void:
	if not world_active or paused:
		return
	var result: Dictionary = gameplay.upgrade_weapon()
	notice_label.text = localization.text_for(str(result.get("key", "upgrade_materials")))
	_refresh_systems_text()
	_refresh_overlay_content()
	_save_game()


func _upgrade_armor() -> void:
	if not world_active or paused:
		return
	var result: Dictionary = gameplay.upgrade_armor()
	notice_label.text = localization.text_for(str(result.get("key", "upgrade_materials")))
	_refresh_systems_text()
	_refresh_overlay_content()
	_save_game()


func _use_ration() -> void:
	if not world_active or paused:
		return
	var result: Dictionary = gameplay.use_field_ration()
	notice_label.text = localization.text_for(str(result.get("key", "no_rations")))
	_refresh_systems_text()
	_refresh_overlay_content()
	_save_game()


func _show_inventory() -> void:
	if not world_active or paused:
		return
	# Autosave the latest player/world state before a modal pauses the active
	# gameplay loop and its periodic autosave timer.
	if not _save_game():
		return
	overlay_mode = "inventory"
	overlay_panel.visible = true
	joystick_direction = Vector2.ZERO
	player.virtual_direction = Vector2.ZERO
	joystick.reset_stick()
	get_tree().paused = true
	_refresh_overlay_content()
	_layout_interface()
	overlay_close_button.grab_focus()


func _show_journal() -> void:
	if not world_active or paused:
		return
	# Autosave the latest player/world state before a modal pauses the active
	# gameplay loop and its periodic autosave timer.
	if not _save_game():
		return
	overlay_mode = "journal"
	overlay_panel.visible = true
	joystick_direction = Vector2.ZERO
	player.virtual_direction = Vector2.ZERO
	joystick.reset_stick()
	get_tree().paused = true
	_refresh_overlay_content()
	_layout_interface()
	overlay_close_button.grab_focus()


func _close_overlay() -> void:
	if not is_instance_valid(overlay_panel) or not overlay_panel.visible:
		return
	var return_focus: Control = journal_button if overlay_mode == "journal" else inventory_button
	overlay_panel.visible = false
	overlay_mode = ""
	get_tree().paused = false
	if is_instance_valid(return_focus):
		return_focus.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode != KEY_ESCAPE and event.keycode != KEY_BACK:
		return
	if is_instance_valid(overlay_panel) and overlay_panel.visible:
		_close_overlay()
		get_viewport().set_input_as_handled()
	elif paused:
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif world_active:
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _refresh_overlay_content() -> void:
	if not is_instance_valid(overlay_panel) or not overlay_panel.visible:
		return
	if overlay_mode == "inventory":
		var weapon_cost: int = 10 + gameplay.weapon_tier * 10
		var weapon_fragments: int = 2 + gameplay.weapon_tier
		var armor_cost: int = 10 + gameplay.armor_tier * 10
		var armor_fragments: int = 2 + gameplay.armor_tier
		overlay_title.text = localization.text_for("inventory_equipment")
		overlay_body.text = "%s: %d\n%s: %d\n%s: %d\n\n%s: %d / 3\n%s: %d / 3\n\n%s\n%s\n\n%s\n%s" % [localization.text_for("dust"), gameplay.inventory.continuum_dust, localization.text_for("fragments"), gameplay.inventory.shard_fragment, localization.text_for("rations"), gameplay.inventory.field_ration, localization.text_for("weapon_tier"), gameplay.weapon_tier, localization.text_for("armor_tier"), gameplay.armor_tier, localization.text_for("weapon_next_cost") % [weapon_cost, weapon_fragments] if gameplay.weapon_tier < 3 else localization.text_for("weapon_maxed"), localization.text_for("armor_next_cost") % [armor_cost, armor_fragments] if gameplay.armor_tier < 3 else localization.text_for("armor_maxed"), localization.text_for("weapon_effect"), localization.text_for("armor_effect")]
	elif overlay_mode == "journal":
		var journal: Dictionary = gameplay.quest_journal()
		overlay_title.text = localization.text_for("quest_journal")
		overlay_body.text = "%s: %s\n%s: %s\n%s: %d\n%s: %d\n%s: %d / %d\n\n%s: %d / %d" % [localization.text_for("journal_region"), localization.text_for(str(journal.region_key)), localization.text_for("journal_objective"), localization.text_for(str(journal.objective_key)), localization.text_for("journal_enemies"), int(journal.living_enemies), localization.text_for("journal_defeated"), int(journal.defeated_total), localization.text_for("journal_region_progress"), int(journal.region_number), int(journal.region_count), localization.text_for("journal_shards"), collected_shards.size(), SHARD_POSITIONS.size()]


func _refresh_systems_text() -> void:
	if not is_instance_valid(systems_label) or gameplay == null:
		return
	var region_name: String = localization.text_for(str(gameplay.current_region.get("name_key", "region_verdant")))
	systems_label.text = "%s  |  %s %d  |  %s %d/%d  |  %s %d  |  %s %d  |  %s %d" % [region_name, localization.text_for("level"), gameplay.level, localization.text_for("health"), gameplay.player_health, gameplay.PLAYER_MAX_HEALTH, localization.text_for("xp"), gameplay.xp, localization.text_for("dust"), gameplay.inventory.continuum_dust, localization.text_for("fragments"), gameplay.inventory.shard_fragment] + "  |  " + localization.text_for("rations") + " " + str(gameplay.inventory.field_ration) + "  |  " + localization.text_for("weapon_tier") + " " + str(gameplay.weapon_tier) + "  |  " + localization.text_for("armor_tier") + " " + str(gameplay.armor_tier)
	if gameplay.quest_stage == 0:
		objective_label.text = localization.text_for("quest_speak")
	elif gameplay.quest_stage == 1:
		objective_label.text = localization.text_for("quest_hunt")
	else:
		objective_label.text = localization.text_for("quest_gate")
	_update_progress()
	_refresh_overlay_content()


func _update_progress() -> void:
	if not is_instance_valid(progress_label):
		return
	progress_label.text = localization.text_for("hud_shards") % [collected_shards.size(), SHARD_POSITIONS.size()]
	if gameplay.quest_stage == 0:
		objective_label.text = localization.text_for("quest_speak")
	elif gameplay.quest_stage == 1:
		objective_label.text = localization.text_for("quest_hunt")
	else:
		objective_label.text = localization.text_for("quest_gate")


func _process(_delta: float) -> void:
	if not is_finite(_delta) or _delta <= 0.0 or _delta > MAX_SIMULATION_DELTA:
		return
	if not world_active or paused or get_tree().paused:
		return
	var enemy_positions_before: Array[Vector2] = []
	for enemy in gameplay.enemies:
		enemy_positions_before.append(enemy.get("position", Vector2.ZERO))
	var player_defeated: bool = gameplay.update_world(player.position, _delta)
	if player_defeated:
		player.call("play_action", "hit")
		audio_manager.play_effect("defeat")
		player.position = Vector2(640.0, 390.0)
		notice_label.text = localization.text_for("player_recovered")
		_save_game()
		queue_redraw()
	elif _enemy_positions_changed(enemy_positions_before):
		# The world background is static; redraw its procedural geometry only
		# while dictionary-backed enemies actually move or another event changes it.
		queue_redraw()
	if gameplay.player_health != last_health:
		last_health = gameplay.player_health
		_refresh_systems_text()
		_save_game()
	# PlayerController enforces world bounds immediately after movement.
	for index in range(SHARD_POSITIONS.size()):
		var shard_id := "shard_%02d" % index
		if not collected_shards.has(shard_id) and player.position.distance_to(SHARD_POSITIONS[index]) < 42.0:
			collected_shards.append(shard_id)
			world_fx.call("trigger_effect", SHARD_POSITIONS[index], "collect")
			audio_manager.play_effect("collect")
			_update_progress()
			notice_label.text = localization.text_for("objective_complete") if collected_shards.size() == SHARD_POSITIONS.size() else localization.text_for("shard_found")
			_save_game()
			queue_redraw()
	autosave_elapsed += _delta
	if autosave_elapsed >= AUTOSAVE_INTERVAL_SECONDS:
		autosave_elapsed = 0.0
		_save_game()


func _enemy_positions_changed(previous_positions: Array[Vector2]) -> bool:
	if previous_positions.size() != gameplay.enemies.size():
		return true
	for index in range(previous_positions.size()):
		var current_position: Vector2 = gameplay.enemies[index].get("position", Vector2.ZERO)
		if not previous_positions[index].is_equal_approx(current_position):
			return true
	return false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		joystick_direction = Vector2.ZERO
		if is_instance_valid(player):
			player.virtual_direction = Vector2.ZERO
		if is_instance_valid(joystick):
			joystick.reset_stick()
		_save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		joystick_direction = Vector2.ZERO
		if is_instance_valid(player):
			player.virtual_direction = Vector2.ZERO
		if is_instance_valid(joystick):
			joystick.reset_stick()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
		get_tree().quit()


func _exit_tree() -> void:
	_save_game()



func _world_viewport_scale(viewport_size: Vector2) -> Vector2:
	# Preserve the authored world's aspect ratio; letterbox unused horizontal space
	# instead of stretching characters, circles and polygon details on ultrawide phones.
	var fit_scale := minf(maxf(viewport_size.x, 1.0) / 1280.0, maxf(viewport_size.y, 1.0) / 720.0)
	return Vector2.ONE * fit_scale


func _layout_world() -> void:
	# All simulation and world drawing stay in canonical 1280x720 space.
	# Fit and center the complete world; CanvasLayer HUD remains viewport-relative.
	var viewport_size := get_viewport_rect().size
	scale = _world_viewport_scale(viewport_size)
	position = (viewport_size - Vector2(1280.0, 720.0) * scale) * 0.5
	queue_redraw()


func _draw_region_environment() -> void:
	var region_index: int = int(gameplay.region_index)
	var verdant := Color(0.035, 0.105, 0.075)
	var frost := Color(0.055, 0.105, 0.17)
	var ashen := Color(0.13, 0.055, 0.045)
	var drowned := Color(0.025, 0.095, 0.12)
	var celestial := Color(0.055, 0.045, 0.14)
	var ground: Color = [verdant, frost, ashen, drowned, celestial][clampi(region_index, 0, 4)]
	# The parent Node2D applies the viewport transform to all world geometry.
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), ground, true)

	match region_index:
		0:
			# Verdant Reach: winding woodland trail, clearings and clustered canopy.
			var trail := PackedVector2Array([
				Vector2(0, 515), Vector2(190, 455), Vector2(360, 475),
				Vector2(520, 390), Vector2(700, 410), Vector2(860, 325),
				Vector2(1050, 345), Vector2(1280.0, 285),
				Vector2(1280.0, 385), Vector2(1060, 445), Vector2(880, 430),
				Vector2(710, 515), Vector2(530, 490), Vector2(365, 565),
				Vector2(170, 550), Vector2(0, 610)
			])
			draw_colored_polygon(trail, Color(0.22, 0.19, 0.11, 0.78))
			draw_polyline(PackedVector2Array([Vector2(0, 515), Vector2(190, 455), Vector2(360, 475), Vector2(520, 390), Vector2(700, 410), Vector2(860, 325), Vector2(1050, 345), Vector2(1280.0, 285)]), Color(0.48, 0.42, 0.25, 0.8), 5.0)
			for point in [Vector2(90, 235), Vector2(205, 345), Vector2(430, 235), Vector2(620, 275), Vector2(830, 220), Vector2(1080, 220), Vector2(1160, 560), Vector2(930, 585), Vector2(420, 625), Vector2(180, 625)]:
				_draw_tree_cluster(point, 1.0)
			for point in [Vector2(460, 315), Vector2(740, 570), Vector2(1000, 505)]:
				draw_circle(point, 36.0, Color(0.22, 0.38, 0.23, 0.22))
		1:
			# Frostveil: frozen river crossing, snow shelves and blue ice spires.
			draw_colored_polygon(PackedVector2Array([
				Vector2(0, 360), Vector2(210, 300), Vector2(390, 350),
				Vector2(570, 285), Vector2(760, 340), Vector2(930, 275),
				Vector2(1280.0, 320), Vector2(1280.0, 410),
				Vector2(930, 375), Vector2(760, 440), Vector2(570, 375),
				Vector2(390, 445), Vector2(210, 390), Vector2(0, 445)
			]), Color(0.18, 0.42, 0.55, 0.62))
			draw_polyline(PackedVector2Array([Vector2(0, 360), Vector2(210, 300), Vector2(390, 350), Vector2(570, 285), Vector2(760, 340), Vector2(930, 275), Vector2(1280.0, 320)]), Color(0.56, 0.78, 0.88, 0.75), 4.0)
			draw_polyline(PackedVector2Array([Vector2(0, 445), Vector2(210, 390), Vector2(390, 445), Vector2(570, 375), Vector2(760, 440), Vector2(930, 375), Vector2(1280.0, 410)]), Color(0.56, 0.78, 0.88, 0.55), 4.0)
			for point in [Vector2(130, 235), Vector2(370, 560), Vector2(650, 220), Vector2(890, 555), Vector2(1120, 220)]:
				_draw_crystal_cluster(point, 1.0)
			for x in range(80, int(1280.0), 190):
				draw_arc(Vector2(x, 610), 42.0, PI, TAU, 32, Color(0.72, 0.85, 0.92, 0.28), 3.0)
		2:
			# Ashen Dominion: fractured lava seams, scorched ground and basalt vents.
			for x in [170.0, 465.0, 760.0, 1060.0]:
				var fissure := PackedVector2Array([
					Vector2(x - 18, 145), Vector2(x + 12, 250), Vector2(x - 8, 345),
					Vector2(x + 28, 445), Vector2(x - 2, 570), Vector2(x + 22, 720),
					Vector2(x + 48, 720), Vector2(x + 22, 565), Vector2(x + 52, 445),
					Vector2(x + 18, 345), Vector2(x + 42, 250), Vector2(x + 8, 145)
				])
				draw_colored_polygon(fissure, Color(0.68, 0.19, 0.055, 0.58))
				draw_line(Vector2(x + 5, 155), Vector2(x + 25, 705), Color(1.0, 0.48, 0.12, 0.5), 3.0)
			for point in [Vector2(300, 250), Vector2(590, 570), Vector2(900, 235), Vector2(1120, 560)]:
				draw_circle(point, 54.0, Color(0.025, 0.025, 0.03, 0.42))
				draw_arc(point, 52.0, 0.0, TAU, 64, Color(0.62, 0.24, 0.12, 0.72), 5.0)
				draw_arc(point, 34.0, 0.0, TAU, 48, Color(0.95, 0.39, 0.09, 0.45), 3.0)
			for point in [Vector2(120, 300), Vector2(390, 480), Vector2(690, 230), Vector2(980, 470)]:
				_draw_basalt_vent(point, 1.0)
		3:
			# Drowned Expanse: flooded channels, stone causeways and sunken ruins.
			draw_colored_polygon(PackedVector2Array([
				Vector2(0, 265), Vector2(220, 225), Vector2(360, 285),
				Vector2(520, 250), Vector2(680, 305), Vector2(850, 255),
				Vector2(1030, 300), Vector2(1280.0, 260), Vector2(1280.0, 355),
				Vector2(1030, 390), Vector2(850, 345), Vector2(680, 395),
				Vector2(520, 340), Vector2(360, 380), Vector2(220, 325), Vector2(0, 360)
			]), Color(0.08, 0.32, 0.39, 0.68))
			draw_polyline(PackedVector2Array([Vector2(0, 265), Vector2(220, 225), Vector2(360, 285), Vector2(520, 250), Vector2(680, 305), Vector2(850, 255), Vector2(1030, 300), Vector2(1280.0, 260)]), Color(0.28, 0.62, 0.66, 0.65), 4.0)
			draw_polyline(PackedVector2Array([Vector2(0, 360), Vector2(220, 325), Vector2(360, 380), Vector2(520, 340), Vector2(680, 395), Vector2(850, 345), Vector2(1030, 390), Vector2(1280.0, 355)]), Color(0.28, 0.62, 0.66, 0.5), 4.0)
			for point in [Vector2(160, 520), Vector2(430, 205), Vector2(700, 555), Vector2(1010, 500)]:
				_draw_ruin_column(point, 1.0)
			for x in range(100, int(1280.0), 220):
				draw_arc(Vector2(x, 590), 48.0, 0.0, PI, 36, Color(0.32, 0.72, 0.75, 0.38), 2.0)
		4:
			# Celestial Divide: floating isles, starfield and fractured constellation paths.
			for point in [Vector2(150, 240), Vector2(390, 510), Vector2(670, 235), Vector2(920, 505), Vector2(1130, 245)]:
				draw_circle(point, 66.0, Color(0.19, 0.17, 0.39, 0.42))
				draw_arc(point, 68.0, 0.0, TAU, 64, Color(0.55, 0.49, 0.84, 0.58), 3.0)
				draw_colored_polygon(PackedVector2Array([
					point + Vector2(-48, 24), point + Vector2(-28, 48),
					point + Vector2(22, 55), point + Vector2(48, 24),
					point + Vector2(15, 38), point + Vector2(-22, 36)
				]), Color(0.28, 0.24, 0.48, 0.72))
			var stars := [Vector2(90, 205), Vector2(260, 580), Vector2(500, 210), Vector2(600, 590), Vector2(820, 190), Vector2(1040, 590), Vector2(1190, 430), Vector2(330, 300), Vector2(760, 430)]
			for star in stars:
				draw_circle(star, 3.5, Color(0.85, 0.83, 1.0, 0.78))
			draw_polyline(PackedVector2Array([Vector2(150, 240), Vector2(330, 300), Vector2(500, 210), Vector2(670, 235), Vector2(820, 190), Vector2(1130, 245)]), Color(0.56, 0.52, 0.88, 0.42), 2.0)
			draw_polyline(PackedVector2Array([Vector2(330, 300), Vector2(390, 510), Vector2(600, 590), Vector2(920, 505), Vector2(1040, 590)]), Color(0.56, 0.52, 0.88, 0.32), 2.0)



func _draw_tree_cluster(center: Vector2, scale: float) -> void:
	draw_circle(center + Vector2(0, 12 * scale), 18.0 * scale, Color(0.025, 0.045, 0.035, 0.8))
	draw_rect(Rect2(center + Vector2(-4, 3) * scale, Vector2(8, 24) * scale), Color(0.25, 0.16, 0.09))
	draw_circle(center + Vector2(-10, -8) * scale, 18.0 * scale, Color(0.12, 0.29, 0.17))
	draw_circle(center + Vector2(10, -12) * scale, 20.0 * scale, Color(0.17, 0.36, 0.2))
	draw_circle(center + Vector2(0, -25) * scale, 19.0 * scale, Color(0.21, 0.42, 0.23))


func _draw_crystal_cluster(center: Vector2, scale: float) -> void:
	for offset in [Vector2(-16, 8), Vector2(0, -12), Vector2(16, 8)]:
		var point: Vector2 = center + offset * scale
		draw_colored_polygon(PackedVector2Array([
			point + Vector2(0, -28) * scale,
			point + Vector2(12, 8) * scale,
			point + Vector2(0, 18) * scale,
			point + Vector2(-10, 8) * scale
		]), Color(0.48, 0.78, 0.91, 0.72))
		draw_line(point + Vector2(0, -24) * scale, point + Vector2(0, 12) * scale, Color(0.85, 0.96, 1.0, 0.72), 2.0)


func _draw_basalt_vent(center: Vector2, scale: float) -> void:
	var points := PackedVector2Array([
		center + Vector2(-28, 18) * scale,
		center + Vector2(-18, -12) * scale,
		center + Vector2(-4, -22) * scale,
		center + Vector2(8, -4) * scale,
		center + Vector2(24, -14) * scale,
		center + Vector2(30, 20) * scale
	])
	draw_colored_polygon(points, Color(0.12, 0.09, 0.085, 0.95))
	draw_polyline(points, Color(0.48, 0.25, 0.16, 0.8), 3.0)
	draw_circle(center, 7.0 * scale, Color(0.95, 0.3, 0.06, 0.72))


func _draw_ruin_column(center: Vector2, scale: float) -> void:
	draw_rect(Rect2(center + Vector2(-18, -36) * scale, Vector2(36, 72) * scale), Color(0.28, 0.39, 0.39, 0.86))
	draw_rect(Rect2(center + Vector2(-24, -40) * scale, Vector2(48, 10) * scale), Color(0.48, 0.57, 0.53, 0.9))
	draw_rect(Rect2(center + Vector2(-22, 28) * scale, Vector2(44, 10) * scale), Color(0.18, 0.29, 0.31, 0.9))


func _draw() -> void:
	var bounds := Vector2(1280.0, 720.0)
	_draw_region_environment()
	for x in range(0, int(bounds.x), 80):
		draw_line(Vector2(x, 145), Vector2(x, bounds.y), Color(0.12, 0.19, 0.23, 0.22), 1.0)
	for y in range(160, int(bounds.y), 80):
		draw_line(Vector2(0, y), Vector2(bounds.x, y), Color(0.12, 0.19, 0.23, 0.22), 1.0)
	draw_circle(Vector2(bounds.x * 0.72, bounds.y * 0.53), 110.0, Color(0.16, 0.24, 0.25, 0.12))
	draw_arc(Vector2(bounds.x * 0.72, bounds.y * 0.53), 112.0, 0.0, TAU, 96, Color(0.49, 0.58, 0.43, 0.32), 2.0)
