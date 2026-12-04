extends Node
## Procedural, original offline soundscape. No external files, network or runtime downloads.

const SAMPLE_RATE := 22050
const MUSIC_SECONDS := 8.0
var enabled := true
var current_region := -1
var music_player: AudioStreamPlayer
var effects_player: AudioStreamPlayer
var _effect_serial := 0

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "RegionalMusic"
	music_player.volume_db = -17.0
	add_child(music_player)
	effects_player = AudioStreamPlayer.new()
	effects_player.name = "SoundEffects"
	effects_player.volume_db = -7.0
	add_child(effects_player)

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		music_player.stop()
		effects_player.stop()
	elif current_region >= 0:
		music_player.play()

func set_region(region_index: int) -> void:
	var safe_region := clampi(region_index, 0, 4)
	if safe_region == current_region:
		return
	current_region = safe_region
	music_player.stream = _make_music(safe_region)
	if enabled:
		music_player.play()

func play_effect(kind: String) -> void:
	if not enabled:
		return
	var profile: Dictionary = {
		"attack": {"start_hz": 190.0, "end_hz": 92.0, "duration": 0.16},
		"hit": {"start_hz": 310.0, "end_hz": 145.0, "duration": 0.12},
		"interact": {"start_hz": 520.0, "end_hz": 780.0, "duration": 0.19},
		"collect": {"start_hz": 660.0, "end_hz": 990.0, "duration": 0.24},
		"portal": {"start_hz": 260.0, "end_hz": 520.0, "duration": 0.42},
		"level": {"start_hz": 440.0, "end_hz": 880.0, "duration": 0.48},
		"defeat": {"start_hz": 150.0, "end_hz": 65.0, "duration": 0.32}
	}.get(kind, {"start_hz": 360.0, "end_hz": 540.0, "duration": 0.14})
	effects_player.stream = _make_tone(
		float(profile.get("start_hz", 360.0)),
		float(profile.get("end_hz", 540.0)),
		float(profile.get("duration", 0.14))
	)
	effects_player.play()
	_effect_serial += 1

func _make_tone(start_hz: float, end_hz: float, duration: float) -> AudioStreamWAV:
	var frames := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / float(SAMPLE_RATE)
		var progress := float(i) / float(frames)
		var frequency := lerpf(start_hz, end_hz, progress)
		var envelope := pow(1.0 - progress, 2.0) * minf(1.0, progress * 24.0)
		var sample := sin(TAU * frequency * t) * envelope * 0.38
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_music(region: int) -> AudioStreamWAV:
	var roots := [110.0, 146.83, 82.41, 123.47, 164.81]
	var root: float = roots[region]
	var frames := int(SAMPLE_RATE * MUSIC_SECONDS)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var notes := [1.0, 1.25, 1.5, 1.25, 1.0, 1.5, 1.875, 1.5]
	for i in range(frames):
		var t := float(i) / float(SAMPLE_RATE)
		var beat := fposmod(t, 2.0)
		var note_index := mini(7, int(t / 1.0) % 8)
		var fundamental: float = root * float(notes[note_index])
		var pulse := 0.5 + 0.5 * cos(TAU * beat / 2.0)
		var pad := sin(TAU * root * 0.5 * t) * 0.18 + sin(TAU * root * 1.5 * t) * 0.07
		var melody := sin(TAU * fundamental * t) * (0.08 + 0.10 * pulse)
		var overtone := sin(TAU * fundamental * 2.0 * t) * 0.025
		var swell := 0.72 + 0.28 * sin(PI * fposmod(t, MUSIC_SECONDS) / MUSIC_SECONDS)
		var sample := (pad + melody + overtone) * swell
		bytes.encode_s16(i * 2, int(clampf(sample, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	stream.data = bytes
	return stream
