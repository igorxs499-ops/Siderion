shader_type canvas_item;
render_mode unshaded;

uniform sampler2D stars : source_color, filter_linear, repeat_enable;
uniform sampler2D dust : source_color, filter_linear, repeat_enable;
uniform vec2 steering = vec2(0.0);
uniform float orbit_time = 0.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 view = (UV - vec2(0.5)) * 0.979 + vec2(0.5);
	vec2 drift = vec2(sin(orbit_time * 0.091), cos(orbit_time * 0.074)) * 0.0035;
	vec2 camera_uv = view + drift + steering * 0.004;
	vec3 plate = texture(TEXTURE, camera_uv).rgb;
	vec2 points_uv = view + drift * 1.8 + steering * 0.012 + vec2(orbit_time * 0.00008, 0.0);
	vec4 flecks = texture(stars, points_uv);
	vec4 motes = texture(dust, view + drift * 2.8 + steering * 0.022 - vec2(orbit_time * 0.00033, 0.0));
	float foreground = (1.0 - smoothstep(0.25, 0.84, view.x + view.y * 0.39));
	float readable = mix(0.57, 1.0, smoothstep(0.19, 0.69, UV.x));
	vec3 color = plate * readable + flecks.rgb * flecks.a * 0.31 * foreground + motes.rgb * motes.a * 0.20 * foreground;
	COLOR = vec4(color, 1.0) * tint;
}
