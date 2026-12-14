shader_type canvas_item;

// Warna gradasi
uniform vec4 top_color : source_color = vec4(0.51, 0.68, 0.71, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.24, 0.40, 0.45, 1.0);

// Pengaturan layer & gelombang
uniform int layers : hint_range(2, 12, 1) = 6;
uniform float wave_speed : hint_range(0.0, 5.0) = 0.5;
uniform float wave_amplitude : hint_range(0.0, 0.08) = 0.015;
uniform float wave_frequency : hint_range(1.0, 20.0) = 7.0;

// Kehalusan tepi gelombang (1.0 = tajam tapi mulus, makin besar makin nge-blur)
uniform float edge_softness : hint_range(0.5, 10.0) = 1.5;

void fragment() {
	vec2 uv = UV;

	// Gabungan 2 gelombang sinus dengan fase berbeda di tiap ketinggian
	float phase = uv.y * 8.0;
	float wave1 = sin(uv.x * wave_frequency + TIME * wave_speed + phase);
	float wave2 = sin(uv.x * (wave_frequency * 1.7) - TIME * (wave_speed * 0.6) + phase * 0.5) * 0.4;
	float wave_offset = (wave1 + wave2) * wave_amplitude;

	// Hitung posisi layer
	float warped_y = clamp(uv.y + wave_offset, 0.0, 0.999);
	float y_scaled = warped_y * float(layers);
	float band_index = floor(y_scaled);
	float band_frac = fract(y_scaled);

	// Anti-aliasing otomatis biar garis lengkungnya mulus (tidak bergerigi)
	float aa = fwidth(y_scaled) * edge_softness;
	float smooth_band = band_index + smoothstep(1.0 - aa, 1.0, band_frac);

	float t = clamp(smooth_band / float(layers - 1), 0.0, 1.0);
	COLOR = mix(top_color, bottom_color, t);
}
