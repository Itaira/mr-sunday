// Look — the one screen shader for everything in Hell. Four jobs:
//   1. paper grain fixed to the screen pixel grid
//   2. posterize the darks only, so shadows fuse into flat graphite
//   3. pull every colour toward the nearest palette entry (clamp_strength 1 = hard snap)
//   4. (the down-screen shadow is drawn by the flats themselves; it can't be done here)
// Sits on the TextureRect that shows the 960x540 world. No bloom, no vignette, no aberration.
shader_type canvas_item;

uniform float grain : hint_range(0.0, 0.2) = 0.045;
uniform float posterize_below : hint_range(0.0, 1.0) = 0.42;
uniform int levels : hint_range(2, 8) = 4;
uniform float clamp_strength : hint_range(0.0, 1.0) = 0.55;
uniform int palette_count = 14;
uniform vec3 palette[16];

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 col = c.rgb;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (lum < posterize_below) {
		col = floor(col * float(levels) + 0.5) / float(levels);
	}
	float bd = 1e9;
	vec3 best = col;
	for (int i = 0; i < 16; i++) {
		if (i >= palette_count) { break; }
		vec3 p = palette[i];
		float d = dot(col - p, col - p);
		if (d < bd) { bd = d; best = p; }
	}
	// snap hardest in the darks (where the posterize already flattens form) and barely at all
	// in the highlights, so the page keeps its own colour instead of being pulled off-white.
	float snap = clamp_strength * (1.0 - smoothstep(posterize_below, posterize_below + 0.25, lum));
	col = mix(col, best, snap);
	col += (hash(floor(FRAGCOORD.xy / 2.0)) - 0.5) * grain;
	COLOR = vec4(col, c.a);
}
