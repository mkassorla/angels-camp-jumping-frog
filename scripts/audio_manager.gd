extends Node
class_name AudioManager

var _ambient_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _ambient_playback: AudioStreamGeneratorPlayback
var _sfx_playback: AudioStreamGeneratorPlayback

var _sample_rate: float = 22050.0
var _phase: float = 0.0
var _chord_timer: float = 0.0
var _chord_index: int = 0
var _pluck_timer: float = 0.0
var _pluck_index: int = 0
var _bird_timer: float = 4.5
var _croak_timer: float = 2.5
var _sfx_queue: Array = [] # Array of Dictionaries {freq, end_freq, dur, elapsed, vol, wave}

# Warm Gold Rush old-time parlor progression (C, G7, Am, F)
const SALOON_CHORDS := [
	[261.63, 329.63, 392.00],
	[196.00, 246.94, 349.23],
	[220.00, 261.63, 329.63],
	[174.61, 220.00, 261.63]
]

# Gentle 1850s Sierra camp acoustic guitar fingerpicking (G major pentatonic)
const CAMP_GUITAR_NOTES := [
	196.00, 246.94, 293.66, 329.63, 392.00, 329.63, 293.66, 246.94,
	220.00, 293.66, 329.63, 392.00, 440.00, 392.00, 329.63, 293.66
]

func _ready() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	var amb_stream := AudioStreamGenerator.new()
	amb_stream.mix_rate = _sample_rate
	amb_stream.buffer_length = 0.25
	_ambient_player.stream = amb_stream
	_ambient_player.volume_db = -14.0
	add_child(_ambient_player)
	_ambient_player.play()
	_ambient_playback = _ambient_player.get_stream_playback() as AudioStreamGeneratorPlayback

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	var sfx_stream := AudioStreamGenerator.new()
	sfx_stream.mix_rate = _sample_rate
	sfx_stream.buffer_length = 0.15
	_sfx_player.stream = sfx_stream
	_sfx_player.volume_db = -8.0
	add_child(_sfx_player)
	_sfx_player.play()
	_sfx_playback = _sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(delta: float) -> void:
	if GameState.audio_muted:
		return
	_chord_timer += delta
	if _chord_timer >= 2.6:
		_chord_timer = 0.0
		_chord_index = (_chord_index + 1) % SALOON_CHORDS.size()

	_pluck_timer += delta
	if _pluck_timer >= 0.72:
		_pluck_timer = 0.0
		_pluck_index = (_pluck_index + 1) % CAMP_GUITAR_NOTES.size()

	var loc := GameState.current_location_id
	if loc == "frog_pond":
		_croak_timer -= delta
		if _croak_timer <= 0.0:
			_croak_timer = randf_range(2.6, 5.5)
			play_croak(0.30)

	if loc != "tavern" and loc != "general_store":
		_bird_timer -= delta
		if _bird_timer <= 0.0:
			_bird_timer = randf_range(5.5, 10.5)
			_play_mountain_bird()

	_fill_ambient()
	_fill_sfx()

func _play_mountain_bird() -> void:
	if GameState.audio_muted:
		return
	# Gentle distant Sierra Nevada meadowlark two-note whistle
	var base := randf_range(1480.0, 1850.0)
	_sfx_queue.append({"freq": base, "end_freq": base * 1.18, "dur": 0.11, "elapsed": 0.0, "vol": 0.045, "wave": "sine"})
	_sfx_queue.append({"freq": base * 1.22, "end_freq": base * 0.94, "dur": 0.16, "elapsed": -0.14, "vol": 0.040, "wave": "sine"})

func _fill_ambient() -> void:
	if _ambient_playback == null:
		return
	var frames := _ambient_playback.get_frames_available()
	if frames <= 0:
		return
	var loc := GameState.current_location_id
	var dt := 1.0 / _sample_rate
	var chord: Array = SALOON_CHORDS[_chord_index]
	var guitar_freq: float = float(CAMP_GUITAR_NOTES[_pluck_index])
	var bass_freq: float = 196.00 if _pluck_index < 8 else 146.83

	for _i in range(frames):
		_phase += dt
		var sample := 0.0

		if loc == "tavern":
			# Warm distant saloon parlor piano chords + tiny iron-stove wood crackle pops (no ocean hiss!)
			var env := exp(-_chord_timer * 1.35)
			var piano := 0.0
			for freq in chord:
				var f: float = float(freq)
				piano += (sin(_phase * TAU * f) * 0.026 + sin(_phase * TAU * f * 2.0) * 0.008)
			sample += piano * env
			if randf() < 0.0005:
				sample += (randf() * 2.0 - 1.0) * 0.07
		elif loc == "big_flume" or loc == "frog_pond":
			# Quiet Sierra creek trickle (gentle soft guitar harmonics + tiny water drops, zero ocean surf!)
			var p_env := exp(-_pluck_timer * 4.2)
			sample += sin(_phase * TAU * guitar_freq) * 0.014 * p_env
			if randf() < 0.0009:
				sample += sin(_phase * TAU * randf_range(750.0, 1250.0)) * 0.035
		else:
			# Warm, mellow 1850s Sierra mining-camp acoustic guitar fingerpicking
			var p_env := exp(-_pluck_timer * 4.8)
			var pluck := sin(_phase * TAU * guitar_freq) * 0.024 + sin(_phase * TAU * guitar_freq * 2.0) * 0.007
			var bass := sin(_phase * TAU * bass_freq) * 0.012 * exp(-fmod(_pluck_timer, 0.72) * 2.5)
			sample += pluck * p_env + bass

		sample = clampf(sample, -0.45, 0.45)
		_ambient_playback.push_frame(Vector2(sample, sample))

func _fill_sfx() -> void:
	if _sfx_playback == null:
		return
	var frames := _sfx_playback.get_frames_available()
	if frames <= 0:
		return
	var dt := 1.0 / _sample_rate
	for _i in range(frames):
		var sample := 0.0
		var idx := _sfx_queue.size() - 1
		while idx >= 0:
			var note: Dictionary = _sfx_queue[idx]
			var el: float = float(note["elapsed"])
			var dur: float = float(note["dur"])
			if el < 0.0:
				note["elapsed"] = el + dt
				idx -= 1
				continue
			if el >= dur:
				_sfx_queue.remove_at(idx)
			else:
				var t: float = el / maxf(0.001, dur)
				var freq: float = lerpf(float(note["freq"]), float(note["end_freq"]), t)
				var env := (1.0 - t) * minf(1.0, t * 18.0)
				var ph: float = float(note.get("ph", 0.0)) + dt * freq * TAU
				note["ph"] = ph
				note["elapsed"] = el + dt
				var w := sin(ph)
				if String(note.get("wave", "sine")) == "croak":
					w = sin(ph) * (0.5 + 0.5 * sin(ph * 0.14))
				sample += w * env * float(note["vol"])
			idx -= 1
		sample = clampf(sample, -0.7, 0.7)
		_sfx_playback.push_frame(Vector2(sample, sample))

func play_points() -> void:
	if GameState.audio_muted:
		return
	_sfx_queue.append({"freq": 523.25, "end_freq": 523.25, "dur": 0.14, "elapsed": 0.0, "vol": 0.25, "wave": "sine"})
	_sfx_queue.append({"freq": 659.25, "end_freq": 659.25, "dur": 0.18, "elapsed": -0.09, "vol": 0.25, "wave": "sine"})
	_sfx_queue.append({"freq": 783.99, "end_freq": 783.99, "dur": 0.30, "elapsed": -0.18, "vol": 0.28, "wave": "sine"})

func play_victory_fanfare() -> void:
	if GameState.audio_muted:
		return
	# Triumphant celebratory Gold-Rush fanfare arpeggio + warm final C-major chord!
	_sfx_queue.append({"freq": 523.25, "end_freq": 523.25, "dur": 0.15, "elapsed": 0.0, "vol": 0.30, "wave": "sine"})
	_sfx_queue.append({"freq": 659.25, "end_freq": 659.25, "dur": 0.15, "elapsed": -0.11, "vol": 0.30, "wave": "sine"})
	_sfx_queue.append({"freq": 783.99, "end_freq": 783.99, "dur": 0.15, "elapsed": -0.22, "vol": 0.32, "wave": "sine"})
	_sfx_queue.append({"freq": 1046.50, "end_freq": 1046.50, "dur": 0.24, "elapsed": -0.34, "vol": 0.36, "wave": "sine"})
	_sfx_queue.append({"freq": 783.99, "end_freq": 783.99, "dur": 0.16, "elapsed": -0.52, "vol": 0.30, "wave": "sine"})
	_sfx_queue.append({"freq": 1046.50, "end_freq": 1046.50, "dur": 0.72, "elapsed": -0.66, "vol": 0.38, "wave": "sine"})
	_sfx_queue.append({"freq": 659.25, "end_freq": 659.25, "dur": 0.72, "elapsed": -0.66, "vol": 0.24, "wave": "sine"})
	_sfx_queue.append({"freq": 523.25, "end_freq": 523.25, "dur": 0.72, "elapsed": -0.66, "vol": 0.22, "wave": "sine"})

func play_coin() -> void:
	if GameState.audio_muted:
		return
	_sfx_queue.append({"freq": 1180.0, "end_freq": 1560.0, "dur": 0.12, "elapsed": 0.0, "vol": 0.22, "wave": "sine"})

func play_croak(volume: float = 0.38) -> void:
	if GameState.audio_muted:
		return
	_sfx_queue.append({"freq": 135.0, "end_freq": 92.0, "dur": 0.26, "elapsed": 0.0, "vol": volume, "wave": "croak"})

func play_thud() -> void:
	if GameState.audio_muted:
		return
	_sfx_queue.append({"freq": 110.0, "end_freq": 45.0, "dur": 0.22, "elapsed": 0.0, "vol": 0.42, "wave": "sine"})

func play_ui_click() -> void:
	if GameState.audio_muted:
		return
	_sfx_queue.append({"freq": 440.0, "end_freq": 520.0, "dur": 0.06, "elapsed": 0.0, "vol": 0.14, "wave": "sine"})
