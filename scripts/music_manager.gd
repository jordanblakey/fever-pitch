extends Node

## Pre-rendered Ogg Vorbis BGM player with 20 full-length (~3:50 to 5:10) tracks
## routed to the "Music" audio bus.
##
## Features:
## - Zero runtime synthesis CPU or WebGL2 hitching.
## - On-demand loading of only the active track's 5 synced OGG stems.
## - Smooth phase-locked Fever crossfading (0% / 25% / 50% / 75% / 100%).
## - Looping Title ambient, Stage Clear, and Game Over interstitials.

const BUS_NAME: String = "Music"
const MUSIC_DIR: String = "res://assets/music"
const BASE_VOL_DB: float = -7.0
const FEVER_MUTED_DB: float = -48.0
const FEVER_MAX_DB: float = -6.5
const NUM_STEMS: int = 5
const STARTUP_PRELOAD_SEC: float = 0.20
const STARTUP_GRACE_SEC: float = 0.35
const TITLE_FADE_IN_DB: float = -36.0

signal track_changed(track_name: String)
signal playback_toggled(is_playing: bool)

const TRACKS: Array[Dictionary] = [
	{"name": "Bedside Boogie",  "slug": "bedside_boogie",  "desc": "Warm ward funk & bouncy pulse"},
	{"name": "Night Shift",     "slug": "night_shift",     "desc": "3 AM hum & steady bassline"},
	{"name": "Code Blue",       "slug": "code_blue",       "desc": "Urgent telemetry arpeggios"},
	{"name": "Petri Party",     "slug": "petri_party",     "desc": "Upbeat lab synthpop"},
	{"name": "Fever Dream",     "slug": "fever_dream",     "desc": "Hazy chimes into overdrive"},
	{"name": "Darkfield",       "slug": "darkfield",       "desc": "Deep-focus minor key"},
	{"name": "Cold Centrifuge", "slug": "cold_centrifuge", "desc": "High-RPM 16th-note spin"},
	{"name": "Pipette Noir",    "slug": "pipette_noir",    "desc": "Smoky detective organ"},
	{"name": "Agar Groove",     "slug": "agar_groove",     "desc": "Rubber-bass culture bounce"},
	{"name": "Gram Stain",      "slug": "gram_stain",      "desc": "Violet chiptune & sharp brass"},
	{"name": "Phase Contrast",  "slug": "phase_contrast",  "desc": "Dual-oscillator shimmer"},
	{"name": "Quorum Sensing",  "slug": "quorum_sensing",  "desc": "Swarming call-and-response"},
	{"name": "Autoclave",       "slug": "autoclave",       "desc": "Steaming industrial beats"},
	{"name": "Lysosome",        "slug": "lysosome",        "desc": "Punchy acid bassline"},
	{"name": "Cold Storage",    "slug": "cold_storage",    "desc": "Crystalline -80C FM bells"},
	{"name": "Titer Check",     "slug": "titer_check",     "desc": "Methodical lab-bench rhythm"},
	{"name": "Ribosome Rush",   "slug": "ribosome_rush",   "desc": "Rapid-fire chain arps"},
	{"name": "Biohazard Waltz", "slug": "biohazard_waltz", "desc": "3/4 hazmat carnival sway"},
	{"name": "Serum 9",         "slug": "serum_9",         "desc": "Neon late-game arcade drive"},
	{"name": "Slide Prep",      "slug": "slide_prep",      "desc": "Crisp morning warmup"},
]

var _stem_players: Array[AudioStreamPlayer] = []
var _stem_dbs: Array[float] = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]

var _current_idx: int = -1
var _fever_level: float = 0.0
var _in_title_mode: bool = false
var _in_clear_mode: bool = false
var _in_gameover_mode: bool = false
var _paused: bool = false
var _playing_gameplay: bool = false

var _title_stream: AudioStream
var _clear_stream: AudioStream
var _gameover_stream: AudioStream
var _startup_elapsed: float = 0.0
var _pending_title_play: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_music_bus()
	for i in range(NUM_STEMS):
		var p := AudioStreamPlayer.new()
		p.bus = BUS_NAME
		p.volume_db = BASE_VOL_DB if i == 0 else FEVER_MUTED_DB
		if i == 0:
			p.finished.connect(_on_base_finished)
		add_child(p)
		_stem_players.append(p)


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
	if _in_title_mode and (_stem_players[0].playing or _pending_title_play):
		return
	_in_title_mode = true
	_in_clear_mode = false
	_in_gameover_mode = false
	_playing_gameplay = false
	_fever_level = 0.0
	_stop_all()
	if DisplayServer.get_name() == "headless":
		_pending_title_play = false
		return
	if _startup_elapsed < STARTUP_GRACE_SEC:
		_pending_title_play = true
		_stem_dbs = [TITLE_FADE_IN_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
		return
	_start_title_stream()


func _start_title_stream() -> void:
	_pending_title_play = false
	if _title_stream == null:
		_title_stream = _load_ogg("%s/00_title_ambient.ogg" % MUSIC_DIR, true)
	if _title_stream != null:
		_stem_dbs = [TITLE_FADE_IN_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
		_stem_players[0].stream = _title_stream
		_stem_players[0].volume_db = TITLE_FADE_IN_DB
		_stem_players[0].play()


func play_stage_clear_interstitial() -> void:
	if _in_clear_mode and _stem_players[0].playing:
		return
	var was_paused: bool = _paused
	_in_title_mode = false
	_in_clear_mode = true
	_in_gameover_mode = false
	_playing_gameplay = false
	_pending_title_play = false
	_fever_level = 0.0
	_stem_dbs = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	_stop_all()
	_paused = was_paused
	if was_paused or DisplayServer.get_name() == "headless":
		return
	if _clear_stream == null:
		_clear_stream = _load_ogg("%s/00_clear_interstitial.ogg" % MUSIC_DIR, true)
	if _clear_stream != null:
		_stem_players[0].stream = _clear_stream
		_stem_players[0].volume_db = BASE_VOL_DB
		_stem_players[0].play()


func play_game_over_interstitial() -> void:
	if _in_gameover_mode and _stem_players[0].playing:
		return
	var was_paused: bool = _paused
	_in_title_mode = false
	_in_clear_mode = false
	_in_gameover_mode = true
	_playing_gameplay = false
	_pending_title_play = false
	_fever_level = 0.0
	_stem_dbs = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	_stop_all()
	_paused = was_paused
	if was_paused or DisplayServer.get_name() == "headless":
		return
	if _gameover_stream == null:
		_gameover_stream = _load_ogg("%s/00_game_over_interstitial.ogg" % MUSIC_DIR, true)
	if _gameover_stream != null:
		_stem_players[0].stream = _gameover_stream
		_stem_players[0].volume_db = BASE_VOL_DB
		_stem_players[0].play()


func play_gameplay_music() -> void:
	var was_special: bool = _in_title_mode or _in_clear_mode or _in_gameover_mode
	_in_title_mode = false
	_in_clear_mode = false
	_in_gameover_mode = false
	_playing_gameplay = true
	_pending_title_play = false
	if _paused or DisplayServer.get_name() == "headless":
		return
	if _current_idx >= 0 and _current_idx < GameConstants.enabled_bgm_tracks.size() and GameConstants.enabled_bgm_tracks[_current_idx]:
		if not was_special and _stem_players[0].playing:
			return
	if _current_idx < 0 or was_special:
		_play_random_enabled()
	else:
		_play_next_enabled()


func get_current_track_name() -> String:
	if _current_idx >= 0 and _current_idx < TRACKS.size():
		return String(TRACKS[_current_idx]["name"])
	return ""


func is_music_paused() -> bool:
	return _paused


func toggle_playback() -> void:
	if _stem_players.is_empty():
		return
	_paused = not _paused
	for p in _stem_players:
		p.stream_paused = _paused
	playback_toggled.emit(not _paused)


func skip_track() -> void:
	if _playing_gameplay:
		_play_next_enabled()


func play_track(track_idx: int) -> void:
	if track_idx < 0 or track_idx >= TRACKS.size():
		return
	_in_title_mode = false
	_in_clear_mode = false
	_in_gameover_mode = false
	_playing_gameplay = true
	_play_track(track_idx)


func prev_track() -> void:
	if not _playing_gameplay:
		return
	if not _stem_players.is_empty() and _current_idx >= 0:
		var pos: float = _stem_players[0].get_playback_position()
		if pos > 2.0:
			for p in _stem_players:
				if p.stream != null:
					p.play(0.0)
					if _paused:
						p.stream_paused = true
			return
	_play_prev_enabled()


func on_track_toggled(track_idx: int, enabled: bool) -> void:
	if track_idx < 0 or track_idx >= TRACKS.size():
		return
	GameConstants.enabled_bgm_tracks[track_idx] = enabled
	GameConstants.save_settings()
	if not enabled and _current_idx == track_idx and _playing_gameplay:
		_play_next_enabled()
	elif enabled and _playing_gameplay and not _stem_players[0].playing:
		_play_track(track_idx)


func set_all_tracks_enabled(enabled: bool) -> void:
	for i in range(GameConstants.enabled_bgm_tracks.size()):
		GameConstants.enabled_bgm_tracks[i] = enabled
	GameConstants.save_settings()
	if not enabled and _playing_gameplay:
		_play_next_enabled()
	elif enabled and _playing_gameplay and not _stem_players[0].playing:
		_play_next_enabled()


func _process(delta: float) -> void:
	if _startup_elapsed < STARTUP_GRACE_SEC:
		# Cap per-frame step so a cold-boot shader-compile hitch cannot skip the warmup window.
		_startup_elapsed += minf(delta, 0.05)
		if _pending_title_play and DisplayServer.get_name() != "headless":
			if _startup_elapsed >= STARTUP_PRELOAD_SEC and _title_stream == null:
				_title_stream = _load_ogg("%s/00_title_ambient.ogg" % MUSIC_DIR, true)
			if _startup_elapsed >= STARTUP_GRACE_SEC and _in_title_mode:
				_start_title_stream()

	if _stem_players.is_empty():
		return
	var targets: Array[float] = [BASE_VOL_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB, FEVER_MUTED_DB]
	if _playing_gameplay:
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
		_stem_players[stem_i].volume_db = _stem_dbs[stem_i]


func _on_base_finished() -> void:
	if _playing_gameplay:
		_play_next_enabled()


func _stop_all() -> void:
	_paused = false
	for p in _stem_players:
		p.stream_paused = false
		p.stop()


func _find_first_enabled_track() -> int:
	for i in range(TRACKS.size()):
		if i < GameConstants.enabled_bgm_tracks.size() and GameConstants.enabled_bgm_tracks[i]:
			return i
	return -1


func _play_random_enabled() -> void:
	var enabled: Array[int] = []
	for i in range(TRACKS.size()):
		if i < GameConstants.enabled_bgm_tracks.size() and GameConstants.enabled_bgm_tracks[i]:
			enabled.append(i)
	if enabled.is_empty():
		_stop_all()
		return
	if enabled.size() > 1 and enabled.has(_current_idx):
		enabled.erase(_current_idx)
	_play_track(enabled[randi() % enabled.size()])


func _play_next_enabled() -> void:
	var total: int = TRACKS.size()
	var start: int = (_current_idx + 1) % total
	for offset in range(total):
		var idx: int = (start + offset) % total
		if idx < GameConstants.enabled_bgm_tracks.size() and GameConstants.enabled_bgm_tracks[idx]:
			_play_track(idx)
			return
	_stop_all()


func _play_prev_enabled() -> void:
	var total: int = TRACKS.size()
	var base: int = _current_idx if _current_idx >= 0 else 0
	for offset in range(1, total + 1):
		var idx: int = (base - offset + total) % total
		if idx < GameConstants.enabled_bgm_tracks.size() and GameConstants.enabled_bgm_tracks[idx]:
			_play_track(idx)
			return
	_stop_all()


func _play_track(idx: int) -> void:
	if idx < 0 or idx >= TRACKS.size():
		return
	_current_idx = idx
	_stop_all()
	track_changed.emit(String(TRACKS[idx]["name"]))
	playback_toggled.emit(true)
	if DisplayServer.get_name() == "headless":
		return
	var slug: String = String(TRACKS[idx]["slug"])
	for stem_i in range(NUM_STEMS):
		var path := "%s/%02d_%s_stem_%d.ogg" % [MUSIC_DIR, idx + 1, slug, stem_i]
		var stream: AudioStream = _load_ogg(path, false)
		_stem_players[stem_i].stream = stream
		_stem_players[stem_i].volume_db = _stem_dbs[stem_i]
	for stem_i in range(NUM_STEMS):
		if _stem_players[stem_i].stream != null:
			_stem_players[stem_i].play()


func _load_ogg(path: String, should_loop: bool) -> AudioStream:
	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = should_loop
	return stream
