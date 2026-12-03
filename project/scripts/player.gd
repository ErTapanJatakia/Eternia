extends Node2D

@export var move_speed: float = 250.0
var virtual_direction := Vector2.ZERO


func _process(delta: float) -> void:
	var direction := Vector2(
		float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
		float(Input.is_action_pressed("move_down")) - float(Input.is_action_pressed("move_up"))
	)
	direction += virtual_direction
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	position += direction * move_speed * delta
	if direction != Vector2.ZERO:
		queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0, 7), 22.0, Color(0.01, 0.02, 0.03, 0.42))
	draw_circle(Vector2.ZERO, 19.0, Color(0.68, 0.75, 0.72))
	draw_circle(Vector2(0, -2), 13.0, Color(0.22, 0.39, 0.42))
	draw_circle(Vector2(0, -7), 7.0, Color(0.91, 0.78, 0.58))
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 32, Color(0.88, 0.78, 0.54), 2.0)
