shader_type canvas_item;
render_mode unshaded;

uniform vec4 hair_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D coverage : filter_nearest, repeat_disable;
uniform bool color_base = false;

void fragment() {
	vec4 pixel = COLOR;
	float mask = color_base ? texture(coverage, UV).r : 1.0;
	float luminance = dot(pixel.rgb, vec3(0.2126, 0.7152, 0.0722));
	float tone = color_base ? clamp(luminance * 2.5, 0.0, 1.0) : luminance;
	// Achromatic highlights keep black hair readable and give white hair real depth.
	vec3 colored = hair_color.rgb * (0.26 + tone * 0.74)
		+ (1.0 - hair_color.rgb) * pow(tone, 2.4) * 0.29;
	COLOR = vec4(mix(pixel.rgb, colored, mask), pixel.a);
}
