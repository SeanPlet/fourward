extends "res://tests/harness/suite.gd"
## The values of the traversal cues of task 03-traversal-audio-cues
## (resources/audio/feedback_cues.tres), each compared with the plan entry that gives it
## (docs/TECHNICAL_PLAN.md TD-065 item 7). The pack names the effects (01; MASTER sections 10 and
## 13), not numbers, so every value here is a plan value; a later task that tunes one changes this
## table and TD-065 together. The recipes of the cues are sound design, checked for their limits by
## `AudioCue.problems` (tests/audio/test_traversal_cues.gd), not pinned here.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/audio/feedback_cues.tres"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const CLAUSE: String = "TD-065 item 7"
## The cues of the task, after the 14 of TD-056 in `AudioCueSet.REQUIRED_CUES`.
const TRAVERSAL_CUES: Array[StringName] = [
	&"grind_start", &"grind_loop", &"rail_transfer", &"route_transition", &"draft_start",
]
const PHASE_02_CUES: int = 14
## TD-065 item 7: the loop and the draft start play at least this far below the quietest played
## peak of the other one-shot cues.
const QUIET_MARGIN_DB: float = 6.0

## The loop values of `grind_loop`.
const LOOP_ROWS: Array[Dictionary] = [
	{"property": "loop", "value": true, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `grind_loop`: `loop` | true |", "group": "Loop"},
	{"property": "hold_seconds", "value": 0.5, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `grind_loop`: `hold_seconds` | 0.5 |", "group": "Loop"},
	{"property": "tremolo_hz", "value": 25.0, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `grind_loop`: `tremolo_hz` | 25 |", "group": "Loop"},
	{"property": "tremolo_depth", "value": 0.35, "file": PLAN, "clause": CLAUSE,
		"fragment": "| `grind_loop`: `tremolo_depth` | 0.35 |", "group": "Loop"},
]
## The rules of the table that are no single value.
const RULE_FRAGMENTS: PackedStringArray = [
	"| `grind_loop`: played peak | at least 6 dB below the quietest played peak of the other"
			+ " one-shot cues |",
	"| `draft_start`: played peak | at least 6 dB below the quietest played peak of the other"
			+ " one-shot cues |",
	"| priorities of the five cues | SKILL |",
]


func test_the_grind_loop_holds_the_values_of_td_065() -> void:
	check_eq(DefaultTable.table_problems(LOOP_ROWS), PackedStringArray(), "problems of the table")
	check_eq(DefaultTable.citation_problems(LOOP_ROWS), PackedStringArray(), "citations not found")
	var plan: String = DefaultTable.single_spaced(FileAccess.get_file_as_string(PLAN))
	for fragment: String in RULE_FRAGMENTS:
		check(plan.contains(DefaultTable.single_spaced(fragment)), "TD-065 holds '%s'" % fragment)
	var data: AudioCueSet = load(DATA_PATH) as AudioCueSet
	if not check_not_null(data, "%s is an AudioCueSet" % DATA_PATH):
		return
	var loop: AudioCue = data.cue_of(AudioCueSet.GRIND_LOOP_CUE)
	if not check_not_null(loop, "the data has the grind loop"):
		return
	check_eq(DefaultTable.value_problems(loop, LOOP_ROWS), PackedStringArray(),
			"values of the grind loop that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, LOOP_ROWS), PackedStringArray(),
			"values that the data file does not write")
	var groups: Dictionary[String, String] = DefaultTable.exported_properties(loop)
	for row: Dictionary in LOOP_ROWS:
		check(DefaultTable.group_matches(groups.get(row["property"], ""), row["group"]),
				"%s is in the export group of the loop" % row["property"])
	check_eq(data.problems(), PackedStringArray(), "problems of the data file")


func test_the_five_cues_follow_the_cues_of_td_056_as_skill_cues() -> void:
	var data: AudioCueSet = load(DATA_PATH) as AudioCueSet
	if not check_not_null(data, "the data file loads"):
		return
	check_eq(AudioCueSet.REQUIRED_CUES.slice(PHASE_02_CUES), TRAVERSAL_CUES,
			"the traversal cues close the list")
	for cue_id: StringName in TRAVERSAL_CUES:
		var cue: AudioCue = data.cue_of(cue_id)
		if not check_not_null(cue, "the data has %s" % cue_id):
			continue
		check_eq(cue.priority, AudioCue.Priority.SKILL, "%s is a skill cue" % cue_id)
		check_eq(cue.loop, cue_id == AudioCueSet.GRIND_LOOP_CUE, "%s: a loop only for the grind"
				% cue_id)
		check(cue.event_note != "", "%s names its event" % cue_id)
		if not cue.loop:
			check_eq(cue.hold_seconds, 0.0, "%s holds nothing" % cue_id)


## The played peak of a cue is the peak of its data in dBFS plus the volume of its player (the
## synthesis normalises the samples to that peak: tests/audio/test_traversal_cues.gd).
func test_the_loop_and_the_draft_start_play_quieter_than_every_other_one_shot_cue() -> void:
	var data: AudioCueSet = load(DATA_PATH) as AudioCueSet
	if not check_not_null(data, "the data file loads"):
		return
	var quietest: float = INF
	var quietest_id: StringName = &""
	for cue: AudioCue in data.cues:
		if cue.loop or cue.cue_id == AudioCueSet.DRAFT_START_CUE:
			continue
		if _played_db(cue) < quietest:
			quietest = _played_db(cue)
			quietest_id = cue.cue_id
	check(is_finite(quietest), "the data has other one-shot cues")
	for cue_id: StringName in [AudioCueSet.GRIND_LOOP_CUE, AudioCueSet.DRAFT_START_CUE]:
		var played: float = _played_db(data.cue_of(cue_id))
		check(played <= quietest - QUIET_MARGIN_DB, "%s plays at %.2f dBFS, %.2f dB below %s"
				% [cue_id, played, quietest - played, quietest_id])


func _played_db(cue: AudioCue) -> float:
	return AudioCueSynth.dbfs_of(cue.peak) + cue.volume_db
