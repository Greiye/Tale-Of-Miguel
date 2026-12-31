shader_type canvas_item;
// The picture as on a tape that runs backwards: rows that jump to the side, a pale band and less colour.

uniform sampler2D picture : hint_screen_texture, filter_linear;

void fragment() {
	float row = floor(SCREEN_UV.y * 90.0);
	float shift = fract(sin(row * 12.9898 + floor(TIME * 18.0) * 7.233) * 4375.85) - 0.5;
	float band = 1.0 - smoothstep(0.0, 0.06, abs(fract(SCREEN_UV.y + TIME * 0.9) - 0.5));
	vec2 at = clamp(SCREEN_UV + vec2(shift * (0.0025 + 0.02 * band), 0.0), vec2(0.0), vec2(1.0));
	vec3 seen = textureLod(picture, at, 0.0).rgb;
	float grey = dot(seen, vec3(0.3, 0.59, 0.11));
	vec3 pale = mix(vec3(grey), seen, 0.45) * vec3(1.04, 1.0, 0.9);
	float lines = 0.93 + 0.07 * step(0.5, fract(SCREEN_UV.y * 270.0));
	COLOR = vec4(pale * lines + vec3(band * 0.08), 1.0);
}
