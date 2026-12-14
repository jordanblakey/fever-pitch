extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const FADE_IN_TIME: float = 0.35

@onready var content: VBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/Emblem
@onready var new_game_btn: Button = $Center/Content/MenuButtons/NewGameButton
@onready var continue_btn: Button = $Center/Content/MenuButtons/ContinueButton
@onready var exit_btn: Button = $Center/Content/MenuButtons/ExitButton

var elapsed: float = 0.0
var spin_angle: float = -0.28
var save_level: int = 1


func _ready() -> void:
	content.modulate.a = 0.0
	emblem.draw.connect(_draw_emblem)

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

	if GameConstants.has_save():
		var data: Dictionary = GameConstants.load_save()
		save_level = int(data["level"])
		continue_btn.disabled = false
		continue_btn.text = "Continue: Level %d" % save_level
	else:
		continue_btn.disabled = true
		continue_btn.text = "Continue"

	new_game_btn.grab_focus()
	MenuSfx.hook_buttons(self)


func _process(delta: float) -> void:
	elapsed += delta
	# Slowly spin end-over-end while bobbing.
	spin_angle += delta * 0.55
	emblem.queue_redraw()

	if elapsed < FADE_IN_TIME:
		content.modulate.a = clampf(elapsed / FADE_IN_TIME, 0.0, 1.0)
	else:
		content.modulate.a = 1.0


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
	var pulse: float = 0.92 + 0.08 * sin(elapsed * 5.0)
	var bob: float = sin(elapsed * 3.2) * 4.0
	var c: Vector2 = center + Vector2(0.0, bob)

	# Warm pulsing aura behind the capsule.
	emblem.draw_circle(c, 58.0 * pulse, Color(0.98, 0.30, 0.42, 0.14))
	emblem.draw_circle(c, 42.0 * pulse, Color(1.0, 0.78, 0.20, 0.12))

	# Hero capsule slowly tumbling end-over-end (Coral + Mint Cyan).
	var offset := Vector2(cos(spin_angle), sin(spin_angle)) * 29.0
	var p0: Vector2 = c - offset
	var p1: Vector2 = c + offset
	var r: float = 24.0

	var red: Color = GameConstants.COLORS[0]
	var red_dark: Color = GameConstants.COLORS_DARK[0]
	var red_light: Color = GameConstants.COLORS_LIGHT[0]
	var cyan: Color = GameConstants.COLORS[2]
	var cyan_dark: Color = GameConstants.COLORS_DARK[2]
	var cyan_light: Color = GameConstants.COLORS_LIGHT[2]

	# 1. Outer dark silhouette layer first (seamless, no overlapping rings inside).
	emblem.draw_line(p0, c, red_dark, r * 2.0, true)
	emblem.draw_circle(p0, r, red_dark)
	emblem.draw_line(c, p1, cyan_dark, r * 2.0, true)
	emblem.draw_circle(p1, r, cyan_dark)

	# 2. Inner glossy color layer on top.
	var inner_r: float = r * 0.84
	emblem.draw_line(p0, c, red, inner_r * 2.0, true)
	emblem.draw_circle(p0, inner_r, red)
	emblem.draw_line(c, p1, cyan, inner_r * 2.0, true)
	emblem.draw_circle(p1, inner_r, cyan)

	# 3. Single adaptive specular highlight ribbon along the light-facing edge.
	var axis: Vector2 = (p1 - p0).normalized()
	var perp := Vector2(-axis.y, axis.x)
	var light_dir := Vector2(-0.55, -0.835)
	if perp.dot(light_dir) < 0.0:
		perp = -perp
	var facing: float = clampf(perp.dot(light_dir), 0.15, 1.0)
	var spec_offset: Vector2 = perp * (inner_r * 0.50)
	var spec_a: Vector2 = p0 + axis * 4.0 + spec_offset
	var spec_b: Vector2 = p1 - axis * 4.0 + spec_offset
	var spec_col := Color(1.0, 1.0, 1.0, 0.42 * facing)
	emblem.draw_line(spec_a, spec_b, spec_col, 6.0, true)
	emblem.draw_circle(spec_a, 3.0, spec_col)
	emblem.draw_circle(spec_b, 3.0, spec_col)
