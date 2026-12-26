extends "res://tests/harness/suite.gd"
## The values of the feedback cues of task 02-flow-audio-cues (resources/audio/feedback_cues.tres),
## each compared with the plan entry that gives it (docs/TECHNICAL_PLAN.md TD-056 item 6). The pack
## asks for "distinct audio for perfect actions, rising pitch for combo tiers" (MASTER section 10)
## and names the effects (MASTER section 13), not numbers, so every value here is a plan value; a
## later task that tunes one changes this table and TD-056 together. The recipes of the single cues
## (notes, harmonics, envelopes) are sound design of the task, checked for their limits by
## `AudioCue.problems` (tests/audio/test_audio_cues.gd), not pinned here.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/audio/feedback_cues.tres"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const CLAUSE: String = "TD-056 item 6"
## Tier 1 and 2, 4, 5 and 7 semitones above it, written out as the data file holds them.
const COMBO_RATIOS: PackedFloat64Array = [1.0, 1.122462048309373, 1.259921049894873,
		1.334839854170034, 1.498307076876682]
const COMBO_SEMITONES: PackedInt32Array = [0, 2, 4, 5, 7]

const ROWS: Array[Dictionary] = [
	{"property": "sample_rate", "value": 44100, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `sample_rate` | 44100 |", "group": ""},
	{"property": "voice_cap", "value": 8, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `voice_cap` | 8 |", "group": ""},
	{"property": "bus", "value": &"Master", "file": PLAN, "clause": CLAUSE,
		"fragment": "| `bus` | `Master` |", "group": ""},
	{"property": "combo_tier_ratios", "value": COMBO_RATIOS, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `combo_tier_ratios` | 1, 2^(2/12), 2^(4/12), 2^(5/12), 2^(7/12) |",
		"group": ""},
]


func test_the_data_file_holds_the_values_of_td_056() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(DefaultTable.citation_problems(ROWS), PackedStringArray(), "citations not found")
	var data: AudioCueSet = load(DATA_PATH) as AudioCueSet
	if not check_not_null(data, "%s is an AudioCueSet" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(data, ROWS), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, ROWS), PackedStringArray(),
			"values that the data file does not write")
	for index: int in COMBO_SEMITONES.size():
		check_near(data.combo_tier_ratios[index], pow(2.0, COMBO_SEMITONES[index] / 12.0), 1e-12,
				"tier %d is %d semitones above tier 1" % [index + 1, COMBO_SEMITONES[index]])
	check_eq(data.problems(), PackedStringArray(), "problems of the data file")


func test_the_data_holds_every_listed_cue_with_the_priority_of_td_056() -> void:
	var data: AudioCueSet = load(DATA_PATH) as AudioCueSet
	if not check_not_null(data, "the data file loads"):
		return
	var ids: Array[StringName] = []
	for cue: AudioCue in data.cues:
		ids.append(cue.cue_id)
		var expected: AudioCue.Priority = AudioCue.Priority.SKILL
		if cue.cue_id == &"hit":
			expected = AudioCue.Priority.HAZARD
		elif cue.cue_id == &"ready" or cue.cue_id == &"overdrive_ready":
			expected = AudioCue.Priority.ALERT
		check_eq(cue.priority, expected, "the priority of %s" % cue.cue_id)
		check(cue.event_note != "", "%s names its event" % cue.cue_id)
	check_eq(ids, AudioCueSet.REQUIRED_CUES, "the cues of the data, in the order of the list")
