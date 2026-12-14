class_name ClearSparkle
extends Control

## Gleaming fast occasional light streaks, twinkling sparkles, and delicate rising soap-bubble clusters.

var _active: bool = false
var _time: float = 0.0
var _fade: float = 0.0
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
		_build_fx()
	elif not active:
		_fade = 0.0
		visible = false
	_active = active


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

	for i in range(22):
		_sparkles.append({
			"pos": Vector2(_rng.randf_range(40.0, vp.x - 40.0), _rng.randf_range(40.0, vp.y - 40.0)),
			"size": _rng.randf_range(6.0, 16.0),
			"phase": _rng.randf_range(0.0, TAU),
			"speed": _rng.randf_range(1.5, 3.2),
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

	# 1. Fast, occasional diagonal gleam whipping across the middle of the screen.
	var cycle: float = 4.2
	var sweep_dur: float = 0.62
	var local_t: float = fposmod(_time + 3.4, cycle) # First gleam fires ~0.8s after clear!
	if local_t < sweep_dur:
		var u: float = local_t / sweep_dur
		# S-curve that rockets super fast across the middle (cubic ease-in-out).
		var whip: float = 4.0 * u * u * u if u < 0.5 else 1.0 - pow(-2.0 * u + 2.0, 3.0) * 0.5
		var slant: float = h * 0.55
		var cx: float = lerpf(-260.0, w + slant + 260.0, whip)
		var env: float = sin(u * PI) * _fade
		# Wide soft sheen streak.
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 110.0, 0.0),
			Vector2(cx + 110.0, 0.0),
			Vector2(cx + 110.0 - slant, h),
			Vector2(cx - 110.0 - slant, h),
		]), Color(1.0, 0.99, 0.94, 0.065 * env))
		# Crisp narrow bright streak inside the sweep.
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 18.0, 0.0),
			Vector2(cx + 18.0, 0.0),
			Vector2(cx + 18.0 - slant, h),
			Vector2(cx - 18.0 - slant, h),
		]), Color(1.0, 1.0, 1.0, 0.14 * env))
		# Thin trailing companion glint streak.
		var tx: float = cx - 64.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx - 6.0, 0.0),
			Vector2(tx + 6.0, 0.0),
			Vector2(tx + 6.0 - slant, h),
			Vector2(tx - 6.0 - slant, h),
		]), Color(0.88, 1.0, 0.98, 0.11 * env))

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
