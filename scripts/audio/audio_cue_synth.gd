class_name AudioCueSynth
extends RefCounted
## Makes the samples of an `AudioCue` from its numbers (task 02-flow-audio-cues; TD-056). The
## sounds are original: additive harmonics with an exponential glide per note, white noise from a
## seeded integer generator through a one-pole filter, a linear attack, an exponential decay and a
## short fade at the end of each note, normalised to the peak of the cue. Nothing is recorded,
## downloaded or read from a file. The same cue and rate always give the same bytes: no clock,
## no global random function and no engine state is read.
##
## The samples are 16-bit signed mono, little-endian (`AudioStreamWAV.FORMAT_16_BITS`).
##
## Since task 03-traversal-audio-cues (TD-065): a loop cue (`AudioCue.loop`) is made by
## `_loop_values_of`: one segment of `note_seconds` without an envelope, in which every harmonic and
## the tremolo make a whole number of cycles (the frequency of each is the nearest such one), and
## whose noise is periodic (the seeded noise of one segment, filtered over two periods, the second
## kept), so the last sample runs on into the first without a seam. A tremolo of depth 0 changes
## no sample of a one-shot cue.

## Full scale of a 16-bit sample.
const FULL_SCALE: int = 32767
## The fade at the end of each note, in seconds, and the largest share of a note it may take.
const FADE_SECONDS: float = 0.004
const FADE_SHARE: float = 0.25
## The integer generator of the noise (a linear congruential generator of 31 bits).
const NOISE_MULTIPLIER: int = 1103515245
const NOISE_INCREMENT: int = 12345
const NOISE_MASK: int = 0x7fffffff
const NOISE_HALF: float = 1073741823.5


## The 16-bit samples of the cue at `sample_rate`, with its notes raised by `pitch_ratio`.
static func samples_of(cue: AudioCue, sample_rate: int,
		pitch_ratio: float = 1.0) -> PackedByteArray:
	var values: PackedFloat64Array = (_loop_values_of(cue, sample_rate, pitch_ratio) if cue.loop
			else _values_of(cue, sample_rate, pitch_ratio))
	var loudest: float = 0.0
	for value: float in values:
		loudest = maxf(loudest, absf(value))
	var scale: float = cue.peak / loudest if loudest > 0.0 else 0.0
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(values.size() * 2)
	for index: int in values.size():
		bytes.encode_s16(index * 2, clampi(roundi(values[index] * scale * FULL_SCALE),
				-FULL_SCALE, FULL_SCALE))
	return bytes


## A stream of the samples, ready for a player.
static func stream_of(cue: AudioCue, sample_rate: int, pitch_ratio: float = 1.0) -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = samples_of(cue, sample_rate, pitch_ratio)
	if cue.loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count(stream.data)
	else:
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return stream


## The number of samples of 16-bit mono bytes.
static func sample_count(bytes: PackedByteArray) -> int:
	@warning_ignore("integer_division")
	return bytes.size() / 2


## The largest magnitude of the samples as a share of full scale.
static func peak_of(bytes: PackedByteArray) -> float:
	var loudest: int = 0
	for index: int in sample_count(bytes):
		loudest = maxi(loudest, absi(bytes.decode_s16(index * 2)))
	return float(loudest) / float(FULL_SCALE)


## A peak as decibels below full scale; -inf for silence.
static func dbfs_of(peak: float) -> float:
	return 20.0 * log(peak) / log(10.0) if peak > 0.0 else -INF


## The SHA-256 of the bytes, as lower-case hex.
static func sha256_of(bytes: PackedByteArray) -> String:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish().hex_encode()


static func _values_of(cue: AudioCue, sample_rate: int, pitch_ratio: float) -> PackedFloat64Array:
	var rate: float = float(sample_rate)
	var note_samples: int = maxi(1, roundi(cue.note_seconds * rate))
	var attack: int = roundi(cue.attack_seconds * rate)
	var fade: int = maxi(1, mini(roundi(FADE_SECONDS * rate), roundi(note_samples * FADE_SHARE)))
	var fall: float = exp(-1.0 / (cue.decay_seconds * rate))
	var glide: float = pow(cue.sweep_ratio, 1.0 / float(note_samples))
	var tone_share: float = 1.0 - cue.noise_mix
	var noise_share: float = cue.noise_mix
	var brightness: float = cue.noise_brightness
	var step_per_hz: float = TAU / rate
	var nyquist: float = rate * 0.5
	var noise_state: int = cue.noise_seed & NOISE_MASK
	var noise_level: float = 0.0
	var tremolo: bool = cue.tremolo_depth > 0.0 and cue.tremolo_hz > 0.0
	var tremolo_step: float = TAU * cue.tremolo_hz / rate
	var values: PackedFloat64Array = PackedFloat64Array()
	values.resize(note_samples * cue.notes_hz.size())
	var index: int = 0
	for note: float in cue.notes_hz:
		var start_hz: float = note * pitch_ratio
		# The harmonics that stay below the Nyquist frequency over the whole glide of the note.
		var highest_hz: float = start_hz * maxf(1.0, cue.sweep_ratio)
		var amplitudes: PackedFloat64Array = PackedFloat64Array()
		for harmonic: int in cue.harmonics.size():
			if highest_hz * float(harmonic + 1) < nyquist:
				amplitudes.append(cue.harmonics[harmonic])
		var phase: float = 0.0
		var level: float = 1.0
		var hz: float = start_hz
		for sample: int in note_samples:
			var tone: float = 0.0
			for harmonic: int in amplitudes.size():
				tone += amplitudes[harmonic] * sin(phase * float(harmonic + 1))
			noise_state = (noise_state * NOISE_MULTIPLIER + NOISE_INCREMENT) & NOISE_MASK
			noise_level += brightness * (float(noise_state) / NOISE_HALF - 1.0 - noise_level)
			var envelope: float = level
			if sample < attack:
				envelope *= float(sample) / float(attack)
			if sample >= note_samples - fade:
				envelope *= float(note_samples - sample) / float(fade)
			if tremolo:
				envelope *= _tremolo_gain(cue.tremolo_depth, tremolo_step * float(index))
			values[index] = envelope * (tone_share * tone + noise_share * noise_level)
			level *= fall
			phase += hz * step_per_hz
			hz *= glide
			index += 1
	return values


## The samples of one segment of a loop cue (see the head of the file).
static func _loop_values_of(cue: AudioCue, sample_rate: int,
		pitch_ratio: float) -> PackedFloat64Array:
	var rate: float = float(sample_rate)
	var count: int = maxi(1, roundi(cue.note_seconds * rate))
	var segment: float = float(count) / rate
	var nyquist_cycles: float = rate * 0.5 * segment
	var base_hz: float = cue.notes_hz[0] * pitch_ratio
	var cycles: PackedInt32Array = PackedInt32Array()
	var amplitudes: PackedFloat64Array = PackedFloat64Array()
	for harmonic: int in cue.harmonics.size():
		var whole: int = maxi(1, roundi(base_hz * float(harmonic + 1) * segment))
		if float(whole) < nyquist_cycles:
			cycles.append(whole)
			amplitudes.append(cue.harmonics[harmonic])
	var tremolo_cycles: int = roundi(cue.tremolo_hz * segment)
	var tremolo: bool = cue.tremolo_depth > 0.0 and tremolo_cycles >= 1
	# The raw noise of one segment, then the filter over two periods of it: the second pass starts
	# from the state that the end of the segment leaves, so it repeats without a seam.
	var raw: PackedFloat64Array = PackedFloat64Array()
	raw.resize(count)
	var noise_state: int = cue.noise_seed & NOISE_MASK
	for index: int in count:
		noise_state = (noise_state * NOISE_MULTIPLIER + NOISE_INCREMENT) & NOISE_MASK
		raw[index] = float(noise_state) / NOISE_HALF - 1.0
	var noise: PackedFloat64Array = PackedFloat64Array()
	noise.resize(count)
	var noise_level: float = 0.0
	for index: int in count * 2:
		noise_level += cue.noise_brightness * (raw[index % count] - noise_level)
		if index >= count:
			noise[index - count] = noise_level
	var tone_share: float = 1.0 - cue.noise_mix
	var values: PackedFloat64Array = PackedFloat64Array()
	values.resize(count)
	for index: int in count:
		var turn: float = TAU * float(index) / float(count)
		var tone: float = 0.0
		for harmonic: int in cycles.size():
			tone += amplitudes[harmonic] * sin(turn * float(cycles[harmonic]))
		var gain: float = (_tremolo_gain(cue.tremolo_depth, turn * float(tremolo_cycles)) if tremolo
				else 1.0)
		values[index] = gain * (tone_share * tone + cue.noise_mix * noise[index])
	return values


## The level of a tremolo of `depth` at the phase `angle`: 1 at the phase 0, 1 - depth half a cycle
## later.
static func _tremolo_gain(depth: float, angle: float) -> float:
	return 1.0 - depth * 0.5 * (1.0 - cos(angle))
