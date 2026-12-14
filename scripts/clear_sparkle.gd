class_name ClearSparkle
extends Control

## Gleaming diagonal light sweeps, twinkling 4-point sparkles, and rising bubbles on Stage Clear.

var _active: bool = false
var _time: float = 0.0
var _fade: float = 0.0
var _sparkles: Array[Dictionary] = []
var _bubbles: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_fx()


func set_active(active: bool) -> void:
	if active and not _active:
		_time = 0.0
		_build_fx()
	elif not active:
		_fade = 0.0
		visible = false
	_active = active


func _build_fx() -> void:
	_sparkles.clear()
	_bubbles.clear()
	var vp := Vector2(1280.0, 720.0)
	if is_inside_tree():
		var rect_sz: Vector2 = get_viewport_rect().size
		if rect_sz.x > 10.0 and rect_sz.y > 10.0:
			vp = rect_sz

	var palette: Array[Color] = [
		Color(1.0, 0.96, 0.80),
		Color(0.88, 1.0, 0.98),
		Color(1.0, 1.0, 1.0),
		Color(1.0, 0.84, 0.42),
	]

	for i in range(24):
		_sparkles.append({
			"pos": Vector2(_rng.randf_range(40.0, vp.x - 40.0), _rng.randf_range(40.0, vp.y - 40.0)),
			"size": _rng.randf_range(7.0, 18.0),
			"phase": _rng.randf_range(0.0, TAU),
			"speed": _rng.randf_range(1.4, 3.0),
			"color": palette[i % palette.size()],
		})

	for i in range(10):
		_bubbles.append({
			"pos": Vector2(_rng.randf_range(60.0, vp.x - 60.0), _rng.randf_range(0.0, vp.y)),
			"r": _rng.randf_range(8.0, 22.0),
			"speed": _rng.randf_range(24.0, 52.0),
			"sway_phase": _rng.randf_range(0.0, TAU),
			"sway_amp": _rng.randf_range(8.0, 18.0),
			"alpha": _rng.randf_range(0.14, 0.28),
		})


func _process(delta: float) -> void:
	if not _active:
		return
	visible = true
	_time += delta
	_fade = move_toward(_fade, 1.0, delta * 2.5)
	var vp: Vector2 = size if size.x > 10.0 else Vector2(1280.0, 720.0)
	for b in _bubbles:
		var pos: Vector2 = b["pos"]
		pos.y -= float(b["speed"]) * delta
		if pos.y < -float(b["r"]) * 2.0:
			pos.y = vp.y + float(b["r"]) * 2.0
			pos.x = _rng.randf_range(60.0, vp.x - 60.0)
		b["pos"] = pos
	queue_redraw()


func _draw() -> void:
	if _fade <= 0.005:
		return
	var w: float = size.x
	var h: float = size.y

	# 1. Soft diagonal gleam bands sweeping across the sterilized screen.
	for band_idx in range(2):
		var sweep: float = fposmod(_time * 0.22 + float(band_idx) * 0.5, 1.6) - 0.3
		var cx: float = sweep * (w + h * 0.8) - h * 0.25
		var band_w: float = 150.0 if band_idx == 0 else 72.0
		var alpha: float = (0.075 if band_idx == 0 else 0.055) * _fade
		var slant: float = h * 0.42
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx, 0.0),
			Vector2(cx + band_w, 0.0),
			Vector2(cx + band_w - slant, h),
			Vector2(cx - slant, h),
		]), Color(1.0, 0.98, 0.92, alpha))

	# 2. Rising clean soap bubbles.
	for b in _bubbles:
		var pos: Vector2 = b["pos"]
		pos.x += sin(_time * 1.4 + float(b["sway_phase"])) * float(b["sway_amp"])
		var r: float = float(b["r"])
		var a: float = float(b["alpha"]) * _fade
		draw_arc(pos, r, 0.0, TAU, 24, Color(0.86, 0.98, 1.0, a), 1.8, true)
		draw_arc(pos, r * 0.72, PI * 1.12, PI * 1.45, 8, Color(1.0, 1.0, 1.0, a * 1.3), 1.6, true)

	# 3. Twinkling 4-point diamond sparkles.
	for s in _sparkles:
		var twinkle: float = maxf(0.0, sin(_time * float(s["speed"]) + float(s["phase"])))
		twinkle = pow(twinkle, 1.6) * _fade
		if twinkle < 0.04:
			continue
		var pos: Vector2 = s["pos"]
		var d: float = float(s["size"]) * (0.45 + 0.65 * twinkle)
		var inner: float = d * 0.22
		var col: Color = s["color"]
		col.a = 0.85 * twinkle
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0.0, -d),
			pos + Vector2(inner, -inner),
			pos + Vector2(d, 0.0),
			pos + Vector2(inner, inner),
			pos + Vector2(0.0, d),
			pos + Vector2(-inner, inner),
			pos + Vector2(-d, 0.0),
			pos + Vector2(-inner, -inner),
		]), col)
