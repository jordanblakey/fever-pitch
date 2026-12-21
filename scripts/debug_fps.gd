extends CanvasLayer

## Lightweight FPS counter + sparkline overlay shown only when GameConstants.is_debug_menu_enabled() is true.

class Sparkline extends Control:
	var samples: Array[float] = []
	const MAX_SAMPLES: int = 48

	func push_sample(fps: float) -> void:
		samples.append(clampf(fps, 0.0, 90.0))
		if samples.size() > MAX_SAMPLES:
			samples.pop_front()
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 4.0 or h < 4.0:
			return
		# Subtle 60 FPS reference line.
		var y60: float = h - (60.0 / 75.0) * h
		draw_line(Vector2(0.0, y60), Vector2(w, y60), Color(0.55, 0.65, 0.85, 0.25), 1.0)
		if samples.size() < 2:
			return
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var denom: float = float(MAX_SAMPLES - 1)
		var x_offset: float = float(MAX_SAMPLES - samples.size())
		for i in range(samples.size()):
			var v: float = samples[i]
			var x: float = ((float(i) + x_offset) / denom) * w
			var y: float = clampf(h - (v / 75.0) * h, 1.0, h - 1.0)
			pts.append(Vector2(x, y))
			if v >= 55.0:
				cols.append(Color(0.45, 0.95, 0.62, 0.92))
			elif v >= 35.0:
				cols.append(Color(1.0, 0.84, 0.36, 0.92))
			else:
				cols.append(Color(1.0, 0.42, 0.48, 0.92))
		for i in range(pts.size() - 1):
			draw_line(pts[i], pts[i + 1], cols[i + 1], 1.5, true)

var _label: Label
var _spark: Sparkline
var _timer: float = 0.0
var _frames: int = 0
var _warmed_up: bool = false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not GameConstants.is_debug_menu_enabled():
		visible = false
		set_process(false)
		return

	var panel := PanelContainer.new()
	panel.position = Vector2(10.0, 10.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.11, 0.78)
	style.border_color = Color(0.42, 0.48, 0.66, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(999)
	style.content_margin_left = 10.0
	style.content_margin_right = 12.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	panel.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 8)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size = Vector2(54.0, 0.0)
	_label.add_theme_font_size_override("font_size", 13)
	_label.text = "-- FPS"
	hbox.add_child(_label)

	_spark = Sparkline.new()
	_spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spark.custom_minimum_size = Vector2(64.0, 18.0)
	hbox.add_child(_spark)

	panel.add_child(hbox)
	add_child(panel)
	GameConstants.load_save()
	set_enabled(GameConstants.show_fps)


func set_enabled(en: bool) -> void:
	var active: bool = en and GameConstants.is_debug_menu_enabled()
	visible = active
	set_process(active)


func _process(delta: float) -> void:
	_timer += delta
	_frames += 1
	if _timer < 0.35:
		return
	var fps: float = float(_frames) / _timer
	_timer = 0.0
	_frames = 0
	if not _warmed_up:
		_warmed_up = true
		return
	var fps_i: int = int(round(fps))
	_label.text = "%d FPS" % fps_i
	if fps_i >= 55:
		_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	elif fps_i >= 35:
		_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.36))
	else:
		_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.48))
	_spark.push_sample(fps)
