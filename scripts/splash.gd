extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const FADE_IN_TIME: float = 0.35

@onready var content: VBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/Emblem
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var new_game_btn: Button = $Center/Content/MenuButtons/NewGameButton
@onready var continue_btn: Button = $Center/Content/MenuButtons/ContinueButton
@onready var exit_btn: Button = $Center/Content/MenuButtons/ExitButton

var elapsed: float = 0.0
var spin_angle: float = -0.28
var save_level: int = 1


func _ready() -> void:
	content.modulate.a = 1.0
	fade_overlay.modulate.a = 1.0
	fade_overlay.visible = true
	emblem.draw.connect(_draw_emblem)

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

	if GameConstants.has_save():
		var data: Dictionary = GameConstants.load_save()
		save_level = int(data["level"])
		continue_btn.disabled = false
		continue_btn.text = "Continue: Level %d" % save_level
		continue_btn.grab_focus()
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue"
		new_game_btn.grab_focus()
	MenuSfx.hook_buttons(self)
	MusicManager.play_title_theme()


func _process(delta: float) -> void:
	elapsed += delta
	# Slowly spin end-over-end while bobbing.
	spin_angle += delta * 0.55
	emblem.queue_redraw()

	if elapsed < FADE_IN_TIME:
		fade_overlay.modulate.a = clampf(1.0 - elapsed / FADE_IN_TIME, 0.0, 1.0)
	else:
		fade_overlay.modulate.a = 0.0
		fade_overlay.visible = false


func _on_new_game_pressed() -> void:
	GameConstants.pending_start_level = 1
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_continue_pressed() -> void:
	GameConstants.pending_start_level = save_level
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _draw_emblem() -> void:
	var center: Vector2 = emblem.size * 0.5
	var pulse: float = 0.92 + 0.08 * sin(elapsed * 3.33)
	var bob: float = sin(elapsed * 3.2) * 4.0
	var c: Vector2 = center + Vector2(0.0, bob)

	# Warm pulsing aura behind the capsule (sized comfortably beyond the capsule ends).
	emblem.draw_circle(c, 70.0 * pulse, Color(0.98, 0.30, 0.42, 0.14))
	emblem.draw_circle(c, 54.0 * pulse, Color(1.0, 0.78, 0.20, 0.12))

	# Hero capsule slowly tumbling end-over-end (shared seamless style).
	var offset := Vector2(cos(spin_angle), sin(spin_angle)) * 29.0
	var p0: Vector2 = c - offset
	var p1: Vector2 = c + offset
	GameConstants.draw_capsule(emblem, p0, p1, 0, 2, 24.0, 1.0)
