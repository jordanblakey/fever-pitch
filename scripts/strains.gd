class_name Strains
extends RefCounted

## 20 real human pathogens with distinct silhouettes (zero innocent phages!).
## Shapes: 0=Corona, 1=Flu, 2=Adeno, 3=Bullet, 4=Berry, 5=Wheel, 6=Star
const ROSTER: Array[Dictionary] = [
	{"name": "SARS-CoV-2",   "badge": "COVID",   "shape": 0, "variant": 0},
	{"name": "Influenza A",  "badge": "FLU",     "shape": 1, "variant": 0},
	{"name": "Adenovirus",   "badge": "ADENO",   "shape": 2, "variant": 0},
	{"name": "Rhinovirus",   "badge": "RHINO",   "shape": 4, "variant": 0},
	{"name": "Norovirus",    "badge": "NORO",    "shape": 4, "variant": 1},
	{"name": "Rotavirus",    "badge": "ROTA",    "shape": 5, "variant": 0},
	{"name": "Measles",      "badge": "MEASLES", "shape": 0, "variant": 1},
	{"name": "Mumps",        "badge": "MUMPS",   "shape": 0, "variant": 2},
	{"name": "Rubella",      "badge": "RUBELLA", "shape": 6, "variant": 0},
	{"name": "Rabies",       "badge": "RABIES",  "shape": 3, "variant": 0},
	{"name": "Dengue",       "badge": "DENGUE",  "shape": 6, "variant": 1},
	{"name": "Zika",         "badge": "ZIKA",    "shape": 6, "variant": 2},
	{"name": "Poliovirus",   "badge": "POLIO",   "shape": 4, "variant": 2},
	{"name": "RSV",          "badge": "RSV",     "shape": 1, "variant": 1},
	{"name": "Parainfluenza","badge": "PARAFLU", "shape": 1, "variant": 2},
	{"name": "West Nile",    "badge": "WNILE",   "shape": 6, "variant": 3},
	{"name": "Yellow Fever", "badge": "YFEVER",  "shape": 6, "variant": 4},
	{"name": "Chikungunya",  "badge": "CHIKV",   "shape": 6, "variant": 5},
	{"name": "Hepatitis A",  "badge": "HEPA",    "shape": 4, "variant": 3},
	{"name": "Epstein-Barr", "badge": "EBV",     "shape": 2, "variant": 1},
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
			"variant": int(base.get("variant", 0)),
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
		squash = 1.0 + sin(phase * 2.0) * 0.085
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
	emote: int = 0,
	seamless: bool = false,
	variant: int = 0
) -> void:
	match shape:
		0: # Corona (round sphere + waving club spikes + writhing inner RNA ring)
			var c_count: int = 8
			var c_reach: float = 1.16
			var c_knob_o: float = 0.30
			var c_knob_i: float = 0.20
			if variant == 1: # Measles: denser, tighter stubby spikes
				c_count = 12
				c_reach = 1.04
				c_knob_o = 0.21
				c_knob_i = 0.13
			elif variant == 2: # Mumps: fewer, broader rounded petal spikes
				c_count = 6
				c_reach = 1.12
				c_knob_o = 0.36
				c_knob_i = 0.25
			for i in range(c_count):
				var spike_wobble: float = sin((phase if seamless else phase * 0.45) + float(i) * (TAU / float(c_count)))
				var spike_ext: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / float(maxi(2, c_count / 2)))) * 0.06
				var a: float = float(i) * (TAU / float(c_count)) + spike_wobble * (0.20 if emote == 1 else 0.11)
				var dir := Vector2(cos(a), sin(a))
				var tip: Vector2 = pos + dir * (r * c_reach * flare * spike_ext)
				_draw_capsule_seg(canvas, pos + dir * (r * 0.72), tip, maxf(2.0, r * (0.16 if variant == 1 else 0.22)), dark)
				canvas.draw_circle(tip, r * c_knob_o, dark)
				canvas.draw_circle(tip, r * c_knob_i, col)
			canvas.draw_circle(pos, r, dark)
			canvas.draw_circle(pos, r * 0.85, col)
			# Double lipid bilayer membrane & pulsing glowing RNA nucleocapsid core.
			var bilayer_r: float = r * (0.72 + sin(phase * 2.0) * 0.03)
			var core_pulse: float = 1.0 + sin(phase * 2.0 + 1.0) * 0.12
			canvas.draw_arc(pos, bilayer_r, 0.0, TAU, 36, Color(light.r, light.g, light.b, 0.32), maxf(1.2, r * 0.08))
			canvas.draw_circle(pos, r * 0.56, Color(dark.r, dark.g, dark.b, 0.22))
			canvas.draw_circle(pos, r * 0.34 * core_pulse, Color(light.r, light.g, light.b, 0.34))
			var arc_start: float = (-0.65 + sin(phase) * 0.22) if seamless else (phase * 0.5)
			var arc_r: float = r * (0.44 + sin(phase * 2.0) * 0.025)
			var arc_span: float = PI * (1.35 + sin(phase) * 0.06)
			_draw_rounded_arc(canvas, pos, arc_r, arc_start, arc_start + arc_span, maxf(1.5, r * 0.16), Color(dark.r, dark.g, dark.b, 0.55), 32)

		1: # Flu (tilted ovoid + flexing HA/NA stalks + bobbing RNA genome segments)
			var tilt: float = sin(phase if seamless else phase * (1.5 if emote == 1 else 0.7)) * (0.24 if emote == 1 else 0.14)
			canvas.draw_set_transform(pos, tilt, Vector2.ONE)
			var rx: float = r * 1.06
			var ry: float = r * 0.78
			var f_stalks: int = 10
			var f_segs: int = 4
			if variant == 1: # RSV: elongated filament
				rx = r * 1.24
				ry = r * 0.62
				f_stalks = 12
				f_segs = 5
			elif variant == 2: # Parainfluenza: rounder plump ovoid
				rx = r * 0.98
				ry = r * 0.88
				f_stalks = 8
				f_segs = 3
			for i in range(f_stalks):
				var base_a: float = float(i) * (TAU / float(f_stalks))
				var flex_a: float = base_a + sin(phase + float(i) * (TAU / float(maxi(2, f_stalks / 2)))) * 0.10
				var ext: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / float(maxi(2, f_stalks / 2)))) * 0.06
				var base := Vector2(cos(base_a) * rx * 0.82, sin(base_a) * ry * 0.82)
				var tip := Vector2(cos(flex_a) * (rx + r * 0.38 * flare * ext), sin(flex_a) * (ry + r * 0.38 * flare * ext))
				_draw_capsule_seg(canvas, base, tip, maxf(1.8, r * 0.18), dark)
				var perp := Vector2(-sin(flex_a), cos(flex_a)) * (r * 0.22)
				if i % 2 == 0:
					var out := Vector2(cos(flex_a), sin(flex_a))
					canvas.draw_colored_polygon(PackedVector2Array([
						tip + out * (r * 0.18),
						tip - out * (r * 0.14) + perp,
						tip - out * (r * 0.14) - perp,
					]), col)
				else:
					_draw_capsule_seg(canvas, tip - perp, tip + perp, maxf(2.4, r * 0.26), dark)
					_draw_capsule_seg(canvas, tip - perp, tip + perp, maxf(1.4, r * 0.15), col)
			var pts := PackedVector2Array()
			var pts_in := PackedVector2Array()
			var pts_m1 := PackedVector2Array()
			var m1_pulse: float = 1.0 + sin(phase * 2.0) * 0.04
			for i in range(48):
				var a: float = float(i) * (TAU / 48.0)
				pts.append(Vector2(cos(a) * rx, sin(a) * ry))
				pts_in.append(Vector2(cos(a) * rx * 0.86, sin(a) * ry * 0.84))
				pts_m1.append(Vector2(cos(a) * rx * 0.66 * m1_pulse, sin(a) * ry * 0.62 * m1_pulse))
			canvas.draw_colored_polygon(pts, dark)
			canvas.draw_colored_polygon(pts_in, col)
			# Translucent inner M1 matrix protein shell framing the 8 wriggling RNA segments.
			canvas.draw_colored_polygon(pts_m1, Color(light.r, light.g, light.b, 0.28))
			canvas.draw_circle(Vector2.ZERO, r * (0.36 + sin(phase * 2.0) * 0.04), Color(dark.r, dark.g, dark.b, 0.18))
			var seg_col := Color(dark.r, dark.g, dark.b, 0.52)
			for s in range(f_segs):
				var sx: float = (float(s) - float(f_segs - 1) * 0.5) * (r * (0.26 if f_segs == 5 else 0.31))
				var sy_top: float = sin(phase * 2.0 + float(s) * 1.57) * (r * 0.07)
				var sy_bot: float = sin(phase * 2.0 + float(s) * 1.57 + 2.1) * (r * 0.07)
				_draw_capsule_seg(canvas, Vector2(sx, -ry * 0.42 + sy_top), Vector2(sx, -ry * 0.08 + sy_top), maxf(1.4, r * 0.14), seg_col, 4)
				_draw_capsule_seg(canvas, Vector2(sx, ry * 0.10 + sy_bot), Vector2(sx, ry * 0.44 + sy_bot), maxf(1.4, r * 0.14), seg_col, 4)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		2: # Adeno (faceted icosahedron + articulated swaying antenna fibers + clockwork core)
			var rot: float = (phase / 6.0) if seamless else (phase * (0.35 if emote == 1 else 0.14))
			var a_reach: float = 1.08 if variant == 1 else 1.28 # EBV: shorter stubbier fibers
			var a_stalk: float = 0.20 if variant == 1 else 0.16
			var a_knob_o: float = 0.25 if variant == 1 else 0.21
			var a_knob_i: float = 0.14 if variant == 1 else 0.12
			var a_body: float = 0.96 if variant == 1 else 0.92
			var verts := PackedVector2Array()
			var verts_in := PackedVector2Array()
			for i in range(6):
				var a: float = float(i) * (TAU / 6.0) + rot
				var dir := Vector2(cos(a), sin(a))
				var perp := Vector2(-dir.y, dir.x)
				var sway_phase: float = phase if seamless else (phase + float(i) * (TAU / 6.0))
				var ext_phase: float = (phase * 2.0) if seamless else (phase * 2.0 + float(i) * (TAU / 3.0))
				var sway: float = sin(sway_phase) * r * (0.045 if seamless else 0.10)
				var ext: float = 1.0 + sin(ext_phase) * 0.045
				var tip: Vector2 = pos + dir * (r * a_reach * flare * ext) + perp * sway
				_draw_capsule_seg(canvas, pos + dir * (r * 0.72), tip, maxf(1.6, r * a_stalk), dark)
				canvas.draw_circle(tip, r * a_knob_o, dark)
				canvas.draw_circle(tip, r * a_knob_i, col)
				verts.append(pos + dir * (r * a_body))
				verts_in.append(pos + dir * (r * (a_body - 0.16)))
			canvas.draw_colored_polygon(verts, dark)
			canvas.draw_colored_polygon(verts_in, col)
			# Icosahedral triangular facet lattice ribs + pulsing hex DNA core + counter-rotating facet.
			var rib_col := Color(dark.r, dark.g, dark.b, 0.34)
			var hex_core := PackedVector2Array()
			var hex_pulse: float = 1.0 + sin(phase * 2.0) * 0.09
			for i in range(6):
				var a: float = float(i) * (TAU / 6.0) + rot
				_draw_capsule_seg(canvas, pos, pos + Vector2(cos(a), sin(a)) * (r * 0.78), maxf(1.2, r * 0.08), rib_col, 4)
				var a_mid: float = a + (TAU / 12.0)
				hex_core.append(pos + Vector2(cos(a_mid), sin(a_mid)) * (r * 0.48 * hex_pulse))
			canvas.draw_colored_polygon(hex_core, Color(light.r, light.g, light.b, 0.30))
			var tri := PackedVector2Array()
			var tri_rot: float = (-rot * 2.0) if seamless else (-phase * 0.28)
			for i in range(3):
				var a: float = tri_rot + float(i) * (TAU / 3.0) + PI / 3.0
				tri.append(pos + Vector2(cos(a), sin(a)) * (r * 0.42))
			canvas.draw_colored_polygon(tri, Color(dark.r, dark.g, dark.b, 0.32))
			canvas.draw_circle(pos, r * (0.22 + sin(phase * 2.0 + 1.2) * 0.035), Color(light.r, light.g, light.b, 0.36))

		3: # Bullet (Rhabdovirus / Rabies — seamless bullet dome + crawling helical RNP coils)
			var tilt: float = sin(phase if seamless else phase * 0.6) * 0.16 - 0.18
			canvas.draw_set_transform(pos, tilt, Vector2.ONE)
			var bw: float = r * 1.36 * flare
			var bh: float = r * 0.78
			var dome := Vector2(bw * 0.22, 0.0)
			var tail_x: float = -bw * 0.76
			# Build each layer as a single seamless polygon (flat tail + semicircular dome)
			# so overlapping rect+circle seams never show when drawn semi-transparently.
			var pad_in: float = r * 0.14
			var inner_h: float = bh * (0.64 + sin(phase * 2.0) * 0.04)
			var outer_poly := _bullet_poly(tail_x, dome, bh)
			var body_poly := _bullet_poly(tail_x + pad_in, dome, bh - pad_in)
			var sheath_poly := _bullet_poly(tail_x + r * 0.28, dome, inner_h)
			canvas.draw_colored_polygon(outer_poly, dark)
			canvas.draw_colored_polygon(body_poly, col)
			# Translucent inner nucleocapsid sheath & travelling helical RNP coils (Rhabdovirus cryo-EM!).
			canvas.draw_colored_polygon(sheath_poly, Color(light.r, light.g, light.b, 0.26))
			var stripe_col := Color(dark.r, dark.g, dark.b, 0.46)
			var shine_col := Color(light.r, light.g, light.b, 0.34)
			var scroll: float = fposmod(phase / TAU, 1.0)
			var step_x: float = r * 0.34
			for s in range(4):
				var t_slot: float = (float(s) + scroll) / 4.0
				var env_a: float = clampf(sin(t_slot * PI) * 1.4, 0.0, 1.0)
				var sx: float = tail_x + r * 0.26 + (float(s) + scroll) * step_x
				var lean: float = r * (0.14 + sin(phase + float(s) * 1.57) * 0.04)
				var s_col := Color(stripe_col.r, stripe_col.g, stripe_col.b, stripe_col.a * env_a)
				var sh_col := Color(shine_col.r, shine_col.g, shine_col.b, shine_col.a * env_a)
				_draw_capsule_seg(canvas, Vector2(sx, -bh * 0.56), Vector2(sx + lean, bh * 0.56), maxf(1.5, r * 0.13), s_col, 4)
				_draw_capsule_seg(canvas, Vector2(sx + r * 0.12, -bh * 0.52), Vector2(sx + lean + r * 0.12, bh * 0.52), maxf(1.0, r * 0.08), sh_col, 4)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		4: # Berry (Norovirus / Rhinovirus / Polio / Hep A — rippling scalloped lobes + dimples)
			var b_lobes: int = 8
			var b_out: float = 0.44
			var b_in: float = 0.34
			var b_core: float = 0.68
			var dimples: Array[Vector2] = [Vector2(-0.22, -0.18), Vector2(0.24, -0.12), Vector2(-0.04, 0.24)]
			if variant == 1: # Norovirus: tighter 10-lobe scallop
				b_lobes = 10
				b_out = 0.36
				b_in = 0.27
				dimples = [Vector2(-0.24, -0.18), Vector2(0.22, -0.20), Vector2(-0.18, 0.22), Vector2(0.22, 0.18)]
			elif variant == 2: # Poliovirus: plump cute 6-lobe puff
				b_lobes = 6
				b_out = 0.50
				b_in = 0.40
				dimples = [Vector2(-0.18, -0.12), Vector2(0.16, 0.14)]
			elif variant == 3: # Hepatitis A: 7-lobe rounder berry
				b_lobes = 7
				b_out = 0.46
				b_in = 0.36
				b_core = 0.72
			var berry_rot: float = (sin(phase) * 0.09) if seamless else (phase * 0.12)
			for i in range(b_lobes):
				var a: float = float(i) * (TAU / float(b_lobes)) + berry_rot
				var ripple: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / 4.0)) * 0.07
				var lobe: Vector2 = pos + Vector2(cos(a), sin(a)) * (r * 0.64 * flare * ripple)
				canvas.draw_circle(lobe, r * (b_out + sin(phase * 2.0 + float(i) * 1.57) * 0.025), dark)
			for i in range(b_lobes):
				var a: float = float(i) * (TAU / float(b_lobes)) + berry_rot
				var ripple: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / 4.0)) * 0.07
				var lobe: Vector2 = pos + Vector2(cos(a), sin(a)) * (r * 0.62 * flare * ripple)
				canvas.draw_circle(lobe, r * (b_in + sin(phase * 2.0 + float(i) * 1.57) * 0.02), col)
			canvas.draw_circle(pos, r * b_core, col)
			# Shifting breathing capsid dimples.
			for d_i in range(dimples.size()):
				var d: Vector2 = dimples[d_i]
				var drift := Vector2(sin(phase + float(d_i) * 2.094), cos(phase + float(d_i) * 2.094)) * (r * 0.045)
				var dr: float = r * (0.15 + sin(phase * 2.0 + float(d_i) * 2.094) * 0.025)
				canvas.draw_circle(pos + d * r + drift, dr, Color(dark.r, dark.g, dark.b, 0.38))

		5: # Wheel (Rotavirus — rippling spoked wheel + iris-pulsing inner hub)
			var rot: float = (phase / 8.0) if seamless else (phase * (0.45 if emote == 1 else 0.18))
			var iris_pulse: float = 1.0 + sin(phase * 2.0) * 0.07
			canvas.draw_circle(pos, r * 1.05 * flare, dark)
			canvas.draw_circle(pos, r * 0.90 * flare, col)
			canvas.draw_circle(pos, r * 0.64 * iris_pulse, dark)
			canvas.draw_circle(pos, r * 0.54 * iris_pulse, light.lerp(col, 0.55))
			for i in range(8):
				var a: float = rot + float(i) * (TAU / 8.0)
				var dir := Vector2(cos(a), sin(a))
				var sp_phase: float = (phase * 2.0) if seamless else (phase * 2.0 + float(i) * (TAU / 4.0))
				var sp_ext: float = 0.88 + sin(sp_phase) * 0.04
				_draw_capsule_seg(canvas, pos + dir * (r * 0.20), pos + dir * (r * sp_ext * flare), maxf(1.5, r * 0.14), dark, 4)
			var hub_pulse: float = 1.0 + sin(phase * 2.0 + 1.57) * 0.10
			canvas.draw_circle(pos, r * 0.26 * hub_pulse, col)

		_: # Star (Flavivirus family — 6 unique point counts & proportions!)
			var star_n: int = 8
			var s_out_p: float = 1.14
			var s_out_v: float = 0.72
			var s_in_p: float = 0.94
			var s_in_v: float = 0.58
			match variant:
				1: # Dengue: sharp 6-point hex star
					star_n = 6; s_out_p = 1.22; s_out_v = 0.68; s_in_p = 1.02; s_in_v = 0.54
				2: # Zika: fine 10-point radial crown
					star_n = 10; s_out_p = 1.10; s_out_v = 0.78; s_in_p = 0.92; s_in_v = 0.64
				3: # West Nile: tall 7-point spiky star
					star_n = 7; s_out_p = 1.24; s_out_v = 0.66; s_in_p = 1.02; s_in_v = 0.52
				4: # Yellow Fever: chunky 9-point sunburst
					star_n = 9; s_out_p = 1.14; s_out_v = 0.74; s_in_p = 0.94; s_in_v = 0.60
				5: # Chikungunya: dense 12-point burst
					star_n = 12; s_out_p = 1.12; s_out_v = 0.78; s_in_p = 0.93; s_in_v = 0.64
			var rot: float = (phase / float(star_n)) if seamless else (phase * (0.30 if emote == 1 else 0.12))
			var raft_rot: float = (-rot) if seamless else (-phase * 0.12)
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			var raft := PackedVector2Array()
			var pts_n: int = star_n * 2
			var r_raft_p: float = s_in_v - 0.02
			var r_raft_v: float = r_raft_p * 0.64
			for i in range(pts_n):
				var a: float = rot + float(i) * (TAU / float(pts_n))
				var sq_phase: float = (phase * 2.0) if seamless else (phase * 2.0 + float(i / 2) * (TAU / 4.0))
				var squirm: float = 1.0 + sin(sq_phase) * 0.08 if i % 2 == 0 else 1.0
				var rad_o: float = r * (s_out_p * flare * squirm if i % 2 == 0 else s_out_v)
				var rad_i: float = r * (s_in_p * flare * squirm if i % 2 == 0 else s_in_v)
				outer.append(pos + Vector2(cos(a), sin(a)) * rad_o)
				inner.append(pos + Vector2(cos(a), sin(a)) * rad_i)
				# Interlocking inner E-protein raft kept strictly inside the outer valleys.
				var ar: float = raft_rot + float(i) * (TAU / float(pts_n)) + (TAU / float(pts_n * 2))
				var rad_r: float = r * (r_raft_p if i % 2 == 0 else r_raft_v)
				raft.append(pos + Vector2(cos(ar), sin(ar)) * rad_r)
			canvas.draw_colored_polygon(outer, dark)
			canvas.draw_colored_polygon(inner, col)
			canvas.draw_colored_polygon(raft, Color(light.r, light.g, light.b, 0.34))
			# Subtle icosahedral surface ribs evoking Flavivirus glycoprotein rafts under cryo-EM.
			var rib_col := Color(dark.r, dark.g, dark.b, 0.36)
			for i in range(0, pts_n, 2):
				var a: float = rot + float(i) * (TAU / float(pts_n))
				var dir := Vector2(cos(a), sin(a))
				var sq_phase: float = (phase * 2.0) if seamless else (phase * 2.0 + float(i / 2) * (TAU / 4.0))
				var squirm: float = 1.0 + sin(sq_phase) * 0.08
				_draw_capsule_seg(canvas, pos + dir * (r * 0.28), pos + dir * (r * 0.86 * flare * squirm), maxf(1.2, r * 0.08), rib_col, 4)
			# Lipid envelope ring & pulsing RNA nucleocapsid core.
			var env_pulse: float = 1.0 + sin(phase * 2.0) * 0.06
			var core_beat: float = 1.0 + sin(phase * 2.0 + 0.8) * 0.14
			canvas.draw_circle(pos, r * 0.44 * env_pulse, Color(dark.r, dark.g, dark.b, 0.26))
			canvas.draw_arc(pos, r * 0.44 * env_pulse, 0.0, TAU, 36, Color(dark.r, dark.g, dark.b, 0.48), maxf(1.5, r * 0.11))
			canvas.draw_circle(pos, r * 0.26 * core_beat, Color(light.r, light.g, light.b, 0.44))


static func _bullet_poly(tail_x: float, dome: Vector2, half_h: float, arc_steps: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(Vector2(tail_x, -half_h))
	for i in range(arc_steps + 1):
		var a: float = -PI * 0.5 + float(i) * (PI / float(arc_steps))
		pts.append(dome + Vector2(cos(a), sin(a)) * half_h)
	pts.append(Vector2(tail_x, half_h))
	return pts


static func _draw_capsule_seg(canvas: CanvasItem, a: Vector2, b: Vector2, width: float, color: Color, cap_steps: int = 8) -> void:
	var half_w: float = width * 0.5
	var diff: Vector2 = b - a
	if diff.length_squared() < 0.001:
		canvas.draw_circle(a, half_w, color)
		return
	var ang: float = diff.normalized().angle()
	var poly := PackedVector2Array()
	for i in range(cap_steps + 1):
		var ca: float = ang - PI * 0.5 + float(i) * (PI / float(cap_steps))
		poly.append(b + Vector2(cos(ca), sin(ca)) * half_w)
	for i in range(cap_steps + 1):
		var ca: float = ang + PI * 0.5 + float(i) * (PI / float(cap_steps))
		poly.append(a + Vector2(cos(ca), sin(ca)) * half_w)
	canvas.draw_colored_polygon(poly, color)


static func _draw_rounded_arc(canvas: CanvasItem, center: Vector2, radius: float, start_ang: float, end_ang: float, width: float, color: Color, arc_steps: int = 32, cap_steps: int = 6) -> void:
	var half_w: float = width * 0.5
	var poly := PackedVector2Array()
	for i in range(arc_steps + 1):
		var a: float = lerpf(start_ang, end_ang, float(i) / float(arc_steps))
		poly.append(center + Vector2(cos(a), sin(a)) * (radius + half_w))
	var end_c: Vector2 = center + Vector2(cos(end_ang), sin(end_ang)) * radius
	var end_t: float = Vector2(-sin(end_ang), cos(end_ang)).angle()
	for i in range(1, cap_steps):
		var ca: float = end_t - PI * 0.5 + float(i) * (PI / float(cap_steps))
		poly.append(end_c + Vector2(cos(ca), sin(ca)) * half_w)
	for i in range(arc_steps, -1, -1):
		var a: float = lerpf(start_ang, end_ang, float(i) / float(arc_steps))
		poly.append(center + Vector2(cos(a), sin(a)) * (radius - half_w))
	var start_c: Vector2 = center + Vector2(cos(start_ang), sin(start_ang)) * radius
	var start_t: float = Vector2(sin(start_ang), -cos(start_ang)).angle()
	for i in range(1, cap_steps):
		var ca: float = start_t - PI * 0.5 + float(i) * (PI / float(cap_steps))
		poly.append(start_c + Vector2(cos(ca), sin(ca)) * half_w)
	canvas.draw_colored_polygon(poly, color)
