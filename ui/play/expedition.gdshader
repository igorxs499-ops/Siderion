shader_type canvas_item;
render_mode unshaded;

uniform sampler2D star_field : source_color, filter_nearest, repeat_enable;
uniform float drift_time = 0.0;
uniform float steer = 0.0;
uniform float lighting = 1.0;


void fragment() {
	vec2 artwork_dims = vec2(1.0) / TEXTURE_PIXEL_SIZE;
	vec2 art = (UV - 0.5) * 0.986 + 0.5;
	vec2 camera = vec2(cos(drift_time * 0.082) * 0.0025, sin(drift_time * 0.066) * 0.002);
	camera.x += steer * 0.0018;
	art += camera;
	vec2 coarse = (floor(art * artwork_dims) + 0.5) / artwork_dims;
	vec2 pose = (coarse - vec2(0.552, 0.68)) * vec2(1.78, 1.0);
	float foreground = 1.0 - smoothstep(0.08, 0.155, abs(pose.x));
	float day = exp(-dot((coarse - vec2(0.688, 0.691)) * vec2(1.45, 2.8),
		(coarse - vec2(0.688, 0.691)) * vec2(1.45, 2.8)) * 14.0);
	float atmosphere = smoothstep(0.67, 0.84, coarse.x) * (1.0 - smoothstep(0.47, 0.73, coarse.y));
	vec3 surface = texture(TEXTURE, coarse + vec2(0.0013 * sin(drift_time * 0.085) * atmosphere, 0.0)).rgb;
	float haze_region = smoothstep(0.66, 0.77, coarse.y) * (1.0 - smoothstep(0.89, 0.98, coarse.y));
	float veil = 0.5 + 0.5 * sin(coarse.x * 18.0 + coarse.y * 41.0 - drift_time * 0.16);
	haze_region *= (1.0 - foreground * 0.91) * (0.18 + veil * 0.57) * (0.5 + coarse.x * 0.50);
	vec3 fog = vec3(0.18, 0.23, 0.29) * haze_region * (0.073 + 0.02 * sin(drift_time * 0.17));
	vec4 flecks = texture(star_field, coarse + camera * 0.65 + vec2(drift_time * 0.00017, 0.0));
	float night = (1.0 - smoothstep(0.42, 0.67, coarse.y)) * (1.0 - atmosphere);
	float twinkle = 0.18 + 0.115 * sin(drift_time * 0.63 + coarse.x * 18.0);
	surface += fog + vec3(0.34, 0.22, 0.10) * day * (0.021 + 0.010 * sin(drift_time * 0.38)) * lighting;
	surface += flecks.rgb * flecks.a * twinkle * night * lighting;
	COLOR = vec4(surface, 1.0);
}
