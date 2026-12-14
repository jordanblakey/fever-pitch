class_name ClearSparkle
extends Control

## Gleaming fast occasional light streaks, twinkling sparkles, and delicate rising soap-bubble clusters.

var _active: bool = false
var _time: float = 0.0
var _fade: float = 0.0
var _gleam_start: float = -1.0
var _gleam_dur: float = 1.28
var _gleam_bands: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _clusters: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_fx()


func set_active(active: bool) -> void:
	if active and not _active:
		_time = 0.0
		_gleam_start = _rng.randf_range(0.6, 1.4)
		_gleam_dur = _rng.randf_range(1.15, 1.45)
		_roll_gleam_bands()
		_build_fx()
	elif not active:
		_fade = 0.0
		visible = false
	_active = active


func _roll_gleam_bands() -> void:
	_gleam_bands.clear()
	# Big wide sharp-edged primary gleam band.
	var main_hw: float = _rng.randf_range(44.0, 92.0)
	_gleam_bands.append({
		"offset": 0.0,
		"hw": main_hw,
		"color": Color(1.0, 1.0, 1.0),
		"alpha": _rng.randf_range(0.14, 0.21),
	})
	# Secondary varied-width sharp band (leading or trailing).
	var side: float = -1.0 if _rng.randf() < 0.65 else 1.0
	var sec_hw: float = _rng.randf_range(16.0, 38.0)
	_gleam_bands.append({
		"offset": side * (main_hw + sec_hw + _rng.randf_range(18.0, 48.0)),
		"hw": sec_hw,
		"color": Color(0.92, 1.0, 0.99),
		"alpha": _rng.randf_range(0.11, 0.18),
	})
	# Optional crisp hairline stripe for extra polish.
	if _rng.randf() < 0.85:
		var thin_hw: float = _rng.randf_range(4.0, 11.0)
		var thin_side: float = -side if _rng.randf() < 0.55 else side
		_gleam_bands.append({
			"offset": thin_side * (main_hw + _rng.randf_range(26.0, 110.0)),
			"hw": thin_hw,
			"color": Color(1.0, 0.98, 0.88),
			"alpha": _rng.randf_range(0.13, 0.22),
		})


func _build_fx() -> void:
	_sparkles.clear()
	_clusters.clear()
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

	_roll_gleam_bands()
	for i in range(22):
		var size_t: float = pow(_rng.randf(), 1.5) # Bias toward smaller glints; 30.0 is max.
		_sparkles.append({
			"pos": Vector2(_rng.randf_range(40.0, vp.x - 40.0), _rng.randf_range(40.0, vp.y - 40.0)),
			"size": lerpf(5.0, 30.0, size_t),
			"cycle": _rng.randf_range(10.0, 20.0),
			"dur": _rng.randf_range(0.19, 0.29),
			"offset": _rng.randf_range(0.0, 20.0),
			"color": palette[i % palette.size()],
		})

	# Build small delicate bubble clusters (singles, pairs, trios kissing at the membrane).
	for i in range(14):
		var count: int = _rng.randi_range(1, 3)
		var base_r: float = _rng.randf_range(4.5, 9.5)
		var members: Array[Dictionary] = []
		var r0: float = base_r
		members.append({"offset": Vector2.ZERO, "r": r0, "tint": _rng.randi_range(0, 2)})
		if count >= 2:
			var r1: float = base_r * _rng.randf_range(0.58, 0.88)
			var a1: float = _rng.randf_range(0.0, TAU)
			# Slight membrane overlap (~86% of sum of radii) makes them share a real kissing wall.
			var d1: float = (r0 + r1) * 0.86
			members.append({"offset": Vector2(cos(a1), sin(a1)) * d1, "r": r1, "tint": _rng.randi_range(0, 2)})
			if count == 3:
				var r2: float = base_r * _rng.randf_range(0.45, 0.72)
				var a2: float = a1 + _rng.randf_range(0.95, 1.35) * (1.0 if _rng.randf() < 0.5 else -1.0)
				var d2: float = (r0 + r2) * 0.86
				members.append({"offset": Vector2(cos(a2), sin(a2)) * d2, "r": r2, "tint": _rng.randi_range(0, 2)})

		_clusters.append({
			"pos": Vector2(_rng.randf_range(50.0, vp.x - 50.0), _rng.randf_range(0.0, vp.y)),
			"speed": _rng.randf_range(22.0, 48.0),
			"sway_phase": _rng.randf_range(0.0, TAU),
			"sway_amp": _rng.randf_range(6.0, 15.0),
			"rot": _rng.randf_range(0.0, TAU),
			"rot_speed": _rng.randf_range(-0.35, 0.35),
			"alpha": _rng.randf_range(0.24, 0.42),
			"members": members,
		})


func _process(delta: float) -> void:
	if not _active:
		return
	visible = true
	_time += delta
	_fade = move_toward(_fade, 1.0, delta * 2.5)
	var vp: Vector2 = size if size.x > 10.0 else Vector2(1280.0, 720.0)
	for cl in _clusters:
		var pos: Vector2 = cl["pos"]
		pos.y -= float(cl["speed"]) * delta
		cl["rot"] = float(cl["rot"]) + float(cl["rot_speed"]) * delta
		if pos.y < -40.0:
			pos.y = vp.y + 40.0
			pos.x = _rng.randf_range(50.0, vp.x - 50.0)
		cl["pos"] = pos
	queue_redraw()


func _draw() -> void:
	if _fade <= 0.005:
		return
	var w: float = size.x
	var h: float = size.y

	# 1. Occasional big wide sharp-edged diagonal gleam with varied arrival timing.
	if _gleam_start < 0.0:
		_gleam_start = _time + _rng.randf_range(0.6, 1.4)
		_gleam_dur = _rng.randf_range(1.15, 1.45)
		_roll_gleam_bands()
	var local_t: float = _time - _gleam_start
	if local_t >= _gleam_dur:
		_gleam_start = _time + _rng.randf_range(2.4, 6.0)
		_gleam_dur = _rng.randf_range(1.15, 1.45)
		_roll_gleam_bands()
		local_t = -1.0
	if local_t >= 0.0 and local_t < _gleam_dur:
		var u: float = local_t / _gleam_dur
		# Ease-in-out cubic: glides slowly near the sides, sweeps noticeably faster across the middle.
		var ease_x: float = 4.0 * u * u * u if u < 0.5 else 1.0 - pow(-2.0 * u + 2.0, 3.0) * 0.5
		var slant: float = h * 0.55
		var cx: float = lerpf(-320.0, w + slant + 320.0, ease_x)
		var env: float = sin(u * PI) * _fade
		for band in _gleam_bands:
			var bx: float = cx + float(band["offset"])
			var hw: float = float(band["hw"])
			var col: Color = band["color"]
			col.a = float(band["alpha"]) * env
			draw_colored_polygon(PackedVector2Array([
				Vector2(bx - hw, 0.0),
				Vector2(bx + hw, 0.0),
				Vector2(bx + hw - slant, h),
				Vector2(bx - hw - slant, h),
			]), col)

	# 2. Delicate thin-film soap-bubble clusters attached at their membranes.
	var film_tints: Array[Color] = [
		Color(0.76, 0.97, 1.0), # Cool cyan film
		Color(1.0, 0.84, 0.96), # Soft rose film
		Color(0.98, 0.96, 0.78), # Warm pearl gold film
	]
	for cl in _clusters:
		var base_pos: Vector2 = cl["pos"]
		base_pos.x += sin(_time * 1.3 + float(cl["sway_phase"])) * float(cl["sway_amp"])
		var rot: float = float(cl["rot"])
		var alpha: float = float(cl["alpha"]) * _fade
		var members: Array = cl["members"]
		for m in members:
			var off: Vector2 = Vector2(m["offset"]).rotated(rot)
			var pos: Vector2 = base_pos + off
			var r: float = float(m["r"])
			var tint: Color = film_tints[int(m["tint"])]
			# Ultra-thin shimmering soap film rim.
			draw_arc(pos, r, 0.0, TAU, 20, Color(tint.r, tint.g, tint.b, alpha), 1.05, true)
			# Tiny crisp specular highlight arc.
			draw_arc(pos, r * 0.70, PI * 1.12, PI * 1.48, 6, Color(1.0, 1.0, 1.0, alpha * 1.25), 1.0, true)

	# 3. Fast, blooming 4-point sparkles with long cardinal streak extensions.
	for s in _sparkles:
		var sc: float = float(s["cycle"])
		var sd: float = float(s["dur"])
		var st: float = fposmod(_time + float(s["offset"]), sc)
		if st >= sd:
			continue
		var su: float = st / sd
		# Snappy pop-in and quick taper so sparkles never linger.
		var twinkle: float = sin(su * PI)
		twinkle = pow(twinkle, 1.35) * _fade
		if twinkle < 0.03:
			continue
		var pos: Vector2 = s["pos"]
		var reach: float = float(s["size"]) * (0.45 + 0.75 * twinkle)
		var long_x: float = reach * 2.15
		var long_y: float = reach * 1.95
		var waist: float = maxf(1.2, reach * 0.09)
		var base_col: Color = s["color"]

		# Soft layered bloom halo behind the sparkle center.
		draw_circle(pos, reach * 0.75, Color(base_col.r, base_col.g, base_col.b, 0.10 * twinkle))
		draw_circle(pos, reach * 0.40, Color(base_col.r, base_col.g, base_col.b, 0.22 * twinkle))
		draw_circle(pos, reach * 0.18, Color(1.0, 1.0, 1.0, 0.55 * twinkle))

		# Long cardinal cross-streak extensions (horizontal + vertical needles).
		var h_col := Color(base_col.r, base_col.g, base_col.b, 0.92 * twinkle)
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0.0, -long_y),
			pos + Vector2(waist, -waist),
			pos + Vector2(long_x, 0.0),
			pos + Vector2(waist, waist),
			pos + Vector2(0.0, long_y),
			pos + Vector2(-waist, waist),
			pos + Vector2(-long_x, 0.0),
			pos + Vector2(-waist, -waist),
		]), h_col)

		# Bright white razor-thin inner core flare.
		var c_len_x: float = long_x * 0.62
		var c_len_y: float = long_y * 0.62
		var c_waist: float = maxf(0.8, waist * 0.48)
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(0.0, -c_len_y),
			pos + Vector2(c_waist, -c_waist),
			pos + Vector2(c_len_x, 0.0),
			pos + Vector2(c_waist, c_waist),
			pos + Vector2(0.0, c_len_y),
			pos + Vector2(-c_waist, c_waist),
			pos + Vector2(-c_len_x, 0.0),
			pos + Vector2(-c_waist, -c_waist),
		]), Color(1.0, 1.0, 1.0, 0.96 * twinkle))
