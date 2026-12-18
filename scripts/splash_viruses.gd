class_name SplashViruses
extends Control

## Endless parallax backdrop of all 7 pathogen silhouettes (x 3 colors) drawn
## live every frame inside per-specimen CanvasGroups so each virus renders 100%
## opaque first, then composites cleanly with zero internal alpha overlap.
## An oscillating focal plane sweeps back and forth from the furthest viruses
## to the closest, emphasizing whichever depth band is currently in focus.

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
const NUM_SHAPES: int = 7
const NUM_COLORS: int = 3
const MOBILE_BAKE_SIZE: int = 200
const MOBILE_BAKE_RADIUS: float = 56.0

class SpecimenDrawer extends Node2D:
	var shape: int = 0
	var color_idx: int = 0
	var radius: float = 40.0
	var phase: float = 0.0

	func _draw() -> void:
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]
		Strains.draw_shape(self, Vector2.ZERO, radius, col, dark, light, shape, phase, 1.0, 0, false, 0, true)

var _viruses: Array[Dictionary] = []
var _halo_textures: Array[GradientTexture2D] = []
var _time: float = 0.0
var _rng := RandomNumberGenerator.new()
var _initialized_vp: Vector2 = Vector2.ZERO
var _use_baked_sprites: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_use_baked_sprites = GameConstants.is_mobile_web()
	_rng.randomize()
	_build_halo_textures()
	var view_size: Vector2 = size if size.x > 10.0 and size.y > 10.0 else Vector2(1280.0, 720.0)
	_build_field(view_size)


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


func _build_field(vp: Vector2) -> void:
	for v in _viruses:
		var old_halo: Sprite2D = v.get("halo") as Sprite2D
		if old_halo != null:
			old_halo.queue_free()
		var old_grp: Node = v.get("group") as Node
		if old_grp != null:
			old_grp.queue_free()
		var old_vp: SubViewport = v.get("vp") as SubViewport
		if old_vp != null:
			old_vp.queue_free()
	_viruses.clear()
	_initialized_vp = vp

	var total: int = NUM_SHAPES * NUM_COLORS
	var order: Array[int] = []
	for i in range(total):
		order.append(i)
	order.shuffle()

	for k in range(total):
		var depth: float = float(k) / float(total - 1) # 0.0 (furthest) -> 1.0 (closest)
		var idx: int = order[k]
		var shape: int = idx % NUM_SHAPES
		var c_idx: int = int(floor(float(idx) / float(NUM_SHAPES)))

		var radius: float = lerpf(18.0, 92.0, pow(depth, 1.35))
		var speed: float = lerpf(16.0, 72.0, pow(depth, 1.25))
		var base_alpha: float = lerpf(0.20, 0.34, depth)
		var spawn_pos: Vector2 = _pick_free_pos(depth, vp, radius)
		var x_pos: float = spawn_pos.x
		var y_pos: float = spawn_pos.y

		# Soft radial luminescence halo directly behind the clean CanvasGroup silhouette.
		var halo := Sprite2D.new()
		halo.texture = _halo_textures[c_idx]
		halo.position = Vector2(x_pos, y_pos)
		var halo_scale: float = (radius * 3.4) / 64.0
		halo.scale = Vector2.ONE * halo_scale
		var halo_mat := CanvasItemMaterial.new()
		halo_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = halo_mat
		halo.modulate = Color(1.0, 1.0, 1.0, base_alpha * 0.9)
		add_child(halo)

		if _use_baked_sprites:
			# Mobile WebGL: bake once into a SubViewport and draw as a plain Sprite2D (zero CanvasGroup FBOs).
			var sub_vp := SubViewport.new()
			sub_vp.size = Vector2i(MOBILE_BAKE_SIZE, MOBILE_BAKE_SIZE)
			sub_vp.transparent_bg = true
			sub_vp.disable_3d = true
			sub_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
			sub_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			add_child(sub_vp)

			var drawer := SpecimenDrawer.new()
			drawer.position = Vector2(MOBILE_BAKE_SIZE * 0.5, MOBILE_BAKE_SIZE * 0.5)
			drawer.shape = shape
			drawer.color_idx = c_idx
			drawer.radius = MOBILE_BAKE_RADIUS
			drawer.phase = _rng.randf_range(0.0, TAU)
			sub_vp.add_child(drawer)

			var sp := Sprite2D.new()
			sp.texture = sub_vp.get_texture()
			sp.position = Vector2(x_pos, y_pos)
			sp.rotation = _rng.randf_range(-0.30, 0.30)
			sp.scale = Vector2.ONE * (radius / MOBILE_BAKE_RADIUS)
			sp.modulate = Color(1.0, 1.0, 1.0, base_alpha)
			add_child(sp)

			_viruses.append({
				"halo": halo,
				"vp": sub_vp,
				"group": sp,
				"group_mat": null,
				"drawer": drawer,
				"depth": depth,
				"radius": radius,
				"speed": speed,
				"base_alpha": base_alpha,
				"x": x_pos,
				"base_x": x_pos,
				"y": y_pos,
				"vx": 0.0,
				"vy": 0.0,
				"ang_vel": 0.0,
				"phase": drawer.phase,
				"phase_speed": _rng.randf_range(0.55, 1.10),
				"rot": sp.rotation,
				"bump": 0.0,
			})
		else:
			var group := CanvasGroup.new()
			group.position = Vector2(x_pos, y_pos)
			group.use_mipmaps = false
			group.fit_margin = 22.0
			group.clear_margin = 22.0
			var grp_mat := ShaderMaterial.new()
			grp_mat.shader = GROUP_BOKEH_SHADER
			var no_bokeh: bool = not GameConstants.high_graphics
			grp_mat.set_shader_parameter("blur_amount", 0.0)
			grp_mat.set_shader_parameter("opacity", base_alpha)
			grp_mat.set_shader_parameter("tap_count", 1 if no_bokeh else (8 if OS.has_feature("web") else 16))
			group.material = grp_mat
			add_child(group)

			var drawer := SpecimenDrawer.new()
			drawer.shape = shape
			drawer.color_idx = c_idx
			drawer.radius = radius
			drawer.phase = _rng.randf_range(0.0, TAU)
			drawer.rotation = _rng.randf_range(-0.30, 0.30)
			group.add_child(drawer)

			_viruses.append({
				"halo": halo,
				"group": group,
				"group_mat": grp_mat,
				"drawer": drawer,
				"depth": depth,
				"radius": radius,
				"speed": speed,
				"base_alpha": base_alpha,
				"x": x_pos,
				"base_x": x_pos,
				"y": y_pos,
				"vx": 0.0,
				"vy": 0.0,
				"ang_vel": 0.0,
				"phase": drawer.phase,
				"phase_speed": _rng.randf_range(0.55, 1.10),
				"rot": drawer.rotation,
				"bump": 0.0,
			})


func _pick_free_pos(depth: float, vp: Vector2, radius: float, fixed_y: float = -9999.0) -> Vector2:
	var best := Vector2(_pick_x(depth, vp.x, radius), _rng.randf_range(-radius, vp.y + radius) if fixed_y < -5000.0 else fixed_y)
	for _attempt in range(28):
		var cx: float = _pick_x(depth, vp.x, radius)
		var cy: float = _rng.randf_range(-radius, vp.y + radius) if fixed_y < -5000.0 else fixed_y
		var cand := Vector2(cx, cy)
		var ok: bool = true
		for other in _viruses:
			var min_d: float = (radius + float(other["radius"])) * 1.42 + 16.0
			if cand.distance_to(Vector2(float(other["x"]), float(other["y"]))) < min_d:
				ok = false
				break
		if ok:
			return cand
	return best


func _pick_x(depth: float, vp_w: float, radius: float) -> float:
	if depth > 0.72:
		# Bias closest large specimens toward the left/right edges to frame the title.
		if _rng.randf() < 0.5:
			return _rng.randf_range(radius * 0.35, vp_w * 0.30)
		return _rng.randf_range(vp_w * 0.70, vp_w - radius * 0.35)
	return _rng.randf_range(radius * 0.6, vp_w - radius * 0.6)


func _process(delta: float) -> void:
	_time += delta
	var vp: Vector2 = size
	if vp.x < 10.0 or vp.y < 10.0:
		return
	if _initialized_vp.distance_to(vp) > 2.0:
		_build_field(vp)

	# Smoothly oscillate the focal plane between furthest (0.0) and closest (1.0).
	var focal_depth: float = 0.5 + 0.5 * sin(_time * 0.42 - PI * 0.5)
	var center_x: float = vp.x * 0.5

	# 1. Integrate upward parallax drift + Langevin Brownian motion (Stokes-Einstein scaling).
	var sqrt_dt: float = sqrt(maxf(delta, 0.0001))
	for v in _viruses:
		var r: float = float(v["radius"])
		var depth: float = float(v["depth"])
		# Smaller particles experience livelier thermal kicks (~ 1 / sqrt(r)); large ones feel heavy.
		var mobility: float = sqrt(28.0 / maxf(r, 8.0))
		var kick_strength: float = 34.0 * mobility * sqrt_dt
		var vx: float = float(v["vx"]) * exp(-2.8 * delta) + _rng.randfn(0.0, kick_strength)
		var vy: float = float(v["vy"]) * exp(-2.8 * delta) + _rng.randfn(0.0, kick_strength * 0.72)
		var ang_vel: float = float(v["ang_vel"]) * exp(-2.4 * delta) + _rng.randfn(0.0, 0.52 * mobility * sqrt_dt)

		var x: float = float(v["base_x"]) + vx * delta
		var y: float = float(v["y"]) - float(v["speed"]) * delta + vy * delta
		if y < -r * 1.8:
			y = vp.y + r * 1.8
			x = _pick_free_pos(depth, vp, r, y).x
			vx = 0.0
			vy = 0.0
			ang_vel = 0.0
		# Soft spring push back inside left & right edges instead of hard bounce.
		var margin: float = r * 0.45
		if x < margin:
			vx += (margin - x) * 4.5 * delta
		elif x > vp.x - margin:
			vx -= (x - (vp.x - margin)) * 4.5 * delta

		v["base_x"] = x
		v["y"] = y
		v["vx"] = vx
		v["vy"] = vy
		v["ang_vel"] = ang_vel
		v["rot"] = float(v["rot"]) + ang_vel * delta
		v["bump"] = maxf(0.0, float(v["bump"]) - delta * 2.0)
		v["phase"] = float(v["phase"]) + float(v["phase_speed"]) * delta
		v["x"] = x

	# 2. Smooth fluid repulsion between viruses on the same parallax depth band (zero jitter).
	var n: int = _viruses.size()
	for _iter in range(2):
		for i in range(n):
			var a: Dictionary = _viruses[i]
			var ra: float = float(a["radius"]) * 1.42
			for j in range(i + 1, n):
				var b: Dictionary = _viruses[j]
				var rb: float = float(b["radius"]) * 1.42
				var diff := Vector2(float(b["x"]) - float(a["x"]), float(b["y"]) - float(a["y"]))
				var dist_sq: float = diff.length_squared()
				var min_dist: float = ra + rb + 16.0
				if dist_sq < min_dist * min_dist and dist_sq > 0.001:
					var dist: float = sqrt(dist_sq)
					var normal: Vector2 = diff / dist
					var pen_ratio: float = (min_dist - dist) / min_dist
					var ma: float = ra * ra
					var mb: float = rb * rb
					var total_m: float = ma + mb
					var wa: float = mb / total_m
					var wb: float = ma / total_m
					if _iter == 0:
						var accel: float = (pen_ratio * 240.0 + pen_ratio * pen_ratio * 420.0) * delta
						a["vx"] = float(a["vx"]) - normal.x * accel * wa
						a["vy"] = float(a["vy"]) - normal.y * accel * wa
						b["vx"] = float(b["vx"]) + normal.x * accel * wb
						b["vy"] = float(b["vy"]) + normal.y * accel * wb
						if float(a["bump"]) <= 0.04 and float(b["bump"]) <= 0.04 and pen_ratio > 0.06:
							a["bump"] = 0.75
							b["bump"] = 0.75

					var push_amt: float = (min_dist - dist) * 0.45
					a["base_x"] = float(a["base_x"]) - normal.x * push_amt * wa
					a["x"] = float(a["x"]) - normal.x * push_amt * wa
					a["y"] = float(a["y"]) - normal.y * push_amt * wa
					b["base_x"] = float(b["base_x"]) + normal.x * push_amt * wb
					b["x"] = float(b["x"]) + normal.x * push_amt * wb
					b["y"] = float(b["y"]) + normal.y * push_amt * wb

	# 3. Apply transforms, focal-plane bokeh, and gentle bump wobble.
	for v in _viruses:
		var depth: float = float(v["depth"])
		var phase: float = float(v["phase"])
		var x: float = float(v["x"])
		var y: float = float(v["y"])
		var bump: float = float(v["bump"])

		var halo: Sprite2D = v["halo"] as Sprite2D
		halo.position = Vector2(x, y)
		var squash: float = 1.0 + sin(bump * PI * 2.0) * 0.055 * bump

		# Focal plane distance drives BOTH real optical bokeh blur AND opacity!
		var defocus: float = clampf(absf(depth - focal_depth) * 1.55, 0.0, 1.0)
		var focus_alpha: float = lerpf(1.30, 0.56, defocus)

		# Gently dim viruses behind the center title & buttons for crisp readability.
		var dist_norm: float = clampf(absf(x - center_x) / (vp.x * 0.34), 0.0, 1.0)
		var readability: float = lerpf(0.42, 1.0, dist_norm)
		var alpha: float = clampf(float(v["base_alpha"]) * focus_alpha * readability, 0.05, 0.52)

		if _use_baked_sprites:
			var sp: Sprite2D = v["group"] as Sprite2D
			var base_s: float = float(v["radius"]) / MOBILE_BAKE_RADIUS
			sp.position = Vector2(x, y)
			sp.rotation = float(v["rot"])
			sp.scale = Vector2(base_s * squash, base_s / squash)
			sp.modulate = Color(1.0, 1.0, 1.0, alpha)
		else:
			var group: CanvasGroup = v["group"] as CanvasGroup
			var drawer: SpecimenDrawer = v["drawer"] as SpecimenDrawer
			group.position = Vector2(x, y)
			group.scale = Vector2(squash, 1.0 / squash)
			drawer.phase = phase
			drawer.rotation = float(v["rot"])
			drawer.queue_redraw()
			var no_bokeh: bool = not GameConstants.high_graphics
			var blur_amount: float = 0.0 if no_bokeh else (defocus * defocus * 0.90 + defocus * 0.10)
			var grp_mat: ShaderMaterial = v["group_mat"] as ShaderMaterial
			grp_mat.set_shader_parameter("blur_amount", blur_amount)
			grp_mat.set_shader_parameter("opacity", alpha)

		halo.modulate = Color(1.0, 1.0, 1.0, clampf(alpha * 1.1, 0.06, 0.48))
