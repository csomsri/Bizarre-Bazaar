shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

void fragment() {
	float left = length((UV - vec2(0.3, 0.5)) * vec2(2.0, 1.0));
	float right = length((UV - vec2(0.7, 0.5)) * vec2(2.0, 1.0));

	float dist = min(left, right);

	float eye = 1.0 - smoothstep(0.07, 0.09, dist);
	float glow = 1.0 - smoothstep(0.05, 0.28, dist);
	float core = 1.0 - smoothstep(0.01, 0.06, dist);

	ALBEDO = mix(vec3(1.0, 0.0, 0.0), vec3(1.0, 0.95, 0.95), core);
	ALPHA = max(eye, glow * 0.4);
}