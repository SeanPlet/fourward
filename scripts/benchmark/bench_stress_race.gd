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


## The shipped race, or null if its file does not exist or is not this class.
static func load_default() -> BenchStressRace:
	if not ResourceLoader.exists(PATH):
		return null
	return load(PATH) as BenchStressRace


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
	return race_setup


## Reasons why this race cannot run. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if course == null or movement == null or simulation == null:
		found.append("course, movement and simulation must all be set")
		return found
	found.append_array(course.problems())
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
