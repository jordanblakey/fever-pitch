extends VBoxContainer

const BOLD_FONT: Font = preload("res://assets/fonts/Poppins-Bold.ttf")

const KEYBOARD_BINDINGS := [
	["key:LEFT", "key:RIGHT", "sep:or", "key:A", "key:D"],
	["key:DOWN", "sep:or", "key:S"],
	["key:SPACE"],
	["key:UP", "key:X", "key:W"],
	["key:Z"],
	["key:P", "sep:/", "key:Esc"],
]

const GAMEPAD_BINDINGS := [
	["pad:dpad", "sep:/", "pad:stick"],
	["pad:dpad_down", "sep:/", "pad:stick_down"],
	["pad:dpad_up", "sep:/", "pad:Y"],
	["pad:A", "sep:/", "pad:RB"],
	["pad:B", "sep:/", "pad:X", "sep:/", "pad:LB"],
	["pad:Start"],
]


var _tab_buttons: Array[Button] = []


func _ready() -> void:
	_populate_grid($ControlsTabs/Keyboard/Grid, KEYBOARD_BINDINGS)
	_populate_grid($ControlsTabs/Gamepad/Grid, GAMEPAD_BINDINGS)
	var tabs: TabContainer = $ControlsTabs
	var kb_tab: Control = $ControlsTabs/Keyboard
	var pad_tab: Control = $ControlsTabs/Gamepad
	var max_h: float = maxf(kb_tab.get_combined_minimum_size().y, pad_tab.get_combined_minimum_size().y)
	kb_tab.custom_minimum_size.y = max_h
	pad_tab.custom_minimum_size.y = max_h
	_setup_flex_tab_bar(tabs)


func _setup_flex_tab_bar(tabs: TabContainer) -> void:
	tabs.tabs_visible = false
	var bar := HBoxContainer.new()
	bar.name = "FlexTabBar"
	bar.add_theme_constant_override("separation", 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in range(tabs.get_tab_count()):
		var btn := Button.new()
		btn.text = Loc.t("ui.controls.tab_kb" if i == 0 else "ui.controls.tab_pad")
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 36)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 15)
		btn.pressed.connect(func() -> void:
			tabs.current_tab = i
			MenuSfx.play_hover()
		)
		bar.add_child(btn)
		_tab_buttons.append(btn)
	add_child(bar)
	move_child(bar, tabs.get_index())
	tabs.tab_changed.connect(func(_idx: int) -> void: _sync_flex_tabs(tabs.current_tab))
	_sync_flex_tabs(tabs.current_tab)


func _sync_flex_tabs(active_idx: int) -> void:
	for i in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		var is_active: bool = (i == active_idx)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.09, 0.22, 0.98) if is_active else Color(0.08, 0.06, 0.14, 0.85)
		sb.border_color = Color(1.0, 0.34, 0.46, 0.98) if is_active else Color(0.24, 0.32, 0.48, 0.5)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 12.0
		sb.content_margin_right = 12.0
		sb.content_margin_top = 6.0
		sb.content_margin_bottom = 6.0
		var hov := sb.duplicate() as StyleBoxFlat
		if not is_active:
			hov.border_color = Color(0.18, 0.86, 0.8, 0.85)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_color_override("font_color", Color.WHITE if is_active else Color(0.65, 0.84, 0.88, 0.85))
		btn.add_theme_color_override("font_hover_color", Color.WHITE)


func _populate_grid(grid: GridContainer, rows: Array) -> void:
	for row_idx in range(rows.size()):
		var label_idx: int = row_idx * 2
		var value_idx: int = label_idx + 1
		if value_idx >= grid.get_child_count():
			continue
		var key_lbl := grid.get_child(label_idx) as Label
		if key_lbl != null:
			key_lbl.add_theme_color_override("font_color", Color(0.84, 0.98, 0.98, 1.0))
			key_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var old_val: Node = grid.get_child(value_idx)
		var row_box := HBoxContainer.new()
		row_box.custom_minimum_size = Vector2(0, 26)
		row_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_box.alignment = BoxContainer.ALIGNMENT_END
		row_box.add_theme_constant_override("separation", 5)
		for token in rows[row_idx]:
			if token.begins_with("sep:"):
				var sep := Label.new()
				var sep_txt: String = token.substr(4)
				sep.text = Loc.t("ui.common.or") if sep_txt == "or" else sep_txt
				sep.add_theme_color_override("font_color", Color(0.62, 0.82, 0.88, 0.85))
				sep.add_theme_font_size_override("font_size", 12)
				sep.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				row_box.add_child(sep)
			else:
				var badge := InputBadge.new()
				badge.token = token
				row_box.add_child(badge)
		grid.add_child(row_box)
		grid.move_child(row_box, value_idx)
		grid.remove_child(old_val)
		old_val.queue_free()


class InputBadge extends Control:
	var token: String = ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = _calc_size()

	func _calc_size() -> Vector2:
		if token.begins_with("key:"):
			var k: String = token.substr(4)
			if k in ["LEFT", "RIGHT", "UP", "DOWN"]:
				return Vector2(28, 26)
			if k == "SPACE":
				return Vector2(64, 26)
			if k == "Esc":
				return Vector2(40, 26)
			return Vector2(26, 26)
		if token in ["pad:A", "pad:B", "pad:X", "pad:Y"]:
			return Vector2(26, 26)
		if token in ["pad:LB", "pad:RB"]:
			return Vector2(36, 26)
		if token == "pad:Start":
			return Vector2(52, 26)
		if token.begins_with("pad:dpad"):
			return Vector2(28, 26)
		if token.begins_with("pad:stick"):
			return Vector2(28, 26)
		return Vector2(26, 26)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if token.begins_with("key:"):
			_draw_keycap(r, token.substr(4))
		elif token.begins_with("pad:"):
			_draw_pad(r, token.substr(4))

	func _draw_keycap(r: Rect2, k: String) -> void:
		# Bottom 3D lip + main keycap body.
		var lip := StyleBoxFlat.new()
		lip.bg_color = Color(0.03, 0.02, 0.08, 1.0)
		lip.set_corner_radius_all(6)
		draw_style_box(lip, r)

		var face := StyleBoxFlat.new()
		face.bg_color = Color(0.14, 0.10, 0.25, 1.0)
		face.border_color = Color(0.24, 0.88, 0.84, 0.92)
		face.set_border_width_all(2)
		face.set_corner_radius_all(6)
		var face_r := Rect2(r.position, Vector2(r.size.x, r.size.y - 3.0))
		draw_style_box(face, face_r)

		var c: Vector2 = face_r.get_center()
		if k in ["LEFT", "RIGHT", "UP", "DOWN"]:
			_draw_arrow(c, k, 5.5, Color(1.0, 1.0, 1.0, 0.98))
		else:
			var label: String = "Space" if k == "SPACE" else k
			var fsize: int = 11 if label.length() > 1 else 12
			_draw_centered_text(c, label, fsize, Color(1.0, 1.0, 1.0, 1.0))

	func _draw_pad(r: Rect2, p: String) -> void:
		var c: Vector2 = r.get_center()
		if p in ["A", "B", "X", "Y"]:
			var col_map := {
				"A": Color(0.20, 0.84, 0.52, 1.0),
				"B": Color(0.98, 0.34, 0.44, 1.0),
				"X": Color(0.26, 0.72, 0.98, 1.0),
				"Y": Color(1.0, 0.80, 0.24, 1.0),
			}
			var bg: Color = col_map[p]
			draw_circle(c, 11.5, Color(0.03, 0.02, 0.08, 1.0))
			draw_circle(c, 9.5, bg)
			_draw_centered_text(c, p, 12, Color(0.06, 0.04, 0.10, 1.0))
		elif p in ["LB", "RB", "Start"]:
			var pill := StyleBoxFlat.new()
			pill.bg_color = Color(0.14, 0.10, 0.25, 1.0)
			pill.border_color = Color(0.74, 0.88, 0.98, 0.85)
			pill.set_border_width_all(2)
			pill.set_corner_radius_all(999)
			draw_style_box(pill, Rect2(r.position + Vector2(0, 1), r.size - Vector2(0, 2)))
			_draw_centered_text(c, p, 11, Color(1.0, 1.0, 1.0, 1.0))
		elif p.begins_with("dpad"):
			var base := Color(0.24, 0.28, 0.42, 1.0)
			var hi := Color(0.24, 0.92, 0.86, 1.0)
			draw_rect(Rect2(c - Vector2(3.5, 10.0), Vector2(7.0, 20.0)), base, true)
			draw_rect(Rect2(c - Vector2(10.0, 3.5), Vector2(20.0, 7.0)), base, true)
			if p == "dpad":
				draw_rect(Rect2(c - Vector2(10.0, 3.5), Vector2(20.0, 7.0)), hi, true)
			elif p == "dpad_down":
				draw_rect(Rect2(c + Vector2(-3.5, 1.0), Vector2(7.0, 9.0)), hi, true)
			elif p == "dpad_up":
				draw_rect(Rect2(c + Vector2(-3.5, -10.0), Vector2(7.0, 9.0)), hi, true)
			draw_circle(c, 2.2, Color(0.08, 0.06, 0.14, 1.0))
		elif p.begins_with("stick"):
			draw_circle(c, 10.5, Color(0.22, 0.25, 0.38, 1.0))
			draw_circle(c, 8.0, Color(0.08, 0.06, 0.15, 1.0))
			var knob_off := Vector2(0.0, 3.5) if p == "stick_down" else Vector2.ZERO
			draw_circle(c + knob_off, 5.2, Color(0.24, 0.92, 0.86, 1.0))

	func _draw_arrow(c: Vector2, dir: String, s: float, col: Color) -> void:
		var pts := PackedVector2Array()
		match dir:
			"LEFT":
				pts = PackedVector2Array([c + Vector2(-s, 0), c + Vector2(s * 0.7, -s * 0.8), c + Vector2(s * 0.7, s * 0.8)])
			"RIGHT":
				pts = PackedVector2Array([c + Vector2(s, 0), c + Vector2(-s * 0.7, -s * 0.8), c + Vector2(-s * 0.7, s * 0.8)])
			"UP":
				pts = PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.8, s * 0.7), c + Vector2(-s * 0.8, s * 0.7)])
			"DOWN":
				pts = PackedVector2Array([c + Vector2(0, s), c + Vector2(s * 0.8, -s * 0.7), c + Vector2(-s * 0.8, -s * 0.7)])
		draw_colored_polygon(pts, col)

	func _draw_centered_text(c: Vector2, label: String, fsize: int, col: Color) -> void:
		var ts: Vector2 = BOLD_FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var baseline_y: float = c.y + BOLD_FONT.get_ascent(fsize) * 0.34
		draw_string(BOLD_FONT, Vector2(c.x - ts.x * 0.5, baseline_y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)
