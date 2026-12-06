extends Node2D

const WORLD_WIDTH := 1280.0
const WORLD_HEIGHT := 720.0
const WORLD_MARGIN := 28.0
const WORLD_TOP_BOUND := 155.0
const MAX_SIMULATION_DELTA := 0.25

@export var move_speed: float = 250.0
var virtual_direction := Vector2.ZERO
var animation_clock := 0.0
var facing := 1.0
var action_state := ""
var action_remaining := 0.0

func clamp_to_world_bounds() -> void:
	position.x = clampf(position.x, WORLD_MARGIN, WORLD_WIDTH - WORLD_MARGIN)
	position.y = clampf(position.y, WORLD_TOP_BOUND, WORLD_HEIGHT - WORLD_MARGIN)

const MAX_ACTION_DURATION := 0.6
const VALID_PLAYER_ACTIONS := ["attack", "hit", "interact"]

func play_action(action: String, duration: float = 0.24) -> void:
	# Animation requests are external inputs: reject unknown states and invalid
	# durations before they can leave the action timer non-finite or unbounded.
	if not VALID_PLAYER_ACTIONS.has(action) or not is_finite(duration) or duration <= 0.0 or duration > MAX_ACTION_DURATION:
		return
	action_state = action
	action_remaining = duration
	queue_redraw()

func _process(delta: float) -> void:
	# Reject invalid or paused frame input before changing animation or movement state.
	if not is_finite(delta) or delta <= 0.0 or delta > MAX_SIMULATION_DELTA or not is_finite(move_speed) or move_speed < 0.0:
		return
	var direction := Vector2(
		float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
		float(Input.is_action_pressed("move_down")) - float(Input.is_action_pressed("move_up"))
	)
	direction += virtual_direction
	if not is_finite(direction.x) or not is_finite(direction.y):
		return
	animation_clock += delta
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	position += direction * move_speed * delta
	clamp_to_world_bounds()
	if direction.x != 0.0:
		facing = signf(direction.x)
	if action_remaining > 0.0:
		action_remaining = maxf(0.0, action_remaining - delta)
	else:
		action_state = "walk" if direction.length_squared() > 0.01 else "idle"
	queue_redraw()

func _draw() -> void:
	var bob := sin(animation_clock * (10.0 if action_state == "walk" else 2.4)) * (3.0 if action_state == "walk" else 1.2)
	var stride := sin(animation_clock * 10.0) * 5.0 if action_state == "walk" else 0.0
	var attack := 1.0 - action_remaining / 0.24 if action_state == "attack" else 0.0
	var hit := action_state == "hit"
	var p := Vector2(0,bob)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing,1.0))
	draw_circle(Vector2(0,22),24.0,Color(0.01,0.02,0.03,0.38))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-15,-2),p+Vector2(14,-2),p+Vector2(22,24),p+Vector2(-21,24)]),Color(0.12,0.25,0.29))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-13,0),p+Vector2(13,0),p+Vector2(17,19),p+Vector2(-17,19)]),Color(0.27,0.43,0.43))
	draw_line(p+Vector2(-7,17),p+Vector2(-9+stride,29),Color(0.15,0.16,0.18),6.0)
	draw_line(p+Vector2(7,17),p+Vector2(9-stride,29),Color(0.15,0.16,0.18),6.0)
	draw_line(p+Vector2(-11+stride,30),p+Vector2(-3+stride,30),Color(0.72,0.59,0.39),5.0)
	draw_line(p+Vector2(5-stride,30),p+Vector2(13-stride,30),Color(0.72,0.59,0.39),5.0)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-14,-5),p+Vector2(14,-5),p+Vector2(12,16),p+Vector2(-12,16)]),Color(0.37,0.48,0.42))
	draw_rect(Rect2(p+Vector2(-13,10),Vector2(26,4)),Color(0.79,0.64,0.39))
	draw_rect(Rect2(p+Vector2(5,10),Vector2(5,5)),Color(0.19,0.22,0.23))
	draw_line(p+Vector2(-10,-3),p+Vector2(8,13),Color(0.83,0.75,0.58),3.0)
	draw_circle(p+Vector2(-13,-5),5.0,Color(0.71,0.74,0.66))
	draw_circle(p+Vector2(13,-5),5.0,Color(0.71,0.74,0.66))
	draw_circle(p+Vector2(0,-15),10.0,Color(0.83,0.65,0.48) if not hit else Color(0.95,0.48,0.43))
	draw_arc(p+Vector2(0,-17),11.0,PI,TAU,24,Color(0.16,0.19,0.22),5.0)
	draw_line(p+Vector2(-5,-17),p+Vector2(5,-17),Color(0.15,0.16,0.18),2.0)
	draw_circle(p+Vector2(4,-15),1.4,Color(0.08,0.1,0.12))
	var blade_angle := lerpf(-0.35,0.95,clampf(attack,0.0,1.0)) if action_state == "attack" else -0.15
	var blade_start := p+Vector2(13,1)
	var blade_end := blade_start+Vector2(cos(blade_angle)*29.0,sin(blade_angle)*29.0)
	draw_line(blade_start,blade_end,Color(0.78,0.88,0.91),4.0)
	draw_line(blade_start+Vector2(0,3),blade_start+Vector2(0,-5),Color(0.78,0.59,0.32),3.0)
	if action_state == "attack":
		draw_arc(p+Vector2(12,0),36.0,-0.9,1.0,24,Color(0.82,0.91,0.98,0.7),3.0)
	if hit:
		draw_arc(p,28.0,0.0,TAU,32,Color(1.0,0.35,0.24,0.8),3.0)
