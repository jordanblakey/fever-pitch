class_name PauseMicroscopy
extends Control

## Ambient darkfield microscopy slide footage displayed behind the Pause card.
## Uses CanvasGroup layers so every specimen draws 100% opaque first, then composites
## cleanly as a flat silhouette with zero internal alpha overlap!

class SpecimenDrawer extends Node2D:
	var shape: int = 0
	var color_idx: int = 0
	var radius: float = 70.0
	var phase: float = 0.0
	var flare: float = 1.0

	func _draw() -> void:
		var col: Color = GameConstants.COLORS[color_idx]
		var dark: Color = GameConstants.COLORS_DARK[color_idx]
		var light: Color = GameConstants.COLORS_LIGHT[color_idx]
		Strains.draw_shape(self, Vector2.ZERO, radius, col, dark, light, shape, phase, flare, 0)

var _active: bool = false
var _fade: float = 0.0
var _pause_elapsed: float = 0.0
var _bg_group: CanvasGroup
var _corner_group: CanvasGroup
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

	_bg_group = CanvasGroup.new()
	_bg_group.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(_bg_group)

	_corner_group = CanvasGroup.new()
	_corner_group.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
	add_child(_corner_group)

	_build_specimens()


func set_active(active: bool) -> void:
	if active and not _active:
		# Every pause starts fresh with specimens drifting lazily in from off-screen!
		_pause_elapsed = 0.0
		_reset_offscreen()
	elif not active:
		# Hide immediately on unpause so giant viruses never briefly flash unblurred.
		_fade = 0.0
		visible = false
	_active = active


func _build_specimens() -> void:
	for child in _bg_group.get_children():
		child.queue_free()
	for child in _corner_group.get_children():
		child.queue_free()
	_drifters.clear()
	_corners.clear()

	# 8 large meandering background specimens across all 7 silhouettes.
	for i in range(8):
		var drawer := SpecimenDrawer.new()
		drawer.shape = i % 7
		drawer.color_idx = i % 3
		drawer.radius = _rng.randf_range(58.0, 102.0)
		drawer.phase = _rng.randf_range(0.0, TAU)
		_bg_group.add_child(drawer)
		_drifters.append({
			"node": drawer,
			"pos": Vector2.ZERO,
			"vel": Vector2.ZERO,
			"phase": drawer.phase,
			"phase_speed": _rng.randf_range(0.25, 0.55),
			"delay": float(i) * 0.45,
		})

	# 4 corner hero specimens that slowly float in from outside each corner.
	var corner_defs: Array[Dictionary] = [
		{"r": 76.0, "shape": 0, "color_idx": 0, "delay": 0.15},
		{"r": 70.0, "shape": 1, "color_idx": 1, "delay": 0.55},
		{"r": 74.0, "shape": 2, "color_idx": 2, "delay": 0.90},
		{"r": 66.0, "shape": 5, "color_idx": 1, "delay": 1.25},
	]
	for idx in range(corner_defs.size()):
		var def: Dictionary = corner_defs[idx]
		var drawer := SpecimenDrawer.new()
		drawer.shape = int(def["shape"])
		drawer.color_idx = int(def["color_idx"])
		drawer.radius = float(def["r"])
		drawer.phase = float(idx) * 1.4
		_corner_group.add_child(drawer)
		_corners.append({
			"node": drawer,
			"idx": idx,
			"phase": drawer.phase,
			"delay": float(def["delay"]),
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
		if has_round:
			# ~50% featured strain, ~50% the other 2 active strains from this round.
			var pick_slot: int = _featured_slot if (i % 2 == 0) else _rng.randi_range(0, _round_strains.size() - 1)
			var s: Dictionary = _round_strains[pick_slot]
			node.shape = int(s["shape"])
			node.color_idx = int(s["color_idx"])
		else:
			node.shape = _rng.randi_range(0, 6)
			node.color_idx = _rng.randi_range(0, 2)
		node.radius = _rng.randf_range(54.0, 108.0)
		d["delay"] = _rng.randf_range(0.0, 3.2)
		d["phase"] = _rng.randf_range(0.0, TAU)
		d["phase_speed"] = _rng.randf_range(0.24, 0.58)
		var pad: float = node.radius * 1.6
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
		var speed: float = _rng.randf_range(16.0, 34.0)
		d["pos"] = start_pos
		d["vel"] = (target_pt - start_pos).normalized() * speed
		node.position = start_pos

	for c in _corners:
		var idx: int = int(c["idx"])
		var node: SpecimenDrawer = c["node"]
		if has_round:
			# Corner heroes: 2 featured strains + the other 2 active strains from this round!
			var pick_slot: int = _featured_slot if idx < 2 else (idx - 1) % _round_strains.size()
			var s: Dictionary = _round_strains[pick_slot]
			node.shape = int(s["shape"])
			node.color_idx = int(s["color_idx"])
		else:
			node.shape = _rng.randi_range(0, 6)
			node.color_idx = _rng.randi_range(0, 2)
		node.radius = _rng.randf_range(60.0, 86.0)
		c["delay"] = _rng.randf_range(0.08, 1.55)
		c["phase"] = _rng.randf_range(0.0, TAU)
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
		node.position = out_pos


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
	_bg_group.self_modulate = Color(1.0, 1.0, 1.0, 0.24 * ease_f)
	_corner_group.self_modulate = Color(1.0, 1.0, 1.0, 0.36 * ease_f)

	var vp: Vector2 = size if size.x > 10.0 else Vector2(1280.0, 720.0)
	for d in _drifters:
		var node: SpecimenDrawer = d["node"]
		var delay: float = float(d["delay"])
		if _pause_elapsed >= delay:
			var pos: Vector2 = d["pos"]
			pos += d["vel"] * delta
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
			node.position = pos
		node.phase = float(d["phase"]) + _pause_elapsed * float(d["phase_speed"])
		node.flare = 1.0 + sin(node.phase) * 0.04
		node.queue_redraw()

	# Soft elastic circle-circle collisions between active meandering specimens.
	for i in range(_drifters.size()):
		var da: Dictionary = _drifters[i]
		if _pause_elapsed < float(da["delay"]):
			continue
		var na: SpecimenDrawer = da["node"]
		var ra: float = na.radius * 1.38
		for j in range(i + 1, _drifters.size()):
			var db: Dictionary = _drifters[j]
			if _pause_elapsed < float(db["delay"]):
				continue
			var nb: SpecimenDrawer = db["node"]
			var rb: float = nb.radius * 1.38
			var pa: Vector2 = da["pos"]
			var pb: Vector2 = db["pos"]
			var delta_p: Vector2 = pb - pa
			var dist: float = delta_p.length()
			var min_dist: float = ra + rb
			if dist > 0.001 and dist < min_dist:
				var n: Vector2 = delta_p / dist
				var overlap: float = (min_dist - dist) * 0.5
				pa -= n * overlap
				pb += n * overlap
				da["pos"] = pa
				db["pos"] = pb
				na.position = pa
				nb.position = pb
				var va: Vector2 = da["vel"]
				var vb: Vector2 = db["vel"]
				var rel_vn: float = (vb - va).dot(n)
				if rel_vn < 0.0:
					var impulse: Vector2 = n * rel_vn * 0.92
					da["vel"] = va + impulse
					db["vel"] = vb - impulse

	for c in _corners:
		var node: SpecimenDrawer = c["node"]
		var delay: float = float(c["delay"])
		var u: float = clampf((_pause_elapsed - delay) / 3.4, 0.0, 1.0)
		var glide: float = 1.0 - pow(1.0 - u, 2.6)
		var phase: float = float(c["phase"]) + _pause_elapsed * 0.52
		var bob := Vector2(sin(phase * 0.9) * 10.0, cos(phase * 0.7) * 8.0) * glide
		node.position = c["out_pos"].lerp(c["in_pos"], glide) + bob
		node.phase = phase
		node.flare = 1.0 + sin(phase) * 0.045
		node.queue_redraw()
