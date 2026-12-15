class_name Strains
extends RefCounted

## 20 real human pathogens with distinct silhouettes (zero innocent phages!).
## Shapes: 0=Corona, 1=Flu, 2=Adeno, 3=Bullet, 4=Berry, 5=Wheel, 6=Star
const ROSTER: Array[Dictionary] = [
	{"name": "SARS-CoV-2",   "badge": "COVID",   "shape": 0},
	{"name": "Influenza A",  "badge": "FLU",     "shape": 1},
	{"name": "Adenovirus",   "badge": "ADENO",   "shape": 2},
	{"name": "Rhinovirus",   "badge": "RHINO",   "shape": 4},
	{"name": "Norovirus",    "badge": "NORO",    "shape": 4},
	{"name": "Rotavirus",    "badge": "ROTA",    "shape": 5},
	{"name": "Measles",      "badge": "MEASLES", "shape": 0},
	{"name": "Mumps",        "badge": "MUMPS",   "shape": 0},
	{"name": "Rubella",      "badge": "RUBELLA", "shape": 6},
	{"name": "Rabies",       "badge": "RABIES",  "shape": 3},
	{"name": "Dengue",       "badge": "DENGUE",  "shape": 6},
	{"name": "Zika",         "badge": "ZIKA",    "shape": 6},
	{"name": "Poliovirus",   "badge": "POLIO",   "shape": 4},
	{"name": "RSV",          "badge": "RSV",     "shape": 1},
	{"name": "Parainfluenza","badge": "PARAFLU", "shape": 1},
	{"name": "West Nile",    "badge": "WNILE",   "shape": 6},
	{"name": "Yellow Fever", "badge": "YFEVER",  "shape": 6},
	{"name": "Chikungunya",  "badge": "CHIKV",   "shape": 6},
	{"name": "Hepatitis A",  "badge": "HEPA",    "shape": 4},
	{"name": "Epstein-Barr", "badge": "EBV",     "shape": 2},
]

## Personality IDs: 0=Angry/Seething, 1=Ebullient/Hyper, 2=Lazy/Chill.
const PERSONALITY_NAMES: Array[String] = ["Seething", "Hyper", "Sleepy"]


static func roll_roster(rng: RandomNumberGenerator, featured_idx: int = -1) -> Array[Dictionary]:
	var pool: Array[int] = []
	for i in range(ROSTER.size()):
		if i != featured_idx:
			pool.append(i)
	# Fisher-Yates shuffle remaining strains.
	for i in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp

	var chosen: Array[int] = [-1, -1, -1]
	var slot_for_featured: int = -1
	if featured_idx >= 0 and featured_idx < ROSTER.size():
		slot_for_featured = featured_idx % 3
		chosen[slot_for_featured] = featured_idx

	var p_cursor: int = 0
	for s in range(3):
		if chosen[s] < 0:
			chosen[s] = pool[p_cursor]
			p_cursor += 1

	var result: Array[Dictionary] = []
	for color_idx in range(3):
		var base: Dictionary = ROSTER[chosen[color_idx]]
		var personality: int = rng.randi_range(0, 2)
		result.append({
			"name": String(base["name"]),
			"badge": String(base["badge"]),
			"shape": int(base["shape"]),
			"personality": personality,
			"color_idx": color_idx,
		})
	return result


## Computes expressive body-language motion offsets for a strain's personality & emote.
static func compute_motion(anim_time: float, seed_offset: int, personality: int, emote: int) -> Dictionary:
	var base_phase: float = anim_time + float(seed_offset) * 0.65
	var phase: float = base_phase * 4.0
	var jitter_x: float = 0.0
	var bob: float = 0.0
	var squash: float = 1.0
	var flare: float = 1.0

	if emote == 1:
		# Threatened / panicked: frantic quiver + flared spikes.
		phase = base_phase * 12.5
		jitter_x = sin(phase * 2.9) * 1.6
		bob = sin(phase) * 1.4
		squash = 1.0 + sin(phase * 2.0) * 0.11
		flare = 1.14
	elif emote == 2:
		# Game Over smug bounce.
		phase = base_phase * 6.5
		bob = sin(phase) * 2.6
		squash = 1.0 + sin(phase * 2.0) * 0.10
		flare = 1.06
	else:
		match personality:
			0: # ANGRY / SEETHING (random clench-trembles alternating with grumpy head-shakes)
				phase = base_phase * 4.5
				var window_idx: int = int(floor((anim_time + float(seed_offset) * 1.13) / 3.4))
				var local_t: float = fposmod(anim_time + float(seed_offset) * 1.13, 3.4)
				var h: float = fposmod(sin(float(window_idx * 127 + seed_offset * 311)) * 43758.5453, 1.0)
				var h2: float = fposmod(sin(float(window_idx * 269 + seed_offset * 193)) * 12731.231, 1.0)
				var start_delay: float = 0.35 + h * 1.55
				var dur: float = 0.95
				if local_t >= start_delay and local_t < start_delay + dur:
					var u: float = (local_t - start_delay) / dur
					var env: float = sin(u * PI)
					if h2 < 0.60:
						var clench: float = pow(env, 1.2)
						squash = 1.0 - clench * 0.14
						flare = 1.0 - clench * 0.16
						jitter_x = sin(anim_time * 46.0 + float(seed_offset)) * clench * 2.2
						bob = sin(anim_time * 34.0 + float(seed_offset)) * clench * 0.8
					else:
						jitter_x = sin(u * TAU * 3.0) * env * 2.6
						squash = 1.0 - env * 0.04
						flare = 1.0 - env * 0.06
				else:
					squash = 1.0 + sin(base_phase * 2.2) * 0.03
			1: # EBULLIENT / HYPER (bubbly double-hop alternating with carefree figure-8 dance)
				phase = base_phase * 6.2
				var flu_win: int = int(floor((anim_time + float(seed_offset) * 0.91) / 3.8))
				var flu_h: float = fposmod(sin(float(flu_win * 197 + seed_offset * 409)) * 28411.732, 1.0)
				if flu_h < 0.55:
					bob = -absf(sin(phase)) * 3.6
					squash = 1.0 + sin(phase * 2.0) * 0.085
					flare = 1.02 + absf(sin(phase)) * 0.05
				else:
					var fig_t: float = base_phase * 3.2
					jitter_x = sin(fig_t) * 2.8
					bob = sin(fig_t * 2.0) * 1.9
					squash = 1.0 + sin(fig_t * 2.0) * 0.055
					flare = 1.04 + absf(sin(fig_t)) * 0.04
			_: # LAZY / CHILL (slow heavy sleepy breathing)
				phase = base_phase * 1.9
				bob = sin(phase) * 1.3 + 1.2
				squash = 1.0 + sin(phase) * 0.045
				flare = 0.98

	return {
		"offset": Vector2(jitter_x, bob),
		"squash": squash,
		"flare": flare,
		"phase": phase,
	}


## Shared vector renderer for all 7 pathogen silhouette archetypes.
static func draw_shape(
	canvas: CanvasItem,
	pos: Vector2,
	r: float,
	col: Color,
	dark: Color,
	light: Color,
	shape: int,
	phase: float,
	flare: float,
	emote: int = 0
) -> void:
	match shape:
		0: # Corona (round sphere + 8 club spikes + coiled RNA ring)
			for i in range(8):
				var a: float = float(i) * (TAU / 8.0) + sin(phase * 0.45) * (0.28 if emote == 1 else 0.14)
				var dir := Vector2(cos(a), sin(a))
				var tip: Vector2 = pos + dir * (r * 1.18 * flare)
				canvas.draw_line(pos + dir * (r * 0.72), tip, dark, maxf(2.0, r * 0.22), false)
				canvas.draw_circle(tip, r * 0.30, dark)
				canvas.draw_circle(tip, r * 0.20, col)
			canvas.draw_circle(pos, r, dark)
			canvas.draw_circle(pos, r * 0.85, col)
			canvas.draw_arc(pos, r * 0.44, phase * 0.5, phase * 0.5 + PI * 1.45, 14, Color(dark.r, dark.g, dark.b, 0.55), maxf(1.5, r * 0.16))
			canvas.draw_circle(pos + Vector2(-r * 0.30, -r * 0.32), r * 0.21, Color(light.r, light.g, light.b, 0.65))

		1: # Flu (tilted ovoid + alternating HA triangles & NA T-stalks + 8 RNA dashes)
			var tilt: float = sin(phase * (1.5 if emote == 1 else 0.7)) * (0.24 if emote == 1 else 0.14)
			canvas.draw_set_transform(pos, tilt, Vector2.ONE)
			var rx: float = r * 1.06
			var ry: float = r * 0.78
			for i in range(10):
				var a: float = float(i) * (TAU / 10.0)
				var base := Vector2(cos(a) * rx * 0.82, sin(a) * ry * 0.82)
				var tip := Vector2(cos(a) * (rx + r * 0.42 * flare), sin(a) * (ry + r * 0.42 * flare))
				canvas.draw_line(base, tip, dark, maxf(1.8, r * 0.18), false)
				var perp := Vector2(-sin(a), cos(a)) * (r * 0.22)
				if i % 2 == 0:
					var out := Vector2(cos(a), sin(a))
					canvas.draw_colored_polygon(PackedVector2Array([
						tip + out * (r * 0.18),
						tip - out * (r * 0.14) + perp,
						tip - out * (r * 0.14) - perp,
					]), col)
				else:
					canvas.draw_line(tip - perp, tip + perp, dark, maxf(2.4, r * 0.26), false)
					canvas.draw_line(tip - perp, tip + perp, col, maxf(1.4, r * 0.15), false)
			var pts := PackedVector2Array()
			var pts_in := PackedVector2Array()
			for i in range(16):
				var a: float = float(i) * (TAU / 16.0)
				pts.append(Vector2(cos(a) * rx, sin(a) * ry))
				pts_in.append(Vector2(cos(a) * rx * 0.86, sin(a) * ry * 0.84))
			canvas.draw_colored_polygon(pts, dark)
			canvas.draw_colored_polygon(pts_in, col)
			var seg_col := Color(dark.r, dark.g, dark.b, 0.50)
			for s in range(4):
				var sx: float = (float(s) - 1.5) * (r * 0.31)
				canvas.draw_line(Vector2(sx, -r * 0.34), Vector2(sx, -r * 0.06), seg_col, maxf(1.4, r * 0.14), false)
				canvas.draw_line(Vector2(sx, r * 0.08), Vector2(sx, r * 0.36), seg_col, maxf(1.4, r * 0.14), false)
			canvas.draw_circle(Vector2(-rx * 0.34, -ry * 0.36), r * 0.20, Color(light.r, light.g, light.b, 0.65))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		2: # Adeno (faceted icosahedron + long knobbed antenna fibers)
			var rot: float = phase * (0.35 if emote == 1 else 0.14)
			var verts := PackedVector2Array()
			var verts_in := PackedVector2Array()
			for i in range(6):
				var a: float = float(i) * (TAU / 6.0) + rot
				var dir := Vector2(cos(a), sin(a))
				var tip: Vector2 = pos + dir * (r * 1.30 * flare)
				canvas.draw_line(pos + dir * (r * 0.72), tip, dark, maxf(1.6, r * 0.16), false)
				canvas.draw_circle(tip, r * 0.21, light)
				canvas.draw_arc(tip, r * 0.21, 0.0, TAU, 10, dark, 1.1)
				verts.append(pos + dir * (r * 0.92))
				verts_in.append(pos + dir * (r * 0.76))
			canvas.draw_colored_polygon(verts, dark)
			canvas.draw_colored_polygon(verts_in, col)
			var tri := PackedVector2Array()
			for i in range(3):
				var a: float = rot + float(i) * (TAU / 3.0) + PI / 3.0
				tri.append(pos + Vector2(cos(a), sin(a)) * (r * 0.42))
			canvas.draw_colored_polygon(tri, Color(dark.r, dark.g, dark.b, 0.30))
			canvas.draw_circle(pos + Vector2(-r * 0.26, -r * 0.30), r * 0.19, Color(light.r, light.g, light.b, 0.65))

		3: # Bullet (Rhabdovirus / Rabies — rounded bullet dome + flat tail + helical coil stripes)
			var tilt: float = sin(phase * 0.6) * 0.16 - 0.18
			canvas.draw_set_transform(pos, tilt, Vector2.ONE)
			var bw: float = r * 1.36 * flare
			var bh: float = r * 0.78
			var dome := Vector2(bw * 0.22, 0.0)
			var tail_x: float = -bw * 0.76
			canvas.draw_rect(Rect2(tail_x, -bh, dome.x - tail_x, bh * 2.0), dark, true)
			canvas.draw_circle(dome, bh, dark)
			canvas.draw_rect(Rect2(tail_x + r * 0.14, -bh + r * 0.14, dome.x - tail_x, (bh - r * 0.14) * 2.0), col, true)
			canvas.draw_circle(dome, bh - r * 0.14, col)
			# Helical inner stripes.
			var stripe_col := Color(dark.r, dark.g, dark.b, 0.45)
			for s in range(3):
				var sx: float = tail_x + r * (0.45 + float(s) * 0.40)
				canvas.draw_line(Vector2(sx, -bh * 0.62), Vector2(sx + r * 0.15, bh * 0.62), stripe_col, maxf(1.6, r * 0.15), false)
			canvas.draw_circle(dome + Vector2(-r * 0.12, -bh * 0.40), r * 0.18, Color(light.r, light.g, light.b, 0.65))
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		4: # Berry (Norovirus / Rhinovirus — bumpy scalloped raspberry cluster with dimples)
			for i in range(8):
				var a: float = float(i) * (TAU / 8.0) + phase * 0.12
				var lobe: Vector2 = pos + Vector2(cos(a), sin(a)) * (r * 0.64 * flare)
				canvas.draw_circle(lobe, r * 0.44, dark)
			for i in range(8):
				var a: float = float(i) * (TAU / 8.0) + phase * 0.12
				var lobe: Vector2 = pos + Vector2(cos(a), sin(a)) * (r * 0.62 * flare)
				canvas.draw_circle(lobe, r * 0.34, col)
			canvas.draw_circle(pos, r * 0.68, col)
			# Cute capsid dimples.
			for d in [Vector2(-0.22, -0.18), Vector2(0.24, -0.12), Vector2(-0.04, 0.24)]:
				canvas.draw_circle(pos + d * r, r * 0.15, Color(dark.r, dark.g, dark.b, 0.38))
			canvas.draw_circle(pos + Vector2(-r * 0.30, -r * 0.30), r * 0.20, Color(light.r, light.g, light.b, 0.65))

		5: # Wheel (Rotavirus — concentric double-ring spoked wheel!)
			var rot: float = phase * (0.45 if emote == 1 else 0.18)
			canvas.draw_circle(pos, r * 1.05 * flare, dark)
			canvas.draw_circle(pos, r * 0.90 * flare, col)
			canvas.draw_circle(pos, r * 0.64, dark)
			canvas.draw_circle(pos, r * 0.54, light.lerp(col, 0.55))
			for i in range(8):
				var a: float = rot + float(i) * (TAU / 8.0)
				var dir := Vector2(cos(a), sin(a))
				canvas.draw_line(pos + dir * (r * 0.20), pos + dir * (r * 0.88 * flare), dark, maxf(1.5, r * 0.14), false)
			canvas.draw_circle(pos, r * 0.26, col)
			canvas.draw_circle(pos + Vector2(-r * 0.12, -r * 0.12), r * 0.10, Color(light.r, light.g, light.b, 0.8))

		_: # Star (Flavivirus: Dengue / Zika / West Nile — crisp 8-point geometric star shell)
			var rot: float = phase * (0.30 if emote == 1 else 0.12)
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			var pts_n: int = 16
			for i in range(pts_n):
				var a: float = rot + float(i) * (TAU / float(pts_n))
				var rad_o: float = r * (1.16 * flare if i % 2 == 0 else 0.72)
				var rad_i: float = r * (0.96 * flare if i % 2 == 0 else 0.58)
				outer.append(pos + Vector2(cos(a), sin(a)) * rad_o)
				inner.append(pos + Vector2(cos(a), sin(a)) * rad_i)
			canvas.draw_colored_polygon(outer, dark)
			canvas.draw_colored_polygon(inner, col)
			canvas.draw_arc(pos, r * 0.40, 0.0, TAU, 16, Color(dark.r, dark.g, dark.b, 0.42), maxf(1.5, r * 0.14))
			canvas.draw_circle(pos + Vector2(-r * 0.20, -r * 0.22), r * 0.18, Color(light.r, light.g, light.b, 0.70))
