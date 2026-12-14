class_name PetriDish
extends Control

## Round glossy glass Petri dish displaying the 3 active strains up close with name badges.

var strains: Array[Dictionary] = []
var _time: float = 0.0


func set_strains(new_strains: Array[Dictionary]) -> void:
	strains = new_strains
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var c := Vector2(size.x * 0.5, size.y * 0.5)
	var dish_r: float = minf(size.x, size.y) * 0.46

	# Soft drop shadow under dish.
	draw_circle(c + Vector2(0.0, 5.0), dish_r + 2.0, Color(0.02, 0.01, 0.06, 0.48))

	# Outer glass rim & subtle agar gel interior.
	draw_circle(c, dish_r + 3.0, Color(0.56, 0.76, 0.94, 0.48))
	draw_circle(c, dish_r, Color(0.09, 0.12, 0.20, 0.92))
	draw_circle(c, dish_r - 8.0, Color(0.14, 0.18, 0.28, 0.86))

	# Curved specular glass highlight along upper-left edge.
	draw_arc(c, dish_r - 5.0, PI * 1.08, PI * 1.48, 18, Color(1.0, 1.0, 1.0, 0.18), 4.0, true)
	draw_arc(c, dish_r - 2.0, 0.0, TAU, 48, Color(0.75, 0.90, 1.0, 0.38), 2.5, true)

	if strains.is_empty():
		return

	# Arrange the 3 strains evenly on an orbit and slowly rotate them CCW around the dish.
	var orbit_r: float = dish_r * 0.44
	var orbit_speed: float = 0.035
	var anchors: Array[Vector2] = []
	for i in range(3):
		var a: float = -PI * 0.5 + float(i) * (TAU / 3.0) - _time * orbit_speed
		anchors.append(c + Vector2(cos(a), sin(a)) * orbit_r)
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 11

	for i in range(mini(3, strains.size())):
		var s: Dictionary = strains[i]
		var color_idx: int = clampi(int(s.get("color_idx", i)), 0, 2)
		var shape: int = int(s.get("shape", 0))
		var personality: int = int(s.get("personality", 0))
		var badge: String = String(s.get("badge", "BUG"))
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]

		var motion: Dictionary = Strains.compute_motion(_time, i * 17 + shape * 5, personality, 0)
		var pos: Vector2 = anchors[i] + motion["offset"] * 0.9
		var r: float = 16.5 * float(motion["squash"])

		# Subtle agar glow pad beneath each specimen.
		draw_circle(anchors[i], 23.0, Color(col.r, col.g, col.b, 0.11))

		Strains.draw_shape(
			self,
			pos,
			r,
			col,
			dark,
			light,
			shape,
			float(motion["phase"]),
			float(motion["flare"]),
			0
		)

		# Adorable color-coded name badge pill underneath each strain.
		var text_size: Vector2 = font.get_string_size(badge, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var pad_x: float = 7.0
		var badge_w: float = text_size.x + pad_x * 2.0
		var badge_h: float = 16.0
		var badge_rect := Rect2(anchors[i].x - badge_w * 0.5, anchors[i].y + 20.0, badge_w, badge_h)

		var pill := StyleBoxFlat.new()
		pill.bg_color = Color(0.08, 0.06, 0.14, 0.94)
		pill.border_color = col
		pill.set_border_width_all(1)
		pill.set_corner_radius_all(8)
		draw_style_box(pill, badge_rect)

		var text_pos := Vector2(badge_rect.position.x + pad_x, badge_rect.position.y + 12.0)
		draw_string(font, text_pos, badge, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, light)
