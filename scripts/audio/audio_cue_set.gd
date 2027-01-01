class_name AudioCueSet
extends Resource
## The feedback cues of the race and how they are played (task 02-flow-audio-cues;
## docs/TECHNICAL_PLAN.md TD-056). Data: resources/audio/feedback_cues.tres. Every value is a plan
## value: the pack asks for "distinct audio for perfect actions, rising pitch for combo tiers"
## (MASTER section 10) and names the effects (MASTER section 13), not numbers.

const CONFIG_PATH: String = "res://resources/audio/feedback_cues.tres"
## The keys that `AudioCueRouter` plays: every one must be a cue of the set. The last five are the
## traversal cues of task 03-traversal-audio-cues (TD-065).
const REQUIRED_CUES: Array[StringName] = [
	&"perfect_dodge", &"perfect_slide", &"trick", &"clean_landing", &"powerstep", &"hyperstep",
	&"gold_step", &"cashout", &"combo_tier", &"boost", &"overdrive", &"ready", &"overdrive_ready",
	&"hit", &"grind_start", &"grind_loop", &"rail_transfer", &"route_transition", &"draft_start",
]
## The cue whose notes are raised by `combo_tier_ratios`, one stream per tier.
const COMBO_CUE: StringName = &"combo_tier"
## The traversal cues (TD-065): the grind loop is the one loop of the set.
const GRIND_START_CUE: StringName = &"grind_start"
const GRIND_LOOP_CUE: StringName = &"grind_loop"
const RAIL_TRANSFER_CUE: StringName = &"rail_transfer"
const ROUTE_TRANSITION_CUE: StringName = &"route_transition"
const DRAFT_START_CUE: StringName = &"draft_start"
const VOICE_CAP_MAX: int = 32

## The sample rate of the made streams, in hertz.
@export var sample_rate: int = 44100
## Voices that play at once: the number of players of `AudioManager`. A cue that finds every voice
## busy takes the voice of a cue of the same or a lower priority, or is dropped.
@export var voice_cap: int = 8
## The bus on which every voice plays. The buses of MASTER section 14 are Phase 09 and 10 work;
## until then the default bus of the engine (TD-056).
@export var bus: StringName = &"Master"
## The pitch of the combo cue at the tiers 1, 2, 3, ... of the combo, as a share of its notes:
## strictly rising (MASTER section 10: "rising pitch for combo tiers").
@export var combo_tier_ratios: PackedFloat64Array = PackedFloat64Array([1.0])
@export var cues: Array[AudioCue] = []


static func load_default() -> AudioCueSet:
	return load(CONFIG_PATH) as AudioCueSet


## The cue with this key, or null.
func cue_of(cue_id: StringName) -> AudioCue:
	for cue: AudioCue in cues:
		if cue != null and cue.cue_id == cue_id:
			return cue
	return null


## The number of combo tiers that have a pitch of their own.
func combo_tier_count() -> int:
	return combo_tier_ratios.size()


## Reasons why the cues cannot be played on these values. Empty when they can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if sample_rate < 8000 or sample_rate > 96000:
		found.append("sample_rate must be 8000 to 96000 Hz")
	if voice_cap < 1 or voice_cap > VOICE_CAP_MAX:
		found.append("voice_cap must be 1 to %d" % VOICE_CAP_MAX)
	if bus == &"":
		found.append("bus must name a bus")
	if combo_tier_ratios.is_empty():
		found.append("combo_tier_ratios must hold the pitch of at least one tier")
	for index: int in combo_tier_ratios.size():
		var ratio: float = combo_tier_ratios[index]
		if not is_finite(ratio) or ratio <= 0.0:
			found.append("combo_tier_ratios must be positive numbers")
		elif index > 0 and ratio <= combo_tier_ratios[index - 1]:
			found.append("combo_tier_ratios must rise strictly from tier to tier")
	var seen: Dictionary[StringName, bool] = {}
	for cue: AudioCue in cues:
		if cue == null:
			found.append("a cue of the set is missing")
			continue
		if seen.has(cue.cue_id):
			found.append("the cue %s is in the set twice" % cue.cue_id)
		seen[cue.cue_id] = true
		found.append_array(cue.problems())
		if cue.loop != (cue.cue_id == GRIND_LOOP_CUE):
			found.append("%s: only %s is a loop" % [cue.cue_id, GRIND_LOOP_CUE])
	for cue_id: StringName in REQUIRED_CUES:
		if not seen.has(cue_id):
			found.append("the set has no cue %s" % cue_id)
	return found
