shader_type canvas_item;
render_mode unshaded;

uniform vec2 panel_size = vec2(242.0, 48.0);
uniform float phase = 0.0;
uniform float luminance = 1.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 centered = (UV - 0.5) * panel_size;
	vec2 edge = abs(centered) - (panel_size * 0.5 - vec2(15.0));
	float sd = length(max(edge, 0.0)) + min(max(edge.x, edge.y), 0.0) - 10.0;
	float angle = atan(centered.y / panel_size.y, centered.x / panel_size.x);
	float wave = 0.5 + 0.5 * cos(angle - phase);
	float gold = max(pow(wave, 10.0), 0.62 * (1.0 - smoothstep(0.02, 0.3, UV.x)));
	float rim = exp(-abs(sd) * 0.92);
	float halo = exp(-abs(sd) * 0.33) * 0.57 * luminance;
	float inside = 1.0 - smoothstep(-2.0, 0.0, sd);
	vec3 blue = vec3(0.24, 0.43, 0.63);
	vec3 warm = vec3(0.99, 0.78, 0.51);
	vec3 border = mix(blue, warm, 0.22 + gold * 0.78);
	vec3 base = mix(vec3(0.08, 0.13, 0.19), vec3(0.025, 0.063, 0.11), UV.x);
	float contour = rim * (0.73 + gold * 0.27) + halo * (0.08 + gold * 0.92);
	float alpha = max(inside * 0.92, contour);
	COLOR = vec4(mix(base, border, clamp(contour, 0.0, 1.0)), alpha) * tint;
}
