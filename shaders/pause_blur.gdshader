shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_radius : hint_range(0.0, 20.0) = 9.0;
uniform vec4 tint_color : source_color = vec4(0.05, 0.04, 0.10, 0.64);

void fragment() {
	// Smooth 5x5 Gaussian kernel (eliminates ringing/ghosting artifacts around crisp text).
	vec2 px = SCREEN_PIXEL_SIZE * (blur_radius * 0.48);
	vec3 col = vec3(0.0);
	float w[5] = float[](0.06136, 0.24477, 0.38774, 0.24477, 0.06136);
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			float weight = w[x + 2] * w[y + 2];
			col += texture(screen_tex, SCREEN_UV + vec2(float(x), float(y)) * px).rgb * weight;
		}
	}
	col = mix(col, tint_color.rgb, tint_color.a);
	COLOR = vec4(col, 1.0);
}
