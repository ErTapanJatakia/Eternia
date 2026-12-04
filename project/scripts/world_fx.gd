extends Node2D
## Lightweight animated actors, collectible shimmer, portal and regional ambience.

const MAX_EFFECT_FRAME_DELTA := 0.25

var elapsed := 0.0
var transient_effects: Array[Dictionary] = []
const MAX_TRANSIENT_EFFECTS := 32
const VALID_EFFECT_KINDS := ["hit", "collect", "portal"]
const SHARD_POINTS := [Vector2(280,265), Vector2(510,520), Vector2(850,255), Vector2(1030,485), Vector2(690,365)]
const GUIDE_PALETTES := [
	[Color(0.32,0.68,0.42), Color(0.92,0.76,0.55)],
	[Color(0.36,0.68,0.88), Color(0.78,0.88,0.96)],
	[Color(0.72,0.30,0.19), Color(0.94,0.70,0.45)],
	[Color(0.18,0.62,0.70), Color(0.76,0.86,0.78)],
	[Color(0.58,0.46,0.86), Color(0.92,0.84,0.72)]
]
const ENEMY_PALETTES := [
	Color(0.45,0.20,0.27), Color(0.28,0.48,0.66), Color(0.68,0.24,0.12),
	Color(0.16,0.48,0.52), Color(0.40,0.28,0.68)
]

func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0 or delta > MAX_EFFECT_FRAME_DELTA:
		return
	elapsed += delta
	for index in range(transient_effects.size() - 1, -1, -1):
		transient_effects[index]["age"] = float(transient_effects[index].get("age", 0.0)) + delta
		if float(transient_effects[index]["age"]) >= float(transient_effects[index].get("duration", 0.45)):
			transient_effects.remove_at(index)
	queue_redraw()

func trigger_effect(point: Vector2, kind: String) -> void:
	if not is_finite(point.x) or not is_finite(point.y) or not VALID_EFFECT_KINDS.has(kind):
		return
	var safe_point := Vector2(clampf(point.x, 0.0, 1280.0), clampf(point.y, 0.0, 720.0))
	if transient_effects.size() >= MAX_TRANSIENT_EFFECTS:
		transient_effects.pop_front()
	transient_effects.append({"position": safe_point, "kind": kind, "age": 0.0, "duration": 0.48})
	queue_redraw()

func _draw() -> void:
	var world := get_parent()
	if world == null or not is_instance_valid(world) or world.get("gameplay") == null:
		return
	var gameplay = world.get("gameplay")
	var region := clampi(int(gameplay.region_index), 0, 4)
	_draw_ambient(region)
	var shards: Array = world.get("collected_shards")
	for i in range(SHARD_POINTS.size()):
		if not shards.has("shard_%02d" % i):
			_draw_shard(SHARD_POINTS[i], i)
	var npc: Vector2 = gameplay.current_region.npc_position
	var guide_player: Node2D = world.get("player")
	var guide_engaged := is_instance_valid(guide_player) and guide_is_engaged(guide_player.position, npc)
	_draw_guide(npc, region, guide_player.position if is_instance_valid(guide_player) else npc, guide_engaged)
	var guide_name: String = str(world.get("localization").text_for(str(gameplay.current_region.npc_key)))
	draw_string(ThemeDB.fallback_font, npc + Vector2(-52.0, -39.0), guide_name, HORIZONTAL_ALIGNMENT_CENTER, 104.0, 16, Color(0.98,0.93,0.78))
	for enemy in gameplay.enemies:
		if bool(enemy.get("alive", false)):
			var p: Vector2 = enemy.get("position", Vector2.ZERO)
			var near_player := false
			var player = world.get("player")
			if is_instance_valid(player):
				near_player = p.distance_to(player.position) < 125.0
			_draw_enemy(p, region, near_player)
	_draw_portal(region)
	_draw_transient_effects()

func _draw_ambient(region: int) -> void:
	var palette: Color = GUIDE_PALETTES[region][0]
	for i in range(22):
		var seed := float(i)
		var x := fposmod(seed * 173.0 + sin(elapsed * (0.18 + seed * 0.006) + seed) * 28.0, 1240.0) + 20.0
		var y := fposmod(seed * 97.0 + cos(elapsed * 0.22 + seed * 1.7) * 18.0, 650.0) + 45.0
		var radius := 1.5 + 1.5 * (0.5 + 0.5 * sin(elapsed * 1.3 + seed))
		draw_circle(Vector2(x,y), radius, Color(palette.r,palette.g,palette.b,0.18))
	if region == 0:
		for i in range(7):
			var x := fposmod(float(i) * 211.0 + elapsed * 12.0, 1280.0)
			draw_circle(Vector2(x, 110.0 + sin(elapsed + float(i)) * 34.0), 3.0, Color(0.74,0.88,0.55,0.42))
	elif region == 1:
		for i in range(9):
			var x := fposmod(float(i) * 157.0 + elapsed * 9.0, 1280.0)
			draw_line(Vector2(x, 120), Vector2(x - 8, 150), Color(0.78,0.9,1.0,0.32), 2.0)
	elif region == 2:
		for i in range(5):
			var x := fposmod(float(i) * 251.0 + elapsed * 18.0, 1280.0)
			draw_circle(Vector2(x, 660.0 - fposmod(elapsed * 38.0 + float(i) * 71.0, 480.0)), 2.5, Color(1.0,0.38,0.12,0.38))
	elif region == 3:
		for i in range(6):
			var x := fposmod(float(i) * 203.0 + elapsed * 7.0, 1280.0)
			draw_arc(Vector2(x, 340.0 + sin(elapsed * 0.7 + float(i)) * 95.0), 18.0, 0.0, TAU, 24, Color(0.32,0.82,0.88,0.24), 2.0)
	else:
		for i in range(18):
			var x := fposmod(float(i) * 83.0 + elapsed * 2.0, 1280.0)
			var y := fposmod(float(i) * 137.0, 620.0) + 40.0
			draw_circle(Vector2(x,y), 1.8, Color(0.9,0.82,1.0,0.52))

func _draw_shard(point: Vector2, index: int) -> void:
	var pulse := 0.72 + 0.28 * sin(elapsed * 2.8 + float(index))
	draw_circle(point, 23.0 * pulse, Color(0.88,0.68,0.28,0.10))
	draw_colored_polygon(PackedVector2Array([point+Vector2(0,-17),point+Vector2(11,0),point+Vector2(0,17),point+Vector2(-11,0)]), Color(0.98,0.82,0.48))
	draw_colored_polygon(PackedVector2Array([point+Vector2(0,-12),point+Vector2(5,0),point+Vector2(0,10),point+Vector2(-4,0)]), Color(1.0,0.96,0.76,0.9))
	draw_arc(point, 20.0 * pulse, 0.0, TAU, 32, Color(0.96,0.79,0.43,0.5), 1.5)

func guide_is_engaged(player_position: Vector2, guide_position: Vector2) -> bool:
	return player_position.distance_to(guide_position) <= 105.0


func guide_gesture_active(at_time: float, region: int) -> bool:
	var regional_offset := float(clampi(region, 0, 4)) * 1.35
	return fposmod(maxf(0.0, at_time) + regional_offset, 8.0) < 1.2


func _draw_guide(point: Vector2, region: int, player_position: Vector2, engaged: bool) -> void:
	var colors: Array = GUIDE_PALETTES[region]
	var bob := sin(elapsed * 2.0) * 2.0
	var p := point + Vector2(0,bob)
	_draw_ellipse_shape(p + Vector2(0,18), Vector2(20,7), Color(0.01,0.02,0.03,0.28))
	if engaged:
		var prompt_pulse := 0.5 + 0.5 * sin(elapsed * 4.0)
		draw_arc(p + Vector2(0, 18), 29.0 + prompt_pulse * 3.0, 0.0, TAU, 32, Color(0.96, 0.82, 0.48, 0.42 + prompt_pulse * 0.35), 2.0)
		draw_circle(p + Vector2(0, -43), 3.0 + prompt_pulse * 1.5, Color(1.0, 0.88, 0.58, 0.75))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-15,7),p+Vector2(15,7),p+Vector2(21,35),p+Vector2(-21,35)]), colors[0])
	draw_rect(Rect2(p+Vector2(-18,6),Vector2(36,6)), colors[1])
	draw_circle(p+Vector2(0,-8), 12.0, colors[1])
	draw_arc(p+Vector2(0,-8), 13.0, PI, TAU, 24, colors[0], 4.0)
	var gaze := (player_position - point).normalized()
	var gaze_offset := Vector2(clampf(gaze.x, -1.0, 1.0) * 2.0, clampf(gaze.y, -1.0, 1.0) * 1.2)
	var gesturing := not engaged and guide_gesture_active(elapsed, region)
	var wave := sin(elapsed * 8.0) * 5.0 if gesturing else 0.0
	draw_line(p+Vector2(-10,18),p+Vector2(-22,27+sin(elapsed*2.0)*3.0),colors[1],5.0)
	var right_hand := p + (Vector2(25, 10.0 + wave) if gesturing else Vector2(21,26-sin(elapsed*2.0)*3.0))
	draw_line(p+Vector2(10,18),right_hand,colors[1],5.0)
	if gesturing:
		draw_circle(right_hand, 3.0, Color(1.0, 0.88, 0.58, 0.82))
	draw_circle(p+Vector2(-4,-9)+gaze_offset,1.4,Color(0.12,0.16,0.18))
	draw_circle(p+Vector2(4,-9)+gaze_offset,1.4,Color(0.12,0.16,0.18))

func _draw_enemy(point: Vector2, region: int, aggressive: bool) -> void:
	var body: Color = ENEMY_PALETTES[region]
	var bob := sin(elapsed * (5.0 if aggressive else 2.2) + point.x * 0.01) * (3.0 if aggressive else 1.5)
	var p := point + Vector2(0,bob)
	_draw_ellipse_shape(p+Vector2(0,18),Vector2(20,7),Color(0.0,0.0,0.0,0.3))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-17,0),p+Vector2(-12,-17),p+Vector2(0,-23),p+Vector2(12,-17),p+Vector2(17,0),p+Vector2(11,15),p+Vector2(-11,15)]),body)
	draw_arc(p,19.0,0.0,TAU,32,body.lightened(0.48),2.0)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-12,-14),p+Vector2(-20,-28),p+Vector2(-5,-22)]),body.darkened(0.12))
	draw_colored_polygon(PackedVector2Array([p+Vector2(12,-14),p+Vector2(20,-28),p+Vector2(5,-22)]),body.darkened(0.12))
	draw_circle(p+Vector2(-6,-5),2.2,Color(1.0,0.38,0.22))
	draw_circle(p+Vector2(6,-5),2.2,Color(1.0,0.38,0.22))
	if aggressive:
		draw_arc(p,25.0,elapsed*2.0,elapsed*2.0+PI*1.25,24,Color(1.0,0.34,0.22,0.58),2.0)

func _draw_portal(region: int) -> void:
	var colors := [Color(0.55,0.85,0.62),Color(0.55,0.82,0.96),Color(1.0,0.42,0.16),Color(0.28,0.78,0.82),Color(0.72,0.62,1.0)]
	var p := Vector2(1225,374)
	var pulse := 1.0 + 0.08 * sin(elapsed * 2.2)
	draw_circle(p,36.0*pulse,Color(colors[region].r,colors[region].g,colors[region].b,0.12))
	draw_arc(p,31.0*pulse,0.0,TAU,48,colors[region],3.5)
	draw_arc(p,22.0*pulse,elapsed*0.7,elapsed*0.7+PI*1.5,40,colors[region].lightened(0.25),2.0)
	draw_line(p+Vector2(-10,-17),p+Vector2(10,17),Color(1,1,1,0.38),2.0)

func _draw_ellipse_shape(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle)*radii.x,sin(angle)*radii.y))
	draw_colored_polygon(points,color)

func _draw_transient_effects() -> void:
	for effect in transient_effects:
		var age := float(effect.get("age", 0.0))
		var duration := maxf(0.01, float(effect.get("duration", 0.48)))
		var progress := clampf(age / duration, 0.0, 1.0)
		var point: Vector2 = effect.get("position", Vector2.ZERO)
		var kind := str(effect.get("kind", "hit"))
		var tint := Color(0.96,0.72,0.32,1.0) if kind == "collect" else Color(0.35,0.86,0.96,1.0) if kind == "portal" else Color(1.0,0.38,0.24,1.0)
		var alpha := 1.0 - progress
		draw_arc(point, 12.0 + 42.0 * progress, 0.0, TAU, 32, Color(tint.r,tint.g,tint.b,alpha), 3.0)
		for ray in range(8):
			var angle := TAU * float(ray) / 8.0 + progress * 0.35
			var direction := Vector2(cos(angle), sin(angle))
			draw_line(point + direction * (9.0 + 10.0 * progress), point + direction * (20.0 + 28.0 * progress), Color(tint.r,tint.g,tint.b,alpha * 0.82), 2.0)
