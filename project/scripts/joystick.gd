extends Control

signal direction_changed(direction: Vector2)

const DEADZONE := 0.14
const VISUAL_RADIUS := 70.0
const KNOB_RADIUS := 27.0

var _active_touch := -1
var _mouse_active := false
var _knob_offset := Vector2.ZERO


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_active_touch = -1
		_mouse_active = false
		reset_stick()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused:
		# A hidden or paused control must not retain a pointer it can no longer
		# observe releasing. Resetting here also prevents stale movement on show.
		reset_stick()
		return
	if event is InputEventScreenTouch:
		var local_position := _to_local_position(event.position)
		if event.pressed and _active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(local_position):
			_active_touch = event.index
			_update_stick(local_position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _active_touch:
			_active_touch = -1
			reset_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _active_touch:
		_update_stick(_to_local_position(event.position))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local_mouse := _to_local_position(event.position)
		if event.pressed and not _mouse_active and Rect2(Vector2.ZERO, size).has_point(local_mouse):
			_mouse_active = true
			_update_stick(local_mouse)
			get_viewport().set_input_as_handled()
		elif not event.pressed and _mouse_active:
			_mouse_active = false
			reset_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _mouse_active:
		_update_stick(_to_local_position(event.position))
		get_viewport().set_input_as_handled()


func _to_local_position(screen_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_position


func _update_stick(local_position: Vector2) -> void:
	# Pointer coordinates and layout dimensions can become invalid during
	# viewport transitions; never let them produce a NaN joystick direction.
	if not is_finite(local_position.x) or not is_finite(local_position.y):
		reset_stick()
		return
	if not is_finite(size.x) or not is_finite(size.y) or size.x <= 0.0 or size.y <= 0.0:
		reset_stick()
		return
	var center := size * 0.5
	var offset := local_position - center
	var max_distance := minf(size.x, size.y) * 0.38
	var offset_length := offset.length()
	if not is_finite(offset_length) or max_distance <= 0.0:
		reset_stick()
		return
	if offset_length > max_distance:
		offset = offset / offset_length * max_distance
	_knob_offset = offset
	var strength := clampf(offset.length() / max_distance, 0.0, 1.0)
	var direction := Vector2.ZERO
	if strength >= DEADZONE:
		direction = offset / max_distance
	direction_changed.emit(direction)
	queue_redraw()


func reset_stick() -> void:
	# Clear pointer ownership as well as the visual direction. This lets the
	# next touch acquire control after pause, focus loss or a screen transition.
	_active_touch = -1
	_mouse_active = false
	_knob_offset = Vector2.ZERO
	direction_changed.emit(Vector2.ZERO)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(VISUAL_RADIUS, minf(size.x, size.y) * 0.42)
	draw_circle(center, radius, Color(0.05, 0.09, 0.13, 0.52))
	draw_arc(center, radius, 0.0, TAU, 72, Color(0.78, 0.84, 0.88, 0.78), 3.0, true)
	draw_arc(center, radius * 0.55, 0.0, TAU, 64, Color(0.78, 0.84, 0.88, 0.22), 1.5, true)
	draw_line(center + Vector2(-radius * 0.72, 0), center + Vector2(radius * 0.72, 0), Color(0.78, 0.84, 0.88, 0.2), 1.0)
	draw_line(center + Vector2(0, -radius * 0.72), center + Vector2(0, radius * 0.72), Color(0.78, 0.84, 0.88, 0.2), 1.0)
	draw_circle(center + _knob_offset, KNOB_RADIUS, Color(0.76, 0.84, 0.88, 0.92))
	draw_arc(center + _knob_offset, KNOB_RADIUS, 0.0, TAU, 40, Color(0.95, 0.82, 0.57, 0.95), 2.0, true)
