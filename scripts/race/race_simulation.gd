class_name RaceSimulation
extends RefCounted
## The authoritative race (docs/ARCHITECTURE.md section 4.6; docs/TECHNICAL_PLAN.md TD-033): no
## node, no clock, no global random source. The host steps it once per tick. A client steps
## its own copy to predict and to replay after a correction. A step reads the state, the data
## converted at set-up and the inputs it is given, and nothing else (R3).
##
## Tick 0 is the first tick of the countdown. The countdown lasts `get_start_tick()` ticks, in
## which nobody moves and every press is dropped. The tick with that number is the first
## racing tick. Proxies and their schedules follow the race time, `tick - get_start_tick()`.
## The race ends in the tick in which the last racer finishes, or in the last tick of the hard
## limit; after that a step changes nothing.

## The first value of the bytes of `snapshot()`. It changes with the byte layout.
const SNAPSHOT_VERSION: int = 1

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)

var _is_set_up: bool = false
var _setup_problems: PackedStringArray = PackedStringArray()
var _state: RaceState = RaceState.new()
var _params: MovementParams = null
var _integrator: MovementIntegrator = null
var _hazards: HazardField = null
var _tracker: RaceProgressTracker = null
## Per stage: the anchors that a racer of that stage may use, the ones that do not lie beyond
## the gate that ends the stage (TD-005).
var _stage_anchors: Array[Array] = []
var _multipliers: PackedFloat64Array = PackedFloat64Array()
var _limit_ticks: int = 0
var _report: StepReport = StepReport.new()
var _no_input: InputFrame = InputFrame.new()


## Builds the race. Returns `ERR_INVALID_PARAMETER` and stays unusable if the set-up has a
## problem (`get_setup_problems`).
func setup(race_setup: RaceSetup) -> Error:
	_is_set_up = false
	_setup_problems = PackedStringArray(["the set-up is missing"])
	if race_setup == null:
		return ERR_INVALID_PARAMETER
	_setup_problems = race_setup.problems()
	if not _setup_problems.is_empty():
		return ERR_INVALID_PARAMETER
	var course: RaceCourse = race_setup.course
	_hazards = HazardField.new(course.build_proxies(), race_setup.config)
	for problem: String in _hazards.problems():
		_setup_problems.append("course: %s" % problem)
	if not _setup_problems.is_empty():
		return ERR_INVALID_PARAMETER
	_params = MovementParams.new(race_setup.movement, race_setup.config)
	_integrator = MovementIntegrator.new(_params)
	_tracker = RaceProgressTracker.new(course)
	_stage_anchors.clear()
	for stage: int in _tracker.stage_count():
		var usable: Array[RecoveryAnchor] = []
		for anchor: RecoveryAnchor in course.anchors:
			if anchor.s <= _tracker.gate_s(stage):
				usable.append(RecoveryAnchor.create(anchor.route_id, anchor.s, anchor.lane))
		_stage_anchors.append(usable)
	_limit_ticks = race_setup.config.seconds_to_ticks(course.time_limit_seconds)
	_multipliers = PackedFloat64Array()
	_state = RaceState.new()
	_state.match_id = race_setup.match_id
	_state.race_id = race_setup.race_id
	_state.start_tick = race_setup.config.seconds_to_ticks(course.countdown_seconds)
	_state.next_event_id = race_setup.first_event_id
	for index: int in race_setup.racer_slots.size():
		var racer: RacerState = RacerState.new()
		racer.slot = race_setup.racer_slots[index]
		var lane: int = course.start_lanes[racer.slot]
		racer.motion.reset_to_lane(lane, _params.lane_center(lane))
		_state.racers.append(racer)
		_multipliers.append(1.0 if race_setup.speed_multipliers.is_empty()
				else race_setup.speed_multipliers[index])
	_state.ranking = RaceProgressTracker.rank(_state.racers)
	_is_set_up = true
	return OK


## Why the last `setup` failed. Empty after a set-up that worked.
func get_setup_problems() -> PackedStringArray:
	return _setup_problems.duplicate()


## The number of ticks stepped so far: the next step simulates the tick with this number.
func get_tick() -> int:
	return _state.tick


## The first racing tick: the length of the countdown in ticks.
func get_start_tick() -> int:
	return _state.start_tick


## The hard limit of the race time in ticks, counted from the first racing tick.
func get_limit_ticks() -> int:
	return _limit_ticks


## The tunables of the movement as this race converted them at set-up; null before it.
func get_params() -> MovementParams:
	return _params


## Advances exactly one tick. `inputs[slot]` is the input of that racer for the tick being
## simulated; a missing entry, null, or a frame of another tick is no input. Returns the
## events of this tick in the order of `RaceEvents.ORDER`.
func step(inputs: Array[InputFrame]) -> Array[RaceEvent]:
	var events: Array[RaceEvent] = []
	if not _is_set_up or _state.phase == RaceState.Phase.ENDED:
		return events
	var tick: int = _state.tick
	if tick < _state.start_tick:
		_state.tick = tick + 1
		return events
	var racing_tick: int = tick - _state.start_tick
	# One list per type of `RaceEvents.ORDER`; the ids are given when the tick is complete.
	var pending: Array[Array] = []
	for index: int in RaceEvents.ORDER.size():
		pending.append([])
	if racing_tick == 0:
		_state.phase = RaceState.Phase.RACING
		pending[0].append(_event(RaceEvents.RACE_STARTED, tick, -1))
	var finishers: Array[RacerState] = []
	var unfinished: int = 0
	for index: int in _state.racers.size():
		var racer: RacerState = _state.racers[index]
		var motion: MotionState = racer.motion
		var input: InputFrame = _no_input
		# A racer that has finished takes no input and runs out to a stop.
		var multiplier: float = 0.0
		if not racer.finished:
			multiplier = _multipliers[index]
			if racer.slot < inputs.size():
				var given: InputFrame = inputs[racer.slot]
				if given != null and given.tick == tick:
					input = given
		var s0: float = motion.s
		var recovery_before: MotionState.Recovery = motion.recovery
		var anchors: Array[RecoveryAnchor] = _stage_anchors[racer.stage_index]
		var bits: int = _integrator.step_on_course(motion, input, multiplier, racing_tick,
				_hazards, anchors, _report)
		if (bits & _HARM) != 0:
			_add_harm(pending, bits, tick, racer.slot)
		if (bits & MovementIntegrator.RECOVERY_ENDED) != 0:
			var recovered: RaceEvent = _event(RaceEvents.RECOVERED, tick, racer.slot)
			recovered.magnitude = float(_report.proxy_id)
			recovered.context_tags.append(_recovery_tag(recovery_before))
			pending[4].append(recovered)
		if racer.finished:
			continue
		var crossed: int = _tracker.advance(racer, s0, tick)
		var checkpoints: int = crossed - 1 if racer.finished else crossed
		for back: int in range(checkpoints, 0, -1):
			var passed: RaceEvent = _event(RaceEvents.CHECKPOINT_PASSED, tick, racer.slot)
			passed.magnitude = float(racer.checkpoints_passed - back + 1)
			pending[1].append(passed)
		if racer.finished:
			# Finish order inside a tick: the smaller crossing fraction first, then the slot.
			var place: int = finishers.size()
			while place > 0 and racer.finish_fraction < finishers[place - 1].finish_fraction:
				place -= 1
			finishers.insert(place, racer)
		else:
			unfinished += 1
	_state.ranking = RaceProgressTracker.rank(_state.racers)
	for passed: RaceEvent in pending[1]:
		passed.place_after = _state.place_of(passed.actor_slot)
	for racer: RacerState in finishers:
		var finish: RaceEvent = _event(RaceEvents.FINISHED, tick, racer.slot)
		finish.place_after = _state.place_of(racer.slot)
		finish.magnitude = (float(racing_tick) + racer.finish_fraction) * _params.tick_seconds
		pending[5].append(finish)
	if unfinished == 0 or racing_tick + 1 >= _limit_ticks:
		_state.phase = RaceState.Phase.ENDED
		var ended: RaceEvent = _event(RaceEvents.RACE_ENDED, tick, -1)
		ended.context_tags.append(RaceEvents.TAG_ALL_FINISHED if unfinished == 0
				else RaceEvents.TAG_TIME_LIMIT)
		pending[6].append(ended)
		for racer: RacerState in _state.racers:
			racer.did_not_finish = not racer.finished
	for of_type: Array in pending:
		for event: RaceEvent in of_type:
			event.event_id = _state.next_event_id
			_state.next_event_id += 1
			events.append(event)
	_state.tick = tick + 1
	return events


## Copies the state after the last step into an object that the caller owns.
func copy_state_to(target: RaceState) -> void:
	target.copy_from(_state)


## The complete state in a canonical byte layout: equal states give equal bytes. The bytes
## start with `SNAPSHOT_VERSION`.
func snapshot() -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(SNAPSHOT_VERSION)
	_state.write_to(writer)
	return writer.to_bytes()


## Takes the state of a snapshot of a race with the same set-up. Returns `ERR_UNCONFIGURED`
## before a set-up, and `ERR_INVALID_DATA` for bytes that are not a snapshot of this race:
## another version, another match or race, another countdown, other racers, a stage that the
## course does not have, a ranking that is not every racer once, a phase that does not fit the
## tick, a negative tick or event id, or bytes that end early or go on. The state is then
## unchanged. The motion of a racer is taken as it is (section 4.10 of the architecture).
func restore(snapshot_bytes: PackedByteArray) -> Error:
	if not _is_set_up:
		return ERR_UNCONFIGURED
	var reader: CanonicalReader = CanonicalReader.new(snapshot_bytes)
	var restored: RaceState = RaceState.new()
	if reader.read_s32() != SNAPSHOT_VERSION or not restored.read_from(reader):
		return ERR_INVALID_DATA
	if (not reader.is_at_end() or restored.match_id != _state.match_id
			or restored.race_id != _state.race_id or restored.start_tick != _state.start_tick
			or restored.tick < 0 or restored.next_event_id < 0
			or restored.racers.size() != _state.racers.size()):
		return ERR_INVALID_DATA
	# The countdown is over once the first racing tick, the one numbered `start_tick`, is done.
	var in_countdown: bool = restored.tick <= restored.start_tick
	if (restored.phase == RaceState.Phase.COUNTDOWN) != in_countdown:
		return ERR_INVALID_DATA
	for index: int in restored.racers.size():
		var racer: RacerState = restored.racers[index]
		if (racer.slot != _state.racers[index].slot or racer.stage_index < 0
				or racer.stage_index >= _tracker.stage_count()
				or restored.ranking.count(racer.slot) != 1):
			return ERR_INVALID_DATA
	_state = restored
	return OK


## Project-owned integer hash of the bytes of `snapshot()`; the determinism tests compare it.
func state_hash() -> int:
	return SimHash.hash_bytes(snapshot())


func _event(type: StringName, tick: int, actor_slot: int) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.match_id = _state.match_id
	event.race_id = _state.race_id
	event.tick = tick
	event.type = type
	event.actor_slot = actor_slot
	return event


## The `hit` or the `fell` of a racer, from what the integrator reported for this tick.
func _add_harm(pending: Array[Array], bits: int, tick: int, slot: int) -> void:
	if (bits & MovementIntegrator.FELL) != 0:
		var fell: RaceEvent = _event(RaceEvents.FELL, tick, slot)
		fell.magnitude = float(_report.proxy_id)
		pending[3].append(fell)
		return
	var hit: RaceEvent = _event(RaceEvents.HIT, tick, slot)
	hit.magnitude = float(_report.proxy_id)
	hit.context_tags.append(RaceEvents.TAG_MAJOR if (bits & MovementIntegrator.HIT_MAJOR) != 0
			else RaceEvents.TAG_MINOR)
	var index: int = _hazards.index_of(_report.proxy_id)
	if index != HazardField.NONE:
		hit.context_tags.append(_hazards.kind_tag_at(index))
	pending[2].append(hit)


func _recovery_tag(recovery: MotionState.Recovery) -> StringName:
	match recovery:
		MotionState.Recovery.MAJOR:
			return RaceEvents.TAG_MAJOR
		MotionState.Recovery.FALL:
			return RaceEvents.TAG_FALL
	return RaceEvents.TAG_MINOR
