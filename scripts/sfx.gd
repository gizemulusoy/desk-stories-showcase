extends Node
## Sound effects (synthesized in code) and background music. Music and effects
## play on separate audio buses; their volumes come from the settings.

const RATE := 22050
const MUSIC_PATH := "res://assets/audio/music_loop.wav"

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_buses()
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_build_sounds()
	GameState.settings_changed.connect(apply_volumes)
	apply_volumes()


func play_music() -> void:
	if _music.playing:
		return
	var s = load(MUSIC_PATH)
	if s == null:
		return
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	_music.stream = s
	_music.volume_db = -30.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", 0.0, 2.5)


func apply_volumes() -> void:
	_set_bus("Music", float(GameState.settings.get("music", 0.6)))
	_set_bus("SFX", float(GameState.settings.get("sfx", 0.8)))


func play(sound: String, volume_db := 0.0, pitch := 1.0) -> void:
	var s: AudioStream = _streams.get(sound)
	if s == null:
		return
	var player: AudioStreamPlayer = _players[0]
	for p in _players:
		if not p.playing:
			player = p
			break
	player.stream = s
	player.volume_db = volume_db
	player.pitch_scale = pitch * _rng.randf_range(0.96, 1.04)
	player.play()


func _setup_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus_name)
			AudioServer.set_bus_send(i, "Master")


func _set_bus(bus_name: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus_name)
	if i == -1:
		return
	AudioServer.set_bus_mute(i, v <= 0.01)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))


func _build_sounds() -> void:
	_streams["tick"] = _wav(_tone(0.05, 1800.0, 1800.0, 80.0, 0.3))
	_streams["pick"] = _wav(_tone(0.08, 520.0, 820.0, 35.0, 0.35))
	_streams["soft"] = _wav(_mix([_tone(0.09, 320.0, 220.0, 40.0, 0.3), _noise(0.06, 0.4, 0.25, false)]))
	_streams["place"] = _wav(_mix([
		_tone(0.12, 660.0, 990.0, 26.0, 0.5),
		_tone(0.2, 1320.0, 1320.0, 20.0, 0.25, 0.05),
	]))
	_streams["thud"] = _wav(_mix([
		_tone(0.2, 150.0, 80.0, 20.0, 0.8),
		_noise(0.1, 0.3, 0.6, false),
	]))
	_streams["whoosh"] = _wav(_noise(0.32, 0.08, 1.6, true))
	_streams["paper"] = _wav(_noise(0.18, 0.45, 0.6, false))
	_streams["slide"] = _wav(_mix([
		_noise(0.24, 0.1, 1.2, true),
		_tone(0.08, 200.0, 140.0, 40.0, 0.4, 0.2),
	]))
	_streams["wipe"] = _wav(_mix([
		_noise(0.36, 0.25, 0.9, true, 3),
		_tone(0.4, 2093.0, 2093.0, 9.0, 0.15, 0.22),
	]))
	_streams["chime"] = _wav(_mix([
		_tone(0.9, 1318.5, 1318.5, 5.0, 0.35),
		_tone(0.9, 1975.5, 1975.5, 6.0, 0.22, 0.06),
		_tone(0.9, 2637.0, 2637.0, 7.0, 0.1, 0.12),
	]))
	_streams["star"] = _wav(_mix([
		_tone(0.35, 1046.5, 1046.5, 9.0, 0.4),
		_tone(0.35, 2093.0, 2093.0, 12.0, 0.18),
	]))
	_streams["unlock"] = _wav(_mix([
		_tone(0.08, 900.0, 900.0, 30.0, 0.4),
		_tone(0.1, 1400.0, 1400.0, 25.0, 0.35, 0.09),
		_tone(0.7, 1760.0, 1760.0, 5.0, 0.25, 0.16),
	]))
	_streams["fanfare"] = _wav(_mix([
		_tone(0.25, 784.0, 784.0, 8.0, 0.3),
		_tone(0.25, 988.0, 988.0, 8.0, 0.3, 0.09),
		_tone(0.25, 1175.0, 1175.0, 8.0, 0.3, 0.18),
		_tone(0.9, 1568.0, 1568.0, 4.0, 0.35, 0.27),
		_tone(0.9, 2349.0, 2349.0, 6.0, 0.12, 0.3),
	]))
	_streams["success"] = _wav(_mix([
		_tone(0.4, 523.3, 523.3, 6.0, 0.35),
		_tone(0.4, 659.3, 659.3, 6.0, 0.35, 0.11),
		_tone(0.4, 784.0, 784.0, 6.0, 0.35, 0.22),
		_tone(0.9, 1046.5, 1046.5, 4.0, 0.4, 0.33),
	]))


func _tone(dur: float, f0: float, f1: float, decay: float, vol: float, delay := 0.0) -> PackedFloat32Array:
	var lead := int(delay * RATE)
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(lead + n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		phase += TAU * lerpf(f0, f1, t / dur) / RATE
		var env := exp(-t * decay) * minf(1.0, t / 0.004)
		out[lead + i] = sin(phase) * env * vol
	return out


func _noise(dur: float, smooth: float, vol: float, bump: bool, bumps := 1) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	for i in n:
		var t := float(i) / n
		y += (_rng.randf_range(-1.0, 1.0) - y) * smooth
		var env := absf(sin(PI * t * bumps)) if bump else exp(-t * 5.0) * minf(1.0, t * 80.0)
		out[i] = y * env * vol
	return out


func _mix(parts: Array) -> PackedFloat32Array:
	var n := 0
	for p in parts:
		n = maxi(n, p.size())
	var out := PackedFloat32Array()
	out.resize(n)
	for p in parts:
		for i in p.size():
			out[i] += p[i]
	return out


func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
