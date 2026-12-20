class_name PetriDish
extends Control

## Round glossy glass Petri dish displaying the 3 active strains up close with name badges.

var strains: Array[Dictionary] = []
var eradicated: Array[bool] = [false, false, false]
var _pop_fx: Array[Dictionary] = []
var _time: float = 0.0
var _badge_pill_style: StyleBoxFlat


func _ready() -> void:
	_badge_pill_style = StyleBoxFlat.new()
	_badge_pill_style.bg_color = Color(0.08, 0.06, 0.14, 0.94)
	_badge_pill_style.set_border_width_all(1)
	_badge_pill_style.set_corner_radius_all(8)


func set_strains(new_strains: Array[Dictionary]) -> void:
	strains = new_strains
	eradicated.resize(maxi(3, strains.size()))
	eradicated.fill(false)
	_pop_fx.clear()
	queue_redraw()


func mark_eradicated(color_idx: int) -> void:
	var idx: int = clampi(color_idx, 0, maxi(0, eradicated.size() - 1))
	if idx >= eradicated.size() or eradicated[idx]:
		return
	eradicated[idx] = true
	var anchor: Vector2 = _get_anchor(idx)
	_pop_fx.append({
		"pos": anchor,
		"color": GameConstants.COLORS[idx],
		"light": GameConstants.COLORS_LIGHT[idx],
		"life": 0.42,
		"max_life": 0.42,
	})
	queue_redraw()


func mark_resurrected(color_idx: int) -> void:
	var idx: int = clampi(color_idx, 0, maxi(0, eradicated.size() - 1))
	if idx >= eradicated.size() or not eradicated[idx]:
		return
	eradicated[idx] = false
	var anchor: Vector2 = _get_anchor(idx)
	_pop_fx.append({
		"pos": anchor,
		"color": GameConstants.COLORS[idx],
		"light": GameConstants.COLORS_LIGHT[idx],
		"life": 0.42,
		"max_life": 0.42,
	})
	queue_redraw()


func _get_anchor(i: int) -> Vector2:
	var c := Vector2(size.x * 0.5, size.y * 0.5)
	var dish_r: float = minf(size.x, size.y) * 0.46
	var n: int = maxi(1, strains.size())
	var orbit_r: float = dish_r * (0.58 if n > 3 else 0.46)
	var orbit_speed: float = 0.07
	var a: float = -PI * 0.5 + float(i) * (TAU / float(n)) - _time * orbit_speed
	return c + Vector2(cos(a), sin(a)) * orbit_r


func _process(delta: float) -> void:
	_time += delta
	var alive: Array[Dictionary] = []
	for fx in _pop_fx:
		fx["life"] -= delta
		if fx["life"] > 0.0:
			alive.append(fx)
	_pop_fx = alive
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

	# Arrange the active strains evenly on an orbit and slowly rotate them CCW around the dish.
	var n: int = strains.size()
	var compact: bool = (n > 3)
	var orbit_r: float = dish_r * (0.58 if compact else 0.46)
	var orbit_speed: float = 0.07
	var anchors: Array[Vector2] = []
	for i in range(n):
		var a: float = -PI * 0.5 + float(i) * (TAU / float(maxi(1, n))) - _time * orbit_speed
		anchors.append(c + Vector2(cos(a), sin(a)) * orbit_r)
	var font: Font = ThemeDB.fallback_font
	var font_size: int = 10 if compact else 11

	for i in range(n):
		var s: Dictionary = strains[i]
		var color_idx: int = clampi(int(s.get("color_idx", i)), 0, GameConstants.COLORS.size() - 1)
		var shape: int = int(s.get("shape", 0))
		var personality: int = int(s.get("personality", 0))
		var badge: String = String(s.get("badge", "BUG"))
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]

		if color_idx < eradicated.size() and eradicated[color_idx]:
			# Faint cleared agar outline + muted badge once eradicated!
			draw_arc(anchors[i], 13.0 if compact else 18.0, 0.0, TAU, 20, Color(col.r, col.g, col.b, 0.16), 1.5, true)
			var clr_txt: String = "CLEAR"
			var clr_sz: Vector2 = font.get_string_size(clr_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 9 if compact else 10)
			draw_string(font, anchors[i] + Vector2(-clr_sz.x * 0.5, 4.0), clr_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9 if compact else 10, Color(light.r, light.g, light.b, 0.36))
			continue

		var motion: Dictionary = Strains.compute_motion(_time, i * 17 + shape * 5, personality, 0)
		var pos: Vector2 = anchors[i] + motion["offset"] * (0.7 if compact else 0.9)
		var r: float = (15.5 if compact else 22.0) * float(motion["squash"])

		# Subtle agar glow pad beneath each specimen.
		draw_circle(anchors[i], 20.0 if compact else 29.0, Color(col.r, col.g, col.b, 0.11))

		var status: int = int(s.get("status", 0))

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
			0,
			false,
			int(s.get("variant", 0))
		)

		if status > 0:
			GameConstants.draw_status_ring(self, pos, r + 1.5, status, color_idx, _time, float(i))

		# Adorable color-coded name badge pill underneath each strain.
		var text_size: Vector2 = font.get_string_size(badge, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		var pad_x: float = 5.0 if compact else 7.0
		var badge_w: float = text_size.x + pad_x * 2.0
		var badge_h: float = 14.0 if compact else 16.0
		var badge_y_off: float = 18.0 if compact else 26.0
		var badge_rect := Rect2(anchors[i].x - badge_w * 0.5, anchors[i].y + badge_y_off, badge_w, badge_h)

		_badge_pill_style.border_color = col
		draw_style_box(_badge_pill_style, badge_rect)

		var text_pos := Vector2(badge_rect.position.x + pad_x, badge_rect.position.y + (10.5 if compact else 12.0))
		draw_string(font, text_pos, badge, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, light)

		if status > 0:
			var st_label: String = "ARMOR" if status == 1 else ("DIVIDE" if status == 2 else "IMMUNE")
			var st_sz: Vector2 = font.get_string_size(st_label, HORIZONTAL_ALIGNMENT_CENTER, -1, 9)
			var icon_r: float = 4.5
			var gap: float = 4.0
			var total_w: float = icon_r * 2.0 + gap + st_sz.x
			var start_x: float = anchors[i].x - total_w * 0.5
			var row_y: float = anchors[i].y - (23.0 if compact else 29.0)
			GameConstants.draw_status_ring(self, Vector2(start_x + icon_r, row_y - 3.0), 1.5, status, color_idx, _time, float(i))
			draw_string(font, Vector2(start_x + icon_r * 2.0 + gap, row_y), st_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(light.r, light.g, light.b, 0.90))

	# Big celebratory soap-bubble burst right out of the dish when a strain is wiped out!
	for fx in _pop_fx:
		var t: float = 1.0 - clampf(float(fx["life"]) / float(fx["max_life"]), 0.0, 1.0)
		var inv: float = 1.0 - t
		var ease_out: float = 1.0 - pow(inv, 2.6)
		var pos: Vector2 = fx["pos"]
		var r: float = lerpf(16.0, 56.0, ease_out)
		var light: Color = fx["light"]
		var ring_col: Color = light.lerp(Color.WHITE, 0.45)
		ring_col.a = 0.95 * inv
		draw_arc(pos, r, 0.0, TAU, 32, ring_col, maxf(1.5, 5.5 * inv), true)
		var tick_col: Color = light
		tick_col.a = 0.9 * inv
		for k in range(8):
			var a: float = float(k) * (TAU / 8.0)
			var dir := Vector2(cos(a), sin(a))
			draw_line(pos + dir * (r + 3.0), pos + dir * (r + 3.0 + 10.0 * inv), tick_col, maxf(1.5, 3.0 * inv), true)
