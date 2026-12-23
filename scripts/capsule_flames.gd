@tool
class_name CapsuleFlames
extends Control

## Cel-shaded 3-band particle flame system matching the flat comic style of the hero art.

@export_group("Colors & Bands")
@export var col_outer := Color(0.94, 0.28, 0.11, 1.0)
@export var col_mid := Color(1.00, 0.55, 0.12, 1.0)
@export var col_core := Color(1.00, 0.87, 0.26, 1.0)
@export_range(0.2, 1.0, 0.01) var mid_scale: float = 0.74
@export_range(0.1, 1.0, 0.01) var core_scale: float = 0.52
@export_range(1.0, 2.0, 0.01) var sheath_outer: float = 1.33
@export_range(1.0, 2.0, 0.01) var sheath_mid: float = 1.21
@export_range(1.0, 2.0, 0.01) var sheath_core: float = 1.11

@export_group("Geometry & Stream")
@export var spine_a := Vector2(0.261, 0.802)
@export var spine_b := Vector2(0.526, 0.421)
@export_range(0.05, 0.4, 0.002) var capsule_r_norm: float = 0.156
@export var stream_dir := Vector2(0.58, -0.81)
@export_range(10.0, 300.0, 1.0) var tongue_rate: float = 300.0
@export_range(0.0, 80.0, 1.0) var shard_rate: float = 80.0
@export_range(0.0, 1.0, 0.02) var crown_ratio: float = 0.34
@export_range(0.1, 2.0, 0.05) var crown_arc_rad: float = 2.0
@export_range(-0.5, 0.5, 0.02) var crown_tilt_factor: float = 0.0
@export_range(0.0, 1.0, 0.02) var flank_min_t: float = 1.0
@export_range(0.0, 1.0, 0.02) var flank_max_t: float = 1.0
@export_range(-0.5, 0.5, 0.02) var flank_tilt: float = -0.08

@export_group("Crown Tongues")
@export var crown_speed_min: float = 150.0
@export var crown_speed_max: float = 200.0
@export var crown_life_min: float = 0.3
@export var crown_life_max: float = 0.7
@export var crown_width_min: float = 0.35
@export var crown_width_max: float = 0.5
@export var crown_len_min: float = 1.0
@export var crown_len_max: float = 2.0

@export_group("Flank Tongues")
@export var flank_speed_min: float = 60.0
@export var flank_speed_max: float = 110.0
@export var flank_life_min: float = 0.3
@export var flank_life_max: float = 0.6
@export var flank_width_min: float = 0.25
@export var flank_width_max: float = 0.5
@export var flank_len_min: float = 1.0
@export var flank_len_max: float = 2.0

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


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	_sync_parent_size()
	_ensure_prewarmed()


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
	for _i in range(42):
		_spawn_tongue(_rng.randf_range(0.0, 0.35))
	for _i in range(10):
		_spawn_shard(_rng.randf_range(0.0, 0.45))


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
		s["pos"] = (s["pos"] as Vector2) + (s["vel"] as Vector2) * delta

	queue_redraw()


func _spawn_tongue(pre_age: float, width_mult: float = 1.0) -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	var a: Vector2 = Vector2(spine_a.x * sz.x, spine_a.y * sz.y)
	var b: Vector2 = Vector2(spine_b.x * sz.x, spine_b.y * sz.y)
	var cap_r: float = capsule_r_norm * minf(sz.x, sz.y)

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
	var a: Vector2 = Vector2(spine_a.x * sz.x, spine_a.y * sz.y)
	var b: Vector2 = Vector2(spine_b.x * sz.x, spine_b.y * sz.y)
	var cap_r: float = capsule_r_norm * minf(sz.x, sz.y)
	var t_spine: float = _rng.randf_range(0.05, 0.92)
	var axis: Vector2 = (b - a).normalized()
	var perp := Vector2(-axis.y, axis.x)
	var side: float = -1.0 if _rng.randf() < 0.5 else 1.0
	var spawn_pt: Vector2 = a.lerp(b, t_spine) + perp * (side * cap_r * _rng.randf_range(1.18, 1.55))
	var dir: Vector2 = stream_dir.normalized().rotated(_rng.randf_range(-0.28, 0.28))
	var vel: Vector2 = dir * _rng.randf_range(130.0, 230.0) + _vel_boost
	_shards.append({
		"pos": spawn_pt + vel * pre_age,
		"vel": vel,
		"dir": dir,
		"age": pre_age,
		"life": _rng.randf_range(0.22, 0.44),
		"w": _rng.randf_range(2.2, 4.2),
		"len": _rng.randf_range(9.0, 18.0),
		"is_yellow": _rng.randf() < 0.35,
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
	var a: Vector2 = Vector2(spine_a.x * sz.x, spine_a.y * sz.y)
	var b: Vector2 = Vector2(spine_b.x * sz.x, spine_b.y * sz.y)
	var cap_r: float = capsule_r_norm * minf(sz.x, sz.y)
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

	# 3-pass cel-shaded rendering batched into one triangle array.
	var pass_cols: Array[Color] = [col_outer, col_mid, col_core]
	var pass_scales: Array[float] = [1.00, mid_scale, core_scale]
	var pass_sheaths: Array[float] = [sheath_outer, sheath_mid, sheath_core]

	for pi in range(3):
		var col: Color = pass_cols[pi]
		var sc: float = pass_scales[pi]
		var sheath_r: float = cap_r * pass_sheaths[pi]
		_batch_capsule_sheath(a, b, axis_perp * sheath_r, sheath_r, col)
		for ti in range(active_n):
			_batch_flame_tongue(t_pos[ti], t_dir[ti], t_w[ti] * sc, t_ln[ti] * sc, col)

	# Detached comic flame shards.
	for s in _shards:
		var t: float = clampf(float(s["age"]) / float(s["life"]), 0.0, 1.0)
		var sc: float = (1.0 - t) * minf(1.0, t * 5.0)
		if sc <= 0.05:
			continue
		var col: Color = col_core if bool(s["is_yellow"]) else col_outer
		var dir: Vector2 = s["dir"]
		var perp := Vector2(-dir.y, dir.x)
		var p: Vector2 = s["pos"]
		var hl: float = float(s["len"]) * 0.5 * sc
		var hw: float = float(s["w"]) * 0.5 * sc
		var base_v: int = _pts.size()
		_pts.append(p + dir * hl)
		_pts.append(p + perp * hw)
		_pts.append(p - dir * hl)
		_pts.append(p - perp * hw)
		_cols.append(col); _cols.append(col); _cols.append(col); _cols.append(col)
		_idx.append(base_v); _idx.append(base_v + 1); _idx.append(base_v + 2)
		_idx.append(base_v); _idx.append(base_v + 2); _idx.append(base_v + 3)

	if not _idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _idx, _pts, _cols)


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
