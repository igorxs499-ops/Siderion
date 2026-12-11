shader_type canvas_item;
render_mode unshaded;

uniform sampler2D star_map : source_color, filter_linear, repeat_enable;
uniform sampler2D dust_map : source_color, filter_linear, repeat_enable;
uniform float phase = 0.0;
uniform float particles = 0.65;
uniform float atmosphere = 1.0;
uniform float glow = 1.0;

void fragment() {
	vec2 art = (UV - 0.5) * 0.986 + 0.5 + vec2(sin(phase * 0.075), cos(phase * 0.064)) * 0.003;
	vec3 base = texture(TEXTURE, art).rgb;
	vec4 stars = texture(star_map, art + vec2(phase * 0.00018, phase * 0.00008));
	vec4 dust = texture(dust_map, art - vec2(phase * 0.00034, 0.0));
	float space = 1.0 - smoothstep(1.00, 1.35, UV.x * 0.8 + UV.y);
	vec2 limb = art - vec2(0.72, 0.72);
	float air = exp(-dot(limb, limb) * 15.0) * atmosphere;
	base += stars.rgb * stars.a * space * 0.18 * glow;
	base += dust.rgb * dust.a * space * 0.32 * particles;
	base += vec3(0.12, 0.29, 0.49) * air * (0.039 + sin(phase * 0.40) * 0.015);
	COLOR = vec4(base, 1.0);
}
