// Squint — through half-closed lids the island is what the Guide sees: paper, graphite,
// a few crayon colours, grain. Reads the screen; alpha is the amount.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float grain : hint_range(0.0, 0.3) = 0.07;
uniform int levels : hint_range(2, 8) = 4;
uniform vec3 paper : source_color = vec3(0.937, 0.902, 0.827);
uniform vec3 graphite : source_color = vec3(0.231, 0.212, 0.192);
uniform vec3 tallow : source_color = vec3(0.851, 0.643, 0.255);
uniform vec3 fade : source_color = vec3(0.831, 0.545, 0.631);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	lum = pow(clamp(lum * 2.2, 0.0, 1.0), 0.8);
	lum = floor(lum * float(levels) + 0.5) / float(levels);
	vec3 page = mix(graphite, paper, lum);
	// what was warm is crayon tallow; what was cold fades like a colour print
	float warm = clamp(col.r - col.b, 0.0, 1.0) * 3.0;
	float cold = clamp(col.b - col.r, 0.0, 1.0) * 3.0;
	page = mix(page, tallow, clamp(warm, 0.0, 0.6) * lum);
	page = mix(page, fade, clamp(cold, 0.0, 0.35) * lum);
	page += (hash(floor(FRAGCOORD.xy / 2.0)) - 0.5) * grain;
	COLOR = vec4(page, amount);
}
