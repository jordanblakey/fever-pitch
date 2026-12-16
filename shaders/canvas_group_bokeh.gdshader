shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform int tap_count : hint_range(6, 20) = 16;

void fragment() {
	if (blur_amount <= 0.03) {
		vec4 c = texture(screen_texture, SCREEN_UV);
		if (c.a > 0.0001) {
			c.rgb /= c.a;
		}
		COLOR = vec4(c.rgb, c.a * opacity);
	} else {
		// Golden-Angle Vogel disk aperture bokeh (scalable tap_count for WebGL vs desktop).
		// Godot CanvasGroup screen_texture is premultiplied alpha.
		float radius_px = blur_amount * 7.5;
		vec4 sum = texture(screen_texture, SCREEN_UV);
		float w_sum = 1.0;
		const float GOLDEN_ANGLE = 2.39996323;
		float f_taps = float(tap_count);
		for (int i = 0; i < 20; i++) {
			if (i >= tap_count) {
				break;
			}
			float fi = float(i) + 0.5;
			float r_norm = sqrt(fi / f_taps);
			float ang = fi * GOLDEN_ANGLE;
			vec2 offset = vec2(cos(ang), sin(ang)) * (r_norm * radius_px) * SCREEN_PIXEL_SIZE;
			// Gentle Gaussian-weighted disk falloff so edges feather cleanly.
			float w = 1.0 - r_norm * 0.35;
			sum += texture(screen_texture, SCREEN_UV + offset) * w;
			w_sum += w;
		}
		vec4 avg = sum / w_sum;
		vec3 rgb = (avg.a > 0.0001) ? (avg.rgb / avg.a) : vec3(0.0);
		COLOR = vec4(rgb, avg.a * opacity);
	}
}
