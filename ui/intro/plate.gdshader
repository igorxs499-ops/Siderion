shader_type canvas_item;
render_mode unshaded;

uniform sampler2D clouds : source_color, filter_nearest, repeat_enable;
uniform vec2 crop = vec2(1.0);
uniform vec2 origin = vec2(0.5);
uniform float drift = 0.0;
uniform float shot = 0.0;
uniform float glow = 1.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 uv = (UV - 0.5) * crop + origin;
	vec2 px = (floor(uv / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec3 art = texture(TEXTURE, px).rgb;
	vec4 veil = texture(clouds, px * vec2(1.15, 3.0) - vec2(drift * 0.0024, 0.0));
	if (shot == 1.0) {
		float ground = smoothstep(0.46, 0.67, px.y + (px.x - 0.65) * 0.58);
		vec2 sun = (px - vec2(0.59, 0.42)) * vec2(1.25, 2.0);
		art += veil.rgb * veil.a * ground * 0.065;
		art += vec3(0.12, 0.075, 0.04) * exp(-dot(sun, sun) * 22.0) * glow
			* (0.085 + sin(drift * 0.38) * 0.032);
	}
	if (shot == 4.0) {
		float valley = smoothstep(0.68, 0.84, px.y) * (1.0 - smoothstep(0.91, 1.0, px.y));
		float astronaut = smoothstep(0.08, 0.17, abs(px.x - 0.19));
		vec2 sun = (px - vec2(0.75, 0.85)) * vec2(1.5, 2.8);
		art += veil.rgb * veil.a * valley * astronaut * 0.10;
		art += vec3(0.16, 0.07, 0.02) * exp(-dot(sun, sun) * 26.0) * glow
			* (0.10 + sin(drift * 0.29) * 0.035);
	}
	COLOR = vec4(art, 1.0) * tint;
}
