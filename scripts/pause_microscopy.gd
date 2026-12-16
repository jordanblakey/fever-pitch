class_name PauseMicroscopy
extends Control

## Ambient darkfield microscopy slide footage displayed behind the Pause card.
## Uses per-specimen CanvasGroups with live mipmapped radial bokeh blur, soft
## additive glow halos, Stokes-Einstein Brownian motion, smooth fluid collisions,
## and an oscillating focal plane sweep — showcasing the current round's strains.

@export_group("Inner Glow")
@export_range(0.0, 3.0, 0.05) var inner_glow_intensity: float = 0.4:
	set(v):
		inner_glow_intensity = v
		GameConstants.microscopy_inner_glow = v
@export_range(0.2, 2.5, 0.05) var inner_glow_size: float = 0.2:
	set(v):
		inner_glow_size = v
		GameConstants.microscopy_glow_size = v
@export_range(0.0, 1.5, 0.05) var inner_glow_spread: float = 1.5:
	set(v):
		inner_glow_spread = v
		GameConstants.microscopy_glow_spread = v
@export var inner_glow_tint: Color = Color(1.0, 1.0, 1.0, 0.0):
	set(v):
		inner_glow_tint = v
		GameConstants.microscopy_glow_tint = v

const GROUP_BOKEH_SHADER: Shader = preload("res://shaders/canvas_group_bokeh.gdshader")
const NUM_COLORS: int = 3

class SpecimenDrawer extends Node2D:
	var shape: int = 0
	var variant: int = 0
	var color_idx: int = 0
	var radius: float = 70.0
	var phase: float = 0.0
	var flare: float = 1.0

	func _draw() -> void:
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]
		Strains.draw_shape(self, Vector2.ZERO, radius, col, dark, light, shape, phase, flare, 0, false, variant, true)

var _active: bool = false
var _rapid_swarm: bool = false
var _fade: float = 0.0
var _pause_elapsed: float = 0.0
var _redraw_timer: float = 0.0
var _halo_textures: Array[GradientTexture2D] = []
var _drifters: Array[Dictionary] = []
var _corners: Array[Dictionary] = []
var _round_strains: Array[Dictionary] = []
var _featured_slot: int = 0
var _rng := RandomNumberGenerator.new()


func set_round_strains(strains: Array[Dictionary], featured_slot: int = 0) -> void:
	_round_strains = strains.duplicate()
	_featured_slot = clampi(featured_slot, 0, maxi(0, _round_strains.size() - 1))


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_halo_textures()
	_build_specimens()


func _build_halo_textures() -> void:
	_halo_textures.clear()
	for c_idx in range(NUM_COLORS):
		var col: Color = GameConstants.COLORS[c_idx]
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.42, 0.78, 1.0])
		grad.colors = PackedColorArray([
			Color(col.r, col.g, col.b, 0.45),
			Color(col.r, col.g, col.b, 0.25),
			Color(col.r, col.g, col.b, 0.08),
			Color(col.r, col.g, col.b, 0.0),
		])
		var tex := GradientTexture2D.new()
		tex.width = 64
		tex.height = 64
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.gradient = grad
		_halo_textures.append(tex)


func _make_specimen_nodes(shape: int, color_idx: int, radius: float, phase: float) -> Dictionary:
	var halo := Sprite2D.new()
	halo.texture = _halo_textures[color_idx]
	halo.scale = Vector2.ONE * ((radius * 3.4) / 64.0)
	var halo_mat := CanvasItemMaterial.new()
	halo_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = halo_mat
	halo.modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(halo)

	# Native CanvasGroup flattens each specimen into one seamless layer before fading alpha,
	# eliminating internal dark/shape overlaps with zero custom shader overhead!
	var group := CanvasGroup.new()
	group.use_mipmaps = false
	group.fit_margin = 22.0
	group.clear_margin = 22.0
	group.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(group)

	var drawer := SpecimenDrawer.new()
	drawer.shape = shape
	drawer.color_idx = color_idx
	drawer.radius = radius
	drawer.phase = phase
	group.add_child(drawer)

	return {
		"halo": halo,
		"group": group,
		"group_mat": null,
		"node": drawer,
	}


func set_active(active: bool, rapid_swarm: bool = false) -> void:
	if active and (not _active or _rapid_swarm != rapid_swarm):
		# Every pause/overflow starts fresh with specimens drifting in from off-screen!
		_rapid_swarm = rapid_swarm
		_pause_elapsed = 0.0
		_reset_offscreen()
	elif not active:
		# Hide immediately on unpause so giant viruses never briefly flash unblurred.
		_fade = 0.0
		_rapid_swarm = false
		visible = false
	_active = active


func _build_specimens() -> void:
	for child in get_children():
		child.queue_free()
	_drifters.clear()
	_corners.clear()

	# 24 meandering background specimens on desktop (8 on WebGL for smooth 60 FPS FBO budget)
	# sorted back-to-front across depth 0.0 -> 0.72.
	var drifter_count: int = 8 if OS.has_feature("web") else 24
	for i in range(drifter_count):
		var depth: float = float(i) / float(maxi(1, drifter_count - 1)) * 0.72
		var nodes: Dictionary = _make_specimen_nodes(i % 7, i % 3, _rng.randf_range(40.0, 84.0), _rng.randf_range(0.0, TAU))
		_drifters.append({
			"halo": nodes["halo"],
			"group": nodes["group"],
			"group_mat": nodes["group_mat"],
			"node": nodes["node"],
			"depth": depth,
			"pos": Vector2.ZERO,
			"vel": Vector2.ZERO,
			"brown_vel": Vector2.ZERO,
			"ang_vel": 0.0,
			"rot": 0.0,
			"bump": 0.0,
			"phase": (nodes["node"] as SpecimenDrawer).phase,
			"phase_speed": _rng.randf_range(0.25, 0.55),
			"delay": float(i) * 0.9,
		})

	# 4 corner hero specimens closer to the lens (depth 0.78 -> 1.0).
	var corner_defs: Array[Dictionary] = [
		{"r": 76.0, "shape": 0, "color_idx": 0, "delay": 0.15, "depth": 0.78},
		{"r": 70.0, "shape": 1, "color_idx": 1, "delay": 0.55, "depth": 0.85},
		{"r": 74.0, "shape": 2, "color_idx": 2, "delay": 0.90, "depth": 0.92},
		{"r": 66.0, "shape": 5, "color_idx": 1, "delay": 1.25, "depth": 1.0},
	]
	for idx in range(corner_defs.size()):
		var def: Dictionary = corner_defs[idx]
		var nodes: Dictionary = _make_specimen_nodes(int(def["shape"]), int(def["color_idx"]), float(def["r"]), float(idx) * 1.4)
		_corners.append({
			"halo": nodes["halo"],
			"group": nodes["group"],
			"group_mat": nodes["group_mat"],
			"node": nodes["node"],
			"depth": float(def["depth"]),
			"idx": idx,
			"phase": (nodes["node"] as SpecimenDrawer).phase,
			"ang_vel": 0.0,
			"rot": 0.0,
			"delay": float(def["delay"]),
			"out_pos": Vector2.ZERO,
			"in_pos": Vector2.ZERO,
		})

	_reset_offscreen()


func _reset_offscreen() -> void:
	var vp := Vector2(1280.0, 720.0)
	if is_inside_tree():
		var rect_sz: Vector2 = get_viewport_rect().size
		if rect_sz.x > 10.0 and rect_sz.y > 10.0:
			vp = rect_sz

	# Randomize positions, sizes, and delays — showcasing this round's strains (led by the featured strain!).
	var has_round: bool = not _round_strains.is_empty()
	for i in range(_drifters.size()):
		var d: Dictionary = _drifters[i]
		var node: SpecimenDrawer = d["node"]
		var halo: Sprite2D = d["halo"]
		var group: Node2D = d["group"]
		if has_round:
			var pick_slot: int = _featured_slot if (i % 2 == 0) else _rng.randi_range(0, _round_strains.size() - 1)
			var s: Dictionary = _round_strains[pick_slot]
			node.shape = int(s["shape"])
			node.variant = int(s.get("variant", 0))
			node.color_idx = int(s["color_idx"])
		else:
			node.shape = _rng.randi_range(0, 6)
			node.variant = 0
			node.color_idx = _rng.randi_range(0, 2)
		node.radius = lerpf(36.0, 82.0, float(d["depth"]) / 0.72) * _rng.randf_range(0.86, 1.12)
		halo.texture = _halo_textures[node.color_idx]
		halo.scale = Vector2.ONE * ((node.radius * 3.2) / 64.0)

		# Staggered wave entrance: rapid outbreak on Game Over, gradual colony on Pause.
		var t_idx: float = float(i) / float(maxi(1, _drifters.size() - 1))
		var wave_span: float = 5.5 if _rapid_swarm else 20.0
		d["delay"] = pow(t_idx, 1.35) * wave_span + _rng.randf_range(0.0, 0.5 if _rapid_swarm else 1.4)
		d["phase"] = _rng.randf_range(0.0, TAU)
		d["phase_speed"] = _rng.randf_range(0.24, 0.58)
		d["brown_vel"] = Vector2.ZERO
		d["ang_vel"] = 0.0
		d["rot"] = _rng.randf_range(-0.30, 0.30)
		d["bump"] = 0.0
		node.rotation = float(d["rot"])

		var pad: float = node.radius * 1.65
		var my_r: float = node.radius * 1.38
		var start_pos := Vector2(-pad, 100.0)
		for _attempt in range(24):
			var side: int = _rng.randi_range(0, 3)
			var candidate: Vector2
			match side:
				0: candidate = Vector2(-pad, _rng.randf_range(60.0, vp.y - 60.0))
				1: candidate = Vector2(vp.x + pad, _rng.randf_range(60.0, vp.y - 60.0))
				2: candidate = Vector2(_rng.randf_range(80.0, vp.x - 80.0), -pad)
				_: candidate = Vector2(_rng.randf_range(80.0, vp.x - 80.0), vp.y + pad)
			var overlaps: bool = false
			for j in range(i):
				var other: Dictionary = _drifters[j]
				var other_node: SpecimenDrawer = other["node"]
				var min_d: float = my_r + other_node.radius * 1.38 + 24.0
				if candidate.distance_to(other["pos"]) < min_d:
					overlaps = true
					break
			start_pos = candidate
			if not overlaps:
				break
		var target_pt := Vector2(_rng.randf_range(160.0, vp.x - 160.0), _rng.randf_range(110.0, vp.y - 110.0))
		var speed: float = _rng.randf_range(34.0, 62.0) if _rapid_swarm else _rng.randf_range(14.0, 30.0)
		d["pos"] = start_pos
		d["vel"] = (target_pt - start_pos).normalized() * speed
		group.position = start_pos
		halo.position = start_pos

	for c in _corners:
		var idx: int = int(c["idx"])
		var node: SpecimenDrawer = c["node"]
		var halo: Sprite2D = c["halo"]
		var group: Node2D = c["group"]
		if has_round:
			var pick_slot: int = _featured_slot if idx < 2 else (idx - 1) % _round_strains.size()
			var s: Dictionary = _round_strains[pick_slot]
			node.shape = int(s["shape"])
			node.variant = int(s.get("variant", 0))
			node.color_idx = int(s["color_idx"])
		else:
			node.shape = _rng.randi_range(0, 6)
			node.variant = 0
			node.color_idx = _rng.randi_range(0, 2)
		node.radius = _rng.randf_range(60.0, 86.0)
		halo.texture = _halo_textures[node.color_idx]
		halo.scale = Vector2.ONE * ((node.radius * 3.4) / 64.0)

		c["delay"] = _rng.randf_range(0.08, 1.55)
		c["phase"] = _rng.randf_range(0.0, TAU)
		c["ang_vel"] = 0.0
		c["rot"] = _rng.randf_range(-0.28, 0.28)
		node.rotation = float(c["rot"])

		var pad: float = node.radius * 1.85
		var jx: float = _rng.randf_range(75.0, 210.0)
		var jy: float = _rng.randf_range(70.0, 175.0)
		var out_pos: Vector2
		var in_pos: Vector2
		match idx:
			0:
				out_pos = Vector2(-pad, -pad)
				in_pos = Vector2(jx, jy)
			1:
				out_pos = Vector2(vp.x + pad, -pad)
				in_pos = Vector2(vp.x - jx, jy)
			2:
				out_pos = Vector2(-pad, vp.y + pad)
				in_pos = Vector2(jx, vp.y - jy)
			_:
				out_pos = Vector2(vp.x + pad, vp.y + pad)
				in_pos = Vector2(vp.x - jx, vp.y - jy)
		c["out_pos"] = out_pos
		c["in_pos"] = in_pos
		group.position = out_pos
		halo.position = out_pos


func _process(delta: float) -> void:
	var target: float = 1.0 if _active else 0.0
	_fade = move_toward(_fade, target, delta * (2.6 if _active else 6.0))
	if _fade <= 0.005:
		visible = false
		return
	visible = true
	if _active:
		_pause_elapsed += delta

	var ease_f: float = 1.0 - pow(1.0 - _fade, 2.2)
	var focal_depth: float = 0.5 + 0.5 * sin(_pause_elapsed * 0.55 - PI * 0.5)
	var sqrt_dt: float = sqrt(maxf(delta, 0.0001))
	var vp: Vector2 = size if size.x > 10.0 else Vector2(1280.0, 720.0)

	# 1. Integrate meandering drift + Langevin Brownian motion for drifters.
	for d in _drifters:
		var node: SpecimenDrawer = d["node"]
		var delay: float = float(d["delay"])
		var mobility: float = sqrt(32.0 / maxf(node.radius, 8.0))
		if _pause_elapsed >= delay:
			var bv: Vector2 = d["brown_vel"]
			var kick_s: float = 28.0 * mobility * sqrt_dt
			bv = bv * exp(-2.8 * delta) + Vector2(_rng.randfn(0.0, kick_s), _rng.randfn(0.0, kick_s))
			d["brown_vel"] = bv

			var pos: Vector2 = d["pos"]
			pos += (d["vel"] + bv) * delta
			var pad: float = node.radius * 1.8
			if pos.x < -pad:
				pos.x = vp.x + pad
			elif pos.x > vp.x + pad:
				pos.x = -pad
			if pos.y < -pad:
				pos.y = vp.y + pad
			elif pos.y > vp.y + pad:
				pos.y = -pad
			d["pos"] = pos

		var ang_vel: float = float(d["ang_vel"]) * exp(-2.4 * delta) + _rng.randfn(0.0, 0.42 * mobility * sqrt_dt)
		d["ang_vel"] = ang_vel
		d["rot"] = float(d["rot"]) + ang_vel * delta
		d["bump"] = maxf(0.0, float(d["bump"]) - delta * 2.0)

	# 2. Smooth fluid repulsion between active meandering specimens (zero jitter).
	for i in range(_drifters.size()):
		var da: Dictionary = _drifters[i]
		if _pause_elapsed < float(da["delay"]):
			continue
		var na: SpecimenDrawer = da["node"]
		var ra: float = na.radius * 1.16
		for j in range(i + 1, _drifters.size()):
			var db: Dictionary = _drifters[j]
			if _pause_elapsed < float(db["delay"]):
				continue
			var nb: SpecimenDrawer = db["node"]
			var rb: float = nb.radius * 1.16
			var pa: Vector2 = da["pos"]
			var pb: Vector2 = db["pos"]
			var diff: Vector2 = pb - pa
			var dist_sq: float = diff.length_squared()
			var min_dist: float = ra + rb
			if dist_sq > 0.001 and dist_sq < min_dist * min_dist:
				var dist: float = sqrt(dist_sq)
				var n: Vector2 = diff / dist
				var pen_ratio: float = (min_dist - dist) / min_dist
				var ma: float = ra * ra
				var mb: float = rb * rb
				var total_m: float = ma + mb
				var wa: float = mb / total_m
				var wb: float = ma / total_m
				var accel: float = (pen_ratio * 220.0 + pen_ratio * pen_ratio * 380.0) * delta
				da["brown_vel"] = (da["brown_vel"] as Vector2) - n * accel * wa
				db["brown_vel"] = (db["brown_vel"] as Vector2) + n * accel * wb
				var push_amt: float = minf((min_dist - dist) * 0.08, 1.8)
				da["pos"] = pa - n * push_amt * wa
				db["pos"] = pb + n * push_amt * wb
				if float(da["bump"]) <= 0.04 and float(db["bump"]) <= 0.04 and pen_ratio > 0.06:
					da["bump"] = 0.70
					db["bump"] = 0.70

	var do_redraw: bool = false
	var redraw_interval: float = 0.066 if OS.has_feature("web") else 0.033
	_redraw_timer += delta
	if _redraw_timer >= redraw_interval: # 30 Hz desktop / 15 Hz WebGL wobble; drift stays 60 FPS!
		_redraw_timer = 0.0
		do_redraw = true

	# 3. Apply transforms, halos, and visibility (group-level CanvasGroup self_modulate.a).
	for d in _drifters:
		var node: SpecimenDrawer = d["node"]
		var group: CanvasGroup = d["group"]
		var halo: Sprite2D = d["halo"]
		var active_now: bool = (_pause_elapsed >= float(d["delay"]))
		group.visible = active_now
		halo.visible = active_now
		if not active_now:
			continue
		var pos: Vector2 = d["pos"]
		var depth: float = float(d["depth"])
		var bump: float = float(d["bump"])

		halo.position = pos
		group.position = pos
		var squash: float = 1.0 + sin(bump * PI * 2.0) * 0.05 * bump
		group.scale = Vector2(squash, 1.0 / squash)
		node.rotation = float(d["rot"])
		node.phase = float(d["phase"]) + _pause_elapsed * float(d["phase_speed"])
		node.flare = 1.0 + sin(node.phase) * 0.04
		if do_redraw:
			node.queue_redraw()

		var defocus: float = clampf(absf(depth - focal_depth) * 1.45, 0.0, 1.0)
		halo.scale = Vector2.ONE * ((node.radius * 3.4) / 64.0)
		var focus_alpha: float = lerpf(1.22, 0.56, defocus)
		var alpha: float = clampf(0.28 * focus_alpha * ease_f, 0.0, 0.42)
		group.self_modulate = Color(1.0, 1.0, 1.0, alpha)
		halo.modulate = Color(1.0, 1.0, 1.0, clampf(alpha * 1.05, 0.0, 0.42))

	# 4. Corner hero specimens with gentle Brownian tumble.
	for c in _corners:
		var node: SpecimenDrawer = c["node"]
		var group: CanvasGroup = c["group"]
		var halo: Sprite2D = c["halo"]
		var delay: float = float(c["delay"])
		var active_now: bool = (_pause_elapsed >= delay)
		group.visible = active_now
		halo.visible = active_now
		if not active_now:
			continue
		var depth: float = float(c["depth"])
		var u: float = clampf((_pause_elapsed - delay) / 3.4, 0.0, 1.0)
		var glide: float = 1.0 - pow(1.0 - u, 2.6)
		var phase: float = float(c["phase"]) + _pause_elapsed * 0.52
		var mobility: float = sqrt(32.0 / maxf(node.radius, 8.0))
		var ang_vel: float = float(c["ang_vel"]) * exp(-2.4 * delta) + _rng.randfn(0.0, 0.34 * mobility * sqrt_dt)
		c["ang_vel"] = ang_vel
		c["rot"] = float(c["rot"]) + ang_vel * delta

		var bob := Vector2(sin(phase * 0.9) * 10.0, cos(phase * 0.7) * 8.0) * glide
		var pos: Vector2 = c["out_pos"].lerp(c["in_pos"], glide) + bob
		halo.position = pos
		group.position = pos
		node.rotation = float(c["rot"])
		node.phase = phase
		node.flare = 1.0 + sin(phase) * 0.045
		if do_redraw:
			node.queue_redraw()

		var defocus: float = clampf(absf(depth - focal_depth) * 1.45, 0.0, 1.0)
		group.scale = Vector2.ONE
		halo.scale = Vector2.ONE * ((node.radius * 3.4) / 64.0)
		var focus_alpha: float = lerpf(1.25, 0.58, defocus)
		var alpha: float = clampf(0.38 * focus_alpha * ease_f, 0.0, 0.50)
		group.self_modulate = Color(1.0, 1.0, 1.0, alpha)
		halo.modulate = Color(1.0, 1.0, 1.0, clampf(alpha * 1.05, 0.0, 0.48))
