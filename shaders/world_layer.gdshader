shader_type canvas_item;

uniform vec3 target_color : source_color = vec3(0.271, 0.541, 0.349);
uniform sampler2D noise_texture1 : repeat_enable;
uniform float noise_treshold1 : hint_range(0.0, 1.0, 0.05) = 0.5;
uniform sampler2D noise_texture2 : repeat_enable;
uniform float noise_treshold2 : hint_range(0.0, 1.0, 0.05) = 0.5;
uniform vec4 grass_color1 : source_color = vec4(0.369, 0.62, 0.392, 1.);
uniform vec4 grass_color2 : source_color = vec4(0.29, 0.576, 0.369, 1.);
varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
}

void fragment() {
	vec2 snapped_pixel = floor(world_position) + 0.5;
	
	// 1
	vec2 noise_size1 = vec2(textureSize(noise_texture1, 0));
	vec2 noise_uv1 = snapped_pixel / noise_size1;
	
	float noise_value1 = texture(noise_texture1, noise_uv1).r;
	
	if (noise_value1 < noise_treshold1) {
		if (distance(COLOR.rgb, target_color) < 0.01) {
			COLOR = grass_color1;
		}
	}
	
	// 2
	vec2 noise_size2 = vec2(textureSize(noise_texture2, 0));
	vec2 noise_uv2 = snapped_pixel / noise_size2;
	
	float noise_value2 = texture(noise_texture2, noise_uv2).r;
	
	if (noise_value2 < noise_treshold2) {
		if (distance(COLOR.rgb, target_color) < 0.01) {
			COLOR = grass_color2;
		}
	}
}