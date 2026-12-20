class_name PauseMicroscopy
extends Control

## Ambient darkfield microscopy slide footage displayed behind the Pause card.
## Pre-bakes up to 6 unique round strains into SubViewport textures (UPDATE_ONCE)
## and renders all drifting/corner specimens as lightweight Sprite2Ds with zero
## per-frame CanvasGroup FBO switches or vector redraws.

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

const SPRITE_BOKEH_SHADER: Shader = preload("res://shaders/sprite_bokeh.gdshader")
const NUM_COLORS: int = 6
const MAX_STRAIN_SLOTS: int = 6
const BAKE_SIZE: int = 384
const BAKE_RADIUS: float = 120.0


class SpecimenDrawer extends Node2D:
	var shape: int = 0
	var variant: int = 0
	var color_idx: int = 0
	var radius: float = BAKE_RADIUS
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
var _anim_slot: int = 0
var _halo_textures: Array[GradientTexture2D] = []
var _strain_pool: Array[Dictionary] = []
var _drifters: Array[Dictionary] = []
var _corners: Array[Dictionary] = []
var _round_strains: Array[Dictionary] = []
var _featured_slot: int = 0
var _rng := RandomNumberGenerator.new()


func set_round_strains(strains: Array[Dictionary], featured_slot: int = 0) -> void:
	_round_strains = strains.duplicate()
	_featured_slot = clampi(featured_slot, 0, maxi(0, _round_strains.size() - 1))
	if _active:
		_refresh_strain_pool()


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_halo_textures()
	_build_strain_pool()
	_build_specimens()
	_refresh_strain_pool()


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


func _build_strain_pool() -> void:
	_strain_pool.clear()
	for i in range(MAX_STRAIN_SLOTS):
		var vp := SubViewport.new()
		vp.size = Vector2i(BAKE_SIZE, BAKE_SIZE)
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.msaa_2d = Viewport.MSAA_4X
		vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)

		var drawer := SpecimenDrawer.new()
		drawer.position = Vector2(BAKE_SIZE * 0.5, BAKE_SIZE * 0.5)
		drawer.shape = i % 7
		drawer.color_idx = i % NUM_COLORS
		drawer.radius = BAKE_RADIUS
		drawer.phase = float(i) * 1.1
		vp.add_child(drawer)

		_strain_pool.append({
			"vp": vp,
			"drawer": drawer,
		})


func _refresh_strain_pool() -> void:
	if _strain_pool.is_empty():
		return
	var has_round: bool = not _round_strains.is_empty()
	for i in range(_strain_pool.size()):
		var entry: Dictionary = _strain_pool[i]
		var vp: SubViewport = entry["vp"]
		var drawer: SpecimenDrawer = entry["drawer"]
		if has_round:
			var s: Dictionary = _round_strains[i % _round_strains.size()]
			drawer.shape = int(s["shape"])
			drawer.variant = int(s.get("variant", 0))
			drawer.color_idx = int(s["color_idx"])
		else:
			drawer.shape = i % 7
			drawer.variant = 0
			drawer.color_idx = i % NUM_COLORS
		drawer.queue_redraw()
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _make_specimen_nodes(color_idx: int, radius: float) -> Dictionary:
	var halo := Sprite2D.new()
	halo.texture = _halo_textures[color_idx]
	halo.scale = Vector2.ONE * ((radius * 3.4) / 64.0)
	var halo_mat := CanvasItemMaterial.new()
	halo_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = halo_mat
	halo.modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(halo)

	var sprite := Sprite2D.new()
	sprite.texture = (_strain_pool[0]["vp"] as SubViewport).get_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var s_mat := ShaderMaterial.new()
	s_mat.shader = SPRITE_BOKEH_SHADER
	s_mat.set_shader_parameter("blur_px", 1.0)
	s_mat.set_shader_parameter("opacity", 0.0)
	sprite.material = s_mat
	add_child(sprite)

	return {
		"halo": halo,
		"sprite": sprite,
		"s_mat": s_mat,
		"radius": radius,
		"color_idx": color_idx,
	}


func set_active(active: bool, rapid_swarm: bool = false) -> void:
	if active and (not _active or _rapid_swarm != rapid_swarm):
		_rapid_swarm = rapid_swarm
		_pause_elapsed = 0.0
		_refresh_strain_pool()
		_reset_offscreen()
	elif not active:
		_fade = 0.0
		_rapid_swarm = false
		visible = false
	_active = active
	if active:
		visible = true


func _build_specimens() -> void:
	for d in _drifters:
		(d["halo"] as Node).queue_free()
		(d["sprite"] as Node).queue_free()
	for c in _corners:
		(c["halo"] as Node).queue_free()
		(c["sprite"] as Node).queue_free()
	_drifters.clear()
	_corners.clear()

	const DRIFTER_COUNT: int = 24
	for i in range(DRIFTER_COUNT):
		var depth: float = float(i) / float(DRIFTER_COUNT - 1) * 0.72
		var nodes: Dictionary = _make_specimen_nodes(i % NUM_COLORS, _rng.randf_range(40.0, 84.0))
		_drifters.append({
			"halo": nodes["halo"],
			"sprite": nodes["sprite"],
			"s_mat": nodes["s_mat"],
			"radius": nodes["radius"],
			"color_idx": nodes["color_idx"],
			"depth": depth,
			"pos": Vector2.ZERO,
			"vel": Vector2.ZERO,
			"brown_vel": Vector2.ZERO,
			"ang_vel": 0.0,
			"rot": 0.0,
			"bump": 0.0,
			"phase": _rng.randf_range(0.0, TAU),
			"phase_speed": _rng.randf_range(0.25, 0.55),
			"delay": float(i) * 0.9,
			"spawned": false,
		})

	var corner_defs: Array[Dictionary] = [
		{"r": 76.0, "color_idx": 0, "delay": 0.15, "depth": 0.78},
		{"r": 70.0, "color_idx": 1, "delay": 0.55, "depth": 0.85},
		{"r": 74.0, "color_idx": 2, "delay": 0.90, "depth": 0.92},
		{"r": 66.0, "color_idx": 1, "delay": 1.25, "depth": 1.0},
	]
	for idx in range(corner_defs.size()):
		var def: Dictionary = corner_defs[idx]
		var nodes: Dictionary = _make_specimen_nodes(int(def["color_idx"]), float(def["r"]))
		_corners.append({
			"halo": nodes["halo"],
			"sprite": nodes["sprite"],
			"s_mat": nodes["s_mat"],
			"radius": nodes["radius"],
			"color_idx": nodes["color_idx"],
			"depth": float(def["depth"]),
			"idx": idx,
			"phase": float(idx) * 1.4,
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

	var has_round: bool = not _round_strains.is_empty()
	var pool_count: int = _strain_pool.size()
	for i in range(_drifters.size()):
		var d: Dictionary = _drifters[i]
		var halo: Sprite2D = d["halo"]
		var sprite: Sprite2D = d["sprite"]
		var slot: int = 0
		var c_idx: int = i % NUM_COLORS
		if has_round:
			var pick_slot: int = _featured_slot if (i % 2 == 0) else _rng.randi_range(0, _round_strains.size() - 1)
			slot = pick_slot % pool_count
			c_idx = int(_round_strains[pick_slot]["color_idx"])
		else:
			slot = i % pool_count
			c_idx = slot % NUM_COLORS
		var r: float = lerpf(36.0, 82.0, float(d["depth"]) / 0.72) * _rng.randf_range(0.86, 1.12)
		d["radius"] = r
		d["color_idx"] = c_idx
		sprite.texture = (_strain_pool[slot]["vp"] as SubViewport).get_texture()
		halo.texture = _halo_textures[c_idx]
		halo.scale = Vector2.ONE * ((r * 3.2) / 64.0)

		var t_idx: float = float(i) / float(maxi(1, _drifters.size() - 1))
		var wave_span: float = 5.5 if _rapid_swarm else 20.0
		d["delay"] = pow(t_idx, 1.35) * wave_span + _rng.randf_range(0.0, 0.5 if _rapid_swarm else 1.4)
		d["phase"] = _rng.randf_range(0.0, TAU)
		d["phase_speed"] = _rng.randf_range(0.24, 0.58)
		d["brown_vel"] = Vector2.ZERO
		d["ang_vel"] = 0.0
		d["rot"] = _rng.randf_range(-0.30, 0.30)
		d["bump"] = 0.0
		d["spawned"] = false
		sprite.rotation = float(d["rot"])

		var pad: float = r * 1.65
		var my_r: float = r * 1.38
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
				var min_d: float = my_r + float(other["radius"]) * 1.38 + 24.0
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
		sprite.position = start_pos
		halo.position = start_pos

	for c in _corners:
		var idx: int = int(c["idx"])
		var halo: Sprite2D = c["halo"]
		var sprite: Sprite2D = c["sprite"]
		var slot: int = idx % pool_count
		var c_idx: int = idx % NUM_COLORS
		if has_round:
			var pick_slot: int = _featured_slot if idx < 2 else (idx - 1) % _round_strains.size()
			slot = pick_slot % pool_count
			c_idx = int(_round_strains[pick_slot]["color_idx"])
		var r: float = _rng.randf_range(60.0, 86.0)
		c["radius"] = r
		c["color_idx"] = c_idx
		sprite.texture = (_strain_pool[slot]["vp"] as SubViewport).get_texture()
		halo.texture = _halo_textures[c_idx]
		halo.scale = Vector2.ONE * ((r * 3.4) / 64.0)

		c["delay"] = _rng.randf_range(0.08, 1.55)
		c["phase"] = _rng.randf_range(0.0, TAU)
		c["ang_vel"] = 0.0
		c["rot"] = _rng.randf_range(-0.28, 0.28)
		sprite.rotation = float(c["rot"])

		var pad: float = r * 1.85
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
		sprite.position = out_pos
		halo.position = out_pos


func _pick_free_edge_spawn(d: Dictionary, vp: Vector2) -> Vector2:
	var r: float = float(d["radius"])
	var pad: float = r * 1.65
	var my_r: float = r * 1.42
	var best_pos := Vector2(-pad, vp.y * 0.5)
	var best_clearance: float = -1e9
	for _attempt in range(40):
		var side: int = _rng.randi_range(0, 3)
		var candidate: Vector2
		match side:
			0: candidate = Vector2(-pad, _rng.randf_range(60.0, vp.y - 60.0))
			1: candidate = Vector2(vp.x + pad, _rng.randf_range(60.0, vp.y - 60.0))
			2: candidate = Vector2(_rng.randf_range(80.0, vp.x - 80.0), -pad)
			_: candidate = Vector2(_rng.randf_range(80.0, vp.x - 80.0), vp.y + pad)
		var min_clearance: float = 1e9
		for other in _drifters:
			if not bool(other.get("spawned", false)):
				continue
			var min_d: float = my_r + float(other["radius"]) * 1.42 + 24.0
			min_clearance = minf(min_clearance, candidate.distance_to(other["pos"]) - min_d)
		for c in _corners:
			if _pause_elapsed < float(c["delay"]):
				continue
			var pc: Vector2 = (c["sprite"] as Sprite2D).position
			var min_c: float = my_r + float(c["radius"]) * 1.42 + 24.0
			min_clearance = minf(min_clearance, candidate.distance_to(pc) - min_c)
		if min_clearance >= 0.0:
			return candidate
		if min_clearance > best_clearance:
			best_clearance = min_clearance
			best_pos = candidate
	return best_pos


func _process(delta: float) -> void:
	var target: float = 1.0 if _active else 0.0
	_fade = move_toward(_fade, target, delta * (2.6 if _active else 6.0))
	if _fade <= 0.005:
		visible = false
		return
	visible = true

	_pause_elapsed += delta
	# Round-robin animate 1 strain slot per frame (at most one 224x224 SubViewport redraw)
	# so cilia, coils, and lobes stay smooth (~20 Hz per strain) with zero CanvasGroup FBOs.
	if GameConstants.high_graphics and not _strain_pool.is_empty():
		var active_slots: int = mini(MAX_STRAIN_SLOTS, maxi(1, _round_strains.size()))
		var updates_per_frame: int = maxi(1, ceili(float(active_slots) / 3.0))
		for _u in range(updates_per_frame):
			_anim_slot = (_anim_slot + 1) % active_slots
			var entry: Dictionary = _strain_pool[_anim_slot]
			var drawer: SpecimenDrawer = entry["drawer"]
			var vp_slot: SubViewport = entry["vp"]
			drawer.phase = _pause_elapsed * 1.15 + float(_anim_slot) * 1.3
			drawer.flare = 1.0 + sin(drawer.phase) * 0.045
			drawer.queue_redraw()
			vp_slot.render_target_update_mode = SubViewport.UPDATE_ONCE
	var ease_f: float = 1.0 - pow(1.0 - _fade, 2.2)
	var vp: Vector2 = get_viewport_rect().size
	var focal_depth: float = 0.5 + 0.45 * sin(_pause_elapsed * 0.45)
	var sqrt_dt: float = sqrt(maxf(delta, 0.0001))

	# 1. Step drift + Langevin Brownian motion for active specimens.
	for d in _drifters:
		if _pause_elapsed < float(d["delay"]):
			continue
		if not bool(d.get("spawned", false)):
			var spawn_pos: Vector2 = _pick_free_edge_spawn(d, vp)
			var target_pt := Vector2(_rng.randf_range(160.0, vp.x - 160.0), _rng.randf_range(110.0, vp.y - 110.0))
			var speed: float = float(d["vel"].length())
			if speed < 1.0:
				speed = _rng.randf_range(34.0, 62.0) if _rapid_swarm else _rng.randf_range(14.0, 30.0)
			d["pos"] = spawn_pos
			d["vel"] = (target_pt - spawn_pos).normalized() * speed
			d["spawned"] = true
		var r: float = float(d["radius"])
		var mobility: float = sqrt(32.0 / maxf(r, 8.0))
		var b_vel: Vector2 = d["brown_vel"] * exp(-3.4 * delta) + Vector2(
			_rng.randfn(0.0, 26.0 * mobility * sqrt_dt),
			_rng.randfn(0.0, 26.0 * mobility * sqrt_dt)
		)
		d["brown_vel"] = b_vel
		var ang_vel: float = float(d["ang_vel"]) * exp(-2.8 * delta) + _rng.randfn(0.0, 0.45 * mobility * sqrt_dt)
		d["ang_vel"] = ang_vel
		d["rot"] = float(d["rot"]) + ang_vel * delta
		d["bump"] = maxf(0.0, float(d["bump"]) - delta * 2.2)

		var pos: Vector2 = d["pos"] + (d["vel"] + b_vel) * delta
		var vel: Vector2 = d["vel"]
		var margin: float = r * 1.45
		if pos.x < -margin and vel.x < 0.0:
			pos.x = vp.x + margin
		elif pos.x > vp.x + margin and vel.x > 0.0:
			pos.x = -margin
		if pos.y < -margin and vel.y < 0.0:
			pos.y = vp.y + margin
		elif pos.y > vp.y + margin and vel.y > 0.0:
			pos.y = -margin
		d["pos"] = pos
		d["vel"] = vel

	# 2. Smooth fluid repulsion between all active drifters and corner heroes (zero overlap).
	for _iter in range(2):
		for i in range(_drifters.size()):
			var da: Dictionary = _drifters[i]
			if _pause_elapsed < float(da["delay"]):
				continue
			for j in range(i + 1, _drifters.size()):
				var db: Dictionary = _drifters[j]
				if _pause_elapsed < float(db["delay"]):
					continue
				var pa: Vector2 = da["pos"]
				var pb: Vector2 = db["pos"]
				var diff: Vector2 = pb - pa
				var dist: float = diff.length()
				var ra: float = float(da["radius"]) * 1.42
				var rb: float = float(db["radius"]) * 1.42
				var min_dist: float = ra + rb + 18.0
				if dist > 0.001 and dist < min_dist:
					var n: Vector2 = diff / dist
					var pen_ratio: float = (min_dist - dist) / min_dist
					var push_amt: float = minf((min_dist - dist) * 0.35, 3.5)
					var wa: float = rb / (ra + rb)
					var wb: float = ra / (ra + rb)
					da["pos"] = pa - n * push_amt * wa
					db["pos"] = pb + n * push_amt * wb
					if _iter == 0 and float(da["bump"]) <= 0.04 and float(db["bump"]) <= 0.04 and pen_ratio > 0.06:
						da["bump"] = 0.70
						db["bump"] = 0.70
			for c in _corners:
				if _pause_elapsed < float(c["delay"]):
					continue
				var pa: Vector2 = da["pos"]
				var pc: Vector2 = (c["sprite"] as Sprite2D).position
				var diff_c: Vector2 = pa - pc
				var dist_c: float = diff_c.length()
				var min_c: float = (float(da["radius"]) + float(c["radius"])) * 1.42 + 18.0
				if dist_c > 0.001 and dist_c < min_c:
					var push_c: float = minf((min_c - dist_c) * 0.35, 3.5)
					da["pos"] = pa + (diff_c / dist_c) * push_c

	# 3. Apply transforms, halos, and visibility (zero FBO switches!).
	for d in _drifters:
		var sprite: Sprite2D = d["sprite"]
		var halo: Sprite2D = d["halo"]
		var active_now: bool = (_pause_elapsed >= float(d["delay"]))
		sprite.visible = active_now
		halo.visible = active_now
		if not active_now:
			continue
		var pos: Vector2 = d["pos"]
		var depth: float = float(d["depth"])
		var bump: float = float(d["bump"])
		var r: float = float(d["radius"])
		var base_scale: float = r / BAKE_RADIUS

		halo.position = pos
		sprite.position = pos
		var squash: float = 1.0 + sin(bump * PI * 2.0) * 0.05 * bump
		var pulse: float = 1.0 + sin(float(d["phase"]) + _pause_elapsed * float(d["phase_speed"])) * 0.03
		sprite.scale = Vector2(squash * pulse * base_scale, (1.0 / squash) * pulse * base_scale)
		sprite.rotation = float(d["rot"])

		var defocus: float = clampf(absf(depth - focal_depth) * 1.45, 0.0, 1.0)
		halo.scale = Vector2.ONE * ((r * 3.4) / 64.0)
		var focus_alpha: float = lerpf(1.22, 0.56, defocus)
		var alpha: float = clampf(0.28 * focus_alpha * ease_f, 0.0, 0.42)
		var s_mat: ShaderMaterial = d["s_mat"]
		s_mat.set_shader_parameter("blur_px", 0.9 + defocus * 3.6)
		s_mat.set_shader_parameter("opacity", alpha)
		halo.modulate = Color(1.0, 1.0, 1.0, clampf(alpha * 1.05, 0.0, 0.42))

	# 4. Corner hero specimens with gentle Brownian tumble.
	for c in _corners:
		var sprite: Sprite2D = c["sprite"]
		var halo: Sprite2D = c["halo"]
		var delay: float = float(c["delay"])
		var active_now: bool = (_pause_elapsed >= delay)
		sprite.visible = active_now
		halo.visible = active_now
		if not active_now:
			continue
		var depth: float = float(c["depth"])
		var r: float = float(c["radius"])
		var base_scale: float = r / BAKE_RADIUS
		var u: float = clampf((_pause_elapsed - delay) / 3.4, 0.0, 1.0)
		var glide: float = 1.0 - pow(1.0 - u, 2.6)
		var phase: float = float(c["phase"]) + _pause_elapsed * 0.52
		var mobility: float = sqrt(32.0 / maxf(r, 8.0))
		var ang_vel: float = float(c["ang_vel"]) * exp(-2.4 * delta) + _rng.randfn(0.0, 0.34 * mobility * sqrt_dt)
		c["ang_vel"] = ang_vel
		c["rot"] = float(c["rot"]) + ang_vel * delta

		var bob := Vector2(sin(phase * 0.9) * 10.0, cos(phase * 0.7) * 8.0) * glide
		var pos: Vector2 = c["out_pos"].lerp(c["in_pos"], glide) + bob
		halo.position = pos
		sprite.position = pos
		sprite.rotation = float(c["rot"])

		var defocus: float = clampf(absf(depth - focal_depth) * 1.45, 0.0, 1.0)
		var pulse: float = 1.0 + sin(phase) * 0.03
		sprite.scale = Vector2.ONE * (pulse * base_scale)
		halo.scale = Vector2.ONE * ((r * 3.4) / 64.0)
		var focus_alpha: float = lerpf(1.25, 0.58, defocus)
		var alpha: float = clampf(0.38 * focus_alpha * ease_f, 0.0, 0.50)
		var s_mat: ShaderMaterial = c["s_mat"]
		s_mat.set_shader_parameter("blur_px", 0.9 + defocus * 3.6)
		s_mat.set_shader_parameter("opacity", alpha)
		halo.modulate = Color(1.0, 1.0, 1.0, clampf(alpha * 1.05, 0.0, 0.48))
