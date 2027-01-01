class_name AudioCueBank
extends RefCounted
## The streams of a cue set, made by `AudioCueSynth` at run time (task 02-flow-audio-cues; TD-056):
## one stream per cue, and one per tier of the combo cue, each with its notes raised by the ratio
## of its tier. A bank is made once per process for each content of a set (`for_set`), so that the
## race screens of a process share one set of samples; `build` always makes a new one (the two
## generations of the evidence).

## The made banks, by the content of their set (`fingerprint_of`).
static var _made: Dictionary[String, AudioCueBank] = {}

var _keys: PackedStringArray = PackedStringArray()
var _streams: Dictionary[String, AudioStreamWAV] = {}
var _cues: Dictionary[String, AudioCue] = {}
var _tiers: Dictionary[String, int] = {}
var _sample_rate: int = 0
var _build_usec: int = 0


## The bank of a set, made on first use in this process and shared afterwards.
static func for_set(cue_set: AudioCueSet) -> AudioCueBank:
	var fingerprint: String = fingerprint_of(cue_set)
	if not _made.has(fingerprint):
		_made[fingerprint] = build(cue_set)
	return _made[fingerprint]


## A new bank of a set: every stream is made again.
static func build(cue_set: AudioCueSet) -> AudioCueBank:
	var bank: AudioCueBank = AudioCueBank.new()
	var started: int = Time.get_ticks_usec()
	bank._sample_rate = cue_set.sample_rate
	for cue: AudioCue in cue_set.cues:
		if cue.cue_id == AudioCueSet.COMBO_CUE:
			for tier: int in range(1, cue_set.combo_tier_count() + 1):
				bank._add(key_of(cue.cue_id, tier), cue, tier, AudioCueSynth.stream_of(cue,
						cue_set.sample_rate, cue_set.combo_tier_ratios[tier - 1]))
		else:
			bank._add(key_of(cue.cue_id, 0), cue, 0, AudioCueSynth.stream_of(cue,
					cue_set.sample_rate))
	bank._build_usec = Time.get_ticks_usec() - started
	return bank


## The key of the stream of a cue: its id, and for a combo tier the id with the tier.
static func key_of(cue_id: StringName, tier: int) -> String:
	return String(cue_id) if tier <= 0 else "%s_%d" % [cue_id, tier]


## A text that differs whenever a value that the samples depend on differs.
static func fingerprint_of(cue_set: AudioCueSet) -> String:
	var parts: PackedStringArray = PackedStringArray([str(cue_set.sample_rate),
			str(cue_set.combo_tier_ratios)])
	for cue: AudioCue in cue_set.cues:
		parts.append(str([cue.cue_id, cue.notes_hz, cue.sweep_ratio, cue.harmonics,
				cue.note_seconds, cue.attack_seconds, cue.decay_seconds, cue.noise_mix,
				cue.noise_brightness, cue.noise_seed, cue.peak, cue.loop, cue.tremolo_hz,
				cue.tremolo_depth]))
	return "|".join(parts)


## The keys of the streams, in the order of the set (the tiers of the combo cue in order).
func keys() -> PackedStringArray:
	return _keys


func stream_of(key: String) -> AudioStreamWAV:
	return _streams.get(key, null)


## The cue that a stream was made from, and its combo tier (0 for every other cue).
func cue_of(key: String) -> AudioCue:
	return _cues.get(key, null)


func tier_of(key: String) -> int:
	return _tiers.get(key, 0)


func get_sample_rate() -> int:
	return _sample_rate


## How long the bank took to make, in microseconds of this process.
func get_build_usec() -> int:
	return _build_usec


func _add(key: String, cue: AudioCue, tier: int, stream: AudioStreamWAV) -> void:
	_keys.append(key)
	_streams[key] = stream
	_cues[key] = cue
	_tiers[key] = tier
