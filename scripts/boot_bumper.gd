extends Control
## Studio boot bumper for Fever Pitch.
## Plays the muted Ogg Theora visual bumper while spawning the uncut harmonic-series
## WAV onto a persistent AudioStreamPlayer on `root`, so the audio rings out smoothly
## across the transition into the Splash / Title screen.

const NEXT_SCENE_PATH: String = "res://scenes/splash.tscn"
const BUMPER_VIDEO_PATH: String = "res://assets/bumper/jordanblakey_games_bumper.ogv"
const BUMPER_AUDIO_PATH: String = "res://assets/bumper/jordanblakey_games_bumper.wav"
const SKIP_GUARD_SEC: float = 0.25
const MAX_DURATION_SEC: float = 6.6

@onready var _video: VideoStreamPlayer = $VideoPlayer

var _elapsed: float = 0.0
var _transitioned: bool = false


func _ready() -> void:
	# Apply saved fullscreen preference (or fullscreen default on fresh install) from frame 1.
	GameConstants.load_save()
	# Start the persistent WAV on root so it continues ringing out after this scene unloads.
	_start_persistent_audio()

	if ResourceLoader.exists(BUMPER_VIDEO_PATH):
		var stream: VideoStream = load(BUMPER_VIDEO_PATH)
		if stream != null:
			_video.stream = stream
			_video.volume_db = -80.0
			_video.finished.connect(_go_to_next)
			_video.play()
			return

	# Fallback if video resource is unavailable.
	_go_to_next()


func _start_persistent_audio() -> void:
	var tree_root: Window = get_tree().root
	if tree_root.has_node("BumperAudioPlayer"):
		return
	if not ResourceLoader.exists(BUMPER_AUDIO_PATH):
		return
	var audio_stream: AudioStream = load(BUMPER_AUDIO_PATH)
	if audio_stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.name = "BumperAudioPlayer"
	player.stream = audio_stream
	player.volume_db = 0.0
	player.autoplay = true
	player.finished.connect(player.queue_free)
	tree_root.add_child.call_deferred(player)


func _process(delta: float) -> void:
	if _transitioned:
		return
	# Advance strictly via delta so WebGL / decoder hiccups can never stall boot.
	_elapsed += delta
	if _elapsed >= MAX_DURATION_SEC:
		_go_to_next()


func _input(event: InputEvent) -> void:
	if _transitioned or _elapsed < SKIP_GUARD_SEC:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_go_to_next(true)
	elif event is InputEventMouseButton and event.pressed:
		_go_to_next(true)
	elif event is InputEventJoypadButton and event.pressed:
		_go_to_next(true)


func _go_to_next(skipped: bool = false) -> void:
	if _transitioned:
		return
	_transitioned = true
	if skipped:
		_fade_out_bumper_audio()
	if _video != null and _video.is_playing():
		_video.stop()
	get_tree().change_scene_to_file(NEXT_SCENE_PATH)


func _fade_out_bumper_audio() -> void:
	var player: Node = get_tree().root.get_node_or_null("BumperAudioPlayer")
	if player is AudioStreamPlayer:
		var ap := player as AudioStreamPlayer
		var tw: Tween = ap.create_tween()
		tw.tween_property(ap, "volume_db", -50.0, 0.32)
		tw.tween_callback(ap.queue_free)
