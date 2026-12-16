extends CanvasLayer

## Lightweight FPS counter overlay shown only when GameConstants.is_debug_menu_enabled() is true.

var _label: Label
var _timer: float = 0.0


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
	style.content_margin_right = 10.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	panel.add_theme_stylebox_override("panel", style)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", 13)
	_label.text = "-- FPS"
	panel.add_child(_label)
	add_child(panel)


func _process(delta: float) -> void:
	_timer += delta
	if _timer < 0.25:
		return
	_timer = 0.0
	var fps: int = int(Engine.get_frames_per_second())
	_label.text = "%d FPS" % fps
	if fps >= 55:
		_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.62))
	elif fps >= 35:
		_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.36))
	else:
		_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.48))
