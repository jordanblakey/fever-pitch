class_name MicroIcon
extends Control

## Animated miniature illustration for the active Lab Note strain (0=Covid, 1=Phage, 2=Adenovirus).

var strain: int = 0
var _time: float = 0.0


func set_strain(strain_idx: int) -> void:
	strain = clampi(strain_idx, 0, 2)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var bob: float = sin(_time * 3.0) * 2.0
	var pos: Vector2 = center + Vector2(0.0, bob)
	var r: float = 16.0
	var col: Color = GameConstants.COLORS[strain]
	var dark: Color = GameConstants.COLORS_DARK[strain]
	var light: Color = GameConstants.COLORS_LIGHT[strain]

	# Soft tinted backdrop circle.
	draw_circle(center, 24.0, Color(col.r, col.g, col.b, 0.14))

	match strain:
		0: # SARS-CoV-2
			for i in range(8):
				var a: float = float(i) * (TAU / 8.0) + _time * 0.25
				var d: Vector2 = Vector2(cos(a), sin(a))
				draw_line(pos + d * (r * 0.72), pos + d * (r * 1.24), dark, 2.8, true)
				draw_circle(pos + d * (r * 1.24), 3.6, dark)
				draw_circle(pos + d * (r * 1.24), 2.4, col)
			draw_circle(pos, r, dark)
			draw_circle(pos, r * 0.85, col)
			draw_circle(pos + Vector2(-5.0, -5.5), 2.5, Color(light.r, light.g, light.b, 0.6))
		1: # Influenza (Flu)
			var rx: float = 19.0
			var ry: float = 14.0
			for i in range(10):
				var a: float = float(i) * (TAU / 10.0) + _time * 0.2
				var base := pos + Vector2(cos(a) * rx * 0.82, sin(a) * ry * 0.82)
				var tip := pos + Vector2(cos(a) * (rx + 5.5), sin(a) * (ry + 5.5))
				draw_line(base, tip, dark, 2.4, true)
				if i % 2 == 0:
					var perp := Vector2(-sin(a), cos(a)) * 2.8
					draw_colored_polygon(PackedVector2Array([
						tip + Vector2(cos(a), sin(a)) * 2.2,
						tip - Vector2(cos(a), sin(a)) * 1.8 + perp,
						tip - Vector2(cos(a), sin(a)) * 1.8 - perp,
					]), col)
				else:
					var perp := Vector2(-sin(a), cos(a)) * 3.0
					draw_line(tip - perp, tip + perp, dark, 3.6, true)
					draw_line(tip - perp, tip + perp, col, 2.0, true)
			var pts := PackedVector2Array()
			var pts_in := PackedVector2Array()
			for i in range(16):
				var a: float = float(i) * (TAU / 16.0)
				pts.append(pos + Vector2(cos(a) * rx, sin(a) * ry))
				pts_in.append(pos + Vector2(cos(a) * rx * 0.86, sin(a) * ry * 0.84))
			draw_colored_polygon(pts, dark)
			draw_colored_polygon(pts_in, col)
			draw_circle(pos + Vector2(-6.0, -5.0), 2.3, Color(light.r, light.g, light.b, 0.6))
		_: # Adenovirus
			var verts := PackedVector2Array()
			var verts_in := PackedVector2Array()
			for i in range(6):
				var a: float = float(i) * (TAU / 6.0) + _time * 0.2
				var d: Vector2 = Vector2(cos(a), sin(a))
				var tip: Vector2 = pos + d * (r * 1.32)
				draw_line(pos + d * (r * 0.72), tip, dark, 2.0, true)
				draw_circle(tip, 2.6, light)
				draw_arc(tip, 2.6, 0.0, TAU, 10, dark, 1.1)
				verts.append(pos + d * (r * 0.92))
				verts_in.append(pos + d * (r * 0.76))
			draw_colored_polygon(verts, dark)
			draw_colored_polygon(verts_in, col)
			draw_circle(pos + Vector2(-4.0, -4.5), 2.2, Color(light.r, light.g, light.b, 0.6))
