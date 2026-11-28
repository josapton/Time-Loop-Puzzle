class_name ProceduralAudio
extends RefCounted

## Utility class to synthesize sound effects at runtime without external audio assets.

static func generate_wav(samples: PackedFloat32Array, mix_rate: int = 22050) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	
	var byte_array := PackedByteArray()
	byte_array.resize(samples.size() * 2)
	
	for i in range(samples.size()):
		var clamped: float = clampf(samples[i], -1.0, 1.0)
		var val: int = int(clamped * 32767.0)
		byte_array.encode_s16(i * 2, val)
		
	wav.data = byte_array
	return wav

static func create_jump() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.16
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		var freq := lerpf(180.0, 520.0, t * t)
		phase += freq / mix_rate * TAU
		var envelope := 1.0 - t
		var wave := sin(phase) * 0.7 + (fmod(phase, TAU) / PI - 1.0) * 0.3
		samples[i] = wave * envelope * 0.5
		
	return generate_wav(samples, mix_rate)

static func create_land() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.08
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		var freq := lerpf(140.0, 45.0, t)
		phase += freq / mix_rate * TAU
		var noise := randf_range(-0.3, 0.3)
		var envelope := (1.0 - t) * (1.0 - t)
		samples[i] = (sin(phase) * 0.7 + noise) * envelope * 0.6
		
	return generate_wav(samples, mix_rate)

static func create_switch(pressed: bool) -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.09
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	var start_freq := 350.0 if pressed else 600.0
	var end_freq := 700.0 if pressed else 300.0
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		var freq := lerpf(start_freq, end_freq, t)
		phase += freq / mix_rate * TAU
		var env := exp(-t * 12.0)
		var square := 1.0 if sin(phase) > 0.0 else -1.0
		samples[i] = (sin(phase) * 0.6 + square * 0.4) * env * 0.5
		
	return generate_wav(samples, mix_rate)

static func create_tick(urgent: bool = false) -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.04
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	var freq := 880.0 if urgent else 440.0
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		phase += freq / mix_rate * TAU
		var env := exp(-t * 35.0)
		samples[i] = sin(phase) * env * 0.4
		
	return generate_wav(samples, mix_rate)

static func create_rewind_whoosh() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.35
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		# Frequency sweeps downward with reverse tape effect
		var freq := lerpf(750.0, 160.0, sqrt(t))
		phase += freq / mix_rate * TAU
		var noise := randf_range(-0.4, 0.4)
		var env := sin(t * PI)
		samples[i] = (sin(phase) * 0.5 + noise * 0.5) * env * 0.6
		
	return generate_wav(samples, mix_rate)

static func create_paradox() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.25
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		var noise := randf_range(-0.9, 0.9)
		var buzz := 1.0 if int(i / 15.0) % 2 == 0 else -1.0
		var env := 1.0 - t
		samples[i] = (noise * 0.6 + buzz * 0.4) * env * 0.6
		
	return generate_wav(samples, mix_rate)

static func create_win() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.6
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)
	
	# Arpeggio of notes: C5 (523), E5 (659), G5 (784), C6 (1046)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	var phase := 0.0
	for i in range(num_samples):
		var t := float(i) / float(num_samples)
		var note_idx := clampi(int(t * 4.0), 0, 3)
		var freq: float = notes[note_idx]
		phase += freq / mix_rate * TAU
		var env := 1.0 - (t * 0.6)
		var wave := sin(phase) * 0.8 + sin(phase * 2.0) * 0.2
		samples[i] = wave * env * 0.45
		
	return generate_wav(samples, mix_rate)

static func create_ambient_pad() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 4.0
	var num_samples := int(mix_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(num_samples)

	# Gentle seamless C-minor/sus2 ambient pad loop
	var freqs := [130.81, 196.00, 261.63, 293.66]
	for i in range(num_samples):
		var t := float(i) / float(mix_rate)
		var lfo := 0.7 + 0.3 * sin(t / duration * TAU)
		var mix := 0.0
		for f in freqs:
			mix += sin(t * float(f) * TAU)
		samples[i] = (mix / float(freqs.size())) * lfo * 0.14

	var wav := generate_wav(samples, mix_rate)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = num_samples
	return wav
