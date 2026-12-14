class_name PauseMicroscopy
extends Control

## Ambient darkfield microscopy slide footage displayed behind the Pause card.

var _active: bool = false
var _fade: float = 0.0
var _time: float = 0.0
var _drifters: Array[Dictionary] = []
var _corners: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_specimens()


func set_active(active: bool) -> void:
	_active = active
	if active and _drifters.is_empty():
		_build_specimens()


func _build_specimens() -> void:
	_drifters.clear()
	_corners.clear()
	var vp := Vector2(1280.0, 720.0)
	if is_inside_tree():
		var rect_sz: Vector2 = get_viewport_rect().size
		if rect_sz.x > 10.0 and rect_sz.y > 10.0:
			vp = rect_sz

	# 8 huge, soft, blurry background meandering specimens across all 7 silhouettes.
	for i in range(8):
		var shape: int = i % 7
		var color_idx: int = i % 3
		var r: float = _rng.randf_range(58.0, 108.0)
		var speed: float = _rng.randf_range(10.0, 24.0)
		var dir_ang: float = _rng.randf_range(0.0, TAU)
		_drifters.append({
			"pos": Vector2(_rng.randf_range(0.0, vp.x), _rng.randf_range(0.0, vp.y)),
			"vel": Vector2(cos(dir_ang), sin(dir_ang)) * speed,
			"r": r,
			"shape": shape,
			"color_idx": color_idx,
			"alpha": _rng.randf_range(0.08, 0.14),
			"phase": _rng.randf_range(0.0, TAU),
			"phase_speed": _rng.randf_range(0.28, 0.65),
		})

	# 4 slightly crisper hero specimens that gently crowd in from each corner when paused.
	var corner_defs: Array[Dictionary] = [
		{"in": Vector2(115.0, 105.0),           "out": Vector2(-130.0, -130.0),         "r": 76.0, "shape": 0, "color_idx": 0},
		{"in": Vector2(vp.x - 125.0, 118.0),    "out": Vector2(vp.x + 135.0, -125.0),   "r": 70.0, "shape": 1, "color_idx": 1},
		{"in": Vector2(130.0, vp.y - 108.0),    "out": Vector2(-130.0, vp.y + 130.0),   "r": 74.0, "shape": 2, "color_idx": 2},
		{"in": Vector2(vp.x - 118.0, vp.y - 112.0), "out": Vector2(vp.x + 135.0, vp.y + 130.0), "r": 66.0, "shape": 5, "color_idx": 1},
	]
	for idx in range(corner_defs.size()):
		var d: Dictionary = corner_defs[idx]
		_corners.append({
			"in_pos": d["in"],
			"out_pos": d["out"],
			"r": float(d["r"]),
			"shape": int(d["shape"]),
			"color_idx": int(d["color_idx"]),
			"alpha": 0.24,
			"phase": float(idx) * 1.4,
		})


func _process(delta: float) -> void:
	var target: float = 1.0 if _active else 0.0
	_fade = move_toward(_fade, target, delta * (3.2 if _active else 5.0))
	if _fade <= 0.005:
		visible = false
		return
	visible = true
	_time += delta

	var vp: Vector2 = size if size.x > 10.0 else Vector2(1280.0, 720.0)
	for d in _drifters:
		var pos: Vector2 = d["pos"]
		pos += d["vel"] * delta
		var pad: float = float(d["r"]) * 1.8
		if pos.x < -pad:
			pos.x = vp.x + pad
		elif pos.x > vp.x + pad:
			pos.x = -pad
		if pos.y < -pad:
			pos.y = vp.y + pad
		elif pos.y > vp.y + pad:
			pos.y = -pad
		d["pos"] = pos

	queue_redraw()


func _draw() -> void:
	if _fade <= 0.005:
		return
	var ease_f: float = 1.0 - pow(1.0 - _fade, 2.4)

	# 1. Background meandering microscopy bokeh specimens.
	for d in _drifters:
		var ci: int = int(d["color_idx"])
		var r: float = float(d["r"])
		var alpha: float = float(d["alpha"]) * ease_f
		var col: Color = GameConstants.COLORS[ci]
		var dark: Color = GameConstants.COLORS_DARK[ci]
		var light: Color = GameConstants.COLORS_LIGHT[ci]
		col.a = alpha
		dark.a = alpha * 0.72
		light.a = alpha * 0.85
		var pos: Vector2 = d["pos"]
		var phase: float = float(d["phase"]) + _time * float(d["phase_speed"])

		# Soft blurry bokeh halo behind each giant meandering specimen.
		draw_circle(pos, r * 1.48, Color(col.r, col.g, col.b, alpha * 0.35))
		Strains.draw_shape(self, pos, r, col, dark, light, int(d["shape"]), phase, 1.0 + sin(phase) * 0.04, 0)

	# 2. Corner crowding hero specimens that slide smoothly in when paused.
	for c in _corners:
		var ci: int = int(c["color_idx"])
		var r: float = float(c["r"])
		var alpha: float = float(c["alpha"]) * ease_f
		var col: Color = GameConstants.COLORS[ci]
		var dark: Color = GameConstants.COLORS_DARK[ci]
		var light: Color = GameConstants.COLORS_LIGHT[ci]
		col.a = alpha
		dark.a = alpha * 0.80
		light.a = alpha * 0.90
		var phase: float = float(c["phase"]) + _time * 0.55
		var bob := Vector2(sin(phase * 0.9) * 10.0, cos(phase * 0.7) * 8.0)
		var pos: Vector2 = c["out_pos"].lerp(c["in_pos"], ease_f) + bob

		draw_circle(pos, r * 1.42, Color(col.r, col.g, col.b, alpha * 0.25))
		Strains.draw_shape(self, pos, r, col, dark, light, int(c["shape"]), phase, 1.0 + sin(phase) * 0.05, 0)
