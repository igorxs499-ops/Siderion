shader_type canvas_item;
render_mode unshaded;

uniform sampler2D star_map : source_color, filter_linear, repeat_enable;
uniform sampler2D dust_map : source_color, filter_linear, repeat_enable;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float sky : hint_range(0.0, 1.0) = 0.0;
uniform float orbit_time = 0.0;
varying vec4 layer_tint;

void vertex() {
	layer_tint = COLOR;
}

void fragment() {
	vec4 tint = layer_tint;
	vec2 artwork = UV;
	vec2 plane = vec2((artwork.x - 0.906) * 1.7778, artwork.y - 1.244);
	float radial = length(plane);
	float surface = 1.0 - smoothstep(0.895, 0.926, radial);
	float cloud_shift = 0.003 * sin(orbit_time * 0.080) * surface;
	vec3 plate = texture(TEXTURE, artwork + vec2(cloud_shift, 0.0)).rgb;
	float planetside = 1.0 - smoothstep(0.892, 0.951, radial);
	vec3 space = plate * mix(sky * 0.80, reveal, planetside);
	vec4 stars = texture(star_map, artwork + vec2(orbit_time * 0.0006, orbit_time * 0.00018));
	space += stars.rgb * stars.a * (1.0 - planetside) * sky * (0.56 + 0.08 * sin(orbit_time));
	vec4 dust = texture(dust_map, artwork - vec2(orbit_time * 0.0019, orbit_time * 0.0008));
	space += dust.rgb * dust.a * reveal * 0.34;
	float limb = exp(-pow((radial - 0.911) * 115.0, 2.0));
	float daylight = exp(-dot(artwork - vec2(0.715, 0.465), artwork - vec2(0.715, 0.465)) * 18.0);
	space += vec3(0.20, 0.31, 0.43) * daylight * limb * reveal * (0.10 + 0.052 * sin(orbit_time * 0.57));
	COLOR = vec4(space, 1.0) * tint;
}
