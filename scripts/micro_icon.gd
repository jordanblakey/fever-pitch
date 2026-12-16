class_name MicroIcon
extends Control

## Animated miniature illustration matching the active Lab Note strain (all 7 silhouettes).

var shape: int = 0
var variant: int = 0
var color_idx: int = 0
var _time: float = 0.0


func set_specimen(shape_idx: int, col_idx: int, variant_idx: int = 0) -> void:
	shape = clampi(shape_idx, 0, 6)
	color_idx = clampi(col_idx, 0, 2)
	variant = variant_idx
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var bob: float = sin(_time * 3.0) * 2.0
	var pos: Vector2 = center + Vector2(0.0, bob)
	var col: Color = GameConstants.COLORS[color_idx]
	var dark: Color = GameConstants.COLORS_DARK[color_idx]
	var light: Color = GameConstants.COLORS_LIGHT[color_idx]

	# Soft tinted backdrop circle.
	draw_circle(center, 24.0, Color(col.r, col.g, col.b, 0.14))
	Strains.draw_shape(self, pos, 16.0, col, dark, light, shape, _time * 1.4, 1.0, 0, false, variant)
