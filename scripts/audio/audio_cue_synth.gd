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
	var values: PackedFloat64Array = _values_of(cue, sample_rate, pitch_ratio)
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
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = samples_of(cue, sample_rate, pitch_ratio)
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
			values[index] = envelope * (tone_share * tone + noise_share * noise_level)
			level *= fall
			phase += hz * step_per_hz
			hz *= glide
			index += 1
	return values
