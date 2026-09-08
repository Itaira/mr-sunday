// Flat — a paper cut-out standing in the room. Unshaded: there are no lights in Hell,
// only the one on floor 7, and its shadow is painted on. Distance is three bands of
// lighter paper, like aerial perspective explained to someone who has never seen air.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, blend_mix, shadows_disabled;

uniform sampler2D tex : source_color, filter_nearest;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 paper : source_color = vec4(0.937, 0.902, 0.827, 1.0);
uniform int band = 0;           // 0 near, 1 middle, 2 far
uniform float alpha = 1.0;      // peripheral flats fade when looked at
uniform float night = 0.0;      // 0 = paper bands lighten with distance; 1 = the dark eats it
uniform vec4 night_colour : source_color = vec4(0.165, 0.149, 0.133, 1.0);
uniform float lit = 0.6;        // 1 next to a painted light, 0.3 far from any. steps, never a gradient.

void fragment() {
	vec4 c = texture(tex, UV);
	float lift = float(band) * 0.24;
	vec3 day = mix(c.rgb, paper.rgb, lift);
	float dark = clamp(float(band) * 0.22 + (1.0 - lit) * 0.55, 0.0, 0.85);
	vec3 dusk = mix(c.rgb, night_colour.rgb, dark);
	vec3 col = mix(day, dusk, night) * tint.rgb;
	ALBEDO = col;
	ALPHA = c.a * tint.a * alpha;
}
