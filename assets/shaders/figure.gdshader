shader_type canvas_item;
// The same light on a person, in their own space with the feet at the origin.
// Captions over their heads and bars at their feet are left alone.
varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float body = step(-84.0, at.y) * step(at.y, 6.0);
	float light = mix(0.84, 1.05, smoothstep(0.0, 34.0, -at.y)) - clamp(at.x / 20.0, -1.0, 1.0) * 0.09;
	COLOR.rgb *= mix(1.0, light, body);
}
