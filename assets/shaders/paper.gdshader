// Paper — a sheet with print grain, fixed to the screen so it never scrolls with the scene.
// No gradients, no vignette. The grain is value noise on the screen pixel grid.
shader_type canvas_item;

uniform vec4 paper : source_color = vec4(0.937, 0.902, 0.827, 1.0);
uniform float grain : hint_range(0.0, 0.2) = 0.06;
uniform float fibre : hint_range(0.0, 0.2) = 0.022;
uniform float darken : hint_range(0.0, 1.0) = 0.0; // the taped photograph of paper, after loop 1
uniform float cell = 2.0; // grain cell size in screen pixels (2 = the 960x540 grid at 1080p... roughly)

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 px = floor(FRAGCOORD.xy / cell);
	float g = hash(px) - 0.5;
	// long faint fibres: low-frequency noise stretched horizontally
	float row = floor(px.y * 0.6 + hash(vec2(0.0, floor(px.y * 0.05))) * 3.0);
	float f = hash(floor(vec2(px.x * 0.02 + row * 0.37, row))) - 0.5;
	vec3 col = paper.rgb + g * grain + f * fibre;
	col = mix(col, col * 0.78, darken);
	COLOR = vec4(col, 1.0);
}
