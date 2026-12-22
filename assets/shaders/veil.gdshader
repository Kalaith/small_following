shader_type canvas_item;
render_mode blend_premul_alpha;
// Over the whole picture, under the HUD: slanting light from the top left and a
// soft darkening at the corners.
uniform vec4 beam_colour : source_color = vec4(1.0, 0.86, 0.6, 1.0);
uniform float beams = 0.10;
uniform float vignette = 0.34;
uniform vec4 shade : source_color = vec4(0.10, 0.06, 0.18, 1.0);
uniform float speed = 1.0;

void fragment() {
	float across = UV.x * 1.25 + UV.y * 0.72;
	float t = TIME * 0.05 * speed;
	float rays = 0.5 + 0.5 * sin(across * 17.0 + t) * sin(across * 7.3 - t * 1.7 + 1.0);
	float reach = smoothstep(1.35, 0.0, UV.x * 0.8 + UV.y);
	vec3 light = beam_colour.rgb * beams * reach * (0.45 + rays * 0.9);
	float edge = smoothstep(0.42, 0.98, length((UV - 0.5) * vec2(1.12, 1.18)) * 1.12) * vignette;
	COLOR = vec4(light + shade.rgb * edge, edge);
}
