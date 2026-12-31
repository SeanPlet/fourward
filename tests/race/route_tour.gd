extends RefCounted
## One race of four racers over every route of the fixture course of tests/race/route_kit.gd, with
## what every tick did to every racer judged against the tables of that kit (task 03-route-graph;
## docs/plans/PHASE_03.md section 4.2, rows C1, C2, C4, C5 and C7). The judge knows the gates, the
## progress anchors and the connectors as numbers and reads the route, the position and the
## progress of each racer after each tick; it never asks `RouteGraph`, `RouteNetwork` or the
## tracker. Used by tests/race/test_route_progress.gd and by the tool
## tests/race/route_progress_report.gd. Bound by path: `preload("res://tests/race/route_tour.gd")`.
##
## The racers start in the lanes 2, 1, 3 and 0. Slot 0 moves to lane 3 beyond the merge of route 1
## and stays on the main route to the finish. Slot 1 presses nothing: route 2 with its drop, then
## route 3 with its finish gate. Slot 2 takes route 1 (the low barricade, the gap and its anchor),
## moves to lane 2 for route 2 and to lane 1 for route 3. Slot 3 falls into the gap of route 2 and
## jumps before its end, so that it crosses the drop in the air.

const Kit := preload("res://tests/race/race_kit.gd")
const Routes := preload("res://tests/race/route_kit.gd")

const SLOTS: PackedInt32Array = [0, 1, 2, 3]
## Where the racers press, in metres along the route they are on.
const KEEP_RIGHT_S: float = 71.0
const LEFT_FOR_ROUTE_2_S: float = 87.5
const LEFT_FOR_ROUTE_3_S: float = 153.0
const JUMP_S: float = 42.5

var rate: int = 0
var speed: float = 0.0
## False if the race could not be set up.
var is_set_up: bool = false
var ended: bool = false
var racing_ticks: int = 0
var events: Array[RaceEvent] = []
## One row per route change: tick, slot, connector, kind, from_route, from_s, to_route, to_s,
## progress_before, progress, gained (their difference) and of_movement (the progress of the
## movement of the tick: the metres before the connector at the progress per metre of the route
## that was left, and the metres beyond it at the one of the route that was entered).
var changes: Array[Dictionary] = []
## One row per fall: tick, slot, route, from_s, to_s, progress_before, progress and stage.
var falls: Array[Dictionary] = []
## C1 and C5: ticks after which the stage or the finish of a racer is not the one of the observer.
var stage_mismatches: PackedStringArray = PackedStringArray()
## C7: ticks in which the progress fell, rose by more than the movement, or is not the one of the
## tables.
var progress_violations: PackedStringArray = PackedStringArray()
## C2: route changes that changed the stage, the checkpoints or the finish.
var connector_violations: PackedStringArray = PackedStringArray()
## C4: falls that left the route, changed the stage or put the racer ahead or beyond its gate.
var recovery_violations: PackedStringArray = PackedStringArray()
## Ticks whose ranking is not the order of TD-005 by the tables.
var ranking_mismatches: PackedStringArray = PackedStringArray()
## Every ranking of the race, with the number of its ticks.
var rankings: Dictionary[String, int] = {}
## The route on which the observer saw each slot cross the finish gate, or -1.
var finish_routes: PackedInt32Array = [-1, -1, -1, -1]
## The ticks of single racers that stayed on their route without a fall, and the least and the
## largest progress of one of them in metres of the main route (for the report of the tool).
var moves: int = 0
var least_gain: float = INF
var largest_gain: float = -INF
## The stage of each slot by the observer, and whether it saw the slot finish.
var _stages: PackedInt32Array = [0, 0, 0, 0]
var _finished: PackedByteArray = [0, 0, 0, 0]
## The progress of each slot by the tables after the tick before.
var _progress: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0]
## The ranking of the ticks before, and how many ticks it has held.
var _ranking: PackedInt32Array = PackedInt32Array()
var _ranking_ticks: int = 0
## The race that `prepare` set up, or null.
var _simulation: RaceSimulation = null


func _init(new_rate: int, new_speed: float) -> void:
	rate = new_rate
	speed = new_speed


## Every problem that the judge found, of every kind.
func violations() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	found.append_array(stage_mismatches)
	found.append_array(progress_violations)
	found.append_array(connector_violations)
	found.append_array(recovery_violations)
	found.append_array(ranking_mismatches)
	return found


## Runs the race to its end.
func run() -> void:
	prepare()
	step_to_end()


## Sets the race up; `is_set_up` stays false if the set-up has a problem. The set-up reads the
## tunables from their files, so it runs on the calling thread.
func prepare() -> void:
	_simulation = Kit.make_race(Routes.make_setup(rate, speed, SLOTS))
	is_set_up = _simulation != null


## Steps the race that `prepare` set up to its end and judges every tick. It loads no file and
## calls no check, and the tour keeps its whole state in its own objects: several tours can be
## stepped side by side (tests/race/test_route_progress.gd; task 03-traversal-validation).
func step_to_end() -> void:
	var simulation: RaceSimulation = _simulation
	if simulation == null:
		return
	Kit.skip_countdown(simulation)
	var before: RaceState = RaceState.new()
	var after: RaceState = RaceState.new()
	simulation.copy_state_to(after)
	var inputs: Array[InputFrame] = []
	for slot: int in SLOTS:
		inputs.append(InputFrame.new())
	for racer: RacerState in after.racers:
		_progress[racer.slot] = Routes.reference_progress(racer.motion.route_id, racer.motion.s)
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while not ended and simulation.get_tick() < last_tick:
		var tick: int = simulation.get_tick()
		var swap: RaceState = before
		before = after
		after = swap
		for racer: RacerState in before.racers:
			inputs[racer.slot].tick = tick
			inputs[racer.slot].pressed = _bits_for(racer)
		var tick_events: Array[RaceEvent] = simulation.step(inputs)
		simulation.copy_state_to(after)
		racing_ticks += 1
		var fallen: PackedInt32Array = PackedInt32Array()
		for event: RaceEvent in tick_events:
			if event.type == RaceEvents.FELL:
				fallen.append(event.actor_slot)
			ended = ended or event.type == RaceEvents.RACE_ENDED
		for index: int in after.racers.size():
			_judge(tick, before.racers[index], after.racers[index],
					fallen.has(after.racers[index].slot))
		var expected: PackedInt32Array = Routes.expected_ranking(after)
		if after.ranking != expected:
			ranking_mismatches.append("tick %d: ranking %s, by the tables %s"
					% [tick, after.ranking, expected])
		if after.ranking != _ranking:
			_count_ranking()
			_ranking = after.ranking.duplicate()
		_ranking_ticks += 1
		events.append_array(tick_events)
	_count_ranking()


## Adds the ticks of the ranking that has held until now to `rankings`.
func _count_ranking() -> void:
	if _ranking_ticks > 0:
		var text: String = str(_ranking)
		rankings[text] = int(rankings.get(text, 0)) + _ranking_ticks
	_ranking_ticks = 0


## What a racer presses in the next tick, from where it is.
func _bits_for(racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	if racer.finished:
		return 0
	match racer.slot:
		0:
			if motion.route_id == 0 and motion.lane_to == 2 and motion.s >= KEEP_RIGHT_S:
				return InputFrame.LANE_RIGHT
		2:
			if motion.route_id == 0 and motion.lane_to == 3 and motion.s >= LEFT_FOR_ROUTE_2_S:
				return InputFrame.LANE_LEFT
			if motion.route_id == 0 and motion.lane_to == 2 and motion.s >= LEFT_FOR_ROUTE_3_S:
				return InputFrame.LANE_LEFT
		3:
			if (motion.route_id == 2 and motion.s >= JUMP_S
					and motion.mode == MotionState.Mode.GROUNDED
					and motion.recovery_ticks_left <= 0):
				return InputFrame.JUMP
	return 0


## One tick of one racer: its state before the tick and after it.
func _judge(tick: int, was: RacerState, now: RacerState, fell: bool) -> void:
	if was.finished:
		return
	var slot: int = now.slot
	var where: String = "tick %d, slot %d" % [tick, slot]
	var route: int = now.motion.route_id
	# The progress by the tables of where the racer was: computed when it came there.
	var progress_before: float = _progress[slot]
	var progress: float = Routes.reference_progress(route, now.motion.s)
	_progress[slot] = progress
	if absf(now.mapped_progress - progress) > Routes.TOLERANCE:
		progress_violations.append("%s: mapped progress %s, by the tables %s"
				% [where, now.mapped_progress, progress])
	if fell:
		_judge_fall(tick, was, now, progress_before, progress)
	elif route != was.motion.route_id:
		_judge_change(tick, was, now, progress_before, progress)
	else:
		var moved: float = now.motion.s - was.motion.s
		var gained: float = progress - progress_before
		moves += 1
		least_gain = minf(least_gain, gained)
		largest_gain = maxf(largest_gain, gained)
		if (moved < 0.0 or gained < 0.0
				or gained > Routes.MAX_SLOPE * moved + Routes.TOLERANCE):
			progress_violations.append("%s: %s m along route %d, progress %s m"
					% [where, moved, route, gained])
		_observe(slot, route, was.motion.s, now.motion.s)
	if now.stage_index != _stages[slot] or now.finished != (_finished[slot] != 0):
		stage_mismatches.append("%s: stage %d, finished %s; by the gates stage %d, finished %s"
				% [where, now.stage_index, now.finished, _stages[slot], _finished[slot] != 0])


## The observer of C1 and C5: a racer passes the gate of its stage on the route that it is on, by
## a movement along that route from before the gate to the gate or beyond it, and nothing else.
func _observe(slot: int, route: int, s_before: float, s: float) -> void:
	while _finished[slot] == 0:
		var gate: float = Routes.gate_on(route, _stages[slot])
		if not (s_before < gate and s >= gate):
			return
		if _stages[slot] == Routes.STAGES - 1:
			_finished[slot] = 1
			finish_routes[slot] = route
		else:
			_stages[slot] += 1


## C4: a fall puts the racer on its own route, at or behind where it was, not beyond the gate of
## its stage, and changes neither the stage nor the checkpoints.
func _judge_fall(tick: int, was: RacerState, now: RacerState, progress_before: float,
		progress: float) -> void:
	var route: int = now.motion.route_id
	var stage: int = now.stage_index
	var gate: float = Routes.gate_on(route, stage)
	var beyond: bool = progress > Routes.gate_on(0, stage)
	if gate != Routes.NO_GATE:
		beyond = now.motion.s > gate
	if (route != was.motion.route_id or stage != was.stage_index
			or now.checkpoints_passed != was.checkpoints_passed
			or now.motion.s > was.motion.s or progress > progress_before or beyond):
		recovery_violations.append(("tick %d, slot %d: from %s m of route %d in stage %d to %s m"
				+ " of route %d in stage %d") % [tick, now.slot, was.motion.s, was.motion.route_id,
				was.stage_index, now.motion.s, route, stage])
	falls.append({"tick": tick, "slot": now.slot, "route": route, "from_s": was.motion.s,
			"to_s": now.motion.s, "progress_before": progress_before, "progress": progress,
			"stage": stage})


## C7 and C2: across a route change the progress rises by the progress of the movement of the tick
## and by no more, and the stage, the checkpoints and the finish stay.
func _judge_change(tick: int, was: RacerState, now: RacerState, progress_before: float,
		progress: float) -> void:
	var where: String = "tick %d, slot %d" % [tick, now.slot]
	var from_route: int = was.motion.route_id
	var route: int = now.motion.route_id
	var connector: int = Routes.connector_between(from_route, route)
	if connector < 0:
		connector_violations.append("%s: from route %d to route %d without a connector"
				% [where, from_route, route])
		return
	var before_point: float = Routes.CONNECTOR_FROM_S[connector] - was.motion.s
	var beyond_point: float = now.motion.s - Routes.CONNECTOR_TO_S[connector]
	var of_movement: float = (Routes.reference_slope(from_route, was.motion.s) * before_point
			+ Routes.reference_slope(route, now.motion.s) * beyond_point)
	var gained: float = progress - progress_before
	if (before_point <= 0.0 or beyond_point < 0.0 or gained < 0.0
			or absf(gained - of_movement) > Routes.TOLERANCE
			or gained > Routes.MAX_SLOPE * (before_point + beyond_point) + Routes.TOLERANCE):
		progress_violations.append("%s: connector %d, progress %s m for a movement worth %s m"
				% [where, connector, gained, of_movement])
	if (now.stage_index != was.stage_index or now.finished
			or now.checkpoints_passed != was.checkpoints_passed
			or Routes.reference_stage(from_route, was.motion.s)
			!= Routes.reference_stage(route, now.motion.s)):
		connector_violations.append("%s: connector %d changed stage %d to stage %d"
				% [where, connector, was.stage_index, now.stage_index])
	changes.append({"tick": tick, "slot": now.slot, "connector": connector,
			"kind": Routes.CONNECTOR_NAMES[connector], "from_route": from_route,
			"from_s": was.motion.s, "to_route": route, "to_s": now.motion.s,
			"progress_before": progress_before, "progress": progress, "gained": gained,
			"of_movement": of_movement})
