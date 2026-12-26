extends SceneTree
## Records the four FLOW scripts of the stress corridor (task 02-phase02-performance; docs/
## BENCHMARKING.md section 16.13) and writes them as data:
##   tools/dev/godot --headless -s res://tests/benchmark/record_stress_flow_scripts.gd
## First the check of Phase 01: the four Phase 01 scripts (resources/benchmark/stress_race.tres)
## play the whole race together at 60 and 120 ticks per second on the stress course with its skill
## opportunities and on the same course without them; they must earn no FLOW event and end with
## the same state hash on both, so that the corridor of Phase 01 is the same race as before.
## Then each plan of `PLANS` is one race of the skilled pilot of G2 (tests/flow/skill_run_pilot.gd)
## on the stress course, alone in its slot, from the start lane of that slot, at `RECORD_RATE`
## ticks per second, with the benchmark movement (base speed 18 m/s) and the benchmark FLOW
## tunables (resources/benchmark/stress_flow_config.tres: the shipped values with a chain gap long
## enough for the far dodges of this course; task 02-phase02-performance-fix1-1, REV-02-PERF-3):
## perfect slides and dodges, E held from the first planned dodge through the slides and lane
## changes up to the last dodge of the chain (`PowerstepUse.CHAIN_THROUGH`, charge 1 to 3) and its
## cashout (the mini-turbo), and BOOST first at a full meter (the Overdrive) and then at the boost
## threshold. Its presses are stored with their race time in seconds in
## resources/maps/stress_scripts/<id>.tres. Each script then plays alone at 60 and 120 ticks per
## second, twice, judged by `CleanFinishChecker`; then the four play one race together at both
## rates, twice. Every line counts the FLOW events by racer. Last, the FLOW effects of the race of
## four are drawn as the benchmark draws them (`check_effects`, with
## resources/benchmark/stress_racer_effects.tres) and each must reach what the racers can show at
## once inside the measured interval of a benchmark run. The tool exits non-zero if any finish is
## not clean, the check of Phase 01 fails, a racer of the race of four earns no grant, no boost or
## no mini-turbo, or an effect misses its cap. The files are committed; run the tool again only
## when the course, the tunables or the rules change on purpose.

const Pilot := preload("res://tests/flow/skill_run_pilot.gd")

const COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const MOVEMENT_PATH: String = "res://resources/benchmark/stress_movement_config.tres"
const SIMULATION_PATH: String = "res://resources/movement/simulation_config.tres"
const FLOW_PATH: String = "res://resources/benchmark/stress_flow_config.tres"
const EFFECTS_PATH: String = "res://resources/benchmark/stress_racer_effects.tres"
## The check of the effects: frames drawn per tick (480 per second at 60 ticks per second, near the
## frame rate of the exported build), and the measured interval of a benchmark run (5 s warm-up,
## 20 s measured) in race ticks at 60 per second.
const FRAMES_PER_TICK: int = 8
const WINDOW_TICKS: Vector2i = Vector2i(300, 1500)
const PHASE01_RACE_PATH: String = "res://resources/benchmark/stress_race.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/stress_scripts/"
const RECORD_RATE: int = 120
const RATES: PackedInt32Array = [60, 120]
## The race seed of the benchmark race (resources/benchmark/stress_race.tres).
const RACE_SEED: int = 20261225
## `BOOST_PLAN`: the FLOW at which each spend is pressed (the last one repeats): 100 an Overdrive,
## 0 a boost at the boost threshold. Every racer plays the same plan, so that the four reach each
## state of the effects together.
const BOOST_PLAN: PackedInt32Array = [100, 0]
const PLAN_TEXT: String = (" Skilled pilot of G2: perfect slides and dodges, Powerstep chained"
		+ " through the slides to the last dodge within the chain gap and its cashout, BOOST"
		+ " first at a full meter (Overdrive), then at the boost threshold.")
const PLANS: Array[Dictionary] = [
	{"id": "stress_flow_0", "slot": 0, "text": "Slot 0, start in lane 2." + PLAN_TEXT},
	{"id": "stress_flow_1", "slot": 1, "text": "Slot 1, start in lane 0." + PLAN_TEXT},
	{"id": "stress_flow_2", "slot": 2, "text": "Slot 2, start in lane 3." + PLAN_TEXT},
	{"id": "stress_flow_3", "slot": 3, "text": "Slot 3, start in lane 1." + PLAN_TEXT},
]
## The multimeshes of the FLOW effects of one racer, in the order of the benchmark record.
const EFFECT_NAMES: PackedStringArray = [
	"SparksTier1", "SparksTier2", "SparksTier3", "PipsTier1", "PipsTier2", "PipsTier3",
	"PipsUnlit", "Trail", "Accent",
]
## The FLOW events counted per racer, by the key of the benchmark record (BenchStressActors).
const COUNTED: Dictionary = {
	"flow_grants": RaceEvents.FLOW_GRANTED, "perfect_actions": RaceEvents.PERFECT_ACTION,
	"powerstep_qualified": RaceEvents.POWERSTEP_QUALIFIED,
	"mini_turbos": RaceEvents.POWERSTEP_CASHOUT, "boosts": RaceEvents.BOOST_STARTED,
	"overdrives": RaceEvents.OVERDRIVE_STARTED,
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCRIPT_FOLDER))
	var failed: int = check_phase01()
	var recordings: Array[RaceInputScript] = []
	for plan: Dictionary in PLANS:
		var recording: RaceInputScript = record(plan)
		var path: String = SCRIPT_FOLDER + str(plan["id"]) + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		var good: bool = saved == OK and recording.problems().is_empty()
		var line: String = ("RECORDED %s slot=%d home=%d boost_plan=%s entries=%d holds=%d"
				+ " saved=%s") % [plan["id"], recording.slot, start_lane(recording.slot),
				BOOST_PLAN, recording.entry_count(), recording.hold_from_seconds.size(),
				error_string(saved)]
		for rate: int in RATES:
			var first: Dictionary = play([recording], rate)
			var second: Dictionary = play([recording], rate)
			var checker: CleanFinishChecker = first["checkers"][recording.slot]
			var verdict: PackedStringArray = checker.verdict(second["checkers"][recording.slot], 0)
			var summary: Dictionary = checker.summary()
			var said: String = "clean" if verdict.is_empty() else str(verdict)
			line += " | %d/s finish_tick=%d hits=%d falls=%d flow=%s verdict=%s" % [rate,
					summary["finish_tick"], summary["hits"], summary["falls"],
					first["counts"][recording.slot], said]
			good = good and verdict.is_empty()
		print(line)
		failed += 0 if good else 1
		recordings.append(recording)
	for rate: int in RATES:
		var first: Dictionary = play(recordings, rate)
		var second: Dictionary = play(recordings, rate)
		var line: String = "TOGETHER %d/s" % rate
		for recording: RaceInputScript in recordings:
			var checker: CleanFinishChecker = first["checkers"][recording.slot]
			var verdict: PackedStringArray = checker.verdict(second["checkers"][recording.slot], 0)
			var summary: Dictionary = checker.summary()
			var counts: Dictionary = first["counts"][recording.slot]
			line += " | slot %d finish_tick=%d hits=%d falls=%d flow=%s verdict=%s" % [
					recording.slot, summary["finish_tick"], summary["hits"], summary["falls"],
					counts, "clean" if verdict.is_empty() else str(verdict)]
			failed += 0 if verdict.is_empty() else 1
			var spends: int = int(counts["boosts"]) + int(counts["overdrives"])
			if int(counts["flow_grants"]) <= 0 or int(counts["mini_turbos"]) <= 0 or spends <= 0:
				printerr("RECORD_FAIL slot %d at %d/s lacks a grant, a mini-turbo or a boost or"
						% [recording.slot, rate] + " an Overdrive: %s" % counts)
				failed += 1
		var same: bool = first["end_hash"] == second["end_hash"]
		failed += 0 if same else 1
		print(line + " end_hash=%s repeat_end_hash=%s ticks=%d" % [first["end_hash"],
				second["end_hash"], first["ticks"]])
	failed += check_effects(recordings)
	print("RECORD_SUMMARY scripts=%d failed=%d" % [PLANS.size(), failed])
	quit(1 if failed > 0 else 0)


## The FLOW effects of the race of four at 60 ticks per second, drawn as the benchmark draws them
## (`BenchStressActors._show_flow_effects`, `RacerEffects._draw_model`) with `FRAMES_PER_TICK`
## frames per tick: per multimesh the largest sum over the racers in one frame inside
## `WINDOW_TICKS` and over the race, against what the racers can show at once
## (`BenchStressActors.drawable_per_racer`). Prints when each racer first reaches each charge and
## starts a boost or an Overdrive. Returns the number of effects that miss their cap in the window.
func check_effects(recordings: Array[RaceInputScript]) -> int:
	var config: RacerEffectsConfig = load(EFFECTS_PATH) as RacerEffectsConfig
	var slots: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in recordings:
		slots.append(recording.slot)
	slots.sort()
	var race_setup: RaceSetup = make_setup(60, slots, load(COURSE_PATH) as RaceCourse,
			load(FLOW_PATH) as FlowConfig)
	var simulation: RaceSimulation = RaceSimulation.new()
	simulation.setup(race_setup)
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
	var models: Array[RacerEffectsModel] = []
	var timeline: Dictionary = {}
	for slot: int in slots:
		var model: RacerEffectsModel = RacerEffectsModel.new()
		model.configure(config, RACE_SEED + slot, Color.WHITE)
		models.append(model)
		timeline[slot] = {"charge": [-1, -1, -1], "boost": [], "overdrive": []}
	var caps: Dictionary = {"Trail": config.trail_cap, "Accent": config.accent_cap}
	var drawable: PackedInt32Array = PackedInt32Array()
	for name_of: String in EFFECT_NAMES:
		var made: int = config.spark_cap if name_of.begins_with("Sparks") else int(caps.get(name_of,
				RacerEffectsConfig.PIP_COUNT))
		drawable.append(slots.size() * BenchStressActors.drawable_per_racer(name_of, made))
	var window_max: PackedInt32Array = PackedInt32Array()
	var race_max: PackedInt32Array = PackedInt32Array()
	var at_cap: PackedInt32Array = PackedInt32Array()
	for array: PackedInt32Array in [window_max, race_max, at_cap]:
		array.resize(EFFECT_NAMES.size())
	var previous: RaceState = RaceState.new()
	var current: RaceState = RaceState.new()
	simulation.copy_state_to(current)
	var inputs: Array[InputFrame] = []
	var tick_seconds: float = race_setup.config.tick_seconds()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	while not ended and simulation.get_tick() < last_tick:
		for player: InputScriptPlayer in players:
			player.write_frame(simulation.get_tick(), inputs)
		previous.copy_from(current)
		for event: RaceEvent in simulation.step(inputs):
			ended = ended or event.type == RaceEvents.RACE_ENDED
			if timeline.has(event.actor_slot) and event.type == RaceEvents.BOOST_STARTED:
				timeline[event.actor_slot]["boost"].append(simulation.get_tick())
			if timeline.has(event.actor_slot) and event.type == RaceEvents.OVERDRIVE_STARTED:
				timeline[event.actor_slot]["overdrive"].append(simulation.get_tick())
		simulation.copy_state_to(current)
		var in_window: bool = previous.tick >= WINDOW_TICKS.x and previous.tick < WINDOW_TICKS.y
		for frame: int in FRAMES_PER_TICK:
			var fraction: float = float(frame) / float(FRAMES_PER_TICK)
			var drawn: float = ((float(previous.tick - previous.start_tick) + fraction)
					* tick_seconds)
			var sums: PackedInt32Array = PackedInt32Array()
			sums.resize(EFFECT_NAMES.size())
			for index: int in slots.size():
				var now: RacerState = current.racer_of_slot(slots[index])
				models[index].advance(drawn, Transform3D.IDENTITY, now.motion, now.flow)
				add_drawn(models[index], sums)
			for effect: int in sums.size():
				race_max[effect] = maxi(race_max[effect], sums[effect])
				if in_window:
					window_max[effect] = maxi(window_max[effect], sums[effect])
					at_cap[effect] += 1 if sums[effect] >= drawable[effect] else 0
		for slot: int in slots:
			var charge: int = current.racer_of_slot(slot).flow.powerstep.charge
			var firsts: Array = timeline[slot]["charge"]
			if charge >= 1 and int(firsts[charge - 1]) < 0:
				firsts[charge - 1] = current.tick
	var missed: int = 0
	for effect: int in EFFECT_NAMES.size():
		var good: bool = window_max[effect] >= drawable[effect]
		missed += 0 if good else 1
		print(("EFFECTS_CHECK effect=%s drawable_all_racers=%d max_in_window=%d"
				+ " frames_at_cap_in_window=%d max_in_race=%d verdict=%s") % [EFFECT_NAMES[effect],
				drawable[effect], window_max[effect], at_cap[effect], race_max[effect],
				"at_cap" if good else "BELOW_CAP"])
	for slot: int in slots:
		print("EFFECTS_TIMELINE slot=%d first_tick_at_charge_1_2_3=%s boost_ticks=%s"
				% [slot, timeline[slot]["charge"], timeline[slot]["boost"]]
				+ " overdrive_ticks=%s" % [timeline[slot]["overdrive"]])
	print(("EFFECTS_CHECK_SUMMARY frames_per_tick=%d window_ticks=%d..%d effects=%d at_cap=%d"
			+ " config=%s flow=%s") % [FRAMES_PER_TICK, WINDOW_TICKS.x, WINDOW_TICKS.y,
			EFFECT_NAMES.size(), EFFECT_NAMES.size() - missed, EFFECTS_PATH, FLOW_PATH])
	return missed


## Adds what one racer shows in this frame to `sums` (the order of `EFFECT_NAMES`), counted as
## `RacerEffects._draw_model` and `_draw_pips` fill the multimeshes.
static func add_drawn(model: RacerEffectsModel, sums: PackedInt32Array) -> void:
	if model.has_live(RacerEffectsModel.EFFECT_SPARKS):
		for index: int in model.get_spark_capacity():
			if model.spark_fade(index) > 0.0:
				sums[clampi(model.spark_tier(index), 1, RacerEffectsConfig.TIER_COUNT) - 1] += 1
	if model.are_pips_shown():
		var lit: int = model.get_lit_pips()
		sums[3 + clampi(lit, 1, RacerEffectsConfig.TIER_COUNT) - 1] += lit
		sums[6] += RacerEffectsConfig.PIP_COUNT - lit
	if model.has_live(RacerEffectsModel.EFFECT_TRAIL):
		for index: int in model.get_trail_capacity():
			sums[7] += 1 if model.trail_fade(index) > 0.0 else 0
	if model.has_live(RacerEffectsModel.EFFECT_ACCENT):
		for index: int in model.get_accent_capacity():
			sums[8] += 1 if model.accent_fade(index) > 0.0 else 0


## The Phase 01 race on the course with and without its opportunities: no FLOW event, the same
## end hash. Returns the number of failed checks.
func check_phase01() -> int:
	var race: BenchStressRace = load(PHASE01_RACE_PATH) as BenchStressRace
	var failed: int = 0
	var bare: RaceCourse = race.course.duplicate()
	bare.opportunity_set = null
	for rate: int in RATES:
		var with_set: Dictionary = play(race.scripts, rate, race.course, null, true)
		var without: Dictionary = play(race.scripts, rate, bare, null, true)
		var events: int = 0
		for slot: int in with_set["counts"]:
			for key: String in COUNTED:
				events += int(with_set["counts"][slot][key])
		var finishes: Array = []
		var hits: int = 0
		var same_finish: bool = true
		for slot: int in with_set["checkers"]:
			var summary: Dictionary = (with_set["checkers"][slot] as CleanFinishChecker).summary()
			var other: Dictionary = (without["checkers"][slot] as CleanFinishChecker).summary()
			hits += int(summary["hits"]) + int(summary["falls"])
			finishes.append(summary["finish_tick"])
			same_finish = same_finish and summary["finish_tick"] == other["finish_tick"]
		var same_motion: bool = with_set["motion"] == without["motion"]
		var first_hash_tick: int = -1
		var hashes: PackedInt64Array = with_set["hashes"]
		var other_hashes: PackedInt64Array = without["hashes"]
		for index: int in mini(hashes.size(), other_hashes.size()):
			if hashes[index] != other_hashes[index]:
				first_hash_tick = index + 1
				break
		var good: bool = events == 0 and hits == 0 and same_motion and same_finish
		print(("PHASE01_CHECK %d/s opportunities=%d flow_events=%d hits_and_falls=%d"
				+ " finish_ticks=%s same_finish=%s same_motion_every_tick=%s motion_values=%d")
				% [rate, race.course.opportunity_set.opportunities.size(), events, hits, finishes,
				same_finish, same_motion, (with_set["motion"] as PackedFloat64Array).size()]
				+ (" end_hash=%s end_hash_without_opportunities=%s first_tick_with_another_hash=%d"
				+ " ticks=%d verdict=%s") % [with_set["end_hash"], without["end_hash"],
				first_hash_tick, with_set["ticks"], "same movement" if good else "DIFFERS"])
		failed += 0 if good else 1
	return failed


static func start_lane(slot: int) -> int:
	return (load(COURSE_PATH) as RaceCourse).start_lanes[slot]


## The set-up of one race on the stress course at one tick rate for the given slots.
func make_setup(rate: int, slots: PackedInt32Array, course: RaceCourse,
		flow: FlowConfig) -> RaceSetup:
	var simulation: SimulationConfig = (load(SIMULATION_PATH) as SimulationConfig).duplicate()
	simulation.ticks_per_second = rate
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = 1
	race_setup.race_id = 1
	race_setup.race_seed = RACE_SEED
	race_setup.config = simulation
	race_setup.movement = load(MOVEMENT_PATH) as MovementConfig
	race_setup.course = course
	race_setup.racer_slots = slots
	race_setup.flow = flow
	return race_setup


## One race of the skilled pilot alone in its slot, from the start lane of the slot; its presses
## and its holds of E as a recorded script (as tests/flow/skill_comparison_kit.gd `record`).
func record(plan: Dictionary) -> RaceInputScript:
	var slot: int = plan["slot"]
	var flow: FlowConfig = load(FLOW_PATH) as FlowConfig
	var race_setup: RaceSetup = make_setup(RECORD_RATE, PackedInt32Array([slot]),
			load(COURSE_PATH) as RaceCourse, flow)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		push_error("the stress course cannot be set up: %s" % [simulation.get_setup_problems()])
		return RaceInputScript.new()
	var pilot: Pilot = Pilot.new(Pilot.Kind.SKILLED, race_setup.course, simulation.get_params(),
			race_setup.config, flow, Pilot.PowerstepUse.CHAIN_THROUGH,
			race_setup.course.start_lanes[slot])
	pilot.boost_plan = BOOST_PLAN
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = StringName(str(plan["id"]))
	recording.description = plan["text"]
	recording.course_id = race_setup.course.course_id
	recording.slot = slot
	recording.race_seed = RACE_SEED
	recording.recorded_speed_mps = race_setup.movement.base_speed_mps
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(slot + 1)
	simulation.copy_state_to(view)
	var held_before: int = 0
	var seconds: float = 0.0
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		var racer: RacerState = view.racer_of_slot(slot)
		var bits: int = 0
		var held: int = 0
		if tick >= view.start_tick and not racer.finished:
			bits = pilot.decide(tick, tick - view.start_tick, racer)
			held = pilot.held_bits()
		seconds = float(tick - view.start_tick) / float(RECORD_RATE)
		var frame_pressed: int = bits
		if held != held_before:
			if held_before != 0:
				recording.hold_until_seconds.append(seconds)
			if held != 0:
				recording.hold_from_seconds.append(seconds)
				recording.hold_bits.append(held)
				frame_pressed |= held
		if bits != 0:
			recording.times_seconds.append(seconds)
			recording.pressed.append(bits)
		inputs[slot] = InputFrame.create(tick, frame_pressed, held)
		simulation.step(inputs)
		simulation.copy_state_to(view)
		held_before = held
	if held_before != 0:
		recording.hold_until_seconds.append(seconds + 1.0 / float(RECORD_RATE))
	return recording


## One race of the given scripts together at one rate, with a checker on each racer, on `course`
## (the stress course by default) with `flow` (the shipped tunables by default). Returns the
## checkers and the FLOW counts by slot, `end_hash` (the state hash after the last tick) and
## `ticks`.
func play(recordings: Array[RaceInputScript], rate: int, course: RaceCourse = null,
		flow: FlowConfig = load(FLOW_PATH) as FlowConfig, trace: bool = false) -> Dictionary:
	var motion: PackedFloat64Array = PackedFloat64Array()
	var hashes: PackedInt64Array = PackedInt64Array()
	var view: RaceState = RaceState.new()
	var slots: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in recordings:
		slots.append(recording.slot)
	slots.sort()
	var race_setup: RaceSetup = make_setup(rate, slots,
			course if course != null else load(COURSE_PATH) as RaceCourse, flow)
	var simulation: RaceSimulation = RaceSimulation.new()
	simulation.setup(race_setup)
	var players: Array[InputScriptPlayer] = []
	var checkers: Dictionary = {}
	var counts: Dictionary = {}
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
		checkers[recording.slot] = CleanFinishChecker.new(race_setup, recording.slot)
		var zero: Dictionary = {}
		for key: String in COUNTED:
			zero[key] = 0
		counts[recording.slot] = zero
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	var ticks: int = 0
	while not ended and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		ticks += 1
		for slot: int in checkers:
			(checkers[slot] as CleanFinishChecker).observe(simulation, events)
		for event: RaceEvent in events:
			ended = ended or event.type == RaceEvents.RACE_ENDED
			for key: String in COUNTED:
				if event.type == COUNTED[key] and counts.has(event.actor_slot):
					counts[event.actor_slot][key] = int(counts[event.actor_slot][key]) + 1
		if trace:
			# The movement of every racer after the tick, and the hash of the whole state.
			simulation.copy_state_to(view)
			for racer: RacerState in view.racers:
				var moved: MotionState = racer.motion
				motion.append_array([moved.s, moved.lateral, moved.height, moved.forward_speed,
						float(moved.lane_from), float(moved.lane_to), float(moved.mode)])
			hashes.append(simulation.state_hash())
	return {"checkers": checkers, "counts": counts,
			"end_hash": SimHash.to_hex(simulation.state_hash()), "ticks": ticks,
			"motion": motion, "hashes": hashes}
