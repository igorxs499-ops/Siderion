shader_type canvas_item;
render_mode unshaded;

uniform sampler2D stars : source_color, filter_nearest, repeat_enable;
uniform sampler2D cloud_veil : source_color, filter_nearest, repeat_enable;
uniform float drift_time = 0.0;
uniform float lighting = 1.0;
uniform vec2 crop_scale = vec2(1.0);
uniform vec2 crop_offset = vec2(0.0);

void fragment() {
	vec2 plate = (UV * crop_scale + crop_offset - 0.5) * 0.987 + 0.5
		+ vec2(sin(drift_time * 0.061) * 0.003, cos(drift_time * 0.049) * 0.0018);
	vec2 pixel = (floor(plate / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec3 color = texture(TEXTURE, pixel).rgb;
	vec2 sun = (pixel - vec2(0.747, 0.846)) * vec2(1.4, 2.8);
	float sunrise = exp(-dot(sun, sun) * 24.0);
	color += vec3(0.31, 0.15, 0.06) * sunrise * (0.012 + 0.012 * sin(drift_time * 0.42)) * lighting;

	float figure_mask = 1.0 - (1.0 - smoothstep(0.08, 0.16, abs(pixel.x - 0.18))) * smoothstep(0.43, 0.52, pixel.y);
	float sky_mask = smoothstep(0.38, 0.58, pixel.y) * (1.0 - smoothstep(0.70, 0.85, pixel.y));
	vec4 cloud = texture(cloud_veil, vec2(pixel.x * 1.17 - drift_time * 0.0017, (pixel.y - 0.4) * 2.7));
	color += cloud.rgb * cloud.a * sky_mask * figure_mask * 0.115;

	float valley_mask = smoothstep(0.79, 0.89, pixel.y) * (1.0 - smoothstep(0.95, 1.0, pixel.y));
	vec4 valley = texture(cloud_veil, vec2(pixel.x * 0.81 - drift_time * 0.00073, (pixel.y - 0.78) * 5.2));
	color += valley.rgb * valley.a * valley_mask * figure_mask * 0.091;

	vec4 spark = texture(stars, pixel + vec2(drift_time * 0.0001, 0.0));
	float twinkle = 0.13 + 0.11 * sin(drift_time * 0.61 + pixel.x * 24.0 + pixel.y * 12.0);
	color += spark.rgb * spark.a * (1.0 - smoothstep(0.34, 0.64, pixel.y)) * twinkle * lighting;
	COLOR = vec4(color, 1.0);
}
