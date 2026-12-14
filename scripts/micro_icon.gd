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
		1: # T4 Bacteriophage (friendly helper!)
			var head_c: Vector2 = pos + Vector2(0.0, -4.5)
			var head_r: float = 11.5
			var neck_top: Vector2 = head_c + Vector2(0.0, 8.5)
			var neck_bot: Vector2 = pos + Vector2(0.0, 11.5)
			draw_line(neck_top, neck_bot, dark, 5.5, true)
			draw_line(neck_top, neck_bot, col, 2.8, true)
			for side in [-1.0, 1.0]:
				for tier in [0.0, 1.0]:
					var swing: float = sin(_time * 4.5 + tier * 1.4 + side) * 1.6
					var knee: Vector2 = neck_bot + Vector2(side * (9.5 + tier * 3.0), -1.5 + swing * 0.4)
					var foot: Vector2 = neck_bot + Vector2(side * (15.5 + tier * 2.5), 6.5 + swing)
					draw_line(neck_bot, knee, dark, 2.2, true)
					draw_line(knee, foot, dark, 2.0, true)
					draw_circle(foot, 1.4, col)
			var hex := PackedVector2Array()
			var hex_in := PackedVector2Array()
			for i in range(6):
				var a: float = float(i) * (TAU / 6.0) - PI * 0.5
				hex.append(head_c + Vector2(cos(a), sin(a)) * head_r)
				hex_in.append(head_c + Vector2(cos(a), sin(a)) * (head_r * 0.82))
			draw_colored_polygon(hex, dark)
			draw_colored_polygon(hex_in, col)
			draw_circle(head_c + Vector2(-3.5, -4.0), 2.0, Color(light.r, light.g, light.b, 0.65))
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
