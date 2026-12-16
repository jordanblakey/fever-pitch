extends Node

## Lightweight procedural UI/menu SFX autoload (zero external assets, Web-safe PCM WAV).

const SAMPLE_RATE: int = 22050
const BUS_NAME: String = "SFX"

var _player_pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _sfx_hover: AudioStreamWAV
var _sfx_confirm: AudioStreamWAV
var _sfx_back: AudioStreamWAV
var _sfx_move: AudioStreamWAV
var _sfx_rotate: AudioStreamWAV
var _sfx_lock: AudioStreamWAV
var _sfx_hard_drop: AudioStreamWAV
var _sfx_match: AudioStreamWAV
var _sfx_virus_pop: AudioStreamWAV
var _sfx_bubble: AudioStreamWAV
var _sfx_antibody: AudioStreamWAV
var _sfx_eradicated: AudioStreamWAV
var _sfx_stage_clear: AudioStreamWAV
var _sfx_game_over: AudioStreamWAV
var _ready_time_ms: int = 0
var _last_hover_ms: int = 0


func _ready() -> void:
	_ready_time_ms = Time.get_ticks_msec()
	_ensure_sfx_bus()
	_ensure_gamepad_bindings()

	_sfx_hover = _make_tone(660.0, 740.0, 0.038, 0.0055)
	_sfx_confirm = _make_chime(523.25, 783.99, 0.095, 0.10)
	_sfx_back = _make_tone(440.0, 293.66, 0.075, 0.085)

	# Gameplay placeholder SFX (kept subtle and comfortable on the SFX bus).
	_sfx_move = _make_tone(320.0, 360.0, 0.025, 0.015)
	_sfx_rotate = _make_tone(390.0, 540.0, 0.04, 0.035)
	_sfx_lock = _make_tone(185.0, 92.0, 0.055, 0.06)
	_sfx_hard_drop = _make_tone(240.0, 72.0, 0.08, 0.08)
	_sfx_match = _make_chime(587.33, 880.0, 0.12, 0.019)
	_sfx_virus_pop = _make_chime(698.46, 1046.5, 0.09, 0.016)
	_sfx_bubble = _make_tone(340.0, 860.0, 0.036, 0.016)
	_sfx_antibody = _make_seq([587.33, 880.0, 1174.66], 0.065, 0.075)
	# Loud triumphant pop + bright fanfare burst when an entire strain leaves the Petri dish!
	_sfx_eradicated = _make_seq([440.0, 659.25, 880.0, 1318.5], 0.07, 0.14)
	_sfx_stage_clear = _make_clear_jingle(0.13)
	_sfx_game_over = _make_overflow_jingle(0.14)

	# Small pool so rapid hover/gameplay sounds never cut off the previous blip.
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = BUS_NAME
		add_child(p)
		_player_pool.append(p)


func _ensure_sfx_bus() -> void:
	var idx: int = AudioServer.get_bus_index(BUS_NAME)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(idx, BUS_NAME)
	AudioServer.set_bus_mute(idx, not GameConstants.sfx_enabled)


func _ensure_gamepad_bindings() -> void:
	var add_btn := func(action: String, btn_idx: JoyButton) -> void:
		if not InputMap.has_action(action):
			return
		var ev := InputEventJoypadButton.new()
		ev.button_index = btn_idx
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)

	var add_axis := func(action: String, axis_idx: JoyAxis, axis_val: float) -> void:
		if not InputMap.has_action(action):
			return
		var ev := InputEventJoypadMotion.new()
		ev.axis = axis_idx
		ev.axis_value = axis_val
		if not InputMap.action_has_event(action, ev):
			InputMap.action_add_event(action, ev)

	# Higher horizontal deadzone prevents accidental sideways nudges while pulling down to soft drop.
	InputMap.action_set_deadzone("move_left", 0.62)
	InputMap.action_set_deadzone("move_right", 0.62)
	InputMap.action_set_deadzone("soft_drop", 0.42)

	add_btn.call("move_left", JOY_BUTTON_DPAD_LEFT)
	add_axis.call("move_left", JOY_AXIS_LEFT_X, -1.0)
	add_btn.call("move_right", JOY_BUTTON_DPAD_RIGHT)
	add_axis.call("move_right", JOY_AXIS_LEFT_X, 1.0)
	add_btn.call("soft_drop", JOY_BUTTON_DPAD_DOWN)
	add_axis.call("soft_drop", JOY_AXIS_LEFT_Y, 1.0)
	add_btn.call("hard_drop", JOY_BUTTON_DPAD_UP)
	add_btn.call("hard_drop", JOY_BUTTON_Y)
	add_btn.call("rotate_cw", JOY_BUTTON_A)
	add_btn.call("rotate_cw", JOY_BUTTON_RIGHT_SHOULDER)
	add_btn.call("rotate_ccw", JOY_BUTTON_B)
	add_btn.call("rotate_ccw", JOY_BUTTON_X)
	add_btn.call("rotate_ccw", JOY_BUTTON_LEFT_SHOULDER)
	add_btn.call("pause", JOY_BUTTON_START)

	# Ensure UI focus navigation & selection work seamlessly on gamepads (desktop & Web).
	for ui_act in ["ui_up", "ui_down", "ui_left", "ui_right"]:
		if InputMap.has_action(ui_act):
			InputMap.action_set_deadzone(ui_act, 0.5)
	add_btn.call("ui_up", JOY_BUTTON_DPAD_UP)
	add_axis.call("ui_up", JOY_AXIS_LEFT_Y, -1.0)
	add_btn.call("ui_down", JOY_BUTTON_DPAD_DOWN)
	add_axis.call("ui_down", JOY_AXIS_LEFT_Y, 1.0)
	add_btn.call("ui_left", JOY_BUTTON_DPAD_LEFT)
	add_axis.call("ui_left", JOY_AXIS_LEFT_X, -1.0)
	add_btn.call("ui_right", JOY_BUTTON_DPAD_RIGHT)
	add_axis.call("ui_right", JOY_AXIS_LEFT_X, 1.0)
	add_btn.call("ui_accept", JOY_BUTTON_A)
	add_btn.call("ui_cancel", JOY_BUTTON_B)


func play_hover() -> void:
	if not GameConstants.sfx_enabled:
		return
	var now: int = Time.get_ticks_msec()
	# Skip initial grab_focus() sound on scene load and debounce rapid duplicates.
	if now - _ready_time_ms < 120 or now - _last_hover_ms < 45:
		return
	_last_hover_ms = now
	_play_stream(_sfx_hover)


func play_confirm() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_confirm)


func play_back() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_back)


func play_move() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_move)


func play_rotate() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_rotate)


func play_lock() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_lock)


func play_hard_drop() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_hard_drop)


func play_match(chain: int = 1) -> void:
	if not GameConstants.sfx_enabled:
		return
	var pitch: float = minf(1.65, 1.0 + float(maxi(0, chain - 1)) * 0.12)
	_play_stream(_sfx_match, pitch)


func play_virus_pop() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_virus_pop)


func play_bubble_pop(step: int = 0, is_virus: bool = false) -> void:
	if not GameConstants.sfx_enabled:
		return
	var pitch: float = minf(1.85, (1.12 if is_virus else 0.96) + float(step) * 0.09)
	_play_stream(_sfx_bubble, pitch)


func play_antibody_ready() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_antibody)


func play_strain_eradicated() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_eradicated)
	_play_stream(_sfx_bubble, 1.45)


func play_stage_clear() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_stage_clear)


func play_game_over() -> void:
	if not GameConstants.sfx_enabled:
		return
	_play_stream(_sfx_game_over)


func hook_buttons(root: Node) -> void:
	for child in root.get_children():
		if child is BaseButton:
			var btn: BaseButton = child
			if not btn.mouse_entered.is_connected(play_hover):
				btn.mouse_entered.connect(func() -> void:
					if not btn.disabled:
						play_hover()
				)
			if not btn.focus_entered.is_connected(play_hover):
				btn.focus_entered.connect(func() -> void:
					if not btn.disabled:
						play_hover()
				)
			var is_back: bool = "back" in btn.name.to_lower()
			var callback: Callable = play_back if is_back else play_confirm
			if btn is CheckButton:
				btn.toggled.connect(func(on: bool) -> void:
					if on:
						play_confirm()
					else:
						play_back()
				)
			else:
				if not btn.pressed.is_connected(callback):
					btn.pressed.connect(callback)
		if child.get_child_count() > 0:
			hook_buttons(child)


func _play_stream(stream: AudioStreamWAV, pitch_scale: float = 1.0) -> void:
	if _player_pool.is_empty():
		return
	var p: AudioStreamPlayer = _player_pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _player_pool.size()
	p.stream = stream
	p.pitch_scale = pitch_scale
	p.play()


func _make_tone(freq_start: float, freq_end: float, duration: float, volume: float) -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0

	for i in range(count):
		var t: float = float(i) / float(maxi(1, count - 1))
		var freq: float = lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		# Soft attack + exponential-ish decay envelope.
		var env: float = minf(1.0, t * 14.0) * pow(1.0 - t, 1.8)
		var sample: float = sin(phase) * env * volume
		var val: int = clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_chime(freq_a: float, freq_b: float, duration: float, volume: float) -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0

	for i in range(count):
		var t: float = float(i) / float(maxi(1, count - 1))
		var freq: float = freq_a if t < 0.42 else freq_b
		phase += TAU * freq / float(SAMPLE_RATE)
		var env: float = minf(1.0, t * 20.0) * pow(1.0 - t, 1.5)
		var sample: float = sin(phase) * env * volume
		var val: int = clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_clear_jingle(volume: float) -> AudioStreamWAV:
	# Joyful ~1.55s ascending fanfare mirroring the overflow sting!
	var notes: Array = [
		[0.00, 0.14, 523.25, 523.25],   # C5
		[0.14, 0.14, 659.25, 659.25],   # E5
		[0.28, 0.16, 783.99, 783.99],   # G5
		[0.46, 0.18, 880.00, 987.77],   # A5 -> B5 pickup
		[0.66, 0.88, 1046.50, 1046.50], # Soaring C6 triumph sustain!
	]
	var total_sec: float = 1.60
	var total_samples: int = int(total_sec * float(SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	var phase_a: float = 0.0
	var phase_h: float = 0.0
	var phase_b: float = 0.0

	for i in range(total_samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var sample: float = 0.0
		for n in notes:
			var start_t: float = float(n[0])
			var dur: float = float(n[1])
			if t >= start_t and t < start_t + dur:
				var u: float = (t - start_t) / dur
				var f: float = lerpf(float(n[2]), float(n[3]), u)
				if start_t >= 0.65:
					f *= 1.0 + sin(u * PI * 9.0) * 0.009 # bright celebratory vibrato
				phase_a += TAU * f / float(SAMPLE_RATE)
				phase_h += TAU * (f * 0.74915) / float(SAMPLE_RATE) # warm fifth below on sustain
				phase_b += TAU * (f * 0.5) / float(SAMPLE_RATE)
				var env: float = minf(1.0, u * 30.0) * pow(1.0 - u, 1.05)
				var bright: float = sin(phase_a) * 0.68 + sin(phase_a * 2.0) * 0.18
				var harm: float = sin(phase_h) * (0.28 if start_t >= 0.65 else 0.0)
				sample += (bright * 0.58 + harm + sin(phase_b) * 0.24) * env
		var val: int = clampi(int(sample * volume * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_overflow_jingle(volume: float) -> AudioStreamWAV:
	# Dramatic ~1.55s descending "Oh no!" overflow sting with a drooping final note.
	var notes: Array = [
		[0.00, 0.22, 587.33, 587.33], # D5
		[0.24, 0.22, 554.37, 554.37], # C#5
		[0.48, 0.24, 523.25, 523.25], # C5
		[0.74, 0.78, 440.00, 392.00], # A4 -> drooping down to G4!
	]
	var total_sec: float = 1.60
	var total_samples: int = int(total_sec * float(SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	var phase_a: float = 0.0
	var phase_b: float = 0.0
	var phase_sub: float = 0.0

	for i in range(total_samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var sample: float = 0.0
		for n in notes:
			var start_t: float = float(n[0])
			var dur: float = float(n[1])
			if t >= start_t and t < start_t + dur:
				var u: float = (t - start_t) / dur
				var f: float = lerpf(float(n[2]), float(n[3]), u * u)
				if start_t >= 0.7:
					f *= 1.0 + sin(u * PI * 7.0) * 0.012 # subtle despairing vibrato on final sigh
				phase_a += TAU * f / float(SAMPLE_RATE)
				phase_b += TAU * (f * 0.5) / float(SAMPLE_RATE)
				phase_sub += TAU * (f * 0.25) / float(SAMPLE_RATE)
				var env: float = minf(1.0, u * 28.0) * pow(1.0 - u, 1.15)
				var lead: float = sin(phase_a) * 0.65 + (0.28 if sin(phase_a) >= 0.0 else -0.28)
				sample += (lead * 0.55 + sin(phase_b) * 0.30 + sin(phase_sub) * 0.22) * env
		var val: int = clampi(int(sample * volume * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, val)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_seq(freqs: Array, note_duration: float, volume: float) -> AudioStreamWAV:
	var note_samples: int = int(SAMPLE_RATE * note_duration)
	var total_samples: int = note_samples * freqs.size()
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	var phase: float = 0.0

	for n in range(freqs.size()):
		var freq: float = float(freqs[n])
		for i in range(note_samples):
			var t: float = float(i) / float(maxi(1, note_samples - 1))
			phase += TAU * freq / float(SAMPLE_RATE)
			var env: float = minf(1.0, t * 18.0) * pow(1.0 - t, 1.4)
			var sample: float = sin(phase) * env * volume
			var idx: int = (n * note_samples + i) * 2
			data.encode_s16(idx, clampi(int(sample * 32767.0), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
