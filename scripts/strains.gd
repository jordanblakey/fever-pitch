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


static func roll_roster(rng: RandomNumberGenerator, featured_idx: int = -1, count: int = 3) -> Array[Dictionary]:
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

	var chosen: Array[int] = []
	chosen.resize(count)
	chosen.fill(-1)
	var slot_for_featured: int = -1
	if featured_idx >= 0 and featured_idx < ROSTER.size():
		slot_for_featured = featured_idx % count
		chosen[slot_for_featured] = featured_idx

	var p_cursor: int = 0
	for s in range(count):
		if chosen[s] < 0:
			chosen[s] = pool[p_cursor]
			p_cursor += 1

	var result: Array[Dictionary] = []
	for color_idx in range(count):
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
	variant: int = 0,
	inner_glow: bool = false
) -> void:
	var glow_amt: float = GameConstants.microscopy_inner_glow if inner_glow else 0.0
	inner_glow = (glow_amt > 0.01)
	var glow_sz: float = maxf(0.1, GameConstants.microscopy_glow_size)
	var glow_sp: float = clampf(GameConstants.microscopy_glow_spread, 0.0, 1.5)
	var g_tint: Color = GameConstants.microscopy_glow_tint
	# Keep the strain's own rich hue (no milky white Screen washout) so the
	# darkfield membrane edge reads as vivid cross-section fluorescence.
	var vivid_col := Color(clampf(col.r * 1.18, 0.0, 1.0), clampf(col.g * 1.18, 0.0, 1.0), clampf(col.b * 1.18, 0.0, 1.0), 1.0)
	var g_base: Color = vivid_col.lerp(Color(g_tint.r, g_tint.g, g_tint.b, 1.0), clampf(g_tint.a, 0.0, 1.0))
	var glow_col := Color(g_base.r, g_base.g, g_base.b, clampf(0.45 * glow_amt, 0.0, 1.0))
	var glow_soft := Color(g_base.r, g_base.g, g_base.b, clampf(0.22 * glow_amt, 0.0, 1.0))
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
				if inner_glow:
					_draw_inner_rim_circle(canvas, tip, r * c_knob_o, glow_col, glow_sz, glow_sp)
			canvas.draw_circle(pos, r, dark)
			canvas.draw_circle(pos, r * 0.85, col)
			if inner_glow:
				_draw_inner_rim_circle(canvas, pos, r, glow_col, glow_sz, glow_sp)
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
			var rx: float = r * 1.04
			var ry: float = r * 0.84
			var f_stalks: int = 10
			var f_segs: int = 4
			if variant == 1: # RSV: elongated filament (balanced so it never looks crushed)
				rx = r * 1.16
				ry = r * 0.78
				f_stalks = 12
				f_segs = 5
			elif variant == 2: # Parainfluenza: rounder plump ovoid
				rx = r * 0.98
				ry = r * 0.90
				f_stalks = 8
				f_segs = 3
			for i in range(f_stalks):
				var base_a: float = float(i) * (TAU / float(f_stalks))
				var flex_a: float = base_a + sin(phase + float(i) * (TAU / float(maxi(2, f_stalks / 2)))) * 0.10
				var ext: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / float(maxi(2, f_stalks / 2)))) * 0.06
				# Anchor slightly inside the dark membrane with a rounded base cap so flexing stalks never gap.
				var base_outer := Vector2(cos(base_a) * rx * 0.94, sin(base_a) * ry * 0.94)
				var tip := Vector2(cos(flex_a) * (rx + r * 0.36 * flare * ext), sin(flex_a) * (ry + r * 0.36 * flare * ext))
				var stalk_dir: Vector2 = (tip - base_outer).normalized()
				var n_dir := Vector2(-stalk_dir.y, stalk_dir.x)
				var sw: float = maxf(0.9, r * 0.085)
				var ang_back: float = (-stalk_dir).angle()
				if i % 2 == 0:
					# Unified HA triangle + stalk polygon with rounded base anchor.
					var hw: float = r * 0.22
					var neck: Vector2 = tip - stalk_dir * (r * 0.14)
					var apex: Vector2 = tip + stalk_dir * (r * 0.18)
					var tri_stalk := PackedVector2Array([
						base_outer - n_dir * sw,
						neck - n_dir * sw,
						neck - n_dir * hw,
						apex,
						neck + n_dir * hw,
						neck + n_dir * sw,
						base_outer + n_dir * sw,
					])
					for bk in range(1, 6):
						var ba: float = ang_back - PI * 0.5 + float(bk) * (PI / 6.0)
						tri_stalk.append(base_outer + Vector2(cos(ba), sin(ba)) * sw)
					canvas.draw_colored_polygon(tri_stalk, dark)
					# Inner colored triangle head sitting cleanly on the outer tip.
					var in_neck: Vector2 = tip - stalk_dir * (r * 0.10)
					var in_hw: float = r * 0.15
					var in_apex: Vector2 = tip + stalk_dir * (r * 0.11)
					canvas.draw_colored_polygon(PackedVector2Array([
						in_apex,
						in_neck + n_dir * in_hw,
						in_neck - n_dir * in_hw,
					]), col)
				else:
					# Unified NA T-bar + stalk polygon with rounded base anchor.
					var t_hw: float = r * 0.22
					var t_hr: float = maxf(1.2, r * 0.125)
					var t_in: Vector2 = tip - stalk_dir * t_hr
					var t_poly := PackedVector2Array()
					t_poly.append(base_outer - n_dir * sw)
					t_poly.append(t_in - n_dir * sw)
					var r_end: Vector2 = tip - n_dir * t_hw
					var ang_n: float = (-n_dir).angle()
					for k in range(13):
						var ka: float = ang_n - PI * 0.5 + float(k) * (PI / 12.0)
						t_poly.append(r_end + Vector2(cos(ka), sin(ka)) * t_hr)
					var l_end: Vector2 = tip + n_dir * t_hw
					var ang_p: float = n_dir.angle()
					for k in range(13):
						var ka: float = ang_p - PI * 0.5 + float(k) * (PI / 12.0)
						t_poly.append(l_end + Vector2(cos(ka), sin(ka)) * t_hr)
					t_poly.append(t_in + n_dir * sw)
					t_poly.append(base_outer + n_dir * sw)
					for bk in range(1, 10):
						var ba: float = ang_back - PI * 0.5 + float(bk) * (PI / 10.0)
						t_poly.append(base_outer + Vector2(cos(ba), sin(ba)) * sw)
					canvas.draw_colored_polygon(t_poly, dark)
					_draw_capsule_seg(canvas, l_end, r_end, maxf(1.2, r * 0.14), col, 14)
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
			if inner_glow:
				_draw_inner_rim_poly(canvas, pts, Vector2.ZERO, glow_col, glow_sz, glow_sp)
			# Translucent inner M1 matrix protein shell framing the 8 wriggling RNA segments.
			canvas.draw_colored_polygon(pts_m1, Color(light.r, light.g, light.b, 0.28))
			canvas.draw_circle(Vector2.ZERO, r * (0.36 + sin(phase * 2.0) * 0.04), Color(dark.r, dark.g, dark.b, 0.18))
			var seg_col := Color(dark.r, dark.g, dark.b, 0.52)
			for s in range(f_segs):
				var sx: float = (float(s) - float(f_segs - 1) * 0.5) * (r * (0.26 if f_segs == 5 else 0.31))
				var sy_top: float = sin(phase * 2.0 + float(s) * 1.57) * (r * 0.07)
				var sy_bot: float = sin(phase * 2.0 + float(s) * 1.57 + 2.1) * (r * 0.07)
				_draw_capsule_seg(canvas, Vector2(sx, -ry * 0.42 + sy_top), Vector2(sx, -ry * 0.08 + sy_top), maxf(1.4, r * 0.14), seg_col, 12)
				_draw_capsule_seg(canvas, Vector2(sx, ry * 0.10 + sy_bot), Vector2(sx, ry * 0.44 + sy_bot), maxf(1.4, r * 0.14), seg_col, 12)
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
				if inner_glow:
					_draw_inner_rim_circle(canvas, tip, r * a_knob_o, glow_col, glow_sz, glow_sp)
				verts.append(pos + dir * (r * a_body))
				verts_in.append(pos + dir * (r * (a_body - 0.16)))
			canvas.draw_colored_polygon(verts, dark)
			canvas.draw_colored_polygon(verts_in, col)
			if inner_glow:
				_draw_inner_rim_poly(canvas, verts, pos, glow_col, glow_sz, glow_sp)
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
			if inner_glow:
				_draw_inner_rim_poly(canvas, outer_poly, Vector2((tail_x + dome.x) * 0.5, 0.0), glow_col, glow_sz, glow_sp)
			# Translucent inner nucleocapsid sheath & travelling helical RNP coils (Rhabdovirus cryo-EM!).
			canvas.draw_colored_polygon(sheath_poly, Color(light.r, light.g, light.b, 0.26))
			var stripe_col := Color(dark.r, dark.g, dark.b, 0.46)
			var shine_col := Color(light.r, light.g, light.b, 0.34)
			var scroll: float = fposmod(phase / TAU, 1.0)
			var step_x: float = r * 0.34
			for s in range(4):
				var t_slot: float = (float(s) + scroll) / 4.0
				var env_a: float = clampf(sin(t_slot * PI) * 1.4, 0.0, 1.0)
				var sx: float = tail_x + r * 0.30 + (float(s) + scroll) * (r * 0.30)
				var lean: float = r * (0.12 + sin(phase + float(s) * 1.57) * 0.03)
				var dome_dx: float = maxf(0.0, (sx + lean * 0.5) - dome.x)
				var y_span: float = sqrt(maxf(0.0, inner_h * inner_h - dome_dx * dome_dx)) * 0.78
				if y_span < r * 0.14:
					continue
				var s_col := Color(stripe_col.r, stripe_col.g, stripe_col.b, stripe_col.a * env_a)
				var sh_col := Color(shine_col.r, shine_col.g, shine_col.b, shine_col.a * env_a)
				_draw_capsule_seg(canvas, Vector2(sx, -y_span), Vector2(sx + lean, y_span), maxf(1.5, r * 0.13), s_col, 4)
				_draw_capsule_seg(canvas, Vector2(sx + r * 0.11, -y_span * 0.92), Vector2(sx + lean + r * 0.11, y_span * 0.92), maxf(1.0, r * 0.08), sh_col, 4)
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
			var lobe_centers: Array[Vector2] = []
			var lobe_radii_out: Array[float] = []
			var lobe_radii_in: Array[float] = []
			for i in range(b_lobes):
				var a: float = float(i) * (TAU / float(b_lobes)) + berry_rot
				var ripple: float = 1.0 + sin(phase * 2.0 + float(i) * (TAU / 4.0)) * 0.07
				var lobe: Vector2 = pos + Vector2(cos(a), sin(a)) * (r * 0.64 * flare * ripple)
				var wobble_r: float = sin(phase * 2.0 + float(i) * 1.57)
				lobe_centers.append(lobe)
				lobe_radii_out.append(r * (b_out + wobble_r * 0.025))
				lobe_radii_in.append(r * (b_in + wobble_r * 0.020))
			# Single seamless union-envelope polygons so Berry never shows Venn-diagram circle overlap.
			var env_steps: int = 96
			var outer_env := PackedVector2Array()
			var inner_env := PackedVector2Array()
			for s in range(env_steps):
				var ang: float = float(s) * (TAU / float(env_steps))
				var u := Vector2(cos(ang), sin(ang))
				var max_out: float = r * (b_core + 0.04)
				var max_in: float = r * b_core
				for j in range(b_lobes):
					var lc: Vector2 = lobe_centers[j] - pos
					var proj: float = u.dot(lc)
					var lcsq: float = lc.length_squared()
					var lr_o: float = lobe_radii_out[j]
					var disc_o: float = proj * proj - (lcsq - lr_o * lr_o)
					if disc_o >= 0.0:
						var to: float = proj + sqrt(disc_o)
						if to > max_out:
							max_out = to
					var lr_i: float = lobe_radii_in[j]
					var disc_i: float = proj * proj - (lcsq - lr_i * lr_i)
					if disc_i >= 0.0:
						var ti: float = proj + sqrt(disc_i)
						if ti > max_in:
							max_in = ti
				outer_env.append(pos + u * max_out)
				inner_env.append(pos + u * max_in)
			canvas.draw_colored_polygon(outer_env, dark)
			canvas.draw_colored_polygon(inner_env, col)
			if inner_glow:
				_draw_inner_rim_poly(canvas, outer_env, pos, glow_col, glow_sz, glow_sp)
			# Shifting breathing capsid dimples.
			for d_i in range(dimples.size()):
				var d: Vector2 = dimples[d_i]
				var drift := Vector2(sin(phase + float(d_i) * 2.094), cos(phase + float(d_i) * 2.094)) * (r * 0.045)
				var dr: float = r * (0.14 + sin(phase * 2.0 + float(d_i) * 2.094) * 0.022)
				var dp: Vector2 = pos + d * r + drift
				canvas.draw_circle(dp, dr * 1.48, Color(light.r, light.g, light.b, 0.16) if inner_glow else Color(dark.r, dark.g, dark.b, 0.16))
				canvas.draw_circle(dp, dr, Color(light.r, light.g, light.b, 0.24) if inner_glow else Color(dark.r, dark.g, dark.b, 0.36))

		5: # Wheel (Rotavirus — rippling spoked wheel + iris-pulsing inner hub)
			var rot: float = (phase / 8.0) if seamless else (phase * (0.45 if emote == 1 else 0.18))
			var iris_pulse: float = 1.0 + sin(phase * 2.0) * 0.07
			canvas.draw_circle(pos, r * 1.05 * flare, dark)
			canvas.draw_circle(pos, r * 0.90 * flare, col)
			if inner_glow:
				_draw_inner_rim_circle(canvas, pos, r * 1.05 * flare, glow_col, glow_sz, glow_sp)
			canvas.draw_circle(pos, r * 0.64 * iris_pulse, dark)
			var wheel_mid: Color = light.lerp(col, 0.55)
			if inner_glow:
				wheel_mid.a = 0.42
			canvas.draw_circle(pos, r * 0.54 * iris_pulse, wheel_mid)
			if inner_glow:
				_draw_inner_rim_circle(canvas, pos, r * 0.64 * iris_pulse, glow_col, glow_sz, glow_sp)
			var hub_pulse: float = 1.0 + sin(phase * 2.0 + 1.57) * 0.10
			var hub_r: float = r * 0.26 * hub_pulse
			var rim_in_r: float = r * 0.90 * flare
			for i in range(8):
				var a: float = rot + float(i) * (TAU / 8.0)
				var dir := Vector2(cos(a), sin(a))
				var sp_phase: float = (phase * 2.0) if seamless else (phase * 2.0 + float(i) * (TAU / 4.0))
				var sp_ext: float = minf(rim_in_r, r * (0.86 + sin(sp_phase) * 0.03) * flare)
				var p_start: Vector2 = pos + dir * (hub_r + r * 0.06)
				var p_end: Vector2 = pos + dir * maxf(hub_r + r * 0.10, sp_ext - r * 0.05)
				_draw_capsule_seg(canvas, p_start, p_end, maxf(1.5, r * 0.13), dark, 4)
			var hub_col: Color = col
			if inner_glow:
				hub_col.a = 0.52
			canvas.draw_circle(pos, hub_r, hub_col)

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
			if inner_glow:
				_draw_inner_rim_poly(canvas, outer, pos, glow_col, glow_sz, glow_sp)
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
	var cr: float = minf(half_h * 0.28, absf(dome.x - tail_x) * 0.35)
	var c_steps: int = 5
	# Top-left rounded tail corner
	var tl_c := Vector2(tail_x + cr, -half_h + cr)
	for i in range(c_steps + 1):
		var a: float = PI + float(i) * (PI * 0.5 / float(c_steps))
		pts.append(tl_c + Vector2(cos(a), sin(a)) * cr)
	# Semicircular right dome
	for i in range(arc_steps + 1):
		var a: float = -PI * 0.5 + float(i) * (PI / float(arc_steps))
		pts.append(dome + Vector2(cos(a), sin(a)) * half_h)
	# Bottom-left rounded tail corner
	var bl_c := Vector2(tail_x + cr, half_h - cr)
	for i in range(c_steps + 1):
		var a: float = PI * 0.5 + float(i) * (PI * 0.5 / float(c_steps))
		pts.append(bl_c + Vector2(cos(a), sin(a)) * cr)
	return pts


static func _draw_capsule_seg(canvas: CanvasItem, a: Vector2, b: Vector2, width: float, color: Color, cap_steps: int = 14) -> void:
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


## Strictly-inside outer-membrane cross-section rim glow (zero seam at 0/TAU, zero outside spill).
static func _draw_inner_rim_circle(canvas: CanvasItem, center: Vector2, radius: float, base_col: Color, glow_sz: float, glow_sp: float) -> void:
	if radius < 3.0:
		return
	var rim_w: float = minf(radius * 0.45, maxf(1.4, radius * 0.06 * glow_sz))
	var soft_w: float = minf(radius * 0.75, maxf(2.4, radius * (0.12 + 0.06 * glow_sp) * glow_sz))
	var soft_col := Color(base_col.r, base_col.g, base_col.b, clampf(base_col.a * 0.34, 0.0, 1.0))
	_draw_closed_ring_circle(canvas, center, radius - soft_w, radius, soft_col, 40)
	_draw_closed_ring_circle(canvas, center, radius - rim_w, radius, base_col, 40)


static func _draw_closed_ring_circle(canvas: CanvasItem, center: Vector2, r_in: float, r_out: float, color: Color, segs: int = 40) -> void:
	if r_out <= r_in or r_out <= 0.5:
		return
	var ri: float = maxf(0.0, r_in)
	var pts := PackedVector2Array()
	var indices := PackedInt32Array()
	var cols := PackedColorArray()
	for i in range(segs):
		var a: float = float(i) * (TAU / float(segs))
		var d := Vector2(cos(a), sin(a))
		pts.append(center + d * r_out)
		pts.append(center + d * ri)
		cols.append(color)
		cols.append(color)
	for i in range(segs):
		var i0: int = i * 2
		var i1: int = i0 + 1
		var i2: int = ((i + 1) % segs) * 2
		var i3: int = i2 + 1
		indices.append(i0); indices.append(i2); indices.append(i1)
		indices.append(i1); indices.append(i2); indices.append(i3)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, pts, cols)


static func _draw_inner_rim_poly(canvas: CanvasItem, poly: PackedVector2Array, center: Vector2, base_col: Color, glow_sz: float, glow_sp: float) -> void:
	var n: int = poly.size()
	if n < 3:
		return
	var avg_r: float = poly[0].distance_to(center)
	var rim_w: float = minf(avg_r * 0.45, maxf(1.4, avg_r * 0.06 * glow_sz))
	var soft_w: float = minf(avg_r * 0.75, maxf(2.4, avg_r * (0.12 + 0.06 * glow_sp) * glow_sz))
	var soft_col := Color(base_col.r, base_col.g, base_col.b, clampf(base_col.a * 0.34, 0.0, 1.0))
	_draw_closed_ring_poly(canvas, poly, center, soft_w, soft_col)
	_draw_closed_ring_poly(canvas, poly, center, rim_w, base_col)


static func _draw_closed_ring_poly(canvas: CanvasItem, poly: PackedVector2Array, center: Vector2, width: float, color: Color) -> void:
	var n: int = poly.size()
	if n < 3 or width <= 0.1:
		return
	var pts := PackedVector2Array()
	var indices := PackedInt32Array()
	var cols := PackedColorArray()
	for i in range(n):
		var d: Vector2 = poly[i] - center
		var len_d: float = d.length()
		var p_in: Vector2 = center if len_d <= width else (center + d * ((len_d - width) / len_d))
		pts.append(poly[i])
		pts.append(p_in)
		cols.append(color)
		cols.append(color)
	for i in range(n):
		var i0: int = i * 2
		var i1: int = i0 + 1
		var i2: int = ((i + 1) % n) * 2
		var i3: int = i2 + 1
		indices.append(i0); indices.append(i2); indices.append(i1)
		indices.append(i1); indices.append(i2); indices.append(i3)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, pts, cols)
