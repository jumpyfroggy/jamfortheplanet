shader_type canvas_item;

// Gerakan ombak halus untuk gambar laut statis
uniform float wave_speed : hint_range(0.0, 5.0) = 1.4;
uniform float wave_x_amp : hint_range(0.0, 0.05) = 0.006;
uniform float wave_y_amp : hint_range(0.0, 0.05) = 0.012;
uniform float wave_x_freq : hint_range(1.0, 30.0) = 10.0;
uniform float wave_y_freq : hint_range(1.0, 30.0) = 14.0;
uniform float scroll_speed : hint_range(-0.5, 0.5) = 0.0;
uniform float shimmer_strength : hint_range(0.0, 0.25) = 0.05;

// Opsional: transisi halus antar stage polusi (stage1 -> stage2 -> dst)
uniform sampler2D next_texture : filter_nearest;
uniform float blend : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;

	// Gelombang vertikal (naik-turun seperti alun ombak)
	float wave_y = sin(uv.x * wave_x_freq - TIME * wave_speed) * wave_y_amp;
	wave_y += sin(uv.x * (wave_x_freq * 1.8) + TIME * (wave_speed * 0.7)) * (wave_y_amp * 0.35);

	// Gelombang horizontal (geser bolak-balik antar lapisan air)
	float wave_x = sin(uv.y * wave_y_freq + TIME * (wave_speed * 0.85)) * wave_x_amp;

	vec2 warped_uv = vec2(uv.x + wave_x + TIME * scroll_speed, uv.y + wave_y);

	// Wrap jika scroll aktif, atau clamp X agar pinggir kiri/kanan tidak bolong
	if (abs(scroll_speed) > 0.0001) {
		warped_uv.x = fract(warped_uv.x);
	} else {
		warped_uv.x = clamp(warped_uv.x, 0.0, 1.0);
	}

	if (warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 col = texture(TEXTURE, warped_uv);
		if (blend > 0.001) {
			vec4 next_col = texture(next_texture, warped_uv);
			col = mix(col, next_col, blend);
		}

		// Kilau air tipis mengikuti puncak ombak
		float shimmer = sin(uv.x * wave_x_freq * 1.5 - TIME * wave_speed * 1.3 + uv.y * 8.0) * 0.5 + 0.5;
		col.rgb += shimmer * shimmer_strength * col.a;

		COLOR = col * COLOR;
	}
}
