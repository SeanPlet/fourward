class_name RaceProgressTracker
extends RefCounted
## Progress along the stages of a course (docs/TECHNICAL_PLAN.md TD-005; 03 "Progress and
## finish"): which gate a racer has crossed, its mapped progress inside its stage, the live
## ranking and the finish with its fraction inside the tick. Built once from a course; nothing
## writes to it afterwards. It never uses a world position (MASTER 8).
##
## A gate is crossed by a racer in the tick that moves it from before the gate to the gate or
## beyond it, and only if it is the gate that ends the stage of that racer: checkpoints count
## in order, and a racer that stands beyond a gate without having crossed it has not passed it.
##
## Routes (TD-057): a racer crosses the gates of the route that it is on, at their positions on
## that route; a route without the gate of a stage has none to cross. Its mapped progress is the
## one of `RouteGraph`, and its progress inside the stage is that progress between the positions of
## the two gates on route 0. A tick that changed the route is measured on the new route from the
## start of the tick re-based on to it (`StepReport.mapped_start_s`): no gate lies near the end of a
## connector, so no part of the movement before the route change crosses one.

## What `crossing_fraction` returns when the movement does not cross the gate.
const NO_CROSSING: float = -1.0

## The positions of the gates on route 0: every checkpoint, then the finish gate.
var _gates: PackedFloat64Array = PackedFloat64Array()
## The routes of a course with branches; null for a course of one route.
var _graph: RouteGraph = null


## `graph` is the route graph of the course; for a course with branches it is built here if it
## is not given.
func _init(course: RaceCourse, graph: RouteGraph = null) -> void:
	_gates = course.checkpoints.duplicate()
	_gates.append(course.finish_s)
	_graph = graph
	if _graph == null and not course.routes.is_empty():
		_graph = RouteGraph.new(course)


## The route graph of the course, or null for a course of one route.
func get_graph() -> RouteGraph:
	return _graph


## The mapped progress of a position (`RouteGraph.mapped_progress`): on route 0 the position.
func mapped_progress(route_id: int, s: float) -> float:
	if route_id == 0 or _graph == null:
		return s
	return _graph.mapped_progress(route_id, s)


func stage_count() -> int:
	return _gates.size()


## Where a stage starts and where it ends, in metres along the route.
func stage_start_s(stage: int) -> float:
	return 0.0 if stage <= 0 else _gates[stage - 1]


func gate_s(stage: int) -> float:
	return _gates[stage]


## The mapped progress inside a stage, 0 to 1: the position between the start of the stage and
## the gate that ends it. A racer that a recovery put behind the start of its stage has 0.
func stage_progress(stage: int, s: float) -> float:
	var from: float = stage_start_s(stage)
	return clampf((s - from) / (_gates[stage] - from), 0.0, 1.0)


## The share of a movement from `s0` to `s1` after which the gate is reached: above 0, at
## most 1. `NO_CROSSING` unless the movement starts before the gate and ends at or beyond it.
static func crossing_fraction(gate: float, s0: float, s1: float) -> float:
	if s0 < gate and s1 >= gate:
		return (gate - s0) / (s1 - s0)
	return NO_CROSSING


## Applies the movement of tick `tick` to the progress of a racer that was at `s0` before the
## tick and is at `racer.motion.s` now, both on the route that it is on now. Returns the number of
## gates that it crossed: each one a checkpoint, except the last one of a racer that is `finished`
## afterwards. This runs for every racer in every tick: `crossing_fraction` and `stage_progress`
## are written out (the same arithmetic), not called.
func advance(racer: RacerState, s0: float, tick: int) -> int:
	var crossed: int = 0
	var s1: float = racer.motion.s
	var stage: int = racer.stage_index
	var progress: float = s1
	var gates: PackedFloat64Array = _gates
	var route_id: int = racer.motion.route_id
	if route_id != 0 and _graph != null:
		gates = _graph.gates_of(route_id)
		progress = _graph.mapped_progress(route_id, s1)
	racer.mapped_progress = progress
	while not racer.finished:
		var gate: float = gates[stage]
		if not (s0 < gate and s1 >= gate):
			break
		crossed += 1
		if stage == _gates.size() - 1:
			racer.finished = true
			racer.finish_tick = tick
			racer.finish_fraction = (gate - s0) / (s1 - s0)
			racer.stage_progress = 1.0
			return crossed
		stage += 1
		racer.stage_index = stage
		racer.checkpoints_passed += 1
		racer.stage_entry_tick = tick
	var from: float = 0.0 if stage <= 0 else _gates[stage - 1]
	racer.stage_progress = clampf((progress - from) / (_gates[stage] - from), 0.0, 1.0)
	return crossed


## True if `first` ranks before `second`. Finished racers come first, in the order of finish
## tick, then crossing fraction, then slot. The others follow by stage, then mapped progress,
## then the earlier tick of entering the stage, then slot.
static func is_ahead(first: RacerState, second: RacerState) -> bool:
	if first.finished != second.finished:
		return first.finished
	if first.finished:
		if first.finish_tick != second.finish_tick:
			return first.finish_tick < second.finish_tick
		if first.finish_fraction != second.finish_fraction:
			return first.finish_fraction < second.finish_fraction
		return first.slot < second.slot
	if first.stage_index != second.stage_index:
		return first.stage_index > second.stage_index
	if first.stage_progress != second.stage_progress:
		return first.stage_progress > second.stage_progress
	if first.stage_entry_tick != second.stage_entry_tick:
		return first.stage_entry_tick < second.stage_entry_tick
	return first.slot < second.slot


## The slots of the racers in rank order.
static func rank(racers: Array[RacerState]) -> PackedInt32Array:
	var ordered: Array[RacerState] = []
	for racer: RacerState in racers:
		var place: int = ordered.size()
		while place > 0 and is_ahead(racer, ordered[place - 1]):
			place -= 1
		ordered.insert(place, racer)
	var slots: PackedInt32Array = PackedInt32Array()
	for racer: RacerState in ordered:
		slots.append(racer.slot)
	return slots
