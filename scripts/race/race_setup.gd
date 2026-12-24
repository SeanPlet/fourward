class_name RaceSetup
extends RefCounted
## Everything a race needs before its first tick (docs/ARCHITECTURE.md section 4.6). Equal
## set-ups and equal inputs give equal races (TD-004). `RaceSimulation.setup` converts what it
## needs once; a later change of these objects does not reach a race that is running.

var match_id: int = 0
var race_id: int = 0
## Source of every random stream of the race (TD-003). Phase 01 draws from none.
var race_seed: int = 0
## The id of the first event of the race. A match gives each race the id after the last
## event of the race before it, so ids increase inside the match (07).
var first_event_id: int = 1
var config: SimulationConfig = null
var movement: MovementConfig = null
var course: RaceCourse = null
## The slots of the racers, 0 to 3, in rising order: one to four.
var racer_slots: PackedInt32Array = PackedInt32Array()
## The strongest speed multiplier of each racer (01), in the order of `racer_slots`; empty
## means 1.0 for everyone. Phase 02 replaces it by the FLOW state of the racer.
var speed_multipliers: PackedFloat64Array = PackedFloat64Array()


## Reasons why no race can be set up from these values. Empty when one can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if match_id < 0 or race_id < 0 or first_event_id < 0:
		found.append("match_id, race_id and first_event_id must not be negative")
	if config == null:
		found.append("config is missing")
	else:
		for problem: String in config.problems():
			found.append("config: %s" % problem)
	if movement == null:
		found.append("movement is missing")
	else:
		for problem: String in movement.problems():
			found.append("movement: %s" % problem)
	if course == null:
		found.append("course is missing")
	else:
		for problem: String in course.problems():
			found.append("course: %s" % problem)
	if racer_slots.is_empty() or racer_slots.size() > RaceState.MAX_RACERS:
		found.append("a race has one to %d racers" % RaceState.MAX_RACERS)
	for index: int in racer_slots.size():
		var slot: int = racer_slots[index]
		if slot < 0 or slot >= RaceState.MAX_RACERS:
			found.append("the racer slot %d does not exist" % slot)
		elif index > 0 and slot <= racer_slots[index - 1]:
			found.append("racer_slots must be in rising order, each slot once")
		elif course != null and slot >= course.start_lanes.size():
			found.append("the course has no start lane for slot %d" % slot)
	if not speed_multipliers.is_empty() and speed_multipliers.size() != racer_slots.size():
		found.append("speed_multipliers must be empty or hold one value per racer")
	for multiplier: float in speed_multipliers:
		if not is_finite(multiplier) or multiplier < 0.0:
			found.append("a speed multiplier must be a finite number, not negative")
	if movement != null and course != null and (movement.lane_count != course.lane_count
			or movement.lane_width_m != course.lane_width_m):
		found.append("the lanes of the course must be the lanes of the movement tunables")
	return found
