// Sheet — a photographed sheet lying flat (the sea, the shore) or hung as a backdrop (the sky).
// Placeholder until the real photographs exist: a colour with print grain in world space,
// so the grain doesn't swim with the camera. `lino` swaps it for the kitchen floor: the squint.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 colour : source_color = vec4(0.549, 0.416, 0.271, 1.0);
uniform float grain : hint_range(0.0, 0.3) = 0.07;
uniform float density = 24.0;       // grain cells per metre
uniform int plane = 0;              // 0 = lying flat (xz), 1 = hung (xy)
uniform float lino : hint_range(0.0, 1.0) = 0.0;
uniform vec4 lino_colour : source_color = vec4(0.722, 0.529, 0.243, 1.0);
uniform vec4 grout : source_color = vec4(0.231, 0.212, 0.196, 1.0);
uniform float tile = 0.8;           // metres per linoleum tile

varying vec3 wpos;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// hung sheets: x+z so a wall at constant x still gets grain in both directions
	vec2 uv = plane == 0 ? wpos.xz : vec2(wpos.x + wpos.z, wpos.y);
	float g = hash(floor(uv * density)) - 0.5;
	vec3 col = colour.rgb + g * grain;
	// the kitchen floor, for the squint: a checker with grout, a bit worn
	vec2 t = uv / tile;
	vec2 f = fract(t);
	float chk = mod(floor(t.x) + floor(t.y), 2.0);
	vec3 l = mix(lino_colour.rgb, lino_colour.rgb * 0.82, chk);
	float gr = step(f.x, 0.05) + step(f.y, 0.05);
	l = mix(l, grout.rgb, clamp(gr, 0.0, 1.0) * 0.6);
	l += g * grain * 1.5;
	col = mix(col, l, lino);
	ALBEDO = col;
}
