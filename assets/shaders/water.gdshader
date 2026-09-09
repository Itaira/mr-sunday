// Water — the sea at night. Slow swell in the vertex, small ripples in the normal, dark and glossy
// so the moon lays a streak on it.
shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform vec4 deep : source_color = vec4(0.03, 0.05, 0.1, 1.0);
uniform vec4 shallow : source_color = vec4(0.08, 0.12, 0.2, 1.0);
uniform float swell = 0.06;
uniform float ripple = 0.35;

void vertex() {
	VERTEX.y += sin(VERTEX.x * 0.35 + TIME * 0.7) * swell + sin(VERTEX.z * 0.27 - TIME * 0.5) * swell;
}

void fragment() {
	vec2 p = VERTEX.xz;
	float dx = cos(p.x * 1.7 + TIME * 1.1) * 0.5 + cos(p.x * 3.1 - p.y * 2.2 + TIME * 0.8) * 0.3;
	float dz = cos(p.y * 1.9 - TIME * 0.9) * 0.5 + cos(p.y * 2.7 + p.x * 1.4 + TIME * 0.6) * 0.3;
	NORMAL_MAP = normalize(vec3(dx * ripple, dz * ripple, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = mix(deep.rgb, shallow.rgb, 0.3);
	ROUGHNESS = 0.12;
	METALLIC = 0.0;
	SPECULAR = 0.7;
}
