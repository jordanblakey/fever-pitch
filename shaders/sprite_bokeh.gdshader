shader_type canvas_item;

uniform float blur_px : hint_range(0.0, 8.0) = 1.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * max(blur_px, 0.85);
	vec4 c = texture(TEXTURE, UV) * 0.36;
	c += texture(TEXTURE, UV + vec2(px.x, px.y)) * 0.16;
	c += texture(TEXTURE, UV + vec2(-px.x, px.y)) * 0.16;
	c += texture(TEXTURE, UV + vec2(px.x, -px.y)) * 0.16;
	c += texture(TEXTURE, UV + vec2(-px.x, -px.y)) * 0.16;
	COLOR = vec4(c.rgb, c.a * opacity);
}
