extends SceneTree
## Records the four input scripts of the stress corridor and writes them as data
## (docs/BENCHMARKING.md section 16):
##   tools/dev/godot --headless -s res://tests/benchmark/record_stress_scripts.gd
## Each plan of `PLANS` is one race of the recording pilot of the race suites
## (tests/race/recording_pilot.gd) on the stress course, alone in its slot, at `RECORD_RATE`
## ticks per second and with the benchmark tunables (base speed 18 m/s, the speed cap). The pilot
## is the lane-keeping one (tests/benchmark/lane_keeping_pilot.gd): it keeps its racer out of the
## lanes of the racers recorded before it, so that four racers at one speed are not drawn in one
## place. Its presses are stored with their race time in seconds in
## resources/maps/stress_scripts/<id>.tres. Each script is then played alone at every rate of
## `RATES`, twice, and judged by `CleanFinishChecker`; then the four play one race together at
## every rate, twice, and each racer is judged again; the ticks in which two racers share a lane
## are counted (`shared_lane_ticks`) and the lanes at the tick of the captures are printed. The
## tool prints one line per check and exits non-zero if any finish is not clean. The files are
## committed; run the tool again only when the course, the tunables or the rules of the movement
## change on purpose.

const Pilot := preload("res://tests/benchmark/lane_keeping_pilot.gd")
## The tick of the captures of the benchmark at 60 ticks per second (scenario time 6.0 s).
const CAPTURE_TICK_60: int = 360

const COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const MOVEMENT_PATH: String = "res://resources/benchmark/stress_movement_config.tres"
const SIMULATION_PATH: String = "res://resources/movement/simulation_config.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/stress_scripts/"
const RECORD_RATE: int = 120
const RATES: PackedInt32Array = [60, 120]
const FIRST_RACE_SEED: int = 20261225
const PLANS: Array[Dictionary] = [
	{"id": "stress_0", "slot": 0, "dodge": 0.3, "wander": 0.2, "hop": 0.0,
		"text": "Slot 0, start in lane 2. Dodges and wanders a little."},
	{"id": "stress_1", "slot": 1, "dodge": 0.5, "wander": 0.1, "hop": 0.1,
		"text": "Slot 1, start in lane 0. Dodges often; a few jumps and slides for no reason."},
	{"id": "stress_2", "slot": 2, "dodge": 0.2, "wander": 0.3, "hop": 0.0,
		"text": "Slot 2, start in lane 3. Wanders on free stretches."},
	{"id": "stress_3", "slot": 3, "dodge": 0.4, "wander": 0.2, "hop": 0.1,
		"text": "Slot 3, start in lane 1. A mix of every answer."},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCRIPT_FOLDER))
	var failed: int = 0
	var recordings: Array[RaceInputScript] = []
	var held: PackedInt32Array = PackedInt32Array()
	for index: int in PLANS.size():
		var plan: Dictionary = PLANS[index]
		var own_lanes: PackedInt32Array = PackedInt32Array()
		var recording: RaceInputScript = record(plan, FIRST_RACE_SEED + index, held, own_lanes)
		if held.size() < own_lanes.size():
			held.resize(own_lanes.size())
		for at: int in own_lanes.size():
			held[at] = held[at] | own_lanes[at]
		var path: String = SCRIPT_FOLDER + str(plan["id"]) + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		var good: bool = saved == OK and recording.problems().is_empty()
		var line: String = "RECORDED %s slot=%d entries=%d saved=%s" % [plan["id"],
				recording.slot, recording.entry_count(), error_string(saved)]
		for rate: int in RATES:
			var first: Dictionary = play([recording], rate)
			var second: Dictionary = play([recording], rate)
			var verdict: PackedStringArray = (first[recording.slot] as CleanFinishChecker).verdict(
					second[recording.slot] as CleanFinishChecker, 0)
			var summary: Dictionary = (first[recording.slot] as CleanFinishChecker).summary()
			line += " | %d/s finish_tick=%d hits=%d falls=%d verdict=%s" % [rate,
					summary["finish_tick"], summary["hits"], summary["falls"],
					"clean" if verdict.is_empty() else str(verdict)]
			good = good and verdict.is_empty()
		print(line)
		failed += 0 if good else 1
		recordings.append(recording)
	for rate: int in RATES:
		var first: Dictionary = play(recordings, rate)
		var second: Dictionary = play(recordings, rate)
		var line: String = "TOGETHER %d/s" % rate
		for recording: RaceInputScript in recordings:
			var checker: CleanFinishChecker = first[recording.slot]
			var verdict: PackedStringArray = checker.verdict(second[recording.slot], 0)
			var summary: Dictionary = checker.summary()
			line += " | slot %d finish_tick=%d hits=%d falls=%d verdict=%s" % [recording.slot,
					summary["finish_tick"], summary["hits"], summary["falls"],
					"clean" if verdict.is_empty() else str(verdict)]
			failed += 0 if verdict.is_empty() else 1
		print(line + " end_hash=%s shared_lane_ticks=%d capture_tick_lanes=%s shared_by_100m=%s" % [
				first["end_hash"], first["shared_lane_ticks"], first["capture_tick_lanes"],
				first["shared_by_100m"]])
	print("RECORD_SUMMARY scripts=%d failed=%d" % [PLANS.size(), failed])
	quit(1 if failed > 0 else 0)


## The set-up of one race on the stress course at one tick rate for the given slots.
func make_setup(rate: int, slots: PackedInt32Array, race_seed: int) -> RaceSetup:
	var simulation: SimulationConfig = (load(SIMULATION_PATH) as SimulationConfig).duplicate()
	simulation.ticks_per_second = rate
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = 1
	race_setup.race_id = 1
	race_setup.race_seed = race_seed
	race_setup.config = simulation
	race_setup.movement = load(MOVEMENT_PATH) as MovementConfig
	race_setup.course = load(COURSE_PATH) as RaceCourse
	race_setup.racer_slots = slots
	return race_setup


## One race of the pilot alone in its slot; its presses as a recorded script. `held` are the
## lanes of the racers recorded before (per tick); the lanes of this racer are written into
## `own_lanes` (per tick, a bit per lane).
func record(plan: Dictionary, race_seed: int, held: PackedInt32Array,
		own_lanes: PackedInt32Array) -> RaceInputScript:
	var slot: int = plan["slot"]
	var race_setup: RaceSetup = make_setup(RECORD_RATE, PackedInt32Array([slot]), race_seed)
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		push_error("the stress course cannot be set up: %s" % [simulation.get_setup_problems()])
		return RaceInputScript.new()
	var pilot: Pilot = Pilot.new(race_setup.course, simulation.get_params(), race_seed)
	pilot.dodge_share = plan["dodge"]
	pilot.wander_share = plan["wander"]
	pilot.hop_share = plan["hop"]
	pilot.held = held
	pilot.ticks_per_second = RECORD_RATE
	pilot.speed_hint = race_setup.movement.base_speed_mps
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = StringName(str(plan["id"]))
	recording.description = plan["text"]
	recording.course_id = race_setup.course.course_id
	recording.slot = slot
	recording.race_seed = race_seed
	recording.recorded_speed_mps = race_setup.movement.base_speed_mps
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(slot + 1)
	simulation.copy_state_to(view)
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		var racer: RacerState = view.racer_of_slot(slot)
		own_lanes.append(lane_bits(racer.motion))
		var bits: int = 0
		pilot.tick = tick
		if tick >= view.start_tick and not racer.finished:
			bits = pilot.decide(racer.motion)
		if bits != 0:
			recording.times_seconds.append(float(tick - view.start_tick) / float(RECORD_RATE))
			recording.pressed.append(bits)
		inputs[slot] = InputFrame.create(tick, bits, 0)
		simulation.step(inputs)
		simulation.copy_state_to(view)
	return recording


## One race of the given scripts together at one rate, with a checker on each racer. Returns
## the checkers by slot and `end_hash`, the state hash after the last tick.
func play(recordings: Array[RaceInputScript], rate: int) -> Dictionary:
	var slots: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in recordings:
		slots.append(recording.slot)
	slots.sort()
	var race_setup: RaceSetup = make_setup(rate, slots, FIRST_RACE_SEED)
	var simulation: RaceSimulation = RaceSimulation.new()
	simulation.setup(race_setup)
	var players: Array[InputScriptPlayer] = []
	var checkers: Dictionary = {}
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
		checkers[recording.slot] = CleanFinishChecker.new(race_setup, recording.slot)
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	var view: RaceState = RaceState.new()
	var shared_ticks: int = 0
	var shared_by_100m: Dictionary = {}
	@warning_ignore("integer_division")
	var capture_tick: int = CAPTURE_TICK_60 * rate / 60
	var capture_lanes: String = ""
	while not ended and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		for slot: int in checkers:
			(checkers[slot] as CleanFinishChecker).observe(simulation, events)
		for event: RaceEvent in events:
			ended = ended or event.type == RaceEvents.RACE_ENDED
		simulation.copy_state_to(view)
		var seen: int = 0
		var shared: bool = false
		for racer: RacerState in view.racers:
			if racer.finished:
				continue
			var bits: int = lane_bits(racer.motion)
			shared = shared or (seen & bits) != 0
			seen = seen | bits
		shared_ticks += 1 if shared else 0
		if shared and not view.racers.is_empty():
			var bucket: int = floori(view.racers[0].motion.s / 100.0)
			shared_by_100m[bucket] = int(shared_by_100m.get(bucket, 0)) + 1
		if view.tick == capture_tick:
			var lanes: PackedStringArray = PackedStringArray()
			for racer: RacerState in view.racers:
				lanes.append("%d:%d" % [racer.slot, racer.motion.lane_to])
			capture_lanes = ",".join(lanes)
	checkers["end_hash"] = SimHash.to_hex(simulation.state_hash())
	checkers["shared_lane_ticks"] = shared_ticks
	checkers["capture_tick_lanes"] = capture_lanes
	checkers["shared_by_100m"] = shared_by_100m
	return checkers


## The lanes that a racer holds: the lane it leaves and the lane it enters, a bit each.
static func lane_bits(motion: MotionState) -> int:
	return (1 << motion.lane_from) | (1 << motion.lane_to)
