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

void fragment() {
	vec4 c = texture(tex, UV);
	float lift = float(band) * 0.24;
	vec3 col = mix(c.rgb, paper.rgb, lift) * tint.rgb;
	ALBEDO = col;
	ALPHA = c.a * tint.a * alpha;
}
