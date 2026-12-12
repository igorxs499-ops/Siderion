shader_type canvas_item;
render_mode unshaded;

uniform sampler2D cloud_veil : source_color, filter_nearest, repeat_enable;
uniform float drift = 0.0;
uniform float glow = 1.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 art = (floor(UV / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec3 room = texture(TEXTURE, art).rgb;
	vec2 horizon = (art - vec2(0.08, 0.43)) * vec2(1.2, 2.5);
	float daylight = exp(-dot(horizon, horizon) * 22.0);
	float windows = 1.0 - smoothstep(0.065, 0.097, art.x);
	float sky = smoothstep(0.18, 0.28, art.y) * (1.0 - smoothstep(0.45, 0.54, art.y));
	vec4 cloud = texture(cloud_veil, art * vec2(1.4, 5.4) - vec2(drift * 0.0016, 0.0));
	room += cloud.rgb * cloud.a * windows * sky * 0.085;
	room += vec3(0.30, 0.18, 0.09) * daylight * (0.014 + sin(drift * 0.39) * 0.006) * glow;
	float shade = smoothstep(0.17, 0.82, art.y);
	COLOR = vec4(room * (0.69 + shade * 0.15), 1.0) * tint;
}
