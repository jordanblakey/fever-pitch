shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	if (blur_amount <= 0.01) {
		vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
		if (c.a > 0.0001) {
			c.rgb /= c.a;
		}
		COLOR = vec4(c.rgb, c.a * opacity);
	} else {
		// Smooth isotropic radial bokeh blur over the flattened CanvasGroup buffer.
		// Godot CanvasGroup screen_texture is premultiplied alpha, so average directly and un-premultiply at the end.
		float lod = blur_amount * 2.4;
		vec2 px = SCREEN_PIXEL_SIZE * (blur_amount * 14.0);

		vec4 sum = textureLod(screen_texture, SCREEN_UV, lod) * 2.0;
		float w_sum = 2.0;

		// Inner ring (8 taps).
		for (int i = 0; i < 8; i++) {
			float ang = float(i) * 0.78539816;
			vec2 off = vec2(cos(ang), sin(ang)) * (px * 0.55);
			sum += textureLod(screen_texture, SCREEN_UV + off, lod) * 1.25;
			w_sum += 1.25;
		}

		// Outer ring (12 taps, rotated half-step for smooth round bokeh).
		for (int i = 0; i < 12; i++) {
			float ang = float(i) * 0.52359877 + 0.26;
			vec2 off = vec2(cos(ang), sin(ang)) * px;
			sum += textureLod(screen_texture, SCREEN_UV + off, lod) * 0.85;
			w_sum += 0.85;
		}

		vec4 avg = sum / w_sum;
		vec3 rgb = (avg.a > 0.0001) ? (avg.rgb / avg.a) : vec3(0.0);
		COLOR = vec4(rgb, avg.a * opacity);
	}
}
