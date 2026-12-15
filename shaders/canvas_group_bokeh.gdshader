shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	if (blur_amount <= 0.08) {
		vec4 c = texture(screen_texture, SCREEN_UV);
		if (c.a > 0.0001) {
			c.rgb /= c.a;
		}
		COLOR = vec4(c.rgb, c.a * opacity);
	} else {
		// Fast 9-tap radial bokeh blur (no mipmaps required — much faster on WebGL2!).
		// Godot CanvasGroup screen_texture is premultiplied alpha.
		vec2 px = SCREEN_PIXEL_SIZE * (blur_amount * 11.0);

		vec4 sum = texture(screen_texture, SCREEN_UV) * 2.0;
		float w_sum = 2.0;

		// 4 cardinal inner taps.
		sum += texture(screen_texture, SCREEN_UV + vec2(px.x * 0.55, 0.0)) * 1.25;
		sum += texture(screen_texture, SCREEN_UV + vec2(-px.x * 0.55, 0.0)) * 1.25;
		sum += texture(screen_texture, SCREEN_UV + vec2(0.0, px.y * 0.55)) * 1.25;
		sum += texture(screen_texture, SCREEN_UV + vec2(0.0, -px.y * 0.55)) * 1.25;
		w_sum += 5.0;

		// 4 diagonal outer taps.
		vec2 d = px * 0.7071;
		sum += texture(screen_texture, SCREEN_UV + vec2(d.x, d.y)) * 0.9;
		sum += texture(screen_texture, SCREEN_UV + vec2(-d.x, d.y)) * 0.9;
		sum += texture(screen_texture, SCREEN_UV + vec2(d.x, -d.y)) * 0.9;
		sum += texture(screen_texture, SCREEN_UV + vec2(-d.x, -d.y)) * 0.9;
		w_sum += 3.6;

		vec4 avg = sum / w_sum;
		vec3 rgb = (avg.a > 0.0001) ? (avg.rgb / avg.a) : vec3(0.0);
		COLOR = vec4(rgb, avg.a * opacity);
	}
}
