shader_type canvas_item;

uniform float swim_phase = 0.0;
uniform float wave_frequency : hint_range(1.0, 25.0) = 10.0;
uniform float wave_amplitude : hint_range(0.0, 0.15) = 0.06;
uniform float sprite_rotation_deg = 48.0;

void fragment() {
	// Arah kepala -> ekor dalam ruang UV sebelum sprite diputar +sprite_rotation_deg
	float angle = radians(-sprite_rotation_deg);
	vec2 forward_dir = vec2(cos(angle), sin(angle));
	vec2 side_dir = vec2(-forward_dir.y, forward_dir.x);

	vec2 centered = UV - vec2(0.5);
	// +0.5 di dekat kepala, -0.5 di dekat ekor
	float along = dot(centered, forward_dir);

	// Kepala lebih stabil, bagian badan sampai ekor makin bergelombang
	float tail_weight = mix(0.2, 1.0, smoothstep(0.35, -0.4, along));

	// Gelombang menjalar dari kepala ke ekor
	float wave = sin(swim_phase + along * wave_frequency) * wave_amplitude * tail_weight;
	vec2 warped_uv = UV + side_dir * wave;

	if (warped_uv.x < 0.0 || warped_uv.x > 1.0 || warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texture(TEXTURE, warped_uv) * COLOR;
	}
}
