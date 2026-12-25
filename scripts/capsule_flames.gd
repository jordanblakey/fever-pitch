@tool
class_name CapsuleFlames
extends Control

## Cel-shaded glowing shell + rising ember particle system matching the flat comic hero art.

@export_group("Colors & Bands")
@export var col_outer := Color(0.96, 0.30, 0.12, 1.0)
@export var col_mid := Color(1.00, 0.58, 0.14, 1.0)
@export var col_core := Color(1.00, 0.90, 0.32, 1.0)
@export var col_ember_hot := Color(1.00, 0.95, 0.62, 1.0)
@export_range(0.2, 1.0, 0.01) var mid_scale: float = 0.72
@export_range(0.1, 1.0, 0.01) var core_scale: float = 0.50
@export_range(1.0, 2.0, 0.01) var sheath_outer: float = 1.29
@export_range(1.0, 2.0, 0.01) var sheath_mid: float = 1.15
@export_range(1.0, 2.0, 0.01) var sheath_core: float = 1.06
@export_range(0.0, 1.0, 0.01) var halo_alpha: float = 0.24
@export_range(1.1, 2.4, 0.02) var halo_outer_scale: float = 1.88
@export_range(1.1, 2.2, 0.02) var halo_inner_scale: float = 1.53

@export_group("Geometry & Stream")
@export var spine_a := Vector2(0.2351, 0.7946)
@export var spine_b := Vector2(0.5219, 0.4270)
@export_range(0.05, 0.4, 0.002) var capsule_r_norm: float = 0.1826
@export var stream_dir := Vector2(0.58, -0.81)
@export_range(0.0, 300.0, 1.0) var tongue_rate: float = 0.0
@export_range(0.0, 120.0, 1.0) var shard_rate: float = 92.0
@export_range(0.0, 1.0, 0.02) var crown_ratio: float = 0.55
@export_range(0.1, 2.0, 0.05) var crown_arc_rad: float = 1.8
@export_range(-0.5, 0.5, 0.02) var crown_tilt_factor: float = 0.0
@export_range(0.0, 1.0, 0.02) var flank_min_t: float = 0.72
@export_range(0.0, 1.0, 0.02) var flank_max_t: float = 1.0
@export_range(-0.5, 0.5, 0.02) var flank_tilt: float = -0.06

@export_group("Crown Tongues")
@export var crown_speed_min: float = 65.0
@export var crown_speed_max: float = 105.0
@export var crown_life_min: float = 0.22
@export var crown_life_max: float = 0.44
@export var crown_width_min: float = 0.22
@export var crown_width_max: float = 0.34
@export var crown_len_min: float = 0.55
@export var crown_len_max: float = 0.95

@export_group("Flank Tongues")
@export var flank_speed_min: float = 35.0
@export var flank_speed_max: float = 65.0
@export var flank_life_min: float = 0.20
@export var flank_life_max: float = 0.38
@export var flank_width_min: float = 0.18
@export var flank_width_max: float = 0.30
@export var flank_len_min: float = 0.45
@export var flank_len_max: float = 0.80

@export_group("Motion & Flutter")
@export_range(0.0, 0.8, 0.02) var spread_rad: float = 0.0
@export var flutter_min: float = 10.0
@export var flutter_max: float = 24.0
@export_range(0.0, 0.5, 0.01) var vel_boost_scale: float = 0.18

var _rng := RandomNumberGenerator.new()
var _tongues: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _time: float = 0.0
var _spawn_accum: float = 0.0
var _shard_accum: float = 0.0
var _last_global_pos: Vector2 = Vector2.ZERO
var _has_last_pos: bool = false
var _vel_boost: Vector2 = Vector2.ZERO
var _prewarmed: bool = false
var _add_mat: CanvasItemMaterial = null
var _front_layer: Control = null


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ensure_front_layer()
	_sync_parent_size()
	_ensure_prewarmed()


func _ensure_front_layer() -> void:
	if _front_layer != null and is_instance_valid(_front_layer):
		return
	var p: Node = get_parent()
	if p == null:
		return
	_front_layer = Control.new()
	_front_layer.name = "CapsuleEmbersFront"
	_front_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_front_layer.material = _add_mat
	_front_layer.draw.connect(_draw_front_embers)
	p.add_child.call_deferred(_front_layer)


func _sync_parent_size() -> void:
	if anchor_right > 0.0 or anchor_bottom > 0.0:
		return
	var p: Node = get_parent()
	if p is Control:
		var pc: Control = p as Control
		if pc.size.x > 1.0 and pc.size.y > 1.0:
			position = Vector2.ZERO
			size = pc.size


func _ensure_prewarmed() -> void:
	if _prewarmed or size.x <= 1.0 or size.y <= 1.0:
		return
	_prewarmed = true
	if tongue_rate > 0.0:
		for _i in range(10):
			_spawn_tongue(_rng.randf_range(0.0, 0.28))
	for _i in range(52):
		_spawn_shard(_rng.randf_range(0.0, 0.85))


func _process(delta: float) -> void:
	_sync_parent_size()
	_ensure_prewarmed()
	_time += delta
	if not is_visible_in_tree():
		_has_last_pos = false
		return
	var cur_pos: Vector2 = global_position
	if _has_last_pos and delta > 0.0001:
		var inst_vel: Vector2 = (cur_pos - _last_global_pos) / delta
		# Convert world-space motion into a trailing flame push.
		_vel_boost = _vel_boost.lerp((-inst_vel * vel_boost_scale).limit_length(140.0), clampf(delta * 10.0, 0.0, 1.0))
	_last_global_pos = cur_pos
	_has_last_pos = true

	var low_fx: bool = (not Engine.is_editor_hint()) and (GameConstants.is_mobile_web() or not GameConstants.high_graphics)
	var rate_mult: float = 0.45 if low_fx else 1.0
	_spawn_accum += delta * tongue_rate * rate_mult
	while _spawn_accum >= 1.0:
		_spawn_accum -= 1.0
		_spawn_tongue(0.0, 1.15 if low_fx else 1.0)

	_shard_accum += delta * shard_rate * rate_mult
	while _shard_accum >= 1.0:
		_shard_accum -= 1.0
		_spawn_shard(0.0)

	var base_dir: Vector2 = stream_dir.normalized()
	var perp := Vector2(-base_dir.y, base_dir.x)
	for i in range(_tongues.size() - 1, -1, -1):
		var p: Dictionary = _tongues[i]
		p["age"] = float(p["age"]) + delta
		if float(p["age"]) >= float(p["life"]):
			_tongues.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		var wobble: float = sin(_time * float(p["freq"]) + float(p["phase"])) * float(p["flutter"])
		p["pos"] = (p["pos"] as Vector2) + (vel + perp * wobble) * delta

	for i in range(_shards.size() - 1, -1, -1):
		var s: Dictionary = _shards[i]
		s["age"] = float(s["age"]) + delta
		if float(s["age"]) >= float(s["life"]):
			_shards.remove_at(i)
			continue
		var s_wobble: float = sin(_time * float(s["freq"]) + float(s["phase"])) * float(s["drift"])
		s["pos"] = (s["pos"] as Vector2) + ((s["vel"] as Vector2) + perp * s_wobble) * delta

	queue_redraw()
	if _front_layer != null and is_instance_valid(_front_layer):
		_front_layer.queue_redraw()


func _get_capsule_geom() -> Dictionary:
	var sz: Vector2 = size
	var parent_tr := get_parent() as TextureRect
	if parent_tr != null and parent_tr.texture != null and parent_tr.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		var tsz: Vector2 = parent_tr.texture.get_size()
		if tsz.x > 0.0 and tsz.y > 0.0:
			var sc: float = minf(sz.x / tsz.x, sz.y / tsz.y)
			var drawn: Vector2 = tsz * sc
			var off: Vector2 = (sz - drawn) * 0.5
			return {
				"a": off + Vector2(spine_a.x * drawn.x, spine_a.y * drawn.y),
				"b": off + Vector2(spine_b.x * drawn.x, spine_b.y * drawn.y),
				"r": capsule_r_norm * minf(drawn.x, drawn.y),
			}
	return {
		"a": Vector2(spine_a.x * sz.x, spine_a.y * sz.y),
		"b": Vector2(spine_b.x * sz.x, spine_b.y * sz.y),
		"r": capsule_r_norm * minf(sz.x, sz.y),
	}


func _spawn_tongue(pre_age: float, width_mult: float = 1.0) -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	var g: Dictionary = _get_capsule_geom()
	var a: Vector2 = g["a"]
	var b: Vector2 = g["b"]
	var cap_r: float = float(g["r"])

	# Mix central crown emitters (top-right cap) with flank emitters.
	var axis: Vector2 = (b - a).normalized()
	var perp := Vector2(-axis.y, axis.x)
	var spawn_pt: Vector2
	var is_crown: bool = (_rng.randf() < crown_ratio)
	var side_sign: float = -1.0 if _rng.randf() < 0.5 else 1.0
	var tilt: float = 0.0
	if is_crown:
		var ang: float = _rng.randf_range(-crown_arc_rad, crown_arc_rad) * _rng.randf_range(0.30, 1.0)
		var dir_cap: Vector2 = axis.rotated(ang)
		spawn_pt = b + dir_cap * (cap_r * _rng.randf_range(0.20, 0.72))
		tilt = ang * crown_tilt_factor
	else:
		var t_spine: float = _rng.randf_range(flank_min_t, flank_max_t)
		spawn_pt = a.lerp(b, t_spine) + perp * (side_sign * cap_r * _rng.randf_range(0.84, 1.10))
		tilt = side_sign * flank_tilt

	var speed: float = _rng.randf_range(crown_speed_min, crown_speed_max) if is_crown else _rng.randf_range(flank_speed_min, flank_speed_max)
	var spread: float = _rng.randf_range(-spread_rad, spread_rad) + tilt
	var dir: Vector2 = stream_dir.normalized().rotated(spread)
	var vel: Vector2 = dir * speed + _vel_boost
	var life: float = _rng.randf_range(crown_life_min, crown_life_max) if is_crown else _rng.randf_range(flank_life_min, flank_life_max)
	var p := {
		"pos": spawn_pt + vel * pre_age,
		"vel": vel,
		"age": pre_age,
		"life": life,
		"w": (_rng.randf_range(cap_r * crown_width_min, cap_r * crown_width_max) if is_crown else _rng.randf_range(cap_r * flank_width_min, cap_r * flank_width_max)) * width_mult,
		"len": _rng.randf_range(cap_r * crown_len_min, cap_r * crown_len_max) if is_crown else _rng.randf_range(cap_r * flank_len_min, cap_r * flank_len_max),
		"phase": _rng.randf_range(0.0, TAU),
		"freq": _rng.randf_range(16.0, 28.0),
		"flutter": _rng.randf_range(flutter_min, flutter_max),
		"tip_bias": _rng.randf_range(0.82, 1.25) if is_crown else _rng.randf_range(0.72, 1.08),
	}
	_tongues.append(p)


func _spawn_shard(pre_age: float) -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	var g: Dictionary = _get_capsule_geom()
	var a: Vector2 = g["a"]
	var b: Vector2 = g["b"]
	var cap_r: float = float(g["r"])
	var t_spine: float = _rng.randf_range(0.08, 1.0)
	var axis: Vector2 = (b - a).normalized()
	var perp := Vector2(-axis.y, axis.x)
	var side: float = -1.0 if _rng.randf() < 0.5 else 1.0
	var spawn_pt: Vector2
	var is_front: bool = (_rng.randf() < 0.48)
	var roll: float = _rng.randf()
	if roll < 0.12:
		# Surface embers forming directly across the front barrel of the pill.
		spawn_pt = a.lerp(b, _rng.randf_range(0.04, 0.98)) + perp * (_rng.randf_range(-0.86, 0.86) * cap_r)
		is_front = true
	elif roll < 0.62:
		# Center-weighted crown distribution fills the top-middle wake cleanly.
		var ang: float = _rng.randf_range(-1.35, 1.35) * _rng.randf_range(0.0, 1.0)
		spawn_pt = b + axis.rotated(ang) * (cap_r * _rng.randf_range(0.78, 1.25))
	else:
		spawn_pt = a.lerp(b, t_spine) + perp * (side * cap_r * _rng.randf_range(1.05, 1.40))
	var dir: Vector2 = stream_dir.normalized().rotated(_rng.randf_range(-0.20, 0.20))
	var vel: Vector2 = dir * _rng.randf_range(70.0, 155.0) + _vel_boost
	var is_big: bool = (_rng.randf() < 0.22)
	_shards.append({
		"pos": spawn_pt + vel * pre_age,
		"vel": vel,
		"dir": dir,
		"age": pre_age,
		"life": _rng.randf_range(0.50, 1.05),
		"r": _rng.randf_range(2.8, 4.4) if is_big else _rng.randf_range(1.4, 2.6),
		"phase": _rng.randf_range(0.0, TAU),
		"freq": _rng.randf_range(1.8, 4.0),
		"drift": _rng.randf_range(3.0, 9.0),
		"is_front": is_front,
		"twinkle_freq": _rng.randf_range(5.0, 11.0),
	})


# Precomputed unit semicircle offsets (angle PI/2 .. 3*PI/2) for rounded tongue bases.
const ARC_OFFSETS: Array[Vector2] = [
	Vector2(0.0, 1.0),
	Vector2(-0.587785, 0.809017),
	Vector2(-0.951057, 0.309017),
	Vector2(-0.951057, -0.309017),
	Vector2(-0.587785, -0.809017),
	Vector2(0.0, -1.0),
]

var _pts := PackedVector2Array()
var _cols := PackedColorArray()
var _idx := PackedInt32Array()


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	var g: Dictionary = _get_capsule_geom()
	var a: Vector2 = g["a"]
	var b: Vector2 = g["b"]
	var cap_r: float = float(g["r"])
	var fallback_dir: Vector2 = stream_dir.normalized()
	var axis: Vector2 = (b - a).normalized()
	var axis_perp := Vector2(-axis.y, axis.x)

	# Precompute active tongue geometry once instead of 3x inside the pass loop.
	var active_n: int = 0
	var t_pos: Array[Vector2] = []
	var t_dir: Array[Vector2] = []
	var t_w: Array[float] = []
	var t_ln: Array[float] = []
	for p in _tongues:
		var t: float = clampf(float(p["age"]) / float(p["life"]), 0.0, 1.0)
		var taper: float = sin(t * PI) * (1.0 - t * 0.35)
		if taper <= 0.04:
			continue
		var vel: Vector2 = p["vel"]
		var d: Vector2 = vel.normalized() if vel.length_squared() > 1.0 else fallback_dir
		t_pos.append(p["pos"])
		t_dir.append(d)
		t_w.append(float(p["w"]) * taper)
		t_ln.append(float(p["len"]) * (0.65 + 0.55 * taper) * float(p["tip_bias"]))
		active_n += 1

	_pts.clear()
	_cols.clear()
	_idx.clear()

	# Hard-drop style tapered streak during the fast entrance fall.
	var boost_len: float = _vel_boost.length()
	if boost_len > 8.0:
		var streak_amt: float = clampf((boost_len - 8.0) / 110.0, 0.0, 1.0)
		var s_dir: Vector2 = _vel_boost / boost_len
		var s_perp := Vector2(-s_dir.y, s_dir.x)
		var s_origin: Vector2 = (a + b) * 0.5
		var s_len: float = cap_r * lerpf(2.2, 7.8, streak_amt)
		var s_hw: float = cap_r * 1.18
		for sp in [[s_hw, s_len, Color(col_outer.r, col_outer.g, col_outer.b, 0.28 * streak_amt)], [s_hw * 0.68, s_len * 0.78, Color(col_mid.r, col_mid.g, col_mid.b, 0.36 * streak_amt)], [s_hw * 0.36, s_len * 0.54, Color(col_core.r, col_core.g, col_core.b, 0.45 * streak_amt)]]:
			var hw: float = float(sp[0])
			var ln: float = float(sp[1])
			var sc_col: Color = sp[2]
			var tail_col := Color(sc_col.r, sc_col.g, sc_col.b, 0.0)
			var base_v: int = _pts.size()
			_pts.append(s_origin - s_perp * hw)
			_pts.append(s_origin + s_perp * hw)
			_pts.append(s_origin + s_dir * ln + s_perp * (hw * 0.12))
			_pts.append(s_origin + s_dir * ln - s_perp * (hw * 0.12))
			_cols.append(sc_col); _cols.append(sc_col); _cols.append(tail_col); _cols.append(tail_col)
			_idx.append(base_v); _idx.append(base_v + 1); _idx.append(base_v + 2)
			_idx.append(base_v); _idx.append(base_v + 2); _idx.append(base_v + 3)

	# 3-pass cel-shaded glowing shell + subtle flame licks batched into one triangle array.
	var pulse: float = 1.0 + 0.045 * sin(_time * 4.4)
	var pass_cols: Array[Color] = [col_outer, col_mid, col_core]
	var pass_scales: Array[float] = [1.00, mid_scale, core_scale]
	var pass_sheaths: Array[float] = [sheath_outer * pulse, sheath_mid * pulse, sheath_core * (1.0 + (pulse - 1.0) * 0.6)]

	for pi in range(3):
		var col: Color = pass_cols[pi]
		var sc: float = pass_scales[pi]
		var sheath_r: float = cap_r * pass_sheaths[pi]
		_batch_capsule_sheath(a, b, axis_perp * sheath_r, sheath_r, col)
		for ti in range(active_n):
			_batch_flame_tongue(t_pos[ti], t_dir[ti], t_w[ti] * sc, t_ln[ti] * sc, col)

	# Background embers (only non-front particles).
	for s in _shards:
		if bool(s["is_front"]):
			continue
		var t: float = clampf(float(s["age"]) / float(s["life"]), 0.0, 1.0)
		var fade: float = (1.0 - t * t) * minf(1.0, t * 7.0)
		if fade <= 0.04:
			continue
		var twinkle: float = 0.85 + 0.15 * sin(_time * float(s["twinkle_freq"]) + float(s["phase"]))
		var r: float = float(s["r"]) * (0.45 + 0.55 * fade) * twinkle
		var p: Vector2 = s["pos"]
		_batch_circle(p, r * 1.95, Color(col_outer.r, col_outer.g, col_outer.b, fade * 0.85), 12)
		_batch_circle(p, r * 1.00, Color(col_core.r, col_core.g, col_core.b, fade), 10)

	if not _idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _idx, _pts, _cols)


func _draw_front_embers() -> void:
	if _front_layer == null:
		return
	var f_pts := PackedVector2Array()
	var f_cols := PackedColorArray()
	var f_idx := PackedInt32Array()
	for s in _shards:
		if not bool(s["is_front"]):
			continue
		var t: float = clampf(float(s["age"]) / float(s["life"]), 0.0, 1.0)
		var fade: float = (1.0 - t * t) * minf(1.0, t * 7.0)
		if fade <= 0.04:
			continue
		var twinkle: float = 0.85 + 0.15 * sin(_time * float(s["twinkle_freq"]) + float(s["phase"]))
		var r: float = float(s["r"]) * (0.45 + 0.55 * fade) * twinkle
		var p: Vector2 = s["pos"]
		_batch_circle_into(f_pts, f_cols, f_idx, p, r * 2.1, Color(col_outer.r, col_outer.g, col_outer.b, fade * 0.70), 12)
		_batch_circle_into(f_pts, f_cols, f_idx, p, r * 0.95, Color(col_core.r, col_core.g, col_core.b, fade * 0.95), 10)
	if not f_idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_front_layer.get_canvas_item(), f_idx, f_pts, f_cols)


func _batch_circle_into(pts: PackedVector2Array, cols: PackedColorArray, idx: PackedInt32Array, center: Vector2, r: float, col: Color, segs: int = 12) -> void:
	var base_v: int = pts.size()
	pts.append(center)
	cols.append(col)
	var step: float = TAU / float(segs)
	for i in range(segs):
		var ang: float = float(i) * step
		pts.append(center + Vector2(cos(ang), sin(ang)) * r)
		cols.append(col)
		var nxt: int = 1 if i == segs - 1 else i + 2
		idx.append(base_v)
		idx.append(base_v + i + 1)
		idx.append(base_v + nxt)


func _batch_circle(center: Vector2, r: float, col: Color, segs: int = 40) -> void:
	var base_v: int = _pts.size()
	_pts.append(center)
	_cols.append(col)
	var step: float = TAU / float(segs)
	for i in range(segs):
		var ang: float = float(i) * step
		_pts.append(center + Vector2(cos(ang), sin(ang)) * r)
		_cols.append(col)
		var nxt: int = 1 if i == segs - 1 else i + 2
		_idx.append(base_v)
		_idx.append(base_v + i + 1)
		_idx.append(base_v + nxt)


func _batch_stadium(a: Vector2, b: Vector2, r: float, col: Color, half_segs: int = 20) -> void:
	# Single seamless fan polygon (no overlapping internal edges when alpha < 1.0).
	var axis: Vector2 = (b - a).normalized()
	var perp := Vector2(-axis.y, axis.x)
	var base_v: int = _pts.size()
	_pts.append((a + b) * 0.5)
	_cols.append(col)
	var perim_start: int = _pts.size()
	for i in range(half_segs + 1):
		var ang: float = lerpf(-PI * 0.5, PI * 0.5, float(i) / float(half_segs))
		_pts.append(b + (axis * cos(ang) + perp * sin(ang)) * r)
		_cols.append(col)
	for i in range(half_segs + 1):
		var ang: float = lerpf(PI * 0.5, PI * 1.5, float(i) / float(half_segs))
		_pts.append(a + (axis * cos(ang) + perp * sin(ang)) * r)
		_cols.append(col)
	var count: int = _pts.size() - perim_start
	for i in range(count):
		_idx.append(base_v)
		_idx.append(perim_start + i)
		_idx.append(perim_start + ((i + 1) % count))


func _batch_capsule_sheath(a: Vector2, b: Vector2, perp: Vector2, r: float, col: Color) -> void:
	_batch_circle(a, r, col)
	_batch_circle(b, r, col)
	var base_v: int = _pts.size()
	_pts.append(a - perp)
	_pts.append(b - perp)
	_pts.append(b + perp)
	_pts.append(a + perp)
	_cols.append(col); _cols.append(col); _cols.append(col); _cols.append(col)
	_idx.append(base_v); _idx.append(base_v + 1); _idx.append(base_v + 2)
	_idx.append(base_v); _idx.append(base_v + 2); _idx.append(base_v + 3)


func _batch_flame_tongue(base: Vector2, dir: Vector2, half_w: float, length: float, col: Color) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var r: float = half_w * 0.85
	var tip: Vector2 = base + dir * length
	var mid: Vector2 = base + dir * (length * 0.35)
	var base_v: int = _pts.size()
	_pts.append(base)
	_cols.append(col)
	for off in ARC_OFFSETS:
		_pts.append(base + dir * (off.x * r) + perp * (off.y * r))
		_cols.append(col)
	_pts.append(mid - perp * (half_w * 0.65))
	_pts.append(tip)
	_pts.append(mid + perp * (half_w * 0.65))
	_cols.append(col); _cols.append(col); _cols.append(col)
	# 9 perimeter vertices (1..9) fanned around center (0).
	for i in range(1, 9):
		_idx.append(base_v)
		_idx.append(base_v + i)
		_idx.append(base_v + i + 1)
	_idx.append(base_v)
	_idx.append(base_v + 9)
	_idx.append(base_v + 1)
