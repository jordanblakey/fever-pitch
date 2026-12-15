shader_type canvas_item;

uniform vec4 base_color : source_color = vec4(0.07, 0.05, 0.13, 1.0);
uniform vec4 color_a : source_color = vec4(0.98, 0.30, 0.42, 1.0);
uniform vec4 color_b : source_color = vec4(1.0, 0.78, 0.20, 1.0);
uniform vec4 color_c : source_color = vec4(0.18, 0.88, 0.78, 1.0);
uniform float cycle_speed = 0.085;
uniform float glow_strength = 0.26;

void fragment() {
	// Smoothly cycle across the 3 main pathogen colors.
	float t = mod(TIME * cycle_speed, 3.0);
	int idx = int(floor(t));
	float f = fract(t);
	float ease = f * f * (3.0 - 2.0 * f);

	vec3 glow = color_a.rgb;
	if (idx == 0) {
		glow = mix(color_a.rgb, color_b.rgb, ease);
	} else if (idx == 1) {
		glow = mix(color_b.rgb, color_c.rgb, ease);
	} else {
		glow = mix(color_c.rgb, color_a.rgb, ease);
	}

	// Smooth vertical horizon fade from bottom (UV.y = 1.0) upward.
	float v_grad = smoothstep(0.18, 1.0, UV.y);
	v_grad = v_grad * v_grad;

	// Wide, seamless radial "light pollution" dome centered just below bottom center.
	vec2 d = (UV - vec2(0.5, 1.18)) * vec2(1.05, 1.45);
	float dist = length(d);
	float dome = 1.0 - smoothstep(0.0, 1.25, dist);
	dome = dome * dome;

	float mix_amt = clamp((v_grad * 0.42 + dome * 0.78) * glow_strength, 0.0, 1.0);

	// Tiny screen-space dither eliminates 8-bit gradient banding completely.
	float dither = (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
	vec3 col = mix(base_color.rgb, glow, mix_amt) + vec3(dither);
	COLOR = vec4(col, 1.0);
}
