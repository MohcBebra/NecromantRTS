shader_type canvas_item;

uniform sampler2D noise_texture1 : repeat_enable;
uniform float noise_treshold1 : hint_range(0.0, 1.0, 0.05) = 0.4;
uniform sampler2D noise_texture2 : repeat_enable;
uniform float noise_treshold2 : hint_range(0.0, 1.0, 0.05) = 0.25;
uniform vec4 grass_color1 : source_color = vec4(0.345, 0.588, 0.373, 1.);
uniform vec4 grass_color2 : source_color = vec4(0.235, 0.506, 0.357, 1.);
uniform sampler2D noise_texture3 : repeat_enable;

uniform float wind_scale = 0.001;
uniform float wind_speed = 0.03;
uniform float wind_strength = 5.;

varying vec2 world_position;
varying vec2 texture_size;
varying vec2 texture_center_noise_uv1;
varying vec2 texture_center_noise_uv2;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
	
	vec2 texture_center = (MODEL_MATRIX * vec4(vec2(5.), 0., 1.)).xy;
	texture_center_noise_uv1 = texture_center / vec2(textureSize(noise_texture1, 0));
	texture_center_noise_uv2 = texture_center / vec2(textureSize(noise_texture2, 0));
	
	// ветер
	vec2 uv = world_position * wind_scale + vec2(TIME * wind_speed, -TIME * wind_speed);
	float noise = texture(noise_texture3, uv).r * 2.0 - 1.0;
	float weight = 1.0 - UV.y;
	VERTEX.x += noise * weight * wind_strength;
}

void fragment() {
	vec2 snapped_pixel = floor(world_position) + 0.5;
	
	//vec2 noise_size = vec2(textureSize(noise_texture3, 0));
	//vec2 noise_uv = snapped_pixel / noise_size;
	
	// 1
	//vec2 noise_size1 = vec2(textureSize(noise_texture1, 0));
	//vec2 noise_uv1 = snapped_pixel / noise_size1;
	
	float noise_value1 = texture(noise_texture1, texture_center_noise_uv1).r;
	
	if (noise_value1 < noise_treshold1) {
		if (COLOR.a > 0.) {
			COLOR = grass_color1;
		}
	}
	
	// 2
	//vec2 noise_size2 = vec2(textureSize(noise_texture2, 0));
	//vec2 noise_uv2 = snapped_pixel / noise_size2;
	
	float noise_value2 = texture(noise_texture2, texture_center_noise_uv2).r;
	
	if (noise_value2 < noise_treshold2) {
		if (COLOR.a > 0.) {
			COLOR = grass_color2;
		}
	}
}