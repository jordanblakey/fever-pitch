extends Control

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const FADE_IN_TIME: float = 0.35
const HOLD_TIME: float = 1.45
const FADE_OUT_TIME: float = 0.35

@onready var content: VBoxContainer = $Center/Content
@onready var emblem: Control = $Center/Content/Emblem

var elapsed: float = 0.0
var leaving: bool = false


func _ready() -> void:
	content.modulate.a = 0.0
	emblem.draw.connect(_draw_emblem)


func _process(delta: float) -> void:
	elapsed += delta
	emblem.queue_redraw()

	if leaving:
		return

	if elapsed < FADE_IN_TIME:
		content.modulate.a = clampf(elapsed / FADE_IN_TIME, 0.0, 1.0)
	elif elapsed < FADE_IN_TIME + HOLD_TIME:
		content.modulate.a = 1.0
	elif elapsed < FADE_IN_TIME + HOLD_TIME + FADE_OUT_TIME:
		var t: float = (elapsed - FADE_IN_TIME - HOLD_TIME) / FADE_OUT_TIME
		content.modulate.a = clampf(1.0 - t, 0.0, 1.0)
	else:
		_go_to_main()


func _unhandled_input(event: InputEvent) -> void:
	if leaving:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_go_to_main()
	elif event is InputEventMouseButton and event.pressed:
		_go_to_main()


func _go_to_main() -> void:
	if leaving:
		return
	leaving = true
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _draw_emblem() -> void:
	var center: Vector2 = emblem.size * 0.5
	var pulse: float = 0.92 + 0.08 * sin(elapsed * 5.0)
	var bob: float = sin(elapsed * 3.2) * 4.0
	var c: Vector2 = center + Vector2(0.0, bob)

	# Warm pulsing aura behind the capsule.
	emblem.draw_circle(c, 58.0 * pulse, Color(0.98, 0.30, 0.42, 0.14))
	emblem.draw_circle(c, 42.0 * pulse, Color(1.0, 0.78, 0.20, 0.12))

	# Horizontal angled hero capsule (Coral + Mint Cyan).
	var offset: Vector2 = Vector2(28.0, -8.0)
	var p0: Vector2 = c - offset
	var p1: Vector2 = c + offset
	var r: float = 24.0

	var red: Color = GameConstants.COLORS[0]
	var red_dark: Color = GameConstants.COLORS_DARK[0]
	var red_light: Color = GameConstants.COLORS_LIGHT[0]
	var cyan: Color = GameConstants.COLORS[2]
	var cyan_dark: Color = GameConstants.COLORS_DARK[2]
	var cyan_light: Color = GameConstants.COLORS_LIGHT[2]

	# Capsule shadow border.
	emblem.draw_line(p0, p1, Color(0.04, 0.03, 0.09, 0.7), r * 2.22, true)
	# Bridge halves.
	emblem.draw_line(p0, c, red, r * 1.9, true)
	emblem.draw_line(c, p1, cyan, r * 1.9, true)

	# End caps.
	emblem.draw_circle(p0, r, red_dark)
	emblem.draw_circle(p0 + Vector2(0.0, -2.0), r * 0.86, red)
	emblem.draw_circle(p0 + Vector2(-7.0, -8.0), 6.0, Color(red_light.r, red_light.g, red_light.b, 0.75))

	emblem.draw_circle(p1, r, cyan_dark)
	emblem.draw_circle(p1 + Vector2(0.0, -2.0), r * 0.86, cyan)
	emblem.draw_circle(p1 + Vector2(-6.0, -8.0), 6.0, Color(cyan_light.r, cyan_light.g, cyan_light.b, 0.75))

	# Center seam.
	var dir: Vector2 = (p1 - p0).normalized()
	var perp: Vector2 = Vector2(-dir.y, dir.x) * (r * 0.82)
	emblem.draw_line(c - perp, c + perp, Color(0.08, 0.06, 0.14, 0.5), 3.0)
