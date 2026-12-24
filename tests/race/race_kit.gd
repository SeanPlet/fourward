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
const MATCH_ID: int = 1
const RACE_ID: int = 1
const RACE_SEED: int = 20261224


## A copy of the greybox course that a test may change. The lists are the copy's own; the
## shapes and the anchors in them are shared with the data file and are not to be changed.
static func load_course() -> RaceCourse:
	var course: RaceCourse = (load(COURSE_PATH) as RaceCourse).duplicate() as RaceCourse
	course.shapes = course.shapes.duplicate()
	course.anchors = course.anchors.duplicate()
	return course


## A copy of the movement tunables; with `base_speed` above 0 the racers run at that speed.
static func load_movement(base_speed: float = 0.0) -> MovementConfig:
	var movement: MovementConfig = ((load(MOVEMENT_CONFIG_PATH) as MovementConfig).duplicate()
			as MovementConfig)
	if base_speed > 0.0:
		movement.base_speed_mps = base_speed
	return movement


## A copy of the tick settings; with `rate` above 0 at that tick rate.
static func load_simulation(rate: int = 0) -> SimulationConfig:
	var simulation: SimulationConfig = ((load(SIMULATION_CONFIG_PATH) as SimulationConfig)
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


static func load_recording(script_name: String) -> RaceInputScript:
	return load(SCRIPT_FOLDER + script_name + ".tres") as RaceInputScript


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
	var race_setup: RaceSetup = setup_for(recording, rate)
	var simulation: RaceSimulation = make_race(race_setup)
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var players: Array[InputScriptPlayer] = [
		InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick()),
	]
	var checkers: Array[CleanFinishChecker] = [checker]
	var events: Array[RaceEvent] = run_race(simulation, players, checkers)
	return {"setup": race_setup, "simulation": simulation, "checker": checker, "events": events}
