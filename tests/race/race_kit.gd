extends RefCounted
## Helper of the race suites and of the race tools: the greybox course, the tunables and the
## recorded input scripts of the data files, a set-up for one tick rate, and a loop that steps
## a race to its end. Bound by path: `preload("res://tests/race/race_kit.gd")`.
##
## The suites run at every rate of `RATES` and take every tick count from the tunables
## (docs/plans/PHASE_01.md section 3, item 2).

## The proposed rate and the recorded alternative (docs/TECHNICAL_PLAN.md TD-002 item 7).
const RATES: PackedInt32Array = [60, 120]
const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
## The ten clean scripts of gate criterion G1, the one that was recorded at the speed cap, and
## the three recovery scenarios (docs/plans/PHASE_01.md section 4.1).
const CLEAN_SCRIPTS: PackedStringArray = [
	"clean_01", "clean_02", "clean_03", "clean_04", "clean_05",
	"clean_06", "clean_07", "clean_08", "clean_09", "clean_10",
]
const FAST_SCRIPT: String = "clean_18"
const RECOVERY_SCRIPTS: PackedStringArray = ["recovery_minor", "recovery_major", "recovery_fall"]
## The recovery script with skill actions (task 02-skill-gate-suites, docs/plans/PHASE_02.md
## section 4.3), recorded by tests/flow/record_skill_recovery.gd beside the 14 scripts of Phase 01
## and judged by tests/flow/test_recovery_with_flow.gd; no suite of Phase 01 plays it.
const SKILL_RECOVERY_SCRIPT: String = "recovery_skill"
## The safe and the skilled script of gate criterion G2 (task 02-skilled-vs-safe,
## docs/plans/PHASE_02.md section 4.2), recorded by tests/flow/record_skill_runs.gd beside the
## others and judged by tests/flow/test_skilled_vs_safe.gd and tests/flow/skill_comparison.gd.
const SKILL_RUN_SCRIPTS: PackedStringArray = ["skill_safe", "skill_skilled"]
const MATCH_ID: int = 1
const RACE_ID: int = 1
const RACE_SEED: int = 20261224

## One copy of each data file of the course and the tunables, made at its first use and never
## handed out: the functions below return copies of it. `load` parses a file again whenever
## nothing holds the resource that it returned last, which cost about 2.7 ms of every race
## set-up (task 02-skill-gate-suites, COMMANDS.md); a copy of a copy has the same values, and
## what others `load` is not held by this kit, so it stays as it was.
static var _masters: Dictionary[String, Resource] = {}


## The copy of the data file at `path` that the copies of this kit are made from.
static func master_of(path: String) -> Resource:
	if not _masters.has(path):
		var loaded: Resource = load(path)
		if loaded == null:
			return null
		_masters[path] = loaded.duplicate()
	return _masters[path]


## A copy of the greybox course that a test may change. The lists are the copy's own; the
## shapes and the anchors in them are shared with the data file and are not to be changed.
static func load_course() -> RaceCourse:
	var course: RaceCourse = (master_of(COURSE_PATH) as RaceCourse).duplicate() as RaceCourse
	course.checkpoints = course.checkpoints.duplicate()
	course.start_lanes = course.start_lanes.duplicate()
	course.shape_keys = course.shape_keys.duplicate()
	course.row_s = course.row_s.duplicate()
	course.row_cells = course.row_cells.duplicate()
	course.shapes = course.shapes.duplicate()
	course.anchors = course.anchors.duplicate()
	return course


## A copy of the greybox course without a hazard, an anchor or a skill opportunity, cut to the
## given gates: a course on which nothing but the speed of a racer decides its progress.
static func load_open_course(checkpoints: PackedFloat64Array, finish_s: float) -> RaceCourse:
	var course: RaceCourse = load_course()
	course.course_id = &"open_test_course"
	course.checkpoints = checkpoints
	course.finish_s = finish_s
	course.route_length_m = finish_s + 40.0
	course.row_s = PackedFloat64Array()
	course.row_cells = PackedStringArray()
	course.anchors = []
	course.opportunity_set = null
	return course


## A copy of the movement tunables; with `base_speed` above 0 the racers run at that speed.
static func load_movement(base_speed: float = 0.0) -> MovementConfig:
	var movement: MovementConfig = ((master_of(MOVEMENT_CONFIG_PATH) as MovementConfig)
			.duplicate() as MovementConfig)
	if base_speed > 0.0:
		movement.base_speed_mps = base_speed
	return movement


## A copy of the tick settings; with `rate` above 0 at that tick rate.
static func load_simulation(rate: int = 0) -> SimulationConfig:
	var simulation: SimulationConfig = ((master_of(SIMULATION_CONFIG_PATH) as SimulationConfig)
			.duplicate() as SimulationConfig)
	if rate > 0:
		simulation.ticks_per_second = rate
	return simulation


## The set-up of a race on the greybox course for the given slots.
static func make_setup(rate: int, slots: PackedInt32Array, base_speed: float = 0.0) -> RaceSetup:
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = MATCH_ID
	race_setup.race_id = RACE_ID
	race_setup.race_seed = RACE_SEED
	race_setup.config = load_simulation(rate)
	race_setup.movement = load_movement(base_speed)
	race_setup.course = load_course()
	race_setup.racer_slots = slots
	return race_setup


## A race that is set up, or null if the set-up has a problem.
static func make_race(race_setup: RaceSetup) -> RaceSimulation:
	var simulation: RaceSimulation = RaceSimulation.new()
	if simulation.setup(race_setup) != OK:
		return null
	return simulation


## A copy of the state of a race, for a test to read or to change.
static func read_state(simulation: RaceSimulation) -> RaceState:
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	return state


## The bytes of a snapshot that holds the given state, with the version of a race of its number
## of racers (TD-059).
static func snapshot_of(state: RaceState) -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(RaceSimulation.snapshot_version_of(state.racers.size()))
	state.write_to(writer)
	return writer.to_bytes()


## Puts a state into a race through `restore`: how a test reaches a place that no input
## reaches quickly, or one that no input reaches at all.
static func write_state(simulation: RaceSimulation, state: RaceState) -> Error:
	return simulation.restore(snapshot_of(state))


## Steps a race `count` ticks without an input. Returns the events of those ticks.
static func step_idle(simulation: RaceSimulation, count: int) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	var no_inputs: Array[InputFrame] = []
	for index: int in count:
		all_events.append_array(simulation.step(no_inputs))
	return all_events


## Steps a race without an input through its countdown: the next step is the first racing tick.
static func skip_countdown(simulation: RaceSimulation) -> void:
	step_idle(simulation, simulation.get_start_tick() - simulation.get_tick())


## The events of one type among the given ones, in their order.
static func events_of(events: Array[RaceEvent], type: StringName) -> Array[RaceEvent]:
	var found: Array[RaceEvent] = []
	for event: RaceEvent in events:
		if event.type == type:
			found.append(event)
	return found


## The slots in the order that TD-005 and 04 give, computed from the positions of a state and
## the gates of its course alone, without the ranking code of the simulation: finished racers
## by finish tick, crossing fraction and slot; the others by stage, by the share of their stage
## that lies behind them, by the earlier tick of entering the stage, and by slot.
##
## The key of a racer is (group, first, share, second, slot): finished racers (group 0) by
## (finish tick, fraction, 0, slot), the others (group 1) by (minus the stage, minus the share,
## entry tick, slot), compared element by element, the first that differs deciding. Written out
## by task 03-test-time-budget: the same keys in typed lists and the same comparisons, sorted by
## insertion instead of `sort_custom` over lists of lists; the slot makes every key unique, so
## any sort gives the same order.
static func expected_ranking(state: RaceState, course: RaceCourse) -> PackedInt32Array:
	var groups: PackedInt32Array = PackedInt32Array()
	var firsts: PackedInt64Array = PackedInt64Array()
	var shares: PackedFloat64Array = PackedFloat64Array()
	var seconds: PackedInt64Array = PackedInt64Array()
	var slots: PackedInt32Array = PackedInt32Array()
	for racer: RacerState in state.racers:
		if racer.finished:
			groups.append(0)
			firsts.append(racer.finish_tick)
			shares.append(racer.finish_fraction)
			seconds.append(0)
			slots.append(racer.slot)
			continue
		var from: float = 0.0 if racer.stage_index == 0 else course.gate_s(racer.stage_index - 1)
		var share: float = clampf((racer.motion.s - from)
				/ (course.gate_s(racer.stage_index) - from), 0.0, 1.0)
		groups.append(1)
		firsts.append(-racer.stage_index)
		shares.append(-share)
		seconds.append(racer.stage_entry_tick)
		slots.append(racer.slot)
	var order: PackedInt32Array = PackedInt32Array()
	for index: int in slots.size():
		# Insertion: the new key goes before every key that it is less than.
		var place: int = order.size()
		while place > 0:
			var other: int = order[place - 1]
			var less: bool = false
			if groups[index] != groups[other]:
				less = groups[index] < groups[other]
			elif firsts[index] != firsts[other]:
				less = firsts[index] < firsts[other]
			elif shares[index] != shares[other]:
				less = shares[index] < shares[other]
			elif seconds[index] != seconds[other]:
				less = seconds[index] < seconds[other]
			else:
				less = slots[index] < slots[other]
			if not less:
				break
			place -= 1
		order.insert(place, index)
	var ranking: PackedInt32Array = PackedInt32Array()
	for index: int in order:
		ranking.append(slots[index])
	return ranking


## A copy of the recorded script `script_name` of `SCRIPT_FOLDER`, or null if there is none. Made
## from the master copy of the file (`master_of`, task 03-test-time-budget): a `load` of a script
## that nothing holds parsed the file again, about 0.9 ms per call, against about 10 us for a
## copy (COMMANDS.md of that task). Every field of a script is a value, so the copy is the
## caller's own. The master is made at the first use in a process: a tool that rewrites a script
## reads it back with this function only after writing it, as the recording tools do.
static func load_recording(script_name: String) -> RaceInputScript:
	var path: String = SCRIPT_FOLDER + script_name + ".tres"
	var master: RaceInputScript = master_of(path) as RaceInputScript
	if master == null:
		return null
	return master.duplicate() as RaceInputScript


## The set-up of the race of one recorded script: its slot alone, its seed, and the base speed
## that it was recorded with, set through the tunables.
static func setup_for(recording: RaceInputScript, rate: int) -> RaceSetup:
	var race_setup: RaceSetup = make_setup(rate, PackedInt32Array([recording.slot]),
			recording.recorded_speed_mps)
	race_setup.race_seed = recording.race_seed
	return race_setup


## Steps a race until it has ended, with the inputs of the players, and lets every checker
## look at each step. Returns every event of the race in the order of its publication.
static func run_race(simulation: RaceSimulation, players: Array[InputScriptPlayer],
		checkers: Array[CleanFinishChecker]) -> Array[RaceEvent]:
	var all_events: Array[RaceEvent] = []
	var inputs: Array[InputFrame] = []
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	var ended: bool = false
	while not ended and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		for checker: CleanFinishChecker in checkers:
			checker.observe(simulation, events)
		for event: RaceEvent in events:
			ended = ended or event.type == RaceEvents.RACE_ENDED
		all_events.append_array(events)
	return all_events


## One race of one recorded script at one tick rate, with a checker on its racer. Returns
## `setup`, `simulation`, `checker` and `events`.
static func play(recording: RaceInputScript, rate: int) -> Dictionary[String, Variant]:
	var race: Dictionary[String, Variant] = prepare(recording, rate)
	var races: Array[Dictionary] = [race]
	_play_prepared(0, races)
	return race


## The race of one recorded script at one tick rate, set up and not yet stepped: `setup`,
## `simulation`, `checker`, `players` (the one player of the script) and `events` (empty).
static func prepare(recording: RaceInputScript, rate: int) -> Dictionary[String, Variant]:
	var race_setup: RaceSetup = setup_for(recording, rate)
	var simulation: RaceSimulation = make_race(race_setup)
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var players: Array[InputScriptPlayer] = [
		InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick()),
	]
	var events: Array[RaceEvent] = []
	return {"setup": race_setup, "simulation": simulation, "checker": checker,
			"players": players, "events": events}


## The races of several recorded scripts at one tick rate, each as `play` gives it, in the order
## of the scripts. Every race is set up on the calling thread, one after the other; then the races
## are stepped to their ends side by side (`run_side_by_side`).
static func play_all(recordings: Array[RaceInputScript],
		rate: int) -> Array[Dictionary]:
	var races: Array[Dictionary] = []
	for recording: RaceInputScript in recordings:
		races.append(prepare(recording, rate))
	run_side_by_side(_play_prepared.bind(races), races.size())
	return races


## Calls `job` once with each number from 0 to `count - 1`, side by side on the worker threads of
## the engine (`WorkerThreadPool`), and returns when every call has returned (task
## 03-segment-templates: the time of the default run). The calls share one process: a job reads
## and writes the objects of its own number alone, such as one prepared race. The simulation
## layer suits that: it holds no `static var`, a race keeps its whole state in its own objects,
## and the data that several set-ups share is only read. No job calls a check of a suite, loads a
## file or touches a node; the caller judges the results when all of them are there. A race that
## is stepped beside others is the race that it is alone, tick for tick: the suites that use this
## compare each one with its pinned hash.
static func run_side_by_side(job: Callable, count: int) -> void:
	if count <= 0:
		return
	var group: int = WorkerThreadPool.add_group_task(job, count)
	WorkerThreadPool.wait_for_group_task_completion(group)


## Steps the prepared race `races[index]` to its end and appends its events to its `events`.
static func _play_prepared(index: int, races: Array[Dictionary]) -> void:
	var race: Dictionary = races[index]
	var players: Array[InputScriptPlayer] = race["players"]
	var checkers: Array[CleanFinishChecker] = [race["checker"]]
	var events: Array[RaceEvent] = race["events"]
	events.append_array(run_race(race["simulation"], players, checkers))
