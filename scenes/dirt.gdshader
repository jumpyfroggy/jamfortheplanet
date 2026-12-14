shader_type canvas_item;

uniform sampler2D noise : filter_nearest;
uniform sampler2D mask : filter_nearest;
uniform vec4 dirt_color : source_color = vec4(0.28, 0.38, 0.18, 0.88);
uniform float dirt_threshold : hint_range(0.0, 1.0) = 0.22;

void fragment() {
	vec4 noise_tex = texture(noise, UV);
	float mask_val = texture(mask, UV).r;
	float dirt_amount = smoothstep(dirt_threshold, 1.0, noise_tex.r);
	COLOR = vec4(dirt_color.rgb * mix(0.65, 1.15, noise_tex.r), dirt_color.a * dirt_amount * mask_val);
}
