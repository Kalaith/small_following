shader_type canvas_item;
// Painted ground: broad warm and cool washes with a fine dry-brush grain, laid
// over whatever flat colours a map draws. World anchored, so it never swims.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float broad = texture(grain, world / 1500.0).r - 0.5;
	float patchy = texture(grain, world / 430.0 + 0.37).r - 0.5;
	float brush = texture(grain, world / vec2(150.0, 70.0) + 0.71).r - 0.5;
	COLOR.rgb *= 1.0 + broad * 0.30 + patchy * 0.18 + brush * 0.12;
	COLOR.rgb += vec3(0.05, 0.015, -0.05) * broad;
}
