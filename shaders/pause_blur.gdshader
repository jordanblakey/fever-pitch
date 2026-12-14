shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_radius : hint_range(0.0, 12.0) = 5.0;
uniform vec4 tint_color : source_color = vec4(0.05, 0.04, 0.10, 0.62);

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec3 col = vec3(0.0);
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x, -px.y)).rgb * 0.0625;
	col += texture(screen_tex, SCREEN_UV + vec2(0.0,   -px.y)).rgb * 0.125;
	col += texture(screen_tex, SCREEN_UV + vec2(px.x,  -px.y)).rgb * 0.0625;
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x,  0.0)).rgb  * 0.125;
	col += texture(screen_tex, SCREEN_UV).rgb                      * 0.25;
	col += texture(screen_tex, SCREEN_UV + vec2(px.x,   0.0)).rgb  * 0.125;
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x,  px.y)).rgb * 0.0625;
	col += texture(screen_tex, SCREEN_UV + vec2(0.0,    px.y)).rgb * 0.125;
	col += texture(screen_tex, SCREEN_UV + vec2(px.x,   px.y)).rgb * 0.0625;
	col = mix(col, tint_color.rgb, tint_color.a);
	COLOR = vec4(col, 1.0);
}
