shader_type sky;

uniform vec3 top_color : source_color = vec3(0.22, 0.12, 0.32);
uniform vec3 horizon_color : source_color = vec3(0.78, 0.45, 0.55);
uniform vec3 cloud_color : source_color = vec3(0.95, 0.65, 0.72);
uniform sampler2D noise_tex : repeat_enable, filter_linear;

uniform float cloud_scale = 0.15;
uniform float stretch = 3.0;         // >1 = streaky wisps
uniform float cloud_cover = 0.5;     // higher = fewer clouds
uniform float cloud_softness = 0.15;
uniform float cloud_speed = 0.005;

void sky() {
	vec3 dir = EYEDIR;
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 col = mix(horizon_color, top_color, pow(h, 0.6));

	if (dir.y > 0.0) {
		// project onto a plane above the camera
		vec2 uv = dir.xz / (dir.y + 0.1);
		uv.x /= stretch;
		uv *= cloud_scale;
		uv += TIME * cloud_speed;

		// two layers for extra detail
		float n = texture(noise_tex, uv).r * 0.65
		        + texture(noise_tex, uv * 2.3 + 0.37).r * 0.35;

		float c = smoothstep(cloud_cover, cloud_cover + cloud_softness, n);
		c *= smoothstep(0.0, 0.15, dir.y); // fade near horizon
		col = mix(col, cloud_color, c);
	}

	COLOR = col;
}