extends Node

## Procedural BGM autoload with 5 full-length (~3:50 to 5:10) structured tracks
## routed to the "Music" audio bus (zero external assets, Web-safe PCM WAV).
##
## Features:
## - Dedicated ambient, echoic title soundscape (not in main rotation).
## - Dedicated sparkling "So Clean" level-clear interstitial loop.
## - Locked concert pitch (no headache-inducing pitch bending!). Instead, each
##   track synthesizes a synced BASE stem and FEVER stem inside the same
##   time-sliced background pass, smoothly fading the energetic Fever layer
##   (driving percussion + rapid counter-arp + bright octave lead) in as the
##   Fever meter rises — just like Tetris Effect / Lumines!

const SAMPLE_RATE: int = 11025 # 2x faster synth & half RAM on WebGL2 with warm retro tone!
const BUS_NAME: String = "Music"
const BASE_VOL_DB: float = -7.0
const FEVER_MUTED_DB: float = -48.0
const FEVER_MAX_DB: float = -6.5

const ARRANGEMENT: Array = [
	["intro", 2],        # 8 bars
	["verse_a", 4],      # 16 bars
	["verse_b", 4],      # 16 bars
	["chorus", 4],       # 16 bars
	["breakdown", 2],    # 8 bars
	["verse_a", 4],      # 16 bars
	["chorus", 4],       # 16 bars
	["bridge", 4],       # 16 bars
	["final_chorus", 4], # 16 bars
	["outro", 2],        # 8 bars
]

const SECTION_KEYS: Array[String] = [
	"intro", "verse_a", "verse_b", "chorus", "breakdown", "bridge", "final_chorus", "outro"
]

const TRACKS: Array[Dictionary] = [
	{
		"name": "Bedside Boogie",
		"bpm": 94.0,
		"wave": "square",
		"volume": 0.22,
		"roots_verse": [130.81, 146.83, 164.81, 196.00], # C - Dm - Em - G
		"roots_chorus": [174.61, 196.00, 130.81, 164.81], # F - G - C - E
		"roots_bridge": [110.00, 174.61, 130.81, 196.00], # Am - F - C - G
		"chord_tones": [0, 4, 7, 12],
		"mel_a": [0, -1, 4, 7, 9, -1, 7, 4, 5, -1, 7, 9, 12, -1, 11, 7],
		"mel_b": [12, 11, 9, 7, 9, -1, 12, 14, 16, -1, 14, 12, 9, 7, 4, -1],
		"mel_c": [12, -1, 12, 14, 16, -1, 14, 12, 17, 16, 14, 12, 11, -1, 7, -1],
		"mel_br": [7, -1, 9, 12, 14, -1, 12, 9, 5, -1, 7, 9, 11, -1, 12, -1],
		"hat_pat": [1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0],
		"kick_pat": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0],
		"snare_pat": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0],
	},
	{
		"name": "Night Shift",
		"bpm": 94.0,
		"wave": "tri",
		"volume": 0.24,
		"roots_verse": [110.00, 87.31, 98.00, 82.41], # Am - F - G - Em
		"roots_chorus": [87.31, 130.81, 98.00, 110.00], # F - C - G - Am
		"roots_bridge": [73.42, 87.31, 110.00, 98.00], # Dm - F - Am - G
		"chord_tones": [0, 3, 7, 10],
		"mel_a": [0, -1, -1, 3, 7, -1, 5, -1, 3, -1, 0, -1, 7, 5, 3, -1],
		"mel_b": [7, -1, 10, 7, 5, -1, 3, -1, 5, -1, 7, 10, 12, -1, 10, -1],
		"mel_c": [12, -1, 10, 7, 10, -1, 7, 5, 7, -1, 12, 10, 7, -1, 3, -1],
		"mel_br": [3, -1, 7, -1, 10, -1, 12, -1, 10, -1, 7, -1, 5, -1, 3, -1],
		"hat_pat": [1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1],
		"kick_pat": [1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0],
		"snare_pat": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1],
	},
	{
		"name": "Code Blue",
		"bpm": 94.0,
		"wave": "saw",
		"volume": 0.19,
		"roots_verse": [82.41, 82.41, 98.00, 110.00], # Em - Em - G - A
		"roots_chorus": [123.47, 110.00, 98.00, 82.41], # B - A - G - E
		"roots_bridge": [98.00, 123.47, 110.00, 73.42], # G - B - A - D
		"chord_tones": [0, 3, 7, 12],
		"mel_a": [12, 12, -1, 10, 7, -1, 10, 12, 15, -1, 14, 12, 10, 7, 5, -1],
		"mel_b": [7, 10, 12, -1, 15, 14, 12, -1, 10, 12, 15, 17, 15, 14, 12, 10],
		"mel_c": [12, -1, 15, 15, 17, -1, 15, 14, 12, -1, 10, 12, 14, 12, 10, 7],
		"mel_br": [15, -1, 14, -1, 12, 10, 7, -1, 10, -1, 12, -1, 14, 12, 10, -1],
		"hat_pat": [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
		"kick_pat": [1, 0, 1, 0, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0],
		"snare_pat": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1],
	},
	{
		"name": "Petri Party",
		"bpm": 94.0,
		"wave": "square",
		"volume": 0.21,
		"roots_verse": [174.61, 130.81, 146.83, 116.54], # F - C - Dm - Bb
		"roots_chorus": [116.54, 130.81, 174.61, 146.83], # Bb - C - F - Dm
		"roots_bridge": [146.83, 116.54, 130.81, 174.61], # Dm - Bb - C - F
		"chord_tones": [0, 4, 7, 11],
		"mel_a": [7, -1, 9, 12, 14, -1, 12, 9, 7, 9, 12, -1, 14, 12, 9, -1],
		"mel_b": [12, 14, 16, -1, 14, 12, 9, -1, 7, 9, 12, 14, 16, -1, 14, 12],
		"mel_c": [16, -1, 16, 14, 12, -1, 9, 12, 14, -1, 16, 14, 12, 9, 7, -1],
		"mel_br": [9, -1, 12, 14, 16, -1, 14, 12, 9, -1, 7, 9, 12, -1, 14, -1],
		"hat_pat": [0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1],
		"kick_pat": [1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0],
		"snare_pat": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0],
	},
	{
		"name": "Fever Dream",
		"bpm": 94.0,
		"wave": "saw",
		"volume": 0.19,
		"roots_verse": [146.83, 130.81, 116.54, 130.81], # Dm - C - Bb - C
		"roots_chorus": [116.54, 130.81, 146.83, 174.61], # Bb - C - Dm - F
		"roots_bridge": [174.61, 130.81, 116.54, 110.00], # F - C - Bb - A
		"chord_tones": [0, 3, 7, 12],
		"mel_a": [0, 3, 7, -1, 10, 7, 3, -1, 5, 7, 10, -1, 12, 10, 7, 3],
		"mel_b": [12, 10, 7, 10, 12, -1, 15, 12, 14, 12, 10, 7, 10, -1, 12, -1],
		"mel_c": [12, -1, 15, -1, 17, 15, 12, 10, 12, 15, 14, 12, 10, 7, 10, -1],
		"mel_br": [10, -1, 12, -1, 15, -1, 14, 12, 10, -1, 7, -1, 5, 7, 10, -1],
		"hat_pat": [1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1],
		"kick_pat": [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0],
		"snare_pat": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0],
	},
]

# Double-buffered 5-stem player banks for gapless, sample-locked Fever layers:
#   0 = base  (0%+)   : sparse half-time groove (quarter bass/arp, beat 1 kick, beat 3 snare)
#   1 = pulse (25%+)  : normal-time groove (snare 2&4, kick 3, 8th hats)
#   2 = spark (50%+)  : rapid 16th-note counter-arp + bright 5th chord stab
#   3 = fever (75%+)  : soaring octave lead + driving 4-on-the-floor kick + top sparkle
#   4 = max   (95%+)  : frantic 32nd-note arp rush + 16th hi-hat frenzy + double-time drive!
const NUM_STEMS: int = 5
var _stem_players: Array = [] # Array of 2 slots, each slot = Array[AudioStreamPlayer] of size 5
var _active_slot: int = 0
var _section_cache: Dictionary = {} # track_idx -> { section_name: Array[AudioStreamWAV] }
var _current_idx: int = -1
var _arr_pos: int = 0
var _arr_rep: int = 0
var _fever_level: float = 0.0
var _stem_dbs: Array[float] = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
var _queued_advance: bool = false
var _in_title_mode: bool = false
var _in_clear_mode: bool = false
var _in_gameover_mode: bool = false
var _title_stream: AudioStreamWAV
var _clear_stream: AudioStreamWAV
var _gameover_stream: AudioStreamWAV
var _interstitial_job: Dictionary = {} # time-sliced background preload (0ms startup hitch!)
var _synth_job: Dictionary = {}
var _noise_rng := RandomNumberGenerator.new()
var _startup_elapsed: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_noise_rng.seed = 424242
	_ensure_music_bus()

	for _slot in range(2):
		var bank: Array[AudioStreamPlayer] = []
		for stem_i in range(NUM_STEMS):
			var p := AudioStreamPlayer.new()
			p.bus = BUS_NAME
			p.volume_db = BASE_VOL_DB if stem_i == 0 else FEVER_MUTED_DB
			p.pitch_scale = 1.0
			p.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(p)
			bank.append(p)
		_stem_players.append(bank)

	if DisplayServer.get_name() != "headless":
		play_title_theme()


func _active_base() -> AudioStreamPlayer:
	return (_stem_players[_active_slot] as Array)[0] as AudioStreamPlayer


func _process(delta: float) -> void:
	if _stem_players.is_empty():
		return

	# Smoothly crossfade each locked-pitch stem in as Fever crosses its threshold.
	var targets: Array[float] = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	if not _in_title_mode and not _in_clear_mode and not _in_gameover_mode:
		if _fever_level >= 0.15:
			var t1: float = clampf((_fever_level - 0.15) / 0.15, 0.0, 1.0)
			targets[1] = lerpf(FEVER_MUTED_DB, -8.5, sqrt(t1))
		if _fever_level >= 0.40:
			var t2: float = clampf((_fever_level - 0.40) / 0.15, 0.0, 1.0)
			targets[2] = lerpf(FEVER_MUTED_DB, -7.5, sqrt(t2))
		if _fever_level >= 0.65:
			var t3: float = clampf((_fever_level - 0.65) / 0.15, 0.0, 1.0)
			targets[3] = lerpf(FEVER_MUTED_DB, FEVER_MAX_DB, sqrt(t3))
		if _fever_level >= 0.90:
			var t4: float = clampf((_fever_level - 0.90) / 0.10, 0.0, 1.0)
			targets[4] = lerpf(FEVER_MUTED_DB, -6.0, sqrt(t4))

	for stem_i in range(NUM_STEMS):
		_stem_dbs[stem_i] = move_toward(_stem_dbs[stem_i], targets[stem_i], delta * 48.0)
	for slot in range(2):
		var bank: Array = _stem_players[slot]
		for stem_i in range(NUM_STEMS):
			(bank[stem_i] as AudioStreamPlayer).volume_db = _stem_dbs[stem_i]

	var cur: AudioStreamPlayer = _active_base()
	if _in_clear_mode:
		if not cur.playing:
			if _clear_stream != null:
				cur.stream = _clear_stream
				cur.volume_db = BASE_VOL_DB
				cur.play()
			else:
				_pump_interstitial_job(4000)
		return
	if _in_gameover_mode:
		if not cur.playing:
			if _gameover_stream != null:
				cur.stream = _gameover_stream
				cur.volume_db = BASE_VOL_DB
				cur.play()
			else:
				_pump_interstitial_job(9000)
		return
	if DisplayServer.get_name() == "headless":
		return

	# While sitting on the title screen, silently pre-bake breadth-first after a short grace window:
	#   1. "intro" of ALL 5 tracks first (instant 0ms start on any track or toggle!)
	#   2. remaining sections of the first enabled track
	#   3. both interstitials (So Clean + Game Over)
	if _in_title_mode:
		_startup_elapsed += delta
		if _startup_elapsed < 0.35:
			return
		var next_intro_track: int = _find_next_track_missing_intro()
		if next_intro_track >= 0:
			_pump_synth_job(next_intro_track, 2200, "intro")
		else:
			var first_track: int = _find_first_enabled_track()
			if first_track >= 0 and not _is_track_fully_cached(first_track):
				_pump_synth_job(first_track, 1800)
			elif _synth_job.is_empty():
				_pump_interstitial_job(1800)
		return

	if _current_idx < 0:
		return
	if not GameConstants.music_enabled or not GameConstants.enabled_bgm_tracks[_current_idx]:
		return

	var waiting_for_start: bool = (not cur.playing)
	if waiting_for_start:
		_pump_synth_job(_current_idx, 7500, String(ARRANGEMENT[_arr_pos][0]))
	else:
		# Prioritize missing intros of all other tracks before interstitials so Tracklist toggles are instant!
		var cur_missing_intro: int = _find_next_track_missing_intro()
		if not _is_track_fully_cached(_current_idx):
			_pump_synth_job(_current_idx, 1800)
		elif cur_missing_intro >= 0:
			_pump_synth_job(cur_missing_intro, 1800, "intro")
		elif _synth_job.is_empty():
			_pump_interstitial_job(1800)

	if not cur.playing:
		var section_name: String = String(ARRANGEMENT[_arr_pos][0])
		if _section_cache.has(_current_idx) and (_section_cache[_current_idx] as Dictionary).has(section_name):
			_play_current_section(false)
		return

	# Seamless double-buffered handoff for both synced stems.
	if cur.stream != null and not _queued_advance:
		var stream_len: float = cur.stream.get_length()
		var pos: float = cur.get_playback_position()
		var remaining: float = stream_len - pos
		if remaining <= maxf(delta * 1.15, 0.012):
			_queued_advance = true
			_advance_section()


func _ensure_music_bus() -> void:
	var idx: int = AudioServer.get_bus_index(BUS_NAME)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(idx, BUS_NAME)
	AudioServer.set_bus_mute(idx, not GameConstants.music_enabled)


func set_fever_intensity(fever_ratio: float) -> void:
	_fever_level = clampf(fever_ratio, 0.0, 1.0)


func play_title_theme() -> void:
	if _in_title_mode and _active_base().playing:
		return
	_in_title_mode = true
	_in_clear_mode = false
	_fever_level = 0.0
	_stem_dbs = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	_synth_job = {}
	_queued_advance = false
	_stop_all()
	if DisplayServer.get_name() == "headless":
		return
	if _title_stream == null:
		_title_stream = _synth_title_ambient()
	var p: AudioStreamPlayer = _active_base()
	p.stream = _title_stream
	p.volume_db = BASE_VOL_DB
	p.play()


func play_stage_clear_interstitial() -> void:
	if _in_clear_mode and _active_base().playing:
		return
	_in_title_mode = false
	_in_clear_mode = true
	_in_gameover_mode = false
	_fever_level = 0.0
	_stem_dbs = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	_synth_job = {}
	_queued_advance = false
	_stop_all()
	if DisplayServer.get_name() == "headless":
		return
	if _clear_stream == null:
		if _interstitial_job.get("kind", "") != "clear":
			_interstitial_job = _make_clear_job()
		return
	var p: AudioStreamPlayer = _active_base()
	p.stream = _clear_stream
	p.volume_db = BASE_VOL_DB
	p.play()


func play_game_over_interstitial() -> void:
	if _in_gameover_mode and _active_base().playing:
		return
	_in_title_mode = false
	_in_clear_mode = false
	_in_gameover_mode = true
	_fever_level = 0.0
	_stem_dbs = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	_synth_job = {}
	_queued_advance = false
	_stop_all()
	if DisplayServer.get_name() == "headless":
		return
	if _gameover_stream == null:
		if _interstitial_job.get("kind", "") != "gameover":
			_interstitial_job = _make_gameover_job()
		return
	var p: AudioStreamPlayer = _active_base()
	p.stream = _gameover_stream
	p.volume_db = BASE_VOL_DB
	p.play()


func play_gameplay_music() -> void:
	if not _in_title_mode and not _in_clear_mode and not _in_gameover_mode and _active_base().playing:
		return
	var was_special: bool = _in_title_mode or _in_clear_mode or _in_gameover_mode
	_in_title_mode = false
	_in_clear_mode = false
	_in_gameover_mode = false
	if DisplayServer.get_name() == "headless":
		return
	if was_special or _current_idx < 0:
		_play_next_enabled()


func _pump_interstitial_job(budget_usec: int) -> void:
	if _interstitial_job.is_empty():
		if _clear_stream == null:
			_interstitial_job = _make_clear_job()
		elif _gameover_stream == null:
			_interstitial_job = _make_gameover_job()
		else:
			return

	var job: Dictionary = _interstitial_job
	var kind: String = String(job["kind"])
	var duration_sec: float = float(job["duration_sec"])
	var total_samples: int = int(job["total_samples"])
	var delay_len: int = int(job["delay_len"])
	var delay_buf: PackedFloat32Array = job["delay_buf"]
	var d_idx: int = int(job["d_idx"])
	var data: PackedByteArray = job["data"]
	var chords: Array = job["chords"]
	var chimes: Array = job["chimes"]
	var lament: Array = job["lament"]
	var s: int = int(job["cursor"])
	var phase_l: float = float(job.get("phase_l", 0.0))
	var deadline: int = Time.get_ticks_usec() + budget_usec
	var active_chimes: Array = []
	var active_lament: Array = []
	var bucket_end: int = -1

	while s < total_samples:
		var t: float = float(s) / float(SAMPLE_RATE)
		# Only scan chimes/lament once every 512 samples (~23ms) instead of every sample (~100x faster!).
		if s >= bucket_end:
			bucket_end = s + 512
			var t_win_end: float = float(mini(bucket_end, total_samples)) / float(SAMPLE_RATE)
			active_chimes.clear()
			var max_ch_dur: float = 1.8 if kind == "clear" else 2.2
			for ch in chimes:
				var c0: float = float(ch[0])
				var dt_s: float = t - c0
				if dt_s < 0.0:
					dt_s += duration_sec
				var dt_e: float = t_win_end - c0
				if dt_e < 0.0:
					dt_e += duration_sec
				if dt_s < max_ch_dur or dt_e < max_ch_dur:
					active_chimes.append(ch)
			active_lament.clear()
			for lm in lament:
				var l0: float = float(lm[0])
				var ld: float = float(lm[1])
				if t_win_end >= l0 and t < l0 + ld:
					active_lament.append(lm)

		if kind == "clear":
			var swell: float = 0.72 + 0.28 * sin(TAU * t / 4.0)
			var pad: float = 0.0
			if t < 4.0:
				pad = (sin(TAU * 174.61 * t) * 0.20 + sin(TAU * 220.00 * t) * 0.14 + sin(TAU * 261.63 * t) * 0.12 + sin(TAU * 329.63 * t) * 0.10) * swell
			else:
				pad = (sin(TAU * 130.81 * t) * 0.20 + sin(TAU * 196.00 * t) * 0.14 + sin(TAU * 246.94 * t) * 0.12 + sin(TAU * 293.66 * t) * 0.10) * swell
			var chime: float = 0.0
			for ch in active_chimes:
				var dt: float = t - float(ch[0])
				if dt < 0.0:
					dt += duration_sec
				if dt >= 0.0 and dt < 1.8:
					var f: float = float(ch[1])
					var env: float = minf(dt * 80.0, 1.0) * exp(-dt * 3.8)
					chime += (sin(TAU * f * dt) + sin(TAU * f * 2.0 * dt) * 0.18) * env * 0.22
			var delayed: float = delay_buf[d_idx]
			delay_buf[d_idx] = chime + delayed * 0.42
			d_idx = (d_idx + 1) % delay_len
			var v: float = clampf((pad * 0.48 + chime + delayed * 0.45) * 0.36, -0.95, 0.95)
			data.encode_s16(s * 2, int(v * 32767.0))
		else:
			var bar_idx: int = mini(int(floor(t / 4.0)), chords.size() - 1)
			var ch_notes: Array = chords[bar_idx]
			var swell: float = 0.72 + 0.28 * sin(TAU * (t / 4.0))
			var rest_fade: float = clampf((41.2 - t) / 3.2, 0.0, 1.0) if t > 38.0 else 1.0
			var pad: float = (
				sin(TAU * float(ch_notes[0]) * t) * 0.22
				+ sin(TAU * float(ch_notes[1]) * t) * 0.14
				+ sin(TAU * float(ch_notes[2]) * t) * 0.12
				+ sin(TAU * float(ch_notes[3]) * t) * 0.09
			) * swell * rest_fade
			var bass: float = 0.0
			if t >= 16.0:
				var bass_fade: float = clampf((t - 16.0) / 2.0, 0.0, 1.0) * rest_fade
				var root_low: float = float(ch_notes[0]) * 0.5
				var beat_t: float = fmod(t, 2.0)
				bass = sin(TAU * root_low * t) * 0.26 * bass_fade * (0.75 + 0.25 * exp(-beat_t * 3.2))
			var lead: float = 0.0
			for lm in active_lament:
				var lt: float = t - float(lm[0])
				var ldur: float = float(lm[1])
				if lt >= 0.0 and lt < ldur:
					var u: float = lt / ldur
					var env_l: float = sin(u * PI)
					var vib_depth: float = float(lm[3]) * env_l # vibrato fades naturally with amplitude!
					var lf: float = float(lm[2]) * (1.0 + sin(lt * TAU * float(lm[4])) * vib_depth)
					phase_l += TAU * lf / float(SAMPLE_RATE)
					lead += (sin(phase_l) + sin(phase_l * 2.0) * 0.14) * env_l * 0.22
			var chime: float = 0.0
			for ch in active_chimes:
				var dt: float = t - float(ch[0])
				if dt < 0.0:
					dt += duration_sec
				if dt >= 0.0 and dt < 2.2:
					var f: float = float(ch[1])
					var env: float = minf(dt * 45.0, 1.0) * exp(-dt * 2.9)
					chime += (sin(TAU * f * dt) + sin(TAU * f * 1.5 * dt) * 0.12) * env * 0.20
			var delayed: float = delay_buf[d_idx]
			delay_buf[d_idx] = chime + lead * 0.30 + delayed * 0.48
			d_idx = (d_idx + 1) % delay_len
			var v: float = clampf((pad * 0.48 + bass + lead + chime + delayed * 0.48) * 0.34, -0.95, 0.95)
			data.encode_s16(s * 2, int(v * 32767.0))
		s += 1
		if (s & 255) == 0 and Time.get_ticks_usec() >= deadline:
			break

	job["delay_buf"] = delay_buf
	job["d_idx"] = d_idx
	job["data"] = data
	job["cursor"] = s
	job["phase_l"] = phase_l

	if s >= total_samples:
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = SAMPLE_RATE
		wav.stereo = false
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = total_samples
		wav.data = data
		if kind == "clear":
			_clear_stream = wav
		else:
			_gameover_stream = wav
		_interstitial_job = {}


func _make_clear_job() -> Dictionary:
	var duration_sec: float = 8.0
	var total_samples: int = int(duration_sec * float(SAMPLE_RATE))
	var delay_len: int = int(0.32 * float(SAMPLE_RATE))
	var delay_buf := PackedFloat32Array()
	delay_buf.resize(delay_len)
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	return {
		"kind": "clear",
		"duration_sec": duration_sec,
		"total_samples": total_samples,
		"delay_len": delay_len,
		"delay_buf": delay_buf,
		"d_idx": 0,
		"data": data,
		"cursor": 0,
		"chords": [],
		"lament": [],
		"chimes": [
			[0.0, 523.25], [0.5, 659.25], [1.0, 783.99], [1.5, 987.77],
			[2.0, 880.00], [2.75, 1046.50], [3.5, 783.99],
			[4.0, 587.33], [4.5, 739.99], [5.0, 880.00], [5.5, 1174.66],
			[6.0, 1046.50], [6.75, 987.77], [7.25, 783.99],
		],
	}


func _make_gameover_job() -> Dictionary:
	var duration_sec: float = 42.0
	var total_samples: int = int(duration_sec * float(SAMPLE_RATE))
	var delay_len: int = int(0.42 * float(SAMPLE_RATE))
	var delay_buf := PackedFloat32Array()
	delay_buf.resize(delay_len)
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	return {
		"kind": "gameover",
		"duration_sec": duration_sec,
		"total_samples": total_samples,
		"delay_len": delay_len,
		"delay_buf": delay_buf,
		"d_idx": 0,
		"data": data,
		"cursor": 0,
		"chords": [
			[146.83, 174.61, 220.00, 261.63],
			[110.00, 130.81, 164.81, 196.00],
			[146.83, 174.61, 220.00, 261.63],
			[110.00, 130.81, 164.81, 196.00],
			[116.54, 146.83, 174.61, 220.00],
			[110.00, 146.83, 164.81, 207.65],
			[146.83, 174.61, 220.00, 261.63],
			[110.00, 130.81, 164.81, 220.00],
			[164.81, 207.65, 246.94, 349.23],
			[110.00, 130.81, 164.81, 220.00],
			[110.00, 130.81, 164.81, 220.00],
		],
		"chimes": [
			[0.0, 587.33], [0.5, 523.25], [1.0, 440.00], [1.5, 349.23],
			[2.0, 329.63], [2.75, 293.66], [3.5, 349.23],
			[4.0, 493.88], [4.5, 440.00], [5.0, 392.00], [5.5, 329.63],
			[6.0, 261.63], [6.75, 246.94], [7.25, 220.00],
			[8.0, 587.33], [8.5, 523.25], [9.0, 440.00], [9.5, 349.23],
			[10.0, 329.63], [10.75, 293.66], [11.5, 349.23],
			[12.0, 493.88], [12.5, 440.00], [13.0, 392.00], [13.5, 329.63],
			[14.0, 261.63], [14.75, 246.94], [15.25, 220.00],
			[16.0, 466.16], [16.5, 587.33], [17.0, 523.25], [17.5, 440.00],
			[18.0, 392.00], [18.75, 349.23], [19.5, 440.00],
			[20.0, 440.00], [20.5, 523.25], [21.0, 587.33], [21.5, 554.37],
			[22.0, 440.00], [22.75, 392.00], [23.5, 329.63],
			[24.0, 587.33], [24.5, 659.25], [25.0, 587.33], [25.5, 523.25],
			[26.0, 440.00], [26.75, 392.00], [27.5, 349.23],
			[28.0, 329.63], [28.75, 293.66], [29.5, 261.63], [30.5, 220.00],
			[32.5, 349.23], [34.5, 329.63], [36.5, 220.00],
		],
		"lament": [
			[24.0, 1.9, 698.46, 0.0075, 4.6], # F5
			[26.0, 1.9, 659.25, 0.0075, 4.6], # E5
			[28.0, 1.9, 587.33, 0.0075, 4.8], # D5
			[30.0, 1.9, 523.25, 0.0075, 4.8], # C5
			[32.0, 1.9, 659.25, 0.0075, 4.8], # E5
			[34.0, 1.9, 698.46, 0.0080, 4.9], # F5 (wistful breath)
			[36.0, 1.9, 659.25, 0.0075, 4.8], # E5
			[38.0, 2.2, 440.00, 0.0075, 4.6], # A4 (quiet melancholic home note)
		],
	}


func get_current_track_name() -> String:
	if _in_title_mode:
		return "Ambient (Title)"
	if _in_clear_mode:
		return "So Clean (Clear)"
	if _in_gameover_mode:
		return "Outbreak (Game Over)"
	if _current_idx >= 0 and _current_idx < TRACKS.size():
		return String(TRACKS[_current_idx]["name"])
	return "None"


func on_track_toggled(track_idx: int, enabled: bool) -> void:
	if track_idx < 0 or track_idx >= TRACKS.size():
		return
	GameConstants.enabled_bgm_tracks[track_idx] = enabled
	GameConstants.save_settings()
	if _in_title_mode or _in_clear_mode or _in_gameover_mode:
		return
	if not enabled and track_idx == _current_idx:
		_play_next_enabled()
	elif enabled and not _active_base().playing and GameConstants.music_enabled:
		_play_track(track_idx)


func _stop_all() -> void:
	for bank in _stem_players:
		for p in (bank as Array):
			(p as AudioStreamPlayer).stop()


func _advance_section() -> void:
	if _current_idx < 0 or not GameConstants.enabled_bgm_tracks[_current_idx]:
		_play_next_enabled()
		return

	_arr_rep += 1
	var entry: Array = ARRANGEMENT[_arr_pos]
	if _arr_rep < int(entry[1]):
		_play_current_section(true)
		return

	_arr_rep = 0
	_arr_pos += 1
	if _arr_pos >= ARRANGEMENT.size():
		_play_next_enabled()
		return
	_play_current_section(true)


func _find_next_track_missing_intro() -> int:
	for i in range(TRACKS.size()):
		if not _section_cache.has(i) or not (_section_cache[i] as Dictionary).has("intro"):
			return i
	return -1


func _find_first_enabled_track() -> int:
	for i in range(TRACKS.size()):
		if GameConstants.enabled_bgm_tracks[i]:
			return i
	return -1


func _is_track_fully_cached(track_idx: int) -> bool:
	if not _section_cache.has(track_idx):
		return false
	var cache: Dictionary = _section_cache[track_idx]
	for key in SECTION_KEYS:
		if not cache.has(key):
			return false
	return true


func _play_next_enabled() -> void:
	var total: int = TRACKS.size()
	for step in range(1, total + 1):
		var cand: int = (_current_idx + step + total) % total
		if GameConstants.enabled_bgm_tracks[cand]:
			_play_track(cand)
			return
	_stop_all()
	_current_idx = -1


func _play_track(idx: int) -> void:
	if idx < 0 or idx >= TRACKS.size():
		return
	_current_idx = idx
	_arr_pos = 0
	_arr_rep = 0
	_synth_job = {}
	if not _section_cache.has(idx):
		_section_cache[idx] = {}
	_play_current_section(false)


func _play_current_section(swap_slot: bool) -> void:
	var section_name: String = String(ARRANGEMENT[_arr_pos][0])
	var cache: Dictionary = _section_cache[_current_idx]
	if not cache.has(section_name):
		_stop_all()
		_queued_advance = false
		_start_synth_job(_current_idx, section_name)
		return

	if swap_slot:
		_active_slot = 1 - _active_slot
	else:
		_stop_all()

	var stems: Array = cache[section_name]
	var bank: Array = _stem_players[_active_slot]
	for stem_i in range(NUM_STEMS):
		var p: AudioStreamPlayer = bank[stem_i] as AudioStreamPlayer
		p.stream = stems[stem_i] as AudioStreamWAV
		p.volume_db = _stem_dbs[stem_i]
	# Start all 5 synced stems back-to-back so they remain sample-locked in phase.
	for stem_i in range(NUM_STEMS):
		(bank[stem_i] as AudioStreamPlayer).play()
	_queued_advance = false


func _semi_to_hz(root_hz: float, semitones: int) -> float:
	return root_hz * pow(2.0, float(semitones) / 12.0)


func _start_synth_job(track_idx: int, section: String) -> void:
	var cfg: Dictionary = TRACKS[track_idx]
	var bpm: float = float(cfg["bpm"])
	var step_sec: float = (60.0 / bpm) * 0.25 # 16th-note resolution
	var steps_per_bar: int = 16
	var num_bars: int = 4
	var total_steps: int = steps_per_bar * num_bars
	var total_samples: int = int(float(total_steps) * step_sec * float(SAMPLE_RATE))

	var roots: Array = cfg["roots_verse"]
	var mel_pat: Array = cfg["mel_a"]
	var use_lead: bool = true
	var use_octave_lead: bool = false
	var use_bass: bool = true
	var use_drums: bool = true
	var use_hats: bool = true
	var use_pad: bool = false
	var section_gain: float = 1.0

	match section:
		"intro":
			roots = cfg["roots_verse"]
			mel_pat = cfg["mel_a"]
			use_lead = false
			use_drums = false
			use_hats = true
			use_pad = true
			section_gain = 0.78
		"verse_a":
			roots = cfg["roots_verse"]
			mel_pat = cfg["mel_a"]
			use_pad = false
			section_gain = 0.90
		"verse_b":
			roots = cfg["roots_verse"]
			mel_pat = cfg["mel_b"]
			use_pad = true
			section_gain = 0.96
		"chorus":
			roots = cfg["roots_chorus"]
			mel_pat = cfg["mel_c"]
			use_octave_lead = true
			use_pad = true
			section_gain = 1.08
		"breakdown":
			roots = cfg["roots_chorus"]
			mel_pat = cfg["mel_br"]
			use_bass = false
			use_drums = false
			use_hats = false
			use_pad = true
			section_gain = 0.74
		"bridge":
			roots = cfg["roots_bridge"]
			mel_pat = cfg["mel_br"]
			use_pad = true
			section_gain = 0.95
		"final_chorus":
			roots = cfg["roots_chorus"]
			mel_pat = cfg["mel_c"]
			use_octave_lead = true
			use_pad = true
			section_gain = 1.15
		"outro":
			roots = cfg["roots_verse"]
			mel_pat = cfg["mel_a"]
			use_lead = false
			use_drums = false
			use_hats = false
			use_pad = true
			section_gain = 0.72

	var d0 := PackedByteArray()
	var d1 := PackedByteArray()
	var d2 := PackedByteArray()
	var d3 := PackedByteArray()
	var d4 := PackedByteArray()
	d0.resize(total_samples * 2)
	d1.resize(total_samples * 2)
	d2.resize(total_samples * 2)
	d3.resize(total_samples * 2)
	d4.resize(total_samples * 2)

	_synth_job = {
		"track_idx": track_idx,
		"section": section,
		"cfg": cfg,
		"step_sec": step_sec,
		"steps_per_bar": steps_per_bar,
		"total_steps": total_steps,
		"total_samples": total_samples,
		"roots": roots,
		"mel_pat": mel_pat,
		"use_lead": use_lead,
		"use_octave_lead": use_octave_lead,
		"use_bass": use_bass,
		"use_drums": use_drums,
		"use_hats": use_hats,
		"use_pad": use_pad,
		"section_gain": section_gain,
		"d0": d0,
		"d1": d1,
		"d2": d2,
		"d3": d3,
		"d4": d4,
		"cursor": 0,
		"phase_mel": 0.0,
		"phase_mel2": 0.0,
		"phase_bass": 0.0,
		"phase_arp": 0.0,
		"phase_f_arp": 0.0,
		"phase_max_arp": 0.0,
		"phase_stab": 0.0,
		"phase_pad1": 0.0,
		"phase_pad2": 0.0,
		"lp_state": 0.0,
	}


func _pump_synth_job(track_idx: int, budget_usec: int, force_section: String = "") -> void:
	if not _section_cache.has(track_idx):
		_section_cache[track_idx] = {}
	var cache: Dictionary = _section_cache[track_idx]

	if _synth_job.is_empty():
		if force_section != "" and not cache.has(force_section):
			_start_synth_job(track_idx, force_section)
		else:
			var cur_section: String = String(ARRANGEMENT[_arr_pos][0])
			if not cache.has(cur_section):
				_start_synth_job(track_idx, cur_section)
			else:
				for key in SECTION_KEYS:
					if not cache.has(key):
						_start_synth_job(track_idx, key)
						break
		if _synth_job.is_empty():
			return

	var job: Dictionary = _synth_job
	var cfg: Dictionary = job["cfg"]
	var wave_kind: String = String(cfg["wave"])
	var vol: float = float(cfg["volume"])
	var chord_tones: Array = cfg["chord_tones"]
	var hat_pat: Array = cfg["hat_pat"]
	var kick_pat: Array = cfg["kick_pat"]
	var snare_pat: Array = cfg["snare_pat"]

	var section: String = String(job["section"])
	var step_sec: float = float(job["step_sec"])
	var steps_per_bar: int = int(job["steps_per_bar"])
	var total_steps: int = int(job["total_steps"])
	var total_samples: int = int(job["total_samples"])
	var roots: Array = job["roots"]
	var mel_pat: Array = job["mel_pat"]
	var use_lead: bool = bool(job["use_lead"])
	var use_octave_lead: bool = bool(job["use_octave_lead"])
	var use_bass: bool = bool(job["use_bass"])
	var use_drums: bool = bool(job["use_drums"])
	var use_hats: bool = bool(job["use_hats"])
	var use_pad: bool = bool(job["use_pad"])
	var section_gain: float = float(job["section_gain"])

	var d0: PackedByteArray = job["d0"]
	var d1: PackedByteArray = job["d1"]
	var d2: PackedByteArray = job["d2"]
	var d3: PackedByteArray = job["d3"]
	var d4: PackedByteArray = job["d4"]
	var s: int = int(job["cursor"])
	var phase_mel: float = float(job["phase_mel"])
	var phase_mel2: float = float(job["phase_mel2"])
	var phase_bass: float = float(job["phase_bass"])
	var phase_arp: float = float(job["phase_arp"])
	var phase_f_arp: float = float(job["phase_f_arp"])
	var phase_max_arp: float = float(job["phase_max_arp"])
	var phase_stab: float = float(job["phase_stab"])
	var phase_pad1: float = float(job["phase_pad1"])
	var phase_pad2: float = float(job["phase_pad2"])
	var lp_state: float = float(job["lp_state"])

	var deadline: int = Time.get_ticks_usec() + budget_usec
	while s < total_samples:
		var t_sec: float = float(s) / float(SAMPLE_RATE)
		var step_f: float = t_sec / step_sec
		var step_i: int = mini(int(step_f), total_steps - 1)
		var step_local: float = step_f - float(step_i)
		var bar_i: int = int(floor(float(step_i) / float(steps_per_bar)))
		var bar_step: int = step_i % steps_per_bar
		var root_hz: float = float(roots[bar_i % roots.size()])

		var s0: float = 0.0 # BASE (0%+)
		var s1: float = 0.0 # PULSE (25%+)
		var s2: float = 0.0 # SPARK (50%+)
		var s3: float = 0.0 # FEVER (75%+)
		var s4: float = 0.0 # MAX (95%+ / 100%!)

		# --- BASE (0%+): sparse half-time feel so lower Fever genuinely feels slower! ---
		if use_pad:
			var third_hz: float = _semi_to_hz(root_hz * 2.0, int(chord_tones[1]))
			var fifth_hz: float = _semi_to_hz(root_hz * 2.0, int(chord_tones[2]))
			phase_pad1 += TAU * third_hz / float(SAMPLE_RATE)
			phase_pad2 += TAU * fifth_hz / float(SAMPLE_RATE)
			var bar_pos: float = float(bar_step) + step_local
			var pad_env: float = sin(clampf(bar_pos / float(steps_per_bar), 0.0, 1.0) * PI)
			s0 += (sin(phase_pad1) + sin(phase_pad2)) * 0.10 * pad_env

		if bar_step % 4 == 0:
			var arp_semi: int = int(chord_tones[(bar_step >> 2) % chord_tones.size()])
			var arp_hz: float = _semi_to_hz(root_hz * 2.0, arp_semi)
			phase_arp += TAU * arp_hz / float(SAMPLE_RATE)
			var env_a: float = minf(step_local * 12.0, 1.0) * exp(-step_local * 2.0)
			s0 += sin(phase_arp) * env_a * 0.22

		if use_bass and bar_step % 4 == 0:
			phase_bass += TAU * root_hz / float(SAMPLE_RATE)
			var env_b: float = minf(step_local * 14.0, 1.0) * exp(-step_local * 1.8)
			s0 += _osc(phase_bass, "tri") * env_b * 0.46

		var mel_semi: int = int(mel_pat[bar_step])
		if use_lead and mel_semi >= 0:
			var mel_hz: float = _semi_to_hz(root_hz * 2.0, mel_semi)
			phase_mel += TAU * mel_hz / float(SAMPLE_RATE)
			phase_mel2 += TAU * (mel_hz * 2.0) / float(SAMPLE_RATE)
			if (bar_step % 4) == 0:
				# 0%+ (BASE): calm, spacious quarter-note lead with longer sustain.
				var env_q: float = minf(step_local * 14.0, 1.0) * exp(-step_local * 1.15)
				s0 += _osc(phase_mel, wave_kind) * env_q * 0.34
				s3 += sin(phase_mel2) * env_q * 0.28
			elif (bar_step % 2) == 0:
				# 25%+ (PULSE): 8th-note melodic pickups wake up with the groove.
				var env_e: float = minf(step_local * 16.0, 1.0) * exp(-step_local * 2.0)
				s1 += _osc(phase_mel, wave_kind) * env_e * 0.28
				s3 += sin(phase_mel2) * env_e * 0.24
			else:
				# 50%+ (SPARK): crisp 16th-note passing runs kick in.
				var env_s: float = minf(step_local * 18.0, 1.0) * exp(-step_local * 2.8)
				s2 += _osc(phase_mel, wave_kind) * env_s * 0.26
				s3 += sin(phase_mel2) * env_s * 0.22

		lp_state += (s0 - lp_state) * 0.42
		s0 = lp_state

		if use_drums:
			# Half-time core groove: kick on beat 1 (step 0), soft snare on beat 3 (step 8).
			if bar_step == 0 and step_local < 0.85:
				var kf: float = lerpf(125.0, 44.0, minf(step_local * 2.2, 1.0))
				s0 += sin(TAU * kf * step_local * step_sec) * exp(-step_local * 7.5) * 0.36
			if bar_step == 8 and step_local < 0.70:
				var noise_s: float = _noise_rng.randf_range(-1.0, 1.0)
				s0 += (noise_s * 0.65 + sin(TAU * 185.0 * step_local * step_sec) * 0.35) * exp(-step_local * 11.0) * 0.24
		if use_hats and bar_step % 4 == 2 and step_local < 0.35:
			s0 += _noise_rng.randf_range(-1.0, 1.0) * exp(-step_local * 22.0) * 0.08

		if section != "outro":
			# Stem 1 (PULSE 25%+): normal-time groove — adds snare on 2&4, kick on 3, 8th hats.
			if use_drums:
				if (bar_step == 4 or bar_step == 12) and step_local < 0.65:
					var sn_n: float = _noise_rng.randf_range(-1.0, 1.0)
					s1 += (sn_n * 0.60 + sin(TAU * 195.0 * step_local * step_sec) * 0.40) * exp(-step_local * 12.0) * 0.22
				if bar_step == 8 and step_local < 0.75:
					var pkf: float = lerpf(118.0, 44.0, minf(step_local * 2.4, 1.0))
					s1 += sin(TAU * pkf * step_local * step_sec) * exp(-step_local * 8.0) * 0.26
			if bar_step % 2 == 0 and step_local < 0.30:
				var hat_gain: float = 0.16 if (bar_step % 4 == 2) else 0.09
				s1 += _noise_rng.randf_range(-1.0, 1.0) * exp(-step_local * 24.0) * hat_gain

			# Stem 2 (SPARK 50%+): rapid 16th-note shimmering counter-arp + bright 5th chord stab.
			var f_semi: int = int(chord_tones[bar_step % chord_tones.size()])
			var f_hz: float = _semi_to_hz(root_hz * 4.0, f_semi)
			phase_f_arp += TAU * f_hz / float(SAMPLE_RATE)
			var env_f: float = minf(step_local * 22.0, 1.0) * exp(-step_local * 5.8)
			s2 += _osc(phase_f_arp, "tri") * env_f * 0.25
			if bar_step % 4 == 0:
				var stab_hz: float = _semi_to_hz(root_hz * 2.0, int(chord_tones[2]))
				phase_stab += TAU * stab_hz / float(SAMPLE_RATE)
				s2 += _osc(phase_stab, "square") * exp(-step_local * 7.0) * 0.10

			# Stem 3 (FEVER 75%+): driving 4-on-the-floor kick boost + top bell sparkle.
			if bar_step % 4 == 0 and step_local < 0.60:
				var fkf: float = lerpf(135.0, 48.0, minf(step_local * 2.5, 1.0))
				s3 += sin(TAU * fkf * step_local * step_sec) * exp(-step_local * 8.0) * 0.26
			if bar_step == 0 or bar_step == 6 or bar_step == 12:
				s3 += sin(TAU * _semi_to_hz(root_hz * 8.0, int(chord_tones[0])) * t_sec) * exp(-step_local * 6.5) * 0.08

			# Stem 4 (MAX 95%+ / 100%!): frantic 32nd-note arp rush + 16th hi-hat frenzy + 8th kick drive!
			var sub32: int = 1 if step_local >= 0.5 else 0
			var sub32_local: float = (step_local - float(sub32) * 0.5) * 2.0
			var m_idx: int = (bar_step * 2 + sub32) % chord_tones.size()
			var m_hz: float = _semi_to_hz(root_hz * 8.0, int(chord_tones[m_idx]))
			phase_max_arp += TAU * m_hz / float(SAMPLE_RATE)
			s4 += _osc(phase_max_arp, "square") * minf(sub32_local * 24.0, 1.0) * exp(-sub32_local * 7.2) * 0.14
			# Breathless 16th-note shaker/hat frenzy.
			if step_local < 0.28:
				var mgain: float = 0.22 if (bar_step % 2 == 1) else 0.12
				s4 += _noise_rng.randf_range(-1.0, 1.0) * exp(-step_local * 26.0) * mgain
			# Double-time 8th-note kick rush on offbeats.
			if bar_step % 2 == 1 and step_local < 0.55:
				var mkf: float = lerpf(130.0, 46.0, minf(step_local * 2.8, 1.0))
				s4 += sin(TAU * mkf * step_local * step_sec) * exp(-step_local * 10.0) * 0.20

		var edge_fade: float = 1.0
		if section == "intro" and s < 128:
			edge_fade = float(s) / 128.0
		elif section == "outro" and bar_i >= 2:
			edge_fade = clampf(1.0 - float(step_i - 32) / 32.0, 0.15, 1.0)

		var g: float = vol * section_gain * edge_fade
		d0.encode_s16(s * 2, int(clampf(s0 * g, -0.95, 0.95) * 32767.0))
		d1.encode_s16(s * 2, int(clampf(s1 * g, -0.95, 0.95) * 32767.0))
		d2.encode_s16(s * 2, int(clampf(s2 * g, -0.95, 0.95) * 32767.0))
		d3.encode_s16(s * 2, int(clampf(s3 * g, -0.95, 0.95) * 32767.0))
		d4.encode_s16(s * 2, int(clampf(s4 * g, -0.95, 0.95) * 32767.0))
		s += 1

		if (s & 255) == 0 and Time.get_ticks_usec() >= deadline:
			break

	job["d0"] = d0
	job["d1"] = d1
	job["d2"] = d2
	job["d3"] = d3
	job["d4"] = d4
	job["cursor"] = s
	job["phase_mel"] = phase_mel
	job["phase_mel2"] = phase_mel2
	job["phase_bass"] = phase_bass
	job["phase_arp"] = phase_arp
	job["phase_f_arp"] = phase_f_arp
	job["phase_max_arp"] = phase_max_arp
	job["phase_stab"] = phase_stab
	job["phase_pad1"] = phase_pad1
	job["phase_pad2"] = phase_pad2
	job["lp_state"] = lp_state

	if s >= total_samples:
		var stems_arr: Array[AudioStreamWAV] = []
		for buf in [d0, d1, d2, d3, d4]:
			var wav := AudioStreamWAV.new()
			wav.format = AudioStreamWAV.FORMAT_16_BITS
			wav.mix_rate = SAMPLE_RATE
			wav.stereo = false
			wav.data = buf
			stems_arr.append(wav)

		var j_track: int = int(job["track_idx"])
		if not _section_cache.has(j_track):
			_section_cache[j_track] = {}
		_section_cache[j_track][section] = stems_arr
		_synth_job = {}


func _synth_title_ambient() -> AudioStreamWAV:
	# 16-second seamless ambient darkfield microscopy soundscape.
	var duration_sec: float = 16.0
	var total_samples: int = int(duration_sec * float(SAMPLE_RATE))
	var delay_len: int = int(0.68 * float(SAMPLE_RATE))
	var delay_buf := PackedFloat32Array()
	delay_buf.resize(delay_len)
	var d_idx: int = 0

	var drops: Array = [
		[0.8, 587.33], [2.9, 440.00], [4.7, 659.25], [6.4, 523.25],
		[8.6, 783.99], [10.8, 493.88], [12.5, 659.25], [14.3, 392.00],
	]

	var drone_rng := RandomNumberGenerator.new()
	drone_rng.seed = 777111
	var lp_air: float = 0.0
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	# Pre-warm the delay line with the last ~2.5s of pings so the reverb tail wraps seamlessly across t=0.
	var warm_samples: int = int(2.5 * float(SAMPLE_RATE))
	for ws in range(total_samples - warm_samples, total_samples):
		var wt: float = float(ws) / float(SAMPLE_RATE)
		var wping: float = 0.0
		for dr in drops:
			var wdt: float = wt - float(dr[0])
			if wdt < 0.0:
				wdt += duration_sec
			if wdt >= 0.0 and wdt < 2.8:
				var wf: float = float(dr[1])
				var wenv: float = minf(wdt * 45.0, 1.0) * exp(-wdt * 2.1)
				wping += (sin(TAU * wf * wdt) + sin(TAU * wf * 2.0 * wdt) * 0.22) * wenv * 0.20
		delay_buf[d_idx] = wping + delay_buf[d_idx] * 0.52
		d_idx = (d_idx + 1) % delay_len

	var mix := PackedFloat32Array()
	mix.resize(total_samples)
	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var lfo_a: float = 0.55 + 0.45 * sin(TAU * t / duration_sec)
		var lfo_b: float = 0.55 + 0.45 * cos(TAU * 2.0 * t / duration_sec)
		var drone: float = (
			sin(TAU * 110.0 * t) * 0.24 * lfo_a
			+ sin(TAU * 165.0 * t) * 0.14 * lfo_b
			+ sin(TAU * 220.0 * t) * 0.09 * (0.5 + 0.5 * sin(TAU * 3.0 * t / duration_sec))
		)
		lp_air += (drone_rng.randf_range(-1.0, 1.0) - lp_air) * 0.04
		var ping: float = 0.0
		for dr in drops:
			var dt: float = t - float(dr[0])
			if dt < 0.0:
				dt += duration_sec
			if dt >= 0.0 and dt < 2.8:
				var f: float = float(dr[1])
				var env: float = minf(dt * 45.0, 1.0) * exp(-dt * 2.1)
				ping += (sin(TAU * f * dt) + sin(TAU * f * 2.0 * dt) * 0.22) * env * 0.20
		var delayed: float = delay_buf[d_idx]
		delay_buf[d_idx] = ping + delayed * 0.52
		d_idx = (d_idx + 1) % delay_len
		mix[s] = (drone + lp_air * 0.09 + ping + delayed * 0.55) * 0.34

	# Tiny 128-sample equal-power crossfade across the seam so even filtered air noise has zero chirp.
	var cf: int = 128
	for k in range(cf):
		var u: float = float(k) / float(cf)
		var blended: float = lerpf(mix[total_samples - cf + k], mix[k], u)
		mix[k] = blended

	for s in range(total_samples):
		data.encode_s16(s * 2, int(clampf(mix[s], -0.95, 0.95) * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = data
	return wav


func _synth_clear_interstitial() -> AudioStreamWAV:
	# 8-second sparkling "so clean!" maj9 interstitial loop.
	var duration_sec: float = 8.0
	var total_samples: int = int(duration_sec * float(SAMPLE_RATE))
	var delay_len: int = int(0.32 * float(SAMPLE_RATE))
	var delay_buf := PackedFloat32Array()
	delay_buf.resize(delay_len)
	var d_idx: int = 0
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	var chimes: Array = [
		[0.0, 523.25], [0.5, 659.25], [1.0, 783.99], [1.5, 987.77],
		[2.0, 880.00], [2.75, 1046.50], [3.5, 783.99],
		[4.0, 587.33], [4.5, 739.99], [5.0, 880.00], [5.5, 1174.66],
		[6.0, 1046.50], [6.75, 987.77], [7.25, 783.99],
	]

	var phase_l: float = 0.0
	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var swell: float = 0.72 + 0.28 * sin(TAU * t / 4.0)
		var pad: float = 0.0
		if t < 4.0:
			pad = (sin(TAU * 174.61 * t) * 0.20 + sin(TAU * 220.00 * t) * 0.14 + sin(TAU * 261.63 * t) * 0.12 + sin(TAU * 329.63 * t) * 0.10) * swell
		else:
			pad = (sin(TAU * 130.81 * t) * 0.20 + sin(TAU * 196.00 * t) * 0.14 + sin(TAU * 246.94 * t) * 0.12 + sin(TAU * 293.66 * t) * 0.10) * swell
		var chime: float = 0.0
		for ch in chimes:
			var dt: float = t - float(ch[0])
			if dt < 0.0:
				dt += duration_sec
			if dt >= 0.0 and dt < 1.8:
				var f: float = float(ch[1])
				var env: float = minf(dt * 80.0, 1.0) * exp(-dt * 3.8)
				chime += (sin(TAU * f * dt) + sin(TAU * f * 2.0 * dt) * 0.18) * env * 0.22
		var delayed: float = delay_buf[d_idx]
		delay_buf[d_idx] = chime + delayed * 0.42
		d_idx = (d_idx + 1) % delay_len
		var v: float = clampf((pad * 0.48 + chime + delayed * 0.45) * 0.36, -0.95, 0.95)
		data.encode_s16(s * 2, int(v * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = data
	return wav


func _synth_game_over_interstitial() -> AudioStreamWAV:
	# 42-second evolving minor mirror of "So Clean":
	#   0-16s : sparse wistful Dm(add9) -> Am(add9) descending echo chimes (x2)
	#   16-24s: low cello/sub-bass enters + Bbmaj7 -> A7sus4/A7 tension + counter-chimes
	#   24-32s: original stepped glassy lament (F5 -> E5 -> D5 -> C5)
	#   32-38s: higher haunting extension (E5 -> G5 -> A5 -> G#5)
	#   38-42s: quiet echo rest before looping cleanly back to bar 1
	var duration_sec: float = 42.0
	var total_samples: int = int(duration_sec * float(SAMPLE_RATE))
	var delay_len: int = int(0.42 * float(SAMPLE_RATE))
	var delay_buf := PackedFloat32Array()
	delay_buf.resize(delay_len)
	var d_idx: int = 0
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	var chords: Array = [
		[146.83, 174.61, 220.00, 261.63], # 0-4s   Dm(add9)
		[110.00, 130.81, 164.81, 196.00], # 4-8s   Am(add9)
		[146.83, 174.61, 220.00, 261.63], # 8-12s  Dm(add9) (repeat)
		[110.00, 130.81, 164.81, 196.00], # 12-16s Am(add9) (repeat)
		[116.54, 146.83, 174.61, 220.00], # 16-20s Bbmaj7
		[110.00, 146.83, 164.81, 207.65], # 20-24s A7sus4 / A7
		[146.83, 174.61, 220.00, 261.63], # 24-28s Dm(add9)
		[110.00, 130.81, 164.81, 220.00], # 28-32s Am
		[164.81, 207.65, 246.94, 349.23], # 32-36s E7b9 (haunting extension)
		[110.00, 130.81, 164.81, 220.00], # 36-40s Am ghost resolve
		[110.00, 130.81, 164.81, 220.00], # 40-42s quiet echo tail rest
	]

	var chimes: Array = [
		# Phrase 1a (0-8s)
		[0.0, 587.33], [0.5, 523.25], [1.0, 440.00], [1.5, 349.23],
		[2.0, 329.63], [2.75, 293.66], [3.5, 349.23],
		[4.0, 493.88], [4.5, 440.00], [5.0, 392.00], [5.5, 329.63],
		[6.0, 261.63], [6.75, 246.94], [7.25, 220.00],
		# Phrase 1b (8-16s repeat)
		[8.0, 587.33], [8.5, 523.25], [9.0, 440.00], [9.5, 349.23],
		[10.0, 329.63], [10.75, 293.66], [11.5, 349.23],
		[12.0, 493.88], [12.5, 440.00], [13.0, 392.00], [13.5, 329.63],
		[14.0, 261.63], [14.75, 246.94], [15.25, 220.00],
		# Phrase 2 (16-24s)
		[16.0, 466.16], [16.5, 587.33], [17.0, 523.25], [17.5, 440.00],
		[18.0, 392.00], [18.75, 349.23], [19.5, 440.00],
		[20.0, 440.00], [20.5, 523.25], [21.0, 587.33], [21.5, 554.37],
		[22.0, 440.00], [22.75, 392.00], [23.5, 329.63],
		# Phrase 3 (24-32s)
		[24.0, 587.33], [24.5, 659.25], [25.0, 587.33], [25.5, 523.25],
		[26.0, 440.00], [26.75, 392.00], [27.5, 349.23],
		[28.0, 329.63], [28.75, 293.66], [29.5, 261.63], [30.5, 220.00],
		# Phrase 4 (32-38s): sparse haunting echo bells, then rest (38-42s)
		[32.5, 349.23], [34.5, 329.63], [36.5, 220.00],
	]

	# Stepped glassy lament locked cleanly to the 2.0s half-bar grid (+25% vibrato vs original).
	var lament: Array = [
		[24.0, 1.9, 698.46, 0.0075, 4.6], # F5
		[26.0, 1.9, 659.25, 0.0075, 4.6], # E5
		[28.0, 1.9, 587.33, 0.0075, 4.8], # D5
		[30.0, 1.9, 523.25, 0.0075, 4.8], # C5
		[32.0, 1.9, 659.25, 0.0075, 4.8], # E5
		[34.0, 1.9, 698.46, 0.0080, 4.9], # F5 (wistful breath)
		[36.0, 1.9, 659.25, 0.0075, 4.8], # E5
		[38.0, 2.2, 440.00, 0.0075, 4.6], # A4 (quiet melancholic home note)
	]

	var phase_l: float = 0.0
	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var bar_idx: int = mini(int(floor(t / 4.0)), chords.size() - 1)
		var ch_notes: Array = chords[bar_idx]
		var swell: float = 0.72 + 0.28 * sin(TAU * (t / 4.0))
		var rest_fade: float = 1.0
		if t > 38.0:
			rest_fade = clampf((41.2 - t) / 3.2, 0.0, 1.0)
		var pad: float = (
			sin(TAU * float(ch_notes[0]) * t) * 0.22
			+ sin(TAU * float(ch_notes[1]) * t) * 0.14
			+ sin(TAU * float(ch_notes[2]) * t) * 0.12
			+ sin(TAU * float(ch_notes[3]) * t) * 0.09
		) * swell * rest_fade

		# Phrase 2, 3, 4 (16-38s): warm low cello/sub-bass drone + slow heartbeat pulse.
		var bass: float = 0.0
		if t >= 16.0:
			var bass_fade: float = clampf((t - 16.0) / 2.0, 0.0, 1.0) * rest_fade
			var root_low: float = float(ch_notes[0]) * 0.5
			var beat_t: float = fmod(t, 2.0)
			var pulse: float = 0.75 + 0.25 * exp(-beat_t * 3.2)
			bass = sin(TAU * root_low * t) * 0.26 * bass_fade * pulse

		# Stepped glassy theremin with balanced variable vibrato.
		var lead: float = 0.0
		for lm in lament:
			var lt: float = t - float(lm[0])
			var ldur: float = float(lm[1])
			if lt >= 0.0 and lt < ldur:
				var u: float = lt / ldur
				var env_l: float = sin(u * PI)
				var lenv: float = env_l * 0.22
				var vib_depth: float = float(lm[3]) * env_l # vibrato fades naturally with amplitude!
				var lf: float = float(lm[2]) * (1.0 + sin(lt * TAU * float(lm[4])) * vib_depth)
				phase_l += TAU * lf / float(SAMPLE_RATE)
				lead += (sin(phase_l) + sin(phase_l * 2.0) * 0.14) * lenv

		var chime: float = 0.0
		for ch in chimes:
			var dt: float = t - float(ch[0])
			if dt < 0.0:
				dt += duration_sec
			if dt >= 0.0 and dt < 2.2:
				var f: float = float(ch[1])
				var env: float = minf(dt * 45.0, 1.0) * exp(-dt * 2.9)
				chime += (sin(TAU * f * dt) + sin(TAU * f * 1.5 * dt) * 0.12) * env * 0.20

		var delayed: float = delay_buf[d_idx]
		delay_buf[d_idx] = chime + lead * 0.30 + delayed * 0.48
		d_idx = (d_idx + 1) % delay_len

		var v: float = clampf((pad * 0.48 + bass + lead + chime + delayed * 0.48) * 0.34, -0.95, 0.95)
		data.encode_s16(s * 2, int(v * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = data
	return wav


func _osc(phase: float, kind: String) -> float:
	match kind:
		"square":
			return 0.62 if sin(phase) >= 0.0 else -0.62
		"saw":
			var p: float = fmod(phase / TAU, 1.0)
			return (p * 2.0 - 1.0) * 0.68
		"tri":
			var p: float = fmod(phase / TAU, 1.0)
			return (1.0 - 4.0 * absf(p - 0.5)) * 0.95
		_:
			return sin(phase)
