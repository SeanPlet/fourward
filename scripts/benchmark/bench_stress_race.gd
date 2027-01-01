class_name BenchStressRace
extends Resource
## The race of the stress corridor (data: resources/benchmark/stress_race.tres;
## docs/BENCHMARKING.md section 16): the course, the benchmark tunables of the movement (the
## pack values with the base speed at the speed cap of 18 m/s), the tick settings and one
## recorded input script per racer slot. A tool of the benchmark harness, not a game mode: the
## four racers are driven by the scripts alone (no AI, Phase 04).

const PATH: String = "res://resources/benchmark/stress_race.tres"

@export var course: RaceCourse = null
@export var movement: MovementConfig = null
@export var simulation: SimulationConfig = null
## One script per racer, in the order of the slots 0 to 3.
@export var scripts: Array[RaceInputScript] = []
## The slot that the camera follows and the HUD shows: Echo, the local athlete of
## `17_live_race.png` (docs/VISUAL_REFERENCE_MAP.md).
@export var local_slot: int = 3
@export var match_id: int = 1
@export var race_id: int = 1
@export var race_seed: int = 20261225
## The FLOW tunables of the race (task 02-phase02-performance; KI-064): null means the defaults of
## `FlowConfig`, as in Phase 01. The FLOW race of the corridor (resources/benchmark/
## stress_flow_race.tres) sets resources/benchmark/stress_flow_config.tres: the shipped values
## of resources/flow/flow_config.tres with a chain gap that lets the far dodges of this course
## chain to charge 3 (task 02-phase02-performance-fix1-1, REV-02-PERF-3; the first campaign
## used the shipped file).
@export var flow: FlowConfig = null
## The tunables of the FLOW effects of the racers (task 02-phase02-performance-fix1-1,
## REV-02-PERF-3): null means the shipped ones (assets/effects/racer_effects.tres). The FLOW
## race of the corridor sets resources/benchmark/stress_racer_effects.tres, whose spark and
## trail clocks fill every pool to its cap (the caps themselves are the shipped ones).
@export var effects: RacerEffectsConfig = null
## The branch previews of the course (task 03-phase03-performance): drawn as arrows by
## `CourseVisuals.build` on a course of `RoutePieces`, as `CourseAssembly.previews` are on the race
## screen. Empty on the races of Phase 01 and Phase 02 (their course has one route).
@export var previews: Array[BranchPreview] = []


## The tunables of the FLOW effects of this race: `effects`, or the shipped ones.
func effects_config() -> RacerEffectsConfig:
	return effects if effects != null else RacerEffectsConfig.load_default()


## The shipped race, or null if its file does not exist or is not this class.
static func load_default() -> BenchStressRace:
	return load_from(PATH)


## The race of a file (`BenchPreset.race_path`; empty: the shipped race), or null if the file does
## not exist or is not this class.
static func load_from(path: String) -> BenchStressRace:
	var file: String = PATH if path == "" else path
	if not ResourceLoader.exists(file):
		return null
	return load(file) as BenchStressRace


## The slots of the racers: one per script, in rising order.
func slots() -> PackedInt32Array:
	var found: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in scripts:
		found.append(recording.slot)
	found.sort()
	return found


## A new set-up of this race. `first_event_id` lets a restarted race go on with its event ids.
func make_setup(first_event_id: int = 0) -> RaceSetup:
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = match_id
	race_setup.race_id = race_id
	race_setup.race_seed = race_seed
	race_setup.first_event_id = first_event_id
	race_setup.config = simulation
	race_setup.movement = movement
	race_setup.course = course
	race_setup.racer_slots = slots()
	race_setup.flow = flow
	return race_setup


## Reasons why this race cannot run. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if course == null or movement == null or simulation == null:
		found.append("course, movement and simulation must all be set")
		return found
	found.append_array(course.problems())
	if flow != null:
		found.append_array(flow.problems())
	if effects != null:
		found.append_array(effects.problems())
	for preview: BranchPreview in previews:
		var fork: RouteConnector = null
		if (preview != null and preview.connector >= 0
				and preview.connector < course.connectors.size()):
			fork = course.connectors[preview.connector]
		if fork == null or fork.kind != RouteConnector.Kind.FORK:
			found.append("a branch preview names no fork of the course")
			continue
		found.append_array(preview.problems(fork, course.lane_count, movement.base_speed_mps,
				movement.lane_change_seconds))
	if scripts.is_empty():
		found.append("at least one recorded script is needed")
	var seen: PackedInt32Array = PackedInt32Array()
	for recording: RaceInputScript in scripts:
		if recording == null:
			found.append("a script is missing")
			continue
		for problem: String in recording.problems():
			found.append("%s: %s" % [recording.script_id, problem])
		if recording.course_id != course.course_id:
			found.append("%s was recorded on another course" % recording.script_id)
		if seen.has(recording.slot):
			found.append("the slot %d has two scripts" % recording.slot)
		seen.append(recording.slot)
		if not is_equal_approx(recording.recorded_speed_mps, movement.base_speed_mps):
			found.append("%s was recorded at another speed" % recording.script_id)
	return found
