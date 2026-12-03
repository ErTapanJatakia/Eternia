extends Node2D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const EN_TEXT := {
	"title": "ETERNIA",
	"subtitle": "The Chronicles of a Living World",
	"hint": "Explore at your own pace",
	"controls": "MOVE"
}
const RU_TEXT := {
	"title": "ЭТЕРНИЯ",
	"subtitle": "Хроники живого мира",
	"hint": "Исследуйте в своём ритме",
	"controls": "ДВИЖЕНИЕ"
}

var player: Node2D
var labels: Dictionary = {}
var active_text: Dictionary


func _ready() -> void:
	_register_input_actions()
	var language := OS.get_locale().to_lower()
	active_text = RU_TEXT if language.begins_with("ru") else EN_TEXT
	_build_world()
	_build_hud()
	get_viewport().size_changed.connect(_layout_hud)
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
	player = Node2D.new()
	player.name = "Wayfarer"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(640.0, 390.0)
	add_child(player)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	var title := Label.new()
	title.text = active_text.title
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.91, 0.83, 0.62))
	title.position = Vector2(42, 28)
	layer.add_child(title)

	var subtitle := Label.new()
	subtitle.text = active_text.subtitle
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.79, 0.86))
	subtitle.position = Vector2(46, 82)
	layer.add_child(subtitle)

	var hint := Label.new()
	hint.text = active_text.hint
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color(0.75, 0.82, 0.77))
	hint.anchor_left = 1.0
	hint.anchor_right = 1.0
	hint.offset_left = -340
	hint.offset_right = -32
	hint.offset_top = 38
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	layer.add_child(hint)

	var control_label := Label.new()
	control_label.text = active_text.controls
	control_label.add_theme_font_size_override("font_size", 14)
	control_label.add_theme_color_override("font_color", Color(0.8, 0.84, 0.9))
	layer.add_child(control_label)
	labels["controls"] = control_label

	_add_direction_button(layer, "◀", "move_left")
	_add_direction_button(layer, "▶", "move_right")
	_add_direction_button(layer, "▲", "move_up")
	_add_direction_button(layer, "▼", "move_down")
	_layout_hud()


func _add_direction_button(parent: Node, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(68, 62)
	button.add_theme_font_size_override("font_size", 26)
	button.modulate = Color(0.82, 0.9, 1.0, 0.92)
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	button.tree_exiting.connect(func() -> void: Input.action_release(action))
	parent.add_child(button)
	labels[action] = button


func _layout_hud() -> void:
	if not labels.has("controls"):
		return
	var viewport_size := get_viewport_rect().size
	var base_x := 34.0
	var base_y := viewport_size.y - 190.0
	labels["controls"].position = Vector2(base_x, base_y - 30.0)
	labels["move_left"].position = Vector2(base_x, base_y + 64.0)
	labels["move_right"].position = Vector2(base_x + 142.0, base_y + 64.0)
	labels["move_up"].position = Vector2(base_x + 71.0, base_y)
	labels["move_down"].position = Vector2(base_x + 71.0, base_y + 128.0)


func _process(_delta: float) -> void:
	if is_instance_valid(player):
		var bounds := get_viewport_rect().size
		player.position.x = clampf(player.position.x, 24.0, bounds.x - 24.0)
		player.position.y = clampf(player.position.y, 150.0, bounds.y - 24.0)


func _draw() -> void:
	var bounds := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, bounds), Color(0.035, 0.055, 0.09), true)
	for x in range(0, int(bounds.x), 80):
		draw_line(Vector2(x, 145), Vector2(x, bounds.y), Color(0.12, 0.19, 0.23, 0.32), 1.0)
	for y in range(160, int(bounds.y), 80):
		draw_line(Vector2(0, y), Vector2(bounds.x, y), Color(0.12, 0.19, 0.23, 0.32), 1.0)
	draw_circle(Vector2(bounds.x * 0.72, bounds.y * 0.53), 110.0, Color(0.16, 0.24, 0.25, 0.22))
	draw_arc(Vector2(bounds.x * 0.72, bounds.y * 0.53), 112.0, 0.0, TAU, 96, Color(0.49, 0.58, 0.43, 0.5), 2.0)
