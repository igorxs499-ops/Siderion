shader_type canvas_item;
render_mode unshaded;

uniform vec2 rect_size = vec2(370.0, 86.0);
uniform float phase = 0.0;
uniform float luminosity = 1.0;
uniform float energy = 0.0;
varying vec4 tint;

void vertex() { tint = COLOR; }

void fragment() {
	vec2 pt = (UV - 0.5) * rect_size;
	vec2 corner = abs(pt) - (rect_size * 0.5 - vec2(25.0));
	float distance_to_rim = min(max(corner.x, corner.y), 0.0) + length(max(corner, 0.0)) - 13.0;
	float angle = atan(pt.y / rect_size.y, pt.x / rect_size.x);
	float sweep = pow(0.5 + 0.5 * cos(angle - phase), 14.0);
	float warmth = max(0.28, max(sweep, (1.0 - smoothstep(0.01, 0.40, UV.x)) * 0.75));
	float rim = exp(-abs(distance_to_rim) * 1.03);
	float bloom = exp(-abs(distance_to_rim) * 0.27) * (warmth * 0.55 + energy * 0.27);
	float alpha = clamp((rim * (0.53 + warmth * 0.45) + bloom) * luminosity, 0.0, 1.0);
	vec3 color = mix(vec3(0.55, 0.48, 0.40), vec3(1.0, 0.83, 0.68), warmth);
	COLOR = vec4(color, alpha) * tint;
}
