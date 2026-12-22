shader_type canvas_item;
// Cloud shadows drifting over a map.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float strength = 0.16;
uniform float speed = 1.0;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 drift = vec2(TIME * 14.0, TIME * 5.0) * speed;
	float cover = texture(grain, (world - drift) / 2300.0).r * 0.7 + texture(grain, (world - drift * 1.3) / 900.0).r * 0.3;
	COLOR = vec4(0.12, 0.10, 0.24, smoothstep(0.50, 0.68, cover) * strength);
}
