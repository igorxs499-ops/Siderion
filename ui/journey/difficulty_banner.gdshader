shader_type canvas_item;
render_mode unshaded;

varying vec4 tint;
varying float banner_y;

void vertex() {
	tint = COLOR;
	banner_y = VERTEX.y / 113.0;
}

void fragment() {
	vec3 art = texture(TEXTURE, UV).rgb;
	float vignette = smoothstep(0.53, 0.97, abs(UV.x - 0.5) * 2.0);
	float opacity = 1.0 - smoothstep(0.73, 1.0, banner_y);
	COLOR = vec4(art * (1.0 - 0.20 * vignette), opacity) * tint;
}
