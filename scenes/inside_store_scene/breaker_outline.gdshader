shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, fog_disabled;

uniform vec4 outline_color : source_color = vec4(1.0, 0.8, 0.0, 1.0);

void fragment() {
	ALBEDO = outline_color.rgb;
	ALPHA = 0.35 + sin(TIME * 4.0) * 0.15;
}