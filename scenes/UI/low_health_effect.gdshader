shader_type canvas_item;
render_mode unshaded;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed = 3.5;
uniform vec4 blood_color : source_color = vec4(0.65, 0.0, 0.0, 1.0);

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;

	float distance_from_center = length(uv);
	float vignette = smoothstep(0.65, 1.35, distance_from_center);

	float pulse = 0.65 + sin(TIME * pulse_speed) * 0.35;

	COLOR = vec4(blood_color.rgb, vignette * pulse * intensity);
}