class_name RaceSetup
extends RefCounted
## Everything a race needs before its first tick (docs/ARCHITECTURE.md section 4.6). Equal
## set-ups and equal inputs give equal races (TD-004). `RaceSimulation.setup` converts or copies
## what it needs once; a later change of these objects does not reach a race that is running.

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
## The tunables of the FLOW economy. Null means the defaults of `FlowConfig`, which
## tests/data/test_flow_defaults.gd shows to equal resources/flow/flow_config.tres.
var flow: FlowConfig = null
## A scale of the base speed of each racer, in the order of `racer_slots`; empty means 1.0 for
## everyone. It is no FLOW source: the strongest active multiplier of the racer applies on top
## of it, and the speed cap to the product (TD-045). Tests give racers different speeds with it.
var speed_scales: PackedFloat64Array = PackedFloat64Array()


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
	if flow != null:
		for problem: String in flow.problems():
			found.append("flow: %s" % problem)
	if not speed_scales.is_empty() and speed_scales.size() != racer_slots.size():
		found.append("speed_scales must be empty or hold one value per racer")
	for scale: float in speed_scales:
		if not is_finite(scale) or scale < 0.0:
			found.append("a speed scale must be a finite number, not negative")
	if movement != null and course != null and (movement.lane_count != course.lane_count
			or movement.lane_width_m != course.lane_width_m):
		found.append("the lanes of the course must be the lanes of the movement tunables")
	# A course with branches keeps gates, proxies, anchors and skill spans a clearance away from
	# the ends of its connectors, so that the tick that changes the route meets none of them:
	# that holds while the movement of one tick and half a racer fit into the clearance (TD-057).
	if (config != null and movement != null and course != null and not course.routes.is_empty()
			and config.ticks_per_second >= 1):
		var reach: float = (movement.speed_cap_mps * config.tick_seconds()
				+ 0.5 * movement.racer_length_m)
		if not reach <= RouteGraph.CONNECTOR_CLEARANCE_M:
			found.append(("a tick at the speed cap moves a racer %s m with half its length, more"
					+ " than the %s m that a course with branches keeps clear at its connectors")
					% [reach, RouteGraph.CONNECTOR_CLEARANCE_M])
	if (config != null and movement != null and course != null and not course.rails.is_empty()
			and config.ticks_per_second >= 1):
		found.append_array(_rail_problems())
	return found


## The rails of the course at the tick rate and with the lane change of this race (TD-058; plan
## section 4.3, I3 and I7): the entry volume of every rail and the window of every transfer are at
## least one tick wide at the fastest speed of a racer there, and a lane change that starts at the
## end of the window of a transfer ends on both of its rails.
func _rail_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var tick_seconds: float = config.tick_seconds()
	var change_seconds: float = (float(config.seconds_to_ticks(movement.lane_change_seconds))
			* tick_seconds)
	for rail: GrindRail in course.rails:
		if rail == null:
			continue
		var step: float = movement.speed_cap_mps * tick_seconds
		if not 2.0 * rail.entry_s_tolerance_m >= step:
			found.append(("rail %d: its entry volume of %s m is shorter than the %s m of one tick"
					+ " at the speed cap: a window of zero ticks")
					% [rail.id, 2.0 * rail.entry_s_tolerance_m, step])
	for transfer: RailTransfer in course.rail_transfers:
		if transfer == null:
			continue
		var from: GrindRail = course.rail_of(transfer.from_rail_id)
		var to: GrindRail = course.rail_of(transfer.to_rail_id)
		if from == null or to == null:
			continue
		var cap: float = minf(from.speed_cap_mps, movement.speed_cap_mps)
		var window: float = transfer.window_length(from.speed_cap_mps)
		if not window >= cap * tick_seconds:
			found.append(("rail transfer %d: its window of %s m is shorter than the %s m of one"
					+ " tick at the cap of its rail: a window of zero ticks")
					% [transfer.id, window, cap * tick_seconds])
		var beyond: float = (transfer.at_s + window + cap * change_seconds
				- minf(from.end_s, to.end_s))
		if beyond > 0.0:
			found.append(("rail transfer %d: a lane change that starts at the end of its window"
					+ " ends %s m beyond its rails: it needs a lane change faster than %s s")
					% [transfer.id, beyond, change_seconds])
	return found
