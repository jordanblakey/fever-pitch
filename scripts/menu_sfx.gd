extends Node

## Lightweight procedural UI/menu SFX autoload (zero external assets, Web-safe PCM WAV).

const SAMPLE_RATE: int = 22050
const BUS_NAME: String = "SFX"

var _player_pool: Array[AudioStreamPlayer] = []
var _pool_idx: int = 0
var _sfx_hover: AudioStreamWAV
var _sfx_confirm: AudioStreamWAV
var _sfx_back: AudioStreamWAV
var _ready_time_ms: int = 0
var _last_hover_ms: int = 0


func _ready() -> void:
	_ready_time_ms = Time.get_ticks_msec()
	_ensure_sfx_bus()

	_sfx_hover = _make_tone(660.0, 740.0, 0.038, 0.0055)
	_sfx_confirm = _make_chime(523.25, 783.99, 0.095, 0.10)
	_sfx_back = _make_tone(440.0, 293.66, 0.075, 0.085)

	# Small pool so rapid hover/click never cuts off the previous blip.
	for i in range(4):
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


func _play_stream(stream: AudioStreamWAV) -> void:
	if _player_pool.is_empty():
		return
	var p: AudioStreamPlayer = _player_pool[_pool_idx]
	_pool_idx = (_pool_idx + 1) % _player_pool.size()
	p.stream = stream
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
