class_name AudioCue
extends Resource
## One feedback cue of the race (task 02-flow-audio-cues; docs/TECHNICAL_PLAN.md TD-056; MASTER
## sections 10 and 13; 01 "HUD and audiovisual feedback"). It is the recipe of a short original
## sound that `AudioCueSynth` makes from these numbers at run time: no recording and no file. A
## cue is one or more notes played one after another, each a sum of harmonics whose frequency may
## glide, with an optional share of seeded noise, under one envelope. Data:
## resources/audio/feedback_cues.tres. Nothing here reaches the simulation (layer rule R7).

## Which cue gives way when every voice is busy (`AudioVoicePool`): a cue never takes the voice
## of a cue of a higher priority. A hit is `HAZARD`, the readiness chimes are `ALERT`, the rest
## `SKILL`.
enum Priority { SKILL, ALERT, HAZARD }

const PRIORITY_COUNT: int = 3
## The loudest peak that `problems` accepts: every cue stays below full scale (about -0.9 dBFS).
const PEAK_MAX: float = 0.9
const NOTES_MAX: int = 8
const HARMONICS_MAX: int = 8
## The longest cue that `problems` accepts, in seconds: feedback is brief (01).
const SECONDS_MAX: float = 1.0
## The longest hold of a loop that `problems` accepts, in seconds (task 03-traversal-audio-cues).
const HOLD_SECONDS_MAX: float = 2.0
## The fastest tremolo that `problems` accepts, in hertz.
const TREMOLO_HZ_MAX: float = 60.0

## The key of the cue; `AudioCueRouter` names the cues by these keys.
@export var cue_id: StringName = &""
## What the cue answers, for the evidence table (the event type and tag of the catalogue).
@export var event_note: String = ""
@export var priority: Priority = Priority.SKILL

@export_group("Pitch")
## The base frequency of each note in hertz, played one after another.
@export var notes_hz: PackedFloat64Array = PackedFloat64Array([880.0])
## The frequency at the end of a note as a share of its start: 1 holds it, above 1 it rises.
@export var sweep_ratio: float = 1.0
## The amplitude of the harmonics 1, 2, 3, ... of each note, before the normalisation.
@export var harmonics: PackedFloat64Array = PackedFloat64Array([1.0])
## The pitch scale that the player is given (1 plays the samples as made).
@export var pitch_scale: float = 1.0

@export_group("Length")
## The length of one note; the cue lasts `notes_hz.size()` times this.
@export var note_seconds: float = 0.08
## The rise at the start of each note, and the time in which its level falls to 1/e after it.
@export var attack_seconds: float = 0.004
@export var decay_seconds: float = 0.06

@export_group("Noise")
## The share of seeded white noise in the cue, 0 to 1, and how much of its high end is kept
## (1 keeps all of it; smaller values make it duller).
@export var noise_mix: float = 0.0
@export var noise_brightness: float = 1.0
## The seed of the noise: the same seed always gives the same samples.
@export var noise_seed: int = 1

@export_group("Gain")
## The peak of the made samples, as a share of full scale (0.5 is about -6 dBFS).
@export var peak: float = 0.5
## The volume that the player is given, in decibels.
@export var volume_db: float = 0.0

@export_group("Loop and tremolo")
## Task 03-traversal-audio-cues (TD-065). A loop cue is one note of `note_seconds` without an
## envelope that the player repeats without a seam (`AudioStreamWAV.LOOP_FORWARD`): every harmonic
## and the tremolo make whole cycles in it, and its noise repeats. It plays while its fact holds
## and holds its voice for at most `hold_seconds` after the last confirmation of that fact.
@export var loop: bool = false
@export var hold_seconds: float = 0.0
## A rise and fall of the level at this rate, `tremolo_depth` deep (0 keeps the level; a one-shot
## cue with a depth of 0 gives the bytes it gave before the tremolo existed).
@export var tremolo_hz: float = 0.0
@export var tremolo_depth: float = 0.0


## The length of the cue in seconds, before the pitch scale of the player.
func seconds() -> float:
	return note_seconds * float(notes_hz.size())


## How long a voice plays the cue, in seconds: its length at the pitch scale of the player; for a
## loop its hold, the time that it plays without a new confirmation.
func playing_seconds() -> float:
	if loop:
		return hold_seconds
	return seconds() / pitch_scale if pitch_scale > 0.0 else seconds()


## Reasons why no sound can be made from these values. Empty when one can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if cue_id == &"":
		found.append("the cue has no id")
	if priority < 0 or priority >= PRIORITY_COUNT:
		found.append("%s: priority must be one of the %d priorities" % [cue_id, PRIORITY_COUNT])
	if notes_hz.is_empty() or notes_hz.size() > NOTES_MAX:
		found.append("%s: 1 to %d notes" % [cue_id, NOTES_MAX])
	for note: float in notes_hz:
		if not is_finite(note) or note < 20.0 or note > 8000.0:
			found.append("%s: a note must be 20 to 8000 Hz" % cue_id)
	if harmonics.is_empty() or harmonics.size() > HARMONICS_MAX:
		found.append("%s: 1 to %d harmonics" % [cue_id, HARMONICS_MAX])
	for amplitude: float in harmonics:
		if not is_finite(amplitude) or amplitude < 0.0:
			found.append("%s: a harmonic must be a number of at least 0" % cue_id)
	var positive: Dictionary[String, float] = {
		"sweep_ratio": sweep_ratio, "pitch_scale": pitch_scale, "note_seconds": note_seconds,
		"decay_seconds": decay_seconds, "peak": peak,
	}
	for value_name: String in positive:
		if not is_finite(positive[value_name]) or positive[value_name] <= 0.0:
			found.append("%s: %s must be a positive number" % [cue_id, value_name])
	if is_finite(peak) and peak > PEAK_MAX:
		found.append("%s: peak must be at most %s (below full scale)" % [cue_id, PEAK_MAX])
	if is_finite(note_seconds) and seconds() > SECONDS_MAX:
		found.append("%s: a cue lasts at most %s s" % [cue_id, SECONDS_MAX])
	if not is_finite(attack_seconds) or attack_seconds < 0.0 or attack_seconds >= note_seconds:
		found.append("%s: attack_seconds must be at least 0 and shorter than a note" % cue_id)
	if not is_finite(noise_mix) or noise_mix < 0.0 or noise_mix > 1.0:
		found.append("%s: noise_mix must be 0 to 1" % cue_id)
	if not is_finite(noise_brightness) or noise_brightness <= 0.0 or noise_brightness > 1.0:
		found.append("%s: noise_brightness must be above 0 and at most 1" % cue_id)
	if not is_finite(volume_db) or volume_db > 0.0 or volume_db < -40.0:
		found.append("%s: volume_db must be -40 to 0" % cue_id)
	if not is_finite(tremolo_hz) or tremolo_hz < 0.0 or tremolo_hz > TREMOLO_HZ_MAX:
		found.append("%s: tremolo_hz must be 0 to %s" % [cue_id, TREMOLO_HZ_MAX])
	if not is_finite(tremolo_depth) or tremolo_depth < 0.0 or tremolo_depth > 1.0:
		found.append("%s: tremolo_depth must be 0 to 1" % cue_id)
	if loop:
		if notes_hz.size() != 1:
			found.append("%s: a loop has one note" % cue_id)
		if sweep_ratio != 1.0:
			found.append("%s: a loop holds its pitch (sweep_ratio 1)" % cue_id)
		if not is_finite(hold_seconds) or hold_seconds <= 0.0 or hold_seconds > HOLD_SECONDS_MAX:
			found.append("%s: hold_seconds of a loop must be above 0 and at most %s"
					% [cue_id, HOLD_SECONDS_MAX])
	elif hold_seconds != 0.0:
		found.append("%s: only a loop has hold_seconds" % cue_id)
	return found
