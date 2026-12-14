class_name NextPreview
extends Control

var color_a: int = 0
var color_b: int = 1


func set_capsule(a: int, b: int) -> void:
	color_a = clampi(a, 0, 2)
	color_b = clampi(b, 0, 2)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var offset_x: float = 20.0
	var p0: Vector2 = center + Vector2(-offset_x, 0.0)
	var p1: Vector2 = center + Vector2(offset_x, 0.0)
	var radius: float = 16.0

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
