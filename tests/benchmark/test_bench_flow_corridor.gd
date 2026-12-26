extends "res://tests/harness/suite.gd"
## The FLOW corridor of task 02-phase02-performance (docs/BENCHMARKING.md section 16.13): the skill
## opportunities of the stress course follow the rules of the greybox course without the moving
## cars of the train (tests/benchmark/write_stress_opportunities.gd); the preset `stress_flow` has
## every count of `stress_representative` and names the FLOW race, whose four scripts are the
## recorded skilled runs; `--flow-fx` and `--audio` decide over the preset when given; a corridor
## with the FLOW effects and the cues records them, constant at their caps, and names what Phase
## 02 added. The race itself (clean finishes, FLOW events, the same movement of the Phase 01
## scripts) is checked by tests/benchmark/record_stress_flow_scripts.gd and by the long run.

const Writer := preload("res://tests/benchmark/write_stress_opportunities.gd")
const Author := preload("res://tests/flow/opportunity_author.gd")
const FRAME_SECONDS: float = 1.0 / 60.0
const SEED: int = 20261222
## Held back from the default run (docs/TESTING_GUIDE.md): a race of 12 s with the HUD.
const LONG_TESTS: PackedStringArray = ["test_a_flow_race_feeds_the_effects_the_hud_and_the_cues"]

var _owned: Array[Node] = []


func tear_down() -> void:
	for node: Node in _owned:
		if is_instance_valid(node):
			node.free()
	_owned.clear()


func test_the_opportunities_of_the_stress_course_follow_the_rules() -> void:
	var course: RaceCourse = load(Writer.COURSE_PATH) as RaceCourse
	if not check_not_null(course.opportunity_set, "the stress course has its opportunities"):
		return
	check_eq(course.opportunity_set.resource_path, Writer.SET_PATH, "the file of the set")
	var expected: Array[SkillOpportunity] = Writer.derive(course)
	var actual: Array[SkillOpportunity] = course.opportunity_set.opportunities
	check_eq(actual.size(), expected.size(), "as many opportunities as the rules give")
	check_eq(actual.size(), 26, "26 opportunities")
	for index: int in mini(actual.size(), expected.size()):
		check_eq(Author.differences(expected[index], actual[index]), PackedStringArray(),
				"opportunity %d equals the rules" % expected[index].id)
	var scheduled: Dictionary[int, bool] = Writer.scheduled_ids(course)
	check_eq(scheduled.size(), 3, "three cars of the train move")
	for opportunity: SkillOpportunity in actual:
		check(not scheduled.has(opportunity.id), "opportunity %d is no moving car" % opportunity.id)
	check(course.opportunity_set.launches.is_empty(), "the stress course has no marked launch")
	check_eq(course.problems(), PackedStringArray(), "the course with its set has no problem")


func test_the_flow_preset_and_race_add_only_the_flow() -> void:
	var flow: BenchPreset = BenchPreset.load_named("stress_flow")
	var phase01: BenchPreset = BenchPreset.load_named("stress_representative")
	if not check_not_null(flow, "the preset stress_flow loads"):
		return
	check(flow.is_stress(), "a stress preset")
	check(flow.flow_effects and flow.audio_cues, "FLOW effects and cues on by default")
	check(not phase01.flow_effects and not phase01.audio_cues and phase01.race_path == "",
			"the Phase 01 preset keeps the race of Phase 01, no FLOW effects, no cues")
	var flow_view: Dictionary = flow.describe()
	var phase01_view: Dictionary = phase01.describe()
	var differing: PackedStringArray = PackedStringArray()
	for key: String in phase01_view:
		if flow_view.get(key) != phase01_view[key]:
			differing.append(key)
	check_eq(differing, PackedStringArray(["name", "race_path", "flow_effects", "audio_cues"]),
			"every count of stress_representative; only the name and the FLOW differ")
	var race: BenchStressRace = BenchStressRace.load_from(flow.race_path)
	if not check_not_null(race, "the FLOW race loads"):
		return
	check_eq(race.problems(), PackedStringArray(), "the FLOW race has no problem")
	check_eq(race.flow.resource_path, "res://resources/flow/flow_config.tres", "shipped tunables")
	check_eq(race.course.resource_path, Writer.COURSE_PATH, "the stress course")
	var ids: PackedStringArray = PackedStringArray()
	for recording: RaceInputScript in race.scripts:
		ids.append(str(recording.script_id))
		check(not recording.hold_from_seconds.is_empty(), "%s holds E" % recording.script_id)
	check_eq(ids, PackedStringArray(["stress_flow_0", "stress_flow_1", "stress_flow_2",
			"stress_flow_3"]), "the four FLOW scripts")
	check_eq(race.slots(), PackedInt32Array([0, 1, 2, 3]), "slots 0 to 3")
	check_null(BenchStressRace.load_default().flow, "the Phase 01 race keeps the FLOW defaults")


func test_the_flow_and_audio_switches_decide_over_the_preset() -> void:
	var given: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray(["--flow-fx=on",
			"--audio=off"])))
	check(given.is_valid(), "known switches: %s" % str(given.problems))
	check(given.flow_fx_given and given.audio_given and given.switches_given, "both given")
	check(given.flow_fx_for(false) and not given.audio_for(true), "the switches decide")
	var plain: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray()))
	check(not plain.flow_fx_given and not plain.audio_given and not plain.switches_given,
			"nothing given")
	check(plain.flow_fx_for(true) and not plain.flow_fx_for(false) and plain.audio_for(true),
			"without the switches the preset decides")
	var wrong: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray(["--audio=loud"])))
	check(not wrong.is_valid(), "a switch takes on or off only")


func test_a_flow_corridor_records_its_effects_cues_and_additions() -> void:
	var corridor: BenchStressCorridor = _make(true, true, false)
	_advance(corridor, 0.0, 0.1)
	var record: Dictionary = corridor.extra_record()
	var effects: Dictionary = record["flow_effects"]
	check_eq(effects["racers"], 4, "FLOW effects on four racers")
	check_eq(effects["nodes"], 40, "nine effects and a root per racer")
	check(bool(effects["constant"]), "made once at their caps")
	var caps: int = 0
	for name_of: String in BenchStressActors.FLOW_EFFECT_NODES:
		caps += 4 * int(effects["effects"][name_of]["cap_per_racer"])
	check_eq(effects["instances"], caps, "every instance of every cap is made")
	var audio: Dictionary = record["audio"]
	check(bool(audio["enabled"]) and int(audio["voice_cap"]) > 0, "the cues with their voices")
	check_eq(audio["configure_problems"], [], "the cue set configures")
	var additions: Dictionary = record["phase02_additions"]
	check_eq(additions["flow_effects"]["nodes"], 40, "the FLOW effects counted as additions")
	check_eq(additions["audio"]["nodes"], 1 + int(audio["voice_cap"]), "the manager and its voices")
	check_eq(additions["hud_feedback"]["nodes"], 0, "no HUD, no feedback nodes")
	check_eq(additions["total"]["nodes"], 41 + int(audio["voice_cap"]), "the sum")
	var off: BenchStressCorridor = _make(false, false, false)
	check_eq(off.extra_record()["flow_effects"]["racers"], 0, "--flow-fx=off builds no effect")
	check(not bool(off.extra_record()["audio"]["enabled"]), "--audio=off builds no cue")


func test_a_flow_race_feeds_the_effects_the_hud_and_the_cues() -> void:
	var corridor: BenchStressCorridor = _make(true, true, true)
	_advance(corridor, 0.0, 12.0)
	var record: Dictionary = corridor.extra_record()
	for slot: String in ["0", "1", "2", "3"]:
		check(int(record["flow"]["per_racer"][slot]["run"]["flow_grants"]) > 0,
				"racer %s earns FLOW by 12 s" % slot)
	var drawn: int = 0
	for name_of: String in BenchStressActors.FLOW_EFFECT_NODES:
		drawn += int(record["flow_effects"]["effects"][name_of]["drawn_max_all_racers"])
	check(drawn > 0, "the effects drew instances")
	check(bool(record["flow_effects"]["constant"]), "still at their caps")
	check(int(record["audio"]["cues_played"]) > 0, "cues played")
	check(bool(record["phase02_additions"]["hud_feedback_fed"]), "the HUD feedback is fed")
	check(int(record["phase02_additions"]["hud_feedback"]["nodes"]) > 0, "feedback nodes counted")
	check_eq(record["simulation"]["hits"], 0, "no hit")


func _make(flow_fx: bool, audio: bool, hud: bool) -> BenchStressCorridor:
	var corridor: BenchStressCorridor = BenchStressCorridor.new()
	corridor.simulation_enabled = true
	corridor.hud_enabled = hud
	corridor.flow_effects_enabled = flow_fx
	corridor.audio_enabled = audio
	scene_tree().root.add_child(corridor)
	_owned.append(corridor)
	corridor.build(BenchPreset.load_named("stress_flow"), PackedStringArray(["racers"]), 1.0, SEED)
	return corridor


func _advance(corridor: BenchStressCorridor, from: float, to: float) -> void:
	var at: float = from
	while at < to - 0.0001:
		at = minf(at + FRAME_SECONDS, to)
		corridor.advance_to(at)
