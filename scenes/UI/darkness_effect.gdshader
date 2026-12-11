shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float radius = 0.05;
uniform float softness = 0.25;
uniform float center_darkness = 0.15;
uniform float edge_darkness = 0.65;

void fragment() {
	float dist = distance(UV, vec2(0.5));
	float vignette = smoothstep(radius, radius + softness, dist);
	float darkness = mix(center_darkness, edge_darkness, vignette);

	COLOR = vec4(0.0, 0.0, 0.0, darkness * intensity);
}