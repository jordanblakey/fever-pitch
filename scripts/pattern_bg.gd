class_name PatternBackground
extends Control

## 20 distinct animated repeating procedural background patterns, one per level theme.
## Bakes a single seamless 2x2 tile (128x128) into a SubViewport on level change
## and tiles it across the screen in one GPU draw call for locked 60 FPS on WebGL2.

const PALETTES: Array[Array] = [
	[Color(0.07, 0.05, 0.13), Color(0.55, 0.35, 0.95)], # 0: Midnight Indigo
	[Color(0.05, 0.10, 0.14), Color(0.18, 0.78, 0.85)], # 1: Deep Teal
	[Color(0.12, 0.05, 0.10), Color(0.95, 0.35, 0.55)], # 2: Berry Plum
	[Color(0.06, 0.11, 0.09), Color(0.28, 0.82, 0.56)], # 3: Emerald Clinic
	[Color(0.11, 0.08, 0.05), Color(0.96, 0.68, 0.24)], # 4: Warm Amber Lab
	[Color(0.06, 0.07, 0.15), Color(0.40, 0.60, 0.98)], # 5: Cobalt Night
	[Color(0.12, 0.06, 0.07), Color(0.96, 0.42, 0.36)], # 6: Crimson Ward
	[Color(0.09, 0.06, 0.14), Color(0.76, 0.44, 0.96)], # 7: Violet Pulse
	[Color(0.05, 0.10, 0.11), Color(0.32, 0.86, 0.78)], # 8: Seafoam Glass
	[Color(0.10, 0.09, 0.06), Color(0.88, 0.78, 0.32)], # 9: Citrine Glow
	[Color(0.07, 0.06, 0.11), Color(0.68, 0.74, 0.92)], # 10: Slate Mist
	[Color(0.11, 0.05, 0.08), Color(0.98, 0.45, 0.68)], # 11: Rose Fever
	[Color(0.05, 0.09, 0.13), Color(0.30, 0.68, 0.96)], # 12: Glacier Blue
	[Color(0.08, 0.11, 0.06), Color(0.56, 0.88, 0.34)], # 13: Lime Serum
	[Color(0.12, 0.07, 0.05), Color(0.98, 0.54, 0.28)], # 14: Tangerine Heat
	[Color(0.08, 0.05, 0.12), Color(0.88, 0.36, 0.82)], # 15: Orchid Lab
	[Color(0.06, 0.08, 0.12), Color(0.45, 0.82, 0.88)], # 16: Arctic Cyan
	[Color(0.10, 0.06, 0.09), Color(0.94, 0.52, 0.48)], # 17: Coral Haze
	[Color(0.06, 0.10, 0.10), Color(0.42, 0.86, 0.66)], # 18: Mint Tonic
	[Color(0.09, 0.07, 0.13), Color(0.82, 0.66, 0.98)], # 19: Lavender Chill
]


class TileDrawer extends Node2D:
	var owner_bg: PatternBackground

	func _draw() -> void:
		if owner_bg != null:
			owner_bg._draw_tile_sheet(self)


var pattern_index: int = 0
var _scroll: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _tile: float = 64.0
var _level_map: Array[int] = []
var _tile_vp: SubViewport
var _tile_drawer: TileDrawer
var _glow_mat: ShaderMaterial


func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_build_level_map()
	_setup_tile_cache()
	_setup_bottom_glow()
	_update_glow_color()


func _setup_bottom_glow() -> void:
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform vec4 glow_color : source_color = vec4(0.18, 0.28, 0.42, 1.0);
uniform float max_alpha = 0.16;

void fragment() {
	float g = smoothstep(0.32, 1.0, UV.y);
	g = g * g;
	// Triangular screen-space dithering eliminates 8-bit gradient banding on dark backgrounds
	float r1 = fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453);
	float r2 = fract(sin(dot(FRAGCOORD.xy, vec2(39.3468, 11.135))) * 43758.5453);
	float dither = (r1 + r2 - 1.0) / 255.0;
	float alpha = clamp(g * max_alpha + dither * smoothstep(0.0, 0.04, g), 0.0, 1.0);
	COLOR = vec4(glow_color.rgb, alpha);
}
"""
	_glow_mat = ShaderMaterial.new()
	_glow_mat.shader = shader

	var glow_rect := ColorRect.new()
	glow_rect.name = "BottomGlow"
	glow_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow_rect.material = _glow_mat
	add_child(glow_rect)


func _update_glow_color() -> void:
	if _glow_mat != null:
		var pal: Array = PALETTES[pattern_index % PALETTES.size()]
		_glow_mat.set_shader_parameter("glow_color", pal[1])


func _setup_tile_cache() -> void:
	var period: int = int(_tile * 2.0)
	_tile_vp = SubViewport.new()
	_tile_vp.size = Vector2i(period, period)
	_tile_vp.transparent_bg = false
	_tile_vp.disable_3d = true
	_tile_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	_tile_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_tile_vp)

	_tile_drawer = TileDrawer.new()
	_tile_drawer.owner_bg = self
	_tile_vp.add_child(_tile_drawer)


func _build_level_map() -> void:
	_level_map.clear()
	for i in range(20):
		_level_map.append(i)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_level_map.shuffle()


func set_level(level: int) -> void:
	if _level_map.is_empty():
		_build_level_map()
	var idx: int = maxi(0, level - 1) % _level_map.size()
	pattern_index = _level_map[idx]
	if _tile_vp != null and _tile_drawer != null:
		_tile_drawer.queue_redraw()
		_tile_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_update_glow_color()
	queue_redraw()


func set_pattern_index(idx: int) -> void:
	pattern_index = posmod(idx, PALETTES.size())
	if _tile_vp != null and _tile_drawer != null:
		_tile_drawer.queue_redraw()
		_tile_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_update_glow_color()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	var angle: float = 0.42 + float(pattern_index % 5) * 0.28
	var speed: float = 14.0 + float(pattern_index % 3) * 4.0
	_scroll += Vector2(cos(angle), sin(angle)) * speed * delta
	_scroll.x = fposmod(_scroll.x, _tile * 2.0)
	_scroll.y = fposmod(_scroll.y, _tile * 2.0)
	queue_redraw()


func _draw() -> void:
	if _tile_vp != null:
		var tex: Texture2D = _tile_vp.get_texture()
		var period: float = _tile * 2.0
		var y: float = -period + _scroll.y
		while y < size.y:
			var x: float = -period + _scroll.x
			while x < size.x:
				draw_texture_rect(tex, Rect2(x, y, period, period), false)
				x += period
			y += period


func _draw_tile_sheet(canvas: CanvasItem) -> void:
	var pal: Array = PALETTES[pattern_index % PALETTES.size()]
	var bg: Color = pal[0]
	var accent: Color = pal[1]
	var fg: Color = Color(accent.r, accent.g, accent.b, 0.085)
	var fg_soft: Color = Color(accent.r, accent.g, accent.b, 0.048)
	var step: float = _tile
	canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(step * 2.0, step * 2.0)), bg, true)

	if pattern_index == 13:
		var seg_dx: float = step / 24.0
		for r in range(2):
			var y: float = float(r) * step
			var pts := PackedVector2Array()
			var x: float = 0.0
			while x <= step * 2.0 + 0.5:
				var phase_x: float = x / step
				pts.append(Vector2(x, y + step * 0.5 + sin(phase_x * TAU) * step * 0.18))
				x += seg_dx
			canvas.draw_polyline(pts, fg, 2.5, true)
		return

	# Draw -1..2 so boundary-crossing motifs (polka dots, honeycomb, bricks, dots) wrap seamlessly.
	for row in range(-1, 3):
		for col in range(-1, 3):
			_draw_tile(canvas, Vector2(float(col) * step, float(row) * step), step, row, col, fg, fg_soft)


func _draw_tile(canvas: CanvasItem, pos: Vector2, s: float, row: int, col: int, fg: Color, fg_soft: Color) -> void:
	var c: Vector2 = pos + Vector2(s * 0.5, s * 0.5)
	var parity_r: int = posmod(row, 2)
	var parity_c: int = posmod(col, 2)
	var parity_rc: int = posmod(row + col, 2)
	match pattern_index:
		0: # Polka Dots (offset)
			var off_x: float = s * 0.5 if parity_r == 1 else 0.0
			canvas.draw_circle(Vector2(c.x + off_x, c.y), s * 0.16, fg)
		1: # Diagonal Stripes
			canvas.draw_line(pos + Vector2(0, s), pos + Vector2(s, 0), fg, 8.0)
			canvas.draw_line(pos + Vector2(0, s * 0.5), pos + Vector2(s * 0.5, 0), fg_soft, 5.0)
		2: # Checkerboard
			if parity_rc == 0:
				canvas.draw_rect(Rect2(pos, Vector2(s, s)), fg_soft, true)
		3: # Medical Crosses / Plus Signs
			var arm: float = s * 0.22
			var thick: float = s * 0.11
			canvas.draw_rect(Rect2(c.x - arm, c.y - thick * 0.5, arm * 2.0, thick), fg, true)
			canvas.draw_rect(Rect2(c.x - thick * 0.5, c.y - arm, thick, arm * 2.0), fg, true)
		4: # Diamonds
			var d: float = s * 0.34
			canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -d), c + Vector2(d, 0),
				c + Vector2(0, d), c + Vector2(-d, 0),
			]), fg_soft)
		5: # Concentric Rings
			canvas.draw_arc(c, s * 0.36, 0.0, TAU, 48, fg_soft, 2.0, true)
			canvas.draw_arc(c, s * 0.20, 0.0, TAU, 36, fg, 2.0, true)
		6: # Chevrons
			canvas.draw_line(pos + Vector2(0, s * 0.7), pos + Vector2(s * 0.5, s * 0.25), fg, 3.0)
			canvas.draw_line(pos + Vector2(s * 0.5, s * 0.25), pos + Vector2(s, s * 0.7), fg, 3.0)
		7: # Honeycomb Hexes
			var off_y: float = s * 0.5 if parity_c == 1 else 0.0
			var hc: Vector2 = c + Vector2(0, off_y)
			var r: float = s * 0.36
			var pts := PackedVector2Array()
			for i in range(7):
				var a: float = float(i) * (TAU / 6.0)
				pts.append(hc + Vector2(cos(a), sin(a)) * r)
			canvas.draw_polyline(pts, fg, 2.0)
		8: # Triangle Mosaic
			canvas.draw_colored_polygon(PackedVector2Array([
				pos, pos + Vector2(s, 0), pos + Vector2(0, s),
			]), fg_soft if parity_rc == 0 else Color(fg_soft.r, fg_soft.g, fg_soft.b, fg_soft.a * 0.45))
		9: # Mini Floating Capsules
			var ang: float = 0.65 if parity_rc == 0 else -0.65
			var dir: Vector2 = Vector2(cos(ang), sin(ang)) * (s * 0.14)
			canvas.draw_line(c - dir, c, fg, 10.0, true)
			canvas.draw_line(c, c + dir, fg_soft, 10.0, true)
		10: # 4-Point Starfield Sparkles
			var d: float = s * (0.18 if parity_rc == 0 else 0.11)
			canvas.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -d), c + Vector2(d * 0.3, -d * 0.3),
				c + Vector2(d, 0), c + Vector2(d * 0.3, d * 0.3),
				c + Vector2(0, d), c + Vector2(-d * 0.3, d * 0.3),
				c + Vector2(-d, 0), c + Vector2(-d * 0.3, -d * 0.3),
			]), fg)
		11: # Brick Wall
			var bx: float = s * 0.5 if parity_r == 1 else 0.0
			canvas.draw_rect(Rect2(pos + Vector2(bx + 3.0, 3.0), Vector2(s - 6.0, s * 0.5 - 6.0)), fg_soft, true)
			canvas.draw_rect(Rect2(pos + Vector2(bx + 3.0, s * 0.5 + 3.0), Vector2(s - 6.0, s * 0.5 - 6.0)), fg, false, 1.5)
		12: # Basketweave
			if parity_rc == 0:
				canvas.draw_rect(Rect2(pos + Vector2(4, 10), Vector2(s - 8, 12)), fg, true)
				canvas.draw_rect(Rect2(pos + Vector2(4, s - 22), Vector2(s - 8, 12)), fg_soft, true)
			else:
				canvas.draw_rect(Rect2(pos + Vector2(10, 4), Vector2(12, s - 8)), fg, true)
				canvas.draw_rect(Rect2(pos + Vector2(s - 22, 4), Vector2(12, s - 8)), fg_soft, true)
		13: # Sine Waves (handled in _draw_tile_sheet)
			pass
		14: # Concentric Squares
			canvas.draw_rect(Rect2(pos + Vector2(8, 8), Vector2(s - 16, s - 16)), fg_soft, false, 2.0)
			canvas.draw_rect(Rect2(pos + Vector2(20, 20), Vector2(s - 40, s - 40)), fg, false, 2.0)
		15: # Dotted Grid
			canvas.draw_line(pos, pos + Vector2(s, 0), fg_soft, 1.0)
			canvas.draw_line(pos, pos + Vector2(0, s), fg_soft, 1.0)
			canvas.draw_circle(pos, 3.5, fg)
		16: # Hourglass / Bowtie
			canvas.draw_colored_polygon(PackedVector2Array([
				pos + Vector2(10, 12), pos + Vector2(s - 10, 12), c,
			]), fg)
			canvas.draw_colored_polygon(PackedVector2Array([
				pos + Vector2(10, s - 12), pos + Vector2(s - 10, s - 12), c,
			]), fg_soft)
		17: # Offset Slashes
			if parity_rc == 0:
				canvas.draw_line(pos + Vector2(12, s - 12), pos + Vector2(s - 12, 12), fg, 3.5)
			else:
				canvas.draw_line(pos + Vector2(12, 12), pos + Vector2(s - 12, s - 12), fg_soft, 3.5)
		18: # Seigaiha Arc Scales
			var ac: Vector2 = pos + Vector2(s * 0.5, s)
			canvas.draw_arc(ac, s * 0.45, PI, TAU, 36, fg_soft, 2.0, true)
			canvas.draw_arc(ac, s * 0.28, PI, TAU, 28, fg, 2.0, true)
		19: # Circuit Nodes
			canvas.draw_line(c, c + Vector2(s * 0.5, 0), fg_soft, 2.0)
			canvas.draw_line(c, c + Vector2(0, s * 0.5), fg_soft, 2.0)
			canvas.draw_circle(c, 5.0, fg)
			canvas.draw_circle(c, 2.2, fg_soft)
