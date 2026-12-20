class_name NextPreview
extends Control

var color_a: int = 0
var color_b: int = 1
var color_c: int = 2
var is_antibody: bool = false
var _time: float = 0.0


func set_capsule(a: int, b: int, c: int = 0) -> void:
	var max_idx: int = GameConstants.COLORS.size() - 1
	color_a = clampi(a, 0, max_idx)
	color_b = clampi(b, 0, max_idx)
	color_c = clampi(c, 0, max_idx)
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
		var orb_r: float = 19.0
		draw_circle(center, orb_r * 1.28, Color(1.0, 0.92, 0.48, 0.25 + 0.25 * pulse))
		draw_circle(center, orb_r, gold)
		draw_circle(center, orb_r * 0.82, pearl)
		var stem_col := Color(0.95, 0.62, 0.08, 1.0)
		draw_line(center + Vector2(0.0, 8.0), center, stem_col, 2.8, true)
		draw_line(center, center + Vector2(-7.0, -7.0), stem_col, 2.8, true)
		draw_line(center, center + Vector2(7.0, -7.0), stem_col, 2.8, true)
		return

	if GameConstants.run_mode == GameConstants.RunMode.TRI_CAPSULES:
		var tri_r: float = 13.0
		var span: float = 28.0
		var p_a: Vector2 = center + Vector2(-span * 0.5, -span * 0.5)
		var p_corner: Vector2 = center + Vector2(-span * 0.5, span * 0.5)
		var p_b: Vector2 = center + Vector2(span * 0.5, span * 0.5)
		GameConstants.draw_tri_capsule(self, p_a, p_corner, p_b, color_a, color_b, color_c, tri_r, 1.0)
		return

	GameConstants.draw_capsule(self, p0, p1, color_a, color_b, radius, 1.0)


func _draw_half(pos: Vector2, color_idx: int, radius: float) -> void:
	draw_circle(pos, radius, GameConstants.COLORS_DARK[color_idx])
	draw_circle(pos + Vector2(0.0, -1.2), radius * 0.86, GameConstants.COLORS[color_idx])
	var light: Color = GameConstants.COLORS_LIGHT[color_idx]
	draw_circle(pos + Vector2(-radius * 0.28, -radius * 0.3), radius * 0.24, Color(light.r, light.g, light.b, 0.72))
