class_name ClipboardPanel
extends PanelContainer

## Draws a charming wooden clipboard with cream lab paper and a silver top clip around its children.


func _init() -> void:
	# Clear default panel box so our custom _draw() owns the entire look.
	var empty := StyleBoxEmpty.new()
	add_theme_stylebox_override("panel", empty)


func _draw() -> void:
	var board_rect := Rect2(Vector2.ZERO, size)

	# 1. Warm walnut clipboard backing.
	var board_shadow := StyleBoxFlat.new()
	board_shadow.bg_color = Color(0.03, 0.02, 0.07, 0.55)
	board_shadow.set_corner_radius_all(14)
	draw_style_box(board_shadow, Rect2(board_rect.position + Vector2(0.0, 5.0), board_rect.size))

	var wood := StyleBoxFlat.new()
	wood.bg_color = Color(0.56, 0.37, 0.22, 1.0)
	wood.border_color = Color(0.32, 0.19, 0.10, 1.0)
	wood.set_border_width_all(3)
	wood.set_corner_radius_all(13)
	draw_style_box(wood, board_rect)

	# Subtle wood top highlight strip.
	var sheen := StyleBoxFlat.new()
	sheen.bg_color = Color(0.85, 0.65, 0.44, 0.22)
	sheen.set_corner_radius_all(10)
	draw_style_box(sheen, Rect2(6.0, 5.0, size.x - 12.0, 10.0))

	# 2. Warm cream lab-note paper sheet.
	var paper_rect := Rect2(9.0, 14.0, size.x - 18.0, size.y - 23.0)
	var paper_shadow := StyleBoxFlat.new()
	paper_shadow.bg_color = Color(0.18, 0.10, 0.05, 0.28)
	paper_shadow.set_corner_radius_all(6)
	draw_style_box(paper_shadow, Rect2(paper_rect.position + Vector2(0.0, 2.0), paper_rect.size))

	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.96, 0.94, 0.88, 1.0)
	paper.border_color = Color(0.82, 0.78, 0.68, 1.0)
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(6)
	draw_style_box(paper, paper_rect)

	# Faint ruled notebook lines on the paper.
	var line_col := Color(0.55, 0.66, 0.80, 0.16)
	var ly: float = paper_rect.position.y + 30.0
	while ly < paper_rect.end.y - 10.0:
		draw_line(Vector2(paper_rect.position.x + 12.0, ly), Vector2(paper_rect.end.x - 12.0, ly), line_col, 1.0)
		ly += 18.0

	# 3. Silver metallic binder clip centered at top edge.
	var clip_w: float = 82.0
	var clip_h: float = 20.0
	var clip_x: float = (size.x - clip_w) * 0.5
	var clip_y: float = -4.0

	# Clip top loop / tab.
	var tab_rect := Rect2(clip_x + 22.0, clip_y - 7.0, clip_w - 44.0, 12.0)
	var tab := StyleBoxFlat.new()
	tab.bg_color = Color(0.72, 0.78, 0.86, 1.0)
	tab.border_color = Color(0.32, 0.37, 0.45, 1.0)
	tab.set_border_width_all(2)
	tab.set_corner_radius_all(5)
	draw_style_box(tab, tab_rect)
	# Punched hang hole inside the tab.
	draw_circle(Vector2(size.x * 0.5, clip_y - 1.5), 3.0, Color(0.18, 0.14, 0.22, 0.9))

	# Main clamp bar.
	var clip_shadow := StyleBoxFlat.new()
	clip_shadow.bg_color = Color(0.10, 0.06, 0.04, 0.38)
	clip_shadow.set_corner_radius_all(6)
	draw_style_box(clip_shadow, Rect2(clip_x, clip_y + 3.0, clip_w, clip_h))

	var clip := StyleBoxFlat.new()
	clip.bg_color = Color(0.78, 0.83, 0.90, 1.0)
	clip.border_color = Color(0.32, 0.37, 0.45, 1.0)
	clip.set_border_width_all(2)
	clip.set_corner_radius_all(6)
	draw_style_box(clip, Rect2(clip_x, clip_y, clip_w, clip_h))

	# Specular metal bar highlight.
	draw_line(Vector2(clip_x + 8.0, clip_y + 6.0), Vector2(clip_x + clip_w - 8.0, clip_y + 6.0), Color(1.0, 1.0, 1.0, 0.65), 2.5, true)
	# Two tiny clip rivets.
	draw_circle(Vector2(clip_x + 12.0, clip_y + 11.0), 2.2, Color(0.40, 0.46, 0.55, 1.0))
	draw_circle(Vector2(clip_x + clip_w - 12.0, clip_y + 11.0), 2.2, Color(0.40, 0.46, 0.55, 1.0))
