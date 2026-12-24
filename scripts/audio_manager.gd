extends Node
class_name AudioManager

var _ambient_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _ambient_playback: AudioStreamGeneratorPlayback
var _sfx_playback: AudioStreamGeneratorPlayback

var _sample_rate: float = 22050.0
var _phase: float = 0.0
var _step_timer: float = 0.0
var _step_index: int = 0
var _bird_timer: float = 6.5
var _croak_timer: float = 3.2
var _sfx_queue: Array = [] # Array of Dictionaries {freq, end_freq, dur, elapsed, vol, wave}

# 1800s Gold-Rush Nickelodeon Player-Piano Medley (100% Public Domain:
# "Oh! Susanna" (1848) + "Camptown Races" (1850) — authentic detuned tack-piano stride!)
const STEP_DUR := 0.24

# Melody frequencies (Hz); 0.0 = rest
const MELODY := [
	# --- "Oh! Susanna" (Stephen Foster, 1848) ---
	261.63, 293.66, 329.63, 392.00, 392.00, 440.00, 392.00, 329.63,
	261.63, 293.66, 329.63, 329.63, 293.66, 261.63, 293.66, 0.0,
	261.63, 293.66, 329.63, 392.00, 392.00, 440.00, 392.00, 329.63,
	261.63, 293.66, 329.63, 329.63, 293.66, 293.66, 261.63, 0.0,
	349.23, 349.23, 440.00, 440.00, 440.00, 392.00, 392.00, 329.63,
	261.63, 293.66, 0.0,    0.0,    261.63, 293.66, 329.63, 392.00,
	392.00, 440.00, 392.00, 329.63, 261.63, 293.66, 329.63, 329.63,
	293.66, 293.66, 261.63, 0.0,    0.0,    0.0,    0.0,    0.0,
	# --- "Camptown Races" (Stephen Foster, 1850) ---
	392.00, 392.00, 329.63, 392.00, 440.00, 392.00, 329.63, 0.0,
	329.63, 293.66, 0.0,    0.0,    329.63, 293.66, 0.0,    0.0,
	392.00, 392.00, 329.63, 392.00, 440.00, 392.00, 329.63, 0.0,
	293.66, 329.66, 293.66, 261.63, 0.0,    0.0,    0.0,    0.0,
	261.63, 261.63, 329.63, 392.00, 523.25, 0.0,    0.0,    0.0,
	440.00, 440.00, 523.25, 440.00, 392.00, 0.0,    0.0,    0.0,
	392.00, 392.00, 329.63, 392.00, 440.00, 392.00, 329.63, 0.0,
	293.66, 329.66, 293.66, 261.63, 0.0,    0.0,    0.0,    0.0
]

# Chord ID per 4-step half-bar: 0=C, 1=G7, 2=F (32 half-bars = 128 steps)
const BAR_CHORDS := [
	0, 0, 0, 1, 0, 0, 1, 0,
	2, 2, 0, 1, 0, 0, 1, 0,
	0, 0, 1, 1, 0, 0, 1, 0,
	0, 0, 2, 0, 0, 0, 1, 0
]

const BASS_ROOTS := [130.81, 98.00, 174.61]
const BASS_FIFTHS := [196.00, 146.83, 130.81]
const CHORD_VOICINGS := [
	[261.63, 329.63, 392.00], # C major
	[246.94, 293.66, 392.00], # G7
	[261.63, 349.23, 440.00]  # F major
]

func _ready() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	var amb_stream := AudioStreamGenerator.new()
	amb_stream.mix_rate = _sample_rate
	amb_stream.buffer_length = 0.25
	_ambient_player.stream = amb_stream
	_ambient_player.volume_db = -20.5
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

	var loc := GameState.current_location_id
	if loc == "frog_pond":
		_croak_timer -= delta
		if _croak_timer <= 0.0:
			_croak_timer = randf_range(3.0, 6.0)
			play_croak(0.28)

	if loc != "tavern" and loc != "general_store":
		_bird_timer -= delta
		if _bird_timer <= 0.0:
			_bird_timer = randf_range(6.5, 12.0)
			_play_mountain_bird()

	_fill_ambient()
	_fill_sfx()

func _play_mountain_bird() -> void:
	if GameState.audio_muted:
		return
	var base := randf_range(1480.0, 1850.0)
	_sfx_queue.append({"freq": base, "end_freq": base * 1.18, "dur": 0.10, "elapsed": 0.0, "vol": 0.035, "wave": "sine"})
	_sfx_queue.append({"freq": base * 1.22, "end_freq": base * 0.94, "dur": 0.14, "elapsed": -0.13, "vol": 0.030, "wave": "sine"})

func _fill_ambient() -> void:
	if _ambient_playback == null:
		return
	var frames := _ambient_playback.get_frames_available()
	if frames <= 0:
		return
	var loc := GameState.current_location_id
	var dt := 1.0 / _sample_rate

	# Subtle, cozy Nickelodeon player piano inside Angel's Tavern, softly drifting through camp!
	var music_gain := 0.50
	if loc == "tavern":
		music_gain = 0.85
	elif loc == "frog_pond" or loc == "big_flume":
		music_gain = 0.25
	else:
		music_gain = 0.50

	for _i in range(frames):
		_phase += dt
		_step_timer += dt
		if _step_timer >= STEP_DUR:
			_step_timer -= STEP_DUR
			_step_index = (_step_index + 1) % MELODY.size()

		var mel_f: float = float(MELODY[_step_index])
		var chord_id: int = int(BAR_CHORDS[(_step_index / 4) % BAR_CHORDS.size()])
		var chord_notes: Array = CHORD_VOICINGS[chord_id]
		var step_env: float = exp(-_step_timer * 8.2) * minf(1.0, _step_timer * 140.0)
		var sample := 0.0

		# 1. Right-hand warm detuned 1800s honky-tonk player-piano melody (subtle & cozy!)
		if mel_f > 1.0:
			var s1 := sin(_phase * TAU * mel_f)
			var s2 := sin(_phase * TAU * (mel_f * 1.0045)) # Gentle vintage player-piano chorus detune
			var h2 := sin(_phase * TAU * (mel_f * 2.0)) * 0.20
			var h3 := sin(_phase * TAU * (mel_f * 3.0)) * 0.06
			sample += (s1 + s2 * 0.75 + h2 + h3) * 0.030 * step_env

		# 2. Left-hand mechanical player-piano oom-pah stride (even beats = bass, odd beats = upbeat chord!)
		if _step_index % 2 == 0:
			var bf: float = float(BASS_ROOTS[chord_id]) if (_step_index % 4 == 0) else float(BASS_FIFTHS[chord_id])
			var bass_env: float = exp(-_step_timer * 6.5) * minf(1.0, _step_timer * 120.0)
			sample += (sin(_phase * TAU * bf) + sin(_phase * TAU * bf * 2.0) * 0.30) * 0.038 * bass_env
		else:
			var ch_env: float = exp(-_step_timer * 11.5) * minf(1.0, _step_timer * 140.0)
			var ch_sum := 0.0
			for nf in chord_notes:
				var f: float = float(nf)
				ch_sum += sin(_phase * TAU * f) + sin(_phase * TAU * (f * 1.0045)) * 0.6
			sample += ch_sum * 0.013 * ch_env

		sample *= music_gain

		# Subtle tavern iron-stove wood crackle (zero ocean hiss!)
		if loc == "tavern" and randf() < 0.00035:
			sample += (randf() * 2.0 - 1.0) * 0.055

		sample = clampf(sample, -0.48, 0.48)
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
