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
## ticks per second, with the benchmark movement (base speed 18 m/s) and the shipped FLOW
## tunables (resources/flow/flow_config.tres): perfect slides and dodges, E held for a Powerstep on
## each planned dodge with the chain and its cashout (the mini-turbo), and BOOST at the boost
## threshold or saved for the Overdrive. Its presses are stored with their race time in seconds
## in resources/maps/stress_scripts/<id>.tres. Each script then plays alone at 60 and 120 ticks per
## second, twice, judged by `CleanFinishChecker`; then the four play one race together at both
## rates, twice. Every line counts the FLOW events by racer. The tool exits non-zero if any finish
## is not clean, the check of Phase 01 fails, or a racer of the race of four earns no grant, no
## boost or no mini-turbo. The files are committed; run the tool again only when the course, the
## tunables or the rules change on purpose.

const Pilot := preload("res://tests/flow/skill_run_pilot.gd")

const COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const MOVEMENT_PATH: String = "res://resources/benchmark/stress_movement_config.tres"
const SIMULATION_PATH: String = "res://resources/movement/simulation_config.tres"
const FLOW_PATH: String = "res://resources/flow/flow_config.tres"
const PHASE01_RACE_PATH: String = "res://resources/benchmark/stress_race.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/stress_scripts/"
const RECORD_RATE: int = 120
const RATES: PackedInt32Array = [60, 120]
## The race seed of the benchmark race (resources/benchmark/stress_race.tres).
const RACE_SEED: int = 20261225
## `boost_at`: 0 boosts at the boost threshold; 100 saves the meter for the Overdrive.
const PLANS: Array[Dictionary] = [
	{"id": "stress_flow_0", "slot": 0, "boost_at": 0,
		"text": "Slot 0, start in lane 2. Skilled pilot of G2: perfect slides and dodges, Powerstep"
		+ " with the chain and its cashout, BOOST at the boost threshold."},
	{"id": "stress_flow_1", "slot": 1, "boost_at": 100,
		"text": "Slot 1, start in lane 0. Skilled pilot of G2: perfect slides and dodges, Powerstep"
		+ " with the chain and its cashout, the meter saved for the Overdrive."},
	{"id": "stress_flow_2", "slot": 2, "boost_at": 0,
		"text": "Slot 2, start in lane 3. Skilled pilot of G2: perfect slides and dodges, Powerstep"
		+ " with the chain and its cashout, BOOST at the boost threshold."},
	{"id": "stress_flow_3", "slot": 3, "boost_at": 100,
		"text": "Slot 3, start in lane 1. Skilled pilot of G2: perfect slides and dodges, Powerstep"
		+ " with the chain and its cashout, the meter saved for the Overdrive."},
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
		var line: String = ("RECORDED %s slot=%d home=%d boost_at=%d entries=%d holds=%d"
				+ " saved=%s") % [plan["id"], recording.slot, start_lane(recording.slot),
				plan["boost_at"], recording.entry_count(), recording.hold_from_seconds.size(),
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
	print("RECORD_SUMMARY scripts=%d failed=%d" % [PLANS.size(), failed])
	quit(1 if failed > 0 else 0)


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
			race_setup.config, flow, Pilot.PowerstepUse.CHAIN, race_setup.course.start_lanes[slot])
	pilot.boost_at_flow = plan["boost_at"]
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
