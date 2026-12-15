shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 direction = vec2(1.0, 0.0);
uniform float blur_radius : hint_range(0.0, 20.0) = 9.0;
uniform vec4 tint_color : source_color = vec4(0.05, 0.04, 0.10, 0.64);
uniform float tint_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Separable 13-tap Gaussian blur (tight ~1.15px step = zero ghosting/rings, 15x15 effective kernel in 2 passes).
	vec2 px = SCREEN_PIXEL_SIZE * direction * max(0.0, blur_radius * 0.14);
	// Normalized Gaussian weights for sigma ~ 3.2, offsets -6..+6.
	float w[7] = float[](0.1303, 0.1241, 0.1072, 0.0839, 0.0596, 0.0384, 0.0224);

	vec3 col = texture(screen_tex, SCREEN_UV).rgb * w[0];
	for (int i = 1; i <= 6; i++) {
		vec2 off = px * float(i);
		col += texture(screen_tex, SCREEN_UV + off).rgb * w[i];
		col += texture(screen_tex, SCREEN_UV - off).rgb * w[i];
	}

	col = mix(col, tint_color.rgb, tint_color.a * tint_amount);
	COLOR = vec4(col, 1.0);
}
