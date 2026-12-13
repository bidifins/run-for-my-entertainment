shader_type canvas_item;

uniform vec4 body_color : source_color = vec4(1.0);
uniform vec4 legs_color : source_color = vec4(1.0);
uniform vec4 head_color : source_color = vec4(1.0);
uniform vec4 visor_color : source_color = vec4(1.0);

uniform float tolerance = 0.6;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 rgb = tex.rgb;

	if (distance(rgb, vec3(1.0, 0.937, 0.0)) < tolerance) {
		rgb = body_color.rgb;
	} else if (distance(rgb, vec3(0.0, 1.0, 0.9765)) < tolerance) {
		rgb = legs_color.rgb;
	} else if (distance(rgb, vec3(0.000, 1.000, 0.075)) < tolerance) {
		rgb = head_color.rgb;
	} else if (distance(rgb, vec3(1.0, 0.0, 0.0)) < tolerance) {
		rgb = visor_color.rgb;
	}

	COLOR = vec4(rgb, tex.a * COLOR.a);
}