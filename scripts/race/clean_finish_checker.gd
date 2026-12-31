class_name CleanFinishChecker
extends RefCounted
## Applies the definition of a clean finish (docs/plans/PHASE_01.md section 4.1) to one racer
## of one race. The caller steps the race and calls `observe` after every step, from the first
## countdown tick on. The checker reads copies of the state and the events of the step; it
## never changes the race.
##
## A finish is clean if the racer crossed the finish gate after every checkpoint in order, took
## no hit, did not fall and entered no recovery, moved forward in every racing tick, overlapped
## no solid proxy at the end of any tick, the engine logged no error, and a second run of the
## same set-up and inputs gave the same state hash at every `HASH_INTERVAL_TICKS`-th tick and
## at the finish. The engine errors and the second run are the caller's to supply (`verdict`).
##
## The checker also keeps what the recovery scenarios are judged by: the hits of each proxy,
## and the falls that put the racer ahead of where it was or beyond the gate of its stage.

## "Every 60th tick" of the definition, at every tick rate.
const HASH_INTERVAL_TICKS: int = 60

var _slot: int = 0
var _params: MovementParams = null
var _tracker: RaceProgressTracker = null
## The solid proxies of the course alone: a racer in the air above a gap overlaps nothing.
var _solids: HazardField = null
## Where along the route the reaches of the solid proxies lie (`RaceCourse.reach_start` to
## `reach_end`), merged into ranges that neither overlap nor touch, in their order. Every box
## of a proxy lies inside its reach at every tick, so a racer whose volume meets none of these
## ranges overlaps no proxy, and `observe` does not ask `_solids` (which would answer `NONE`).
var _reach_from: PackedFloat64Array = PackedFloat64Array()
var _reach_to: PackedFloat64Array = PackedFloat64Array()
var _half_length: float = 0.0
var _half_width: float = 0.0
## The copy of the motion and the progress of the racer after the last observed step.
var _racer: RacerState = RacerState.new()
var _previous_s: float = 0.0
var _was_recovering: bool = false
var _done: bool = false

var _countdown_ticks: int = 0
var _racing_ticks: int = 0
var _finished: bool = false
var _finish_tick: int = RacerState.NO_TICK
var _finish_fraction: float = 0.0
var _checkpoints: int = 0
var _checkpoints_in_order: bool = true
var _hits: int = 0
var _falls: int = 0
var _recoveries: int = 0
var _stalled_ticks: int = 0
var _overlap_ticks: int = 0
var _misplaced_recoveries: int = 0
var _hits_by_proxy: Dictionary[int, int] = {}
var _hashes: PackedInt64Array = PackedInt64Array()


## `slot` is the racer that is judged. The set-up must be the one of the race.
func _init(race_setup: RaceSetup, slot: int) -> void:
	_slot = slot
	_params = MovementParams.new(race_setup.movement, race_setup.config)
	_half_length = 0.5 * _params.racer_length
	_half_width = 0.5 * _params.racer_width
	_tracker = RaceProgressTracker.new(race_setup.course)
	var solids: Array[CollisionProxy] = []
	for proxy: CollisionProxy in race_setup.course.build_proxies():
		if not proxy.is_gap():
			solids.append(proxy)
	_solids = HazardField.new(solids, race_setup.config)
	var reaches: Array[PackedFloat64Array] = []
	for proxy: CollisionProxy in solids:
		reaches.append(PackedFloat64Array([RaceCourse.reach_start(proxy),
				RaceCourse.reach_end(proxy)]))
	reaches.sort_custom(func(first: PackedFloat64Array, second: PackedFloat64Array) -> bool:
		return first[0] < second[0])
	for reach: PackedFloat64Array in reaches:
		var last: int = _reach_to.size() - 1
		if last >= 0 and reach[0] <= _reach_to[last]:
			_reach_to[last] = maxf(_reach_to[last], reach[1])
		else:
			_reach_from.append(reach[0])
			_reach_to.append(reach[1])


## Looks at the race after one step. `events` is what that step returned. It copies the motion
## and the progress of its racer alone (`RaceSimulation.copy_racer_to`), not the whole state.
func observe(simulation: RaceSimulation, events: Array[RaceEvent]) -> void:  # MUTATION PROBE
	var started: int = Time.get_ticks_usec()
	_probed_observe(simulation, events)
	SimHash.probe[13] += 1
	SimHash.probe[14] += Time.get_ticks_usec() - started


func _probed_observe(simulation: RaceSimulation, events: Array[RaceEvent]) -> void:  # MUTATION PROBE
	if _done:
		return
	var racer: RacerState = _racer
	if not simulation.copy_racer_to(_slot, racer):
		return
	var next_tick: int = simulation.get_tick()
	var start_tick: int = simulation.get_start_tick()
	var tick: int = next_tick - 1
	var motion: MotionState = racer.motion
	if tick < start_tick:
		_countdown_ticks += 1
	else:
		_racing_ticks += 1
		for event: RaceEvent in events:
			if event.actor_slot == _slot:
				_note(event, racer)
		var recovering: bool = motion.recovery != MotionState.Recovery.NONE
		if recovering and not _was_recovering:
			_recoveries += 1
		_was_recovering = recovering
		if motion.s <= _previous_s:
			_stalled_ticks += 1
		# The last range of `_reach_from` that starts before the front of the racer: if it ends
		# behind its rear, so does every range before it, and no proxy is near.
		var place: int = _reach_from.bsearch(motion.s + _half_length, true) - 1
		if (place >= 0 and _reach_to[place] > motion.s - _half_length
				and _solids.overlap_at(motion.route_id, next_tick - start_tick, motion.s,
				motion.lateral, motion.height, _half_length, _half_width,
				_params.body_height(motion.low_profile)) != HazardField.NONE):
			_overlap_ticks += 1
	_previous_s = motion.s
	if racer.finished:
		_finished = true
		_finish_tick = racer.finish_tick
		_finish_fraction = racer.finish_fraction
	_done = _finished or simulation.get_phase() == RaceState.Phase.ENDED
	if _done or next_tick % HASH_INTERVAL_TICKS == 0:
		_hashes.append(simulation.state_hash())


func _note(event: RaceEvent, racer: RacerState) -> void:
	match event.type:
		RaceEvents.CHECKPOINT_PASSED:
			_checkpoints += 1
			if roundi(event.magnitude) != _checkpoints:
				_checkpoints_in_order = false
		RaceEvents.HIT:
			_hits += 1
			var proxy_id: int = roundi(event.magnitude)
			_hits_by_proxy[proxy_id] = _hits_by_proxy.get(proxy_id, 0) + 1
		RaceEvents.FELL:
			_falls += 1
			var gap_id: int = roundi(event.magnitude)
			_hits_by_proxy[gap_id] = _hits_by_proxy.get(gap_id, 0) + 1
			if (racer.motion.s > _previous_s
					or racer.motion.s > _tracker.gate_s(racer.stage_index)):
				_misplaced_recoveries += 1


## True once the racer has finished or the race has ended: `observe` then changes nothing.
func is_done() -> bool:
	return _done


func has_finished() -> bool:
	return _finished


## The state hashes that were taken: after every `HASH_INTERVAL_TICKS`-th tick and at the end.
func get_hashes() -> PackedInt64Array:
	return _hashes.duplicate()


## How often each proxy hit the racer or made it fall, by proxy id.
func get_hits_by_proxy() -> Dictionary[int, int]:
	return _hits_by_proxy.duplicate()


## Why this run alone is not a clean finish. Empty if it is one.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if _countdown_ticks == 0:
		found.append("the run was not observed from the first countdown tick")
	if not _finished:
		found.append("the racer did not cross the finish gate")
	if _checkpoints != _tracker.stage_count() - 1 or not _checkpoints_in_order:
		found.append("checkpoints passed in order: %d of %d"
				% [_checkpoints, _tracker.stage_count() - 1])
	if _hits > 0:
		found.append("hits: %d" % _hits)
	if _falls > 0:
		found.append("falls: %d" % _falls)
	if _recoveries > 0:
		found.append("recoveries: %d" % _recoveries)
	if _stalled_ticks > 0:
		found.append("racing ticks without progress: %d" % _stalled_ticks)
	if _overlap_ticks > 0:
		found.append("ticks that end inside a proxy: %d" % _overlap_ticks)
	return found


## Why the race is not a clean finish, with the second run of the same set-up and inputs and
## the number of errors that the engine logged during both. Empty if it is one.
func verdict(repeat: CleanFinishChecker, engine_errors: int) -> PackedStringArray:
	var found: PackedStringArray = problems()
	if repeat == null or repeat.get_hashes() != _hashes or _hashes.is_empty():
		found.append("the second run does not give the same state hashes")
	if engine_errors != 0:
		found.append("engine errors: %d" % engine_errors)
	return found


## The measured values of the run, for a log line.
func summary() -> Dictionary[String, Variant]:
	return {
		"slot": _slot,
		"countdown_ticks": _countdown_ticks,
		"racing_ticks": _racing_ticks,
		"finished": _finished,
		"finish_tick": _finish_tick,
		"finish_fraction": _finish_fraction,
		"checkpoints": _checkpoints,
		"checkpoints_in_order": _checkpoints_in_order,
		"hits": _hits,
		"falls": _falls,
		"recoveries": _recoveries,
		"stalled_ticks": _stalled_ticks,
		"overlap_ticks": _overlap_ticks,
		"misplaced_recoveries": _misplaced_recoveries,
		"hash_samples": _hashes.size(),
		"final_hash": SimHash.to_hex(_hashes[_hashes.size() - 1]) if not _hashes.is_empty()
				else "",
	}
