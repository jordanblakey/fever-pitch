class_name NextPreview
extends Control

var color_a: int = 0
var color_b: int = 1
var is_antibody: bool = false
var _time: float = 0.0


func set_capsule(a: int, b: int) -> void:
	color_a = clampi(a, 0, 2)
	color_b = clampi(b, 0, 2)
	queue_redraw()


func set_antibody(enabled: bool) -> void:
	is_antibody = enabled
	queue_redraw()


func _process(delta: float) -> void:
	if is_antibody:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var offset_x: float = 20.0
	var p0: Vector2 = center + Vector2(-offset_x, 0.0)
	var p1: Vector2 = center + Vector2(offset_x, 0.0)
	var radius: float = 16.0

	if is_antibody:
		var pulse: float = 0.5 + 0.5 * sin(_time * 9.0)
		var gold := Color(1.0, 0.88, 0.36, 1.0)
		var pearl := Color(0.98, 0.99, 1.0, 1.0)
		draw_line(p0, p1, Color(1.0, 0.92, 0.48, 0.25 + 0.25 * pulse), radius * 2.5, true)
		draw_line(p0, p1, gold, radius * 2.0, true)
		draw_circle(p0, radius, gold)
		draw_circle(p1, radius, gold)
		draw_circle(p0, radius * 0.82, pearl)
		draw_circle(p1, radius * 0.82, pearl)
		var stem_col := Color(0.95, 0.62, 0.08, 1.0)
		draw_line(center + Vector2(0.0, 6.0), center, stem_col, 2.6, true)
		draw_line(center, center + Vector2(-5.5, -5.5), stem_col, 2.6, true)
		draw_line(center, center + Vector2(5.5, -5.5), stem_col, 2.6, true)
		return

	# Bridge
	draw_line(p0, center, GameConstants.COLORS[color_a], radius * 1.9, true)
	draw_line(center, p1, GameConstants.COLORS[color_b], radius * 1.9, true)
	draw_line(center + Vector2(0, -radius * 0.8), center + Vector2(0, radius * 0.8), Color(0.08, 0.06, 0.14, 0.45), 2.2)

	# Caps
	_draw_half(p0, color_a, radius)
	_draw_half(p1, color_b, radius)


func _draw_half(pos: Vector2, color_idx: int, radius: float) -> void:
	draw_circle(pos, radius, GameConstants.COLORS_DARK[color_idx])
	draw_circle(pos + Vector2(0.0, -1.2), radius * 0.86, GameConstants.COLORS[color_idx])
	var light: Color = GameConstants.COLORS_LIGHT[color_idx]
	draw_circle(pos + Vector2(-radius * 0.28, -radius * 0.3), radius * 0.24, Color(light.r, light.g, light.b, 0.72))
