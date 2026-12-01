shader_type canvas_item;

uniform vec4 color_a : source_color = vec4(0.15, 0.15, 0.15, 1.0);
uniform vec4 color_b : source_color = vec4(0.22, 0.22, 0.22, 1.0);
uniform float tiles = 12.0;
uniform vec2 direction = vec2(0.05, 0.05);

void fragment() {
	vec2 uv = (UV + TIME * direction) * tiles;
	float checker = mod(floor(uv.x) + floor(uv.y), 2.0);
	COLOR = mix(color_a, color_b, checker);
}