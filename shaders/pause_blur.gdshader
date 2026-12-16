shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 direction = vec2(1.0, 0.0);
uniform float blur_radius : hint_range(0.0, 20.0) = 9.0;
uniform vec4 tint_color : source_color = vec4(0.05, 0.04, 0.10, 0.64);
uniform float tint_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Smooth 9-tap separable Gaussian (dense weights eliminate ghosting/banding at wide radii).
	vec2 px = SCREEN_PIXEL_SIZE * direction * max(0.0, blur_radius * 0.24);
	vec3 col = texture(screen_tex, SCREEN_UV).rgb * 0.2270;
	col += texture(screen_tex, SCREEN_UV + px * 1.0).rgb * 0.1946;
	col += texture(screen_tex, SCREEN_UV - px * 1.0).rgb * 0.1946;
	col += texture(screen_tex, SCREEN_UV + px * 2.0).rgb * 0.1216;
	col += texture(screen_tex, SCREEN_UV - px * 2.0).rgb * 0.1216;
	col += texture(screen_tex, SCREEN_UV + px * 3.0).rgb * 0.0541;
	col += texture(screen_tex, SCREEN_UV - px * 3.0).rgb * 0.0541;
	col += texture(screen_tex, SCREEN_UV + px * 4.0).rgb * 0.0162;
	col += texture(screen_tex, SCREEN_UV - px * 4.0).rgb * 0.0162;

	col = mix(col, tint_color.rgb, tint_color.a * tint_amount);
	COLOR = vec4(col, 1.0);
}
