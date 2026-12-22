shader_type canvas_item;
// Light on a standing prop: brighter at the top left, darker towards its feet
// and right side, with a dry-brush grain.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec2 feet;
uniform float tall = 160.0;
varying vec2 from_feet;

void vertex() {
	from_feet = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - feet;
}

void fragment() {
	float up = smoothstep(0.0, 0.8, -from_feet.y / tall);
	float side = clamp(from_feet.x / tall, -1.0, 1.0);
	float brush = texture(grain, (from_feet + feet) / vec2(110.0, 170.0)).r - 0.5;
	COLOR.rgb *= mix(0.84, 1.07, up) - side * 0.12 + brush * 0.20;
}
