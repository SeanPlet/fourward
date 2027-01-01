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
const SHIPPED_FLOW_PATH: String = "res://resources/flow/flow_config.tres"
const BENCH_FLOW_PATH: String = "res://resources/benchmark/stress_flow_config.tres"
const BENCH_EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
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
	check_eq(race.flow.resource_path, BENCH_FLOW_PATH, "the benchmark FLOW tunables")
	check_eq(race.effects_config().resource_path, BENCH_EFFECTS_PATH, "the benchmark effects")
	check_eq(race.course.resource_path, Writer.COURSE_PATH, "the stress course")
	var ids: PackedStringArray = PackedStringArray()
	for recording: RaceInputScript in race.scripts:
		ids.append(str(recording.script_id))
		check(not recording.hold_from_seconds.is_empty(), "%s holds E" % recording.script_id)
	check_eq(ids, PackedStringArray(["stress_flow_0", "stress_flow_1", "stress_flow_2",
			"stress_flow_3"]), "the four FLOW scripts")
	check_eq(race.slots(), PackedInt32Array([0, 1, 2, 3]), "slots 0 to 3")
	# KI-064 (task 03-phase03-performance): the Phase 01 race takes the FLOW data file, which equals
	# the defaults of FlowConfig value for value (tests/data/test_flow_defaults.gd).
	var phase01_race: BenchStressRace = BenchStressRace.load_default()
	check_eq(phase01_race.flow.resource_path if phase01_race.flow != null else "",
			"res://resources/flow/flow_config.tres", "the Phase 01 race takes the FLOW data file")
	check_eq(LatencyCost.FLOW_CONFIG_PATH, "res://resources/flow/flow_config.tres",
			"the cost mode of the latency instrument takes the FLOW data file")
	check_null(phase01_race.effects, "the Phase 01 race keeps its effects")


## The benchmark tunables of the FLOW race (task 02-phase02-performance-fix1-1, REV-02-PERF-3) are
## the shipped files with only the values that let the effects of the corridor reach their caps:
## the chain gap of the FLOW tunables, the spark and trail clocks of the effects (the caps stay).
func test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks() -> void:
	var shipped_flow: FlowConfig = load(SHIPPED_FLOW_PATH) as FlowConfig
	var bench_flow: FlowConfig = load(BENCH_FLOW_PATH) as FlowConfig
	if not check_not_null(bench_flow, "the benchmark FLOW tunables load"):
		return
	check_eq(_differing(shipped_flow, bench_flow), PackedStringArray([
			"powerstep_chain_gap_seconds"]), "only the chain gap differs")
	check_eq(bench_flow.problems(), PackedStringArray(), "the benchmark FLOW tunables are valid")
	var shipped_effects: RacerEffectsConfig = RacerEffectsConfig.load_default()
	var bench_effects: RacerEffectsConfig = load(BENCH_EFFECTS_PATH) as RacerEffectsConfig
	if not check_not_null(bench_effects, "the benchmark effects load"):
		return
	check_eq(_differing(shipped_effects, bench_effects), PackedStringArray(["spark_rate_hz",
			"spark_idle_rate_hz", "trail_interval_seconds"]), "only the clocks differ, no cap")
	check_eq(bench_effects.problems(), PackedStringArray(), "the benchmark effects are valid")
	# Every pool can fill: sparks born per life at least the cap, trail and accent segments too.
	check(bench_effects.spark_idle_rate_hz * bench_effects.spark_seconds
			>= float(bench_effects.spark_cap), "the sparks can fill their cap without a skid")
	check(bench_effects.trail_seconds / bench_effects.trail_interval_seconds
			>= float(bench_effects.accent_cap), "the accent can fill its cap")
	check(2.0 * bench_effects.trail_seconds / bench_effects.trail_interval_seconds
			>= float(bench_effects.trail_cap), "the trail (two streaks a segment) can fill its cap")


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
	# Task 02-phase02-performance-fix1-2: the diagnostic `--phase02-off`, outside the switches.
	var parts: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray([
			"--phase02-off=markers,sparks"])))
	check(parts.is_valid(), "known parts: %s" % str(parts.problems))
	check(parts.phase02_off_given and not parts.switches_given, "given, and no switch")
	check_eq(parts.phase02_off, PackedStringArray(["sparks", "markers"]),
			"in the order of the parts")
	check(not plain.phase02_off_given and plain.phase02_off.is_empty(), "nothing hidden by default")
	var unknown: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray([
			"--phase02-off=sparks,smoke,sparks"])))
	check_eq(unknown.problems, PackedStringArray(["--phase02-off: sparks twice",
			"--phase02-off: unknown part \"smoke\" (known: %s)"
			% ",".join(BenchArgs.PHASE02_PARTS)]),
			"a part twice and an unknown part are refused")
	# The same task: `--part-costs` and `--phase02-toggle`, outside the switches as well.
	var timed: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray([
			"--part-costs", "--phase02-toggle=markers,trail"])))
	check(timed.is_valid() and timed.part_costs and not timed.switches_given,
			"both diagnostics known: %s" % str(timed.problems))
	check_eq(timed.phase02_toggle, PackedStringArray(["trail", "markers"]), "toggled, in order")
	check(not plain.part_costs and not plain.phase02_toggle_given, "neither by default")
	var bad: BenchArgs = BenchArgs.new(UserArgs.new(PackedStringArray(["--part-costs=yes",
			"--phase02-off=trail", "--phase02-toggle=trail,camera_feedback"])))
	check_eq(bad.problems, PackedStringArray(["--part-costs takes no value",
			"--phase02-toggle: trail is hidden by --phase02-off",
			"--phase02-toggle: unknown part \"camera_feedback\" (known: %s)"
			% ",".join(BenchArgs.PHASE02_TOGGLE_PARTS)]),
			"a value, a hidden part and the camera are refused")


func test_a_flow_corridor_records_its_effects_cues_and_additions() -> void:
	var corridor: BenchStressCorridor = _make(true, true, false)
	_advance(corridor, 0.0, 0.1)
	var record: Dictionary = corridor.extra_record()
	var effects: Dictionary = record["flow_effects"]
	check_eq(effects["racers"], 4, "FLOW effects on four racers")
	# Task 03-phase03-performance (KI-071): the layout MERGED of the race screen, three multimeshes
	# and a root per racer.
	check_eq(effects["layout"], "MERGED", "the layout of the race screen")
	check_eq(effects["nodes"], 16, "three multimeshes and a root per racer")
	check(bool(effects["constant"]), "made once at their caps")
	var parts: Dictionary = effects["effects"]
	var made: int = 4 * (int(parts["SparksTier1"]["cap_per_racer"])
			+ int(parts["GrindSparks"]["cap_per_racer"]) + 3
			+ int(parts["Trail"]["cap_per_racer"]) + int(parts["Accent"]["cap_per_racer"]))
	check_eq(effects["instances"], made, "one spark pool, the grind sparks, pips, trail and bands")
	check_eq(effects["config"], BENCH_EFFECTS_PATH, "the effects of the FLOW race are recorded")
	var drawable: PackedInt32Array = PackedInt32Array()
	for name_of: String in BenchStressActors.EFFECT_PARTS:
		drawable.append(int(parts[name_of]["drawable_all_racers"]))
	# Per racer: sparks 24 of each tier, lit pips 1, 2 and 3 of tiers 1 to 3, 3 unlit, trail and
	# accent 20 (RacerEffects._draw_pips lights as many pips as the charge), grind sparks 16.
	check_eq(drawable, PackedInt32Array([96, 96, 96, 4, 8, 12, 12, 80, 80, 64]),
			"what the four racers can show at once, by part")
	var audio: Dictionary = record["audio"]
	check(bool(audio["enabled"]) and int(audio["voice_cap"]) > 0, "the cues with their voices")
	check_eq(audio["configure_problems"], [], "the cue set configures")
	var additions: Dictionary = record["phase02_additions"]
	check_eq(additions["flow_effects"]["nodes"], 16, "the FLOW effects counted as additions")
	check_eq(additions["audio"]["nodes"], 1 + int(audio["voice_cap"]), "the manager and its voices")
	check_eq(additions["hud_feedback"]["nodes"], 0, "no HUD, no feedback nodes")
	check_eq(additions["total"]["nodes"], 17 + int(audio["voice_cap"]), "the sum")
	check(not record.has("phase02_off"), "without --phase02-off the record has no such part")
	# Task 03-phase03-performance (section 16.15): on a course without rails or branches, what
	# Phase 03 adds is the draft indicator of the HUD (none without a HUD) and the grind sparks
	# made in the "Sparks" multimesh of each racer; there is no check of the traversal items.
	var phase03: Dictionary = record["phase03_additions"]
	check_eq(phase03["grind_spark_instances"], 4 * int(parts["GrindSparks"]["cap_per_racer"]),
			"the grind sparks made for four racers")
	check_eq([phase03["hud_draft_indicator"]["nodes"], phase03["total"]["nodes"]], [0, 0],
			"no HUD: no draft indicator, nothing else")
	check(not phase03.has("route_pieces") and not record.has("phase03_check"),
			"no traversal item and no check of them")
	check_eq(audio["voices_max_without_phase03_cues"], audio["voices_max"],
			"no cue of Phase 03 on this course")
	# Task 02-phase02-performance-fix1-2: the diagnostic hides drawing only, on the built corridor
	# (in the layout MERGED the trail and the accent share "Streaks").
	var actors: BenchStressActors = corridor.stress_actors
	actors.phase02_off = PackedStringArray(["sparks", "trail", "camera_feedback"])
	actors.apply_phase02_off()
	var hidden: Dictionary = actors.phase02_off_record()
	check_eq((hidden["nodes_hidden"] as Array).size(), 8, "the sparks and the streaks, 4 racers")
	check(not bool(hidden["camera_feedback"]), "the camera follows without the feedback")
	var first: RacerEffects = actors.flow_effects[0]
	check(not (first.get_node("Streaks") as Node3D).visible, "the trail is not drawn")
	check((first.get_node("Pips") as Node3D).visible, "a part not named stays drawn")
	_advance(corridor, 0.1, 0.2)
	check(bool(corridor.extra_record()["flow_effects"]["constant"]), "still made at their caps")
	# `--phase02-toggle` hides the named parts in every second block of measured frames.
	actors.phase02_toggle = PackedStringArray(["pips"])
	actors.collect_phase02_toggle()
	check_eq(actors.phase02_toggle_record()["nodes"].size(), 4, "the pips of four racers")
	actors.toggle_at(BenchStressActors.TOGGLE_BLOCK_FRAMES)
	check(actors.is_toggled_hidden() and not (first.get_node("Pips") as Node3D).visible,
			"hidden in an odd block")
	actors.toggle_at(2 * BenchStressActors.TOGGLE_BLOCK_FRAMES)
	check((first.get_node("Pips") as Node3D).visible, "drawn again in an even block")
	# `--part-costs` times the parts of each measured frame.
	actors.part_costs = true
	actors.reserve_part_costs(0.05)
	actors.begin_measure()
	_advance(corridor, 0.2, 0.25)
	actors.end_measure()
	var costs: Dictionary = actors.part_costs_record()
	check_eq(costs["frames"], 3, "three measured frames")
	check_eq(costs["frames_with_interval"], 2, "the last frame has no next start")
	check_eq((costs["parts"] as Dictionary).keys(), Array(BenchStressActors.PART_NAMES),
			"every part, in order")
	check(float(costs["parts"]["flow_effects"]["mean_usec"]) > 0.0, "the effects took time")
	check(float(costs["rest_of_frame"]["mean_usec"]) >= 0.0, "the parts fit in their frames")
	check(not corridor.extra_record().has("part_costs"), "no such record unless asked for")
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


## The stored script variables whose values differ between two resources of one class.
static func _differing(first: Resource, second: Resource) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for property: Dictionary in first.get_property_list():
		var usage: int = int(property["usage"])
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE == 0 or usage & PROPERTY_USAGE_STORAGE == 0:
			continue
		var key: String = property["name"]
		if first.get(key) != second.get(key):
			found.append(key)
	return found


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
