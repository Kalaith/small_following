shader_type canvas_item;
render_mode blend_premul_alpha;
// A sketch drawn once into a texture and shown from it. `sway` leans the top of
// the picture in the wind, up to that share of its width.
uniform float sway = 0.0;
uniform float phase = 0.0;
varying vec4 tint;

void vertex() {
	// In fragment() COLOR already holds the texture, so keep the plain tint.
	tint = COLOR;
}

void fragment() {
	float lift = 1.0 - UV.y;
	float wind = sin(TIME * 1.1 + phase) + 0.45 * sin(TIME * 2.3 + phase * 1.7);
	vec2 at = UV - vec2(wind * sway * lift * lift, 0.0);
	COLOR = texture(TEXTURE, at) * vec4(tint.rgb * tint.a, tint.a);
}
