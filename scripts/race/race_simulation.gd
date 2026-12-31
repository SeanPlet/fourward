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
##
## Every FLOW reward is decided inside `step` (docs/FLOW_SYSTEM.md): per racer, `FlowEconomy`
## judges the BOOST press and a release of E before the movement, and a JUMP_CONTEXT press of a
## racer in the air after a marked launch goes to its windows first (`take_air_press`, 01
## "Inputs"); the strongest multiplier drives the movement over the ramps of the launches, a hit
## or a fall applies the crash rules, then `SkillActionValidator` judges and resolves the perfect
## actions, the Powerstep transitions and the launch of the racer and the grants of the tick are
## decided, the skid, the mini-turbo and the boost run down and a finish resets the transient FLOW
## state. On a course with rails or technical connectors the movement keeps the rail of each racer
## in its `GrindState`, the JUMP_CONTEXT press of a racer on a rail is the grind hop before any
## window of a launch, and the validator judges the rail grind and the perfect route transition
## after the launch (docs/FLOW_SYSTEM.md section 20; TD-058). In a race with more than one racer
## the slipstream of every racer is decided after all of them have moved, from their states at
## the end of the tick, so that the order of the racers changes nothing: `SlipstreamJudge` says
## who drafts a rival, and the draft earns passive FLOW (docs/FLOW_SYSTEM.md section 21; TD-059).

## The first value of the bytes of `snapshot()` of a race with more than one racer. It changes
## with the byte layout: 2 since the FLOW state is part of `RacerState` (TD-047), 3 since the
## skill attempts are (TD-048), 4 since the Powerstep state and the Powerstep flag of an attempt
## are (TD-049), 5 since the launch of a racer is (TD-050), 6 since its mapped progress across
## routes is (TD-057), 7 since its grind is (TD-058), 8 since the slipstream of each racer of a
## race with rivals is (TD-059).
const SNAPSHOT_VERSION: int = 8
## The first value of the bytes of `snapshot()` of a race of one racer. Such a race has no rival
## and no slipstream: its bytes keep the layout of version 7 and, with it, that version, so the
## state hash of a solo race is the one that it was before the slipstream (TD-059). The next
## change of the layout of every race gives both kinds of race one version again.
const SOLO_SNAPSHOT_VERSION: int = 7

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## The events of a movement that may start a perfect action.
const _ACTIONS: int = MovementIntegrator.LANE_CHANGE_STARTED | MovementIntegrator.SLIDE_STARTED

var _is_set_up: bool = false
var _setup_problems: PackedStringArray = PackedStringArray()
var _state: RaceState = RaceState.new()
var _params: MovementParams = null
var _integrator: MovementIntegrator = null
var _hazards: HazardField = null
var _tracker: RaceProgressTracker = null
## Per stage: the anchors that a racer of that stage may use, the ones that do not lie beyond
## the gate that ends the stage (TD-005), on a branch by `RouteGraph.anchor_usable` (TD-057).
var _stage_anchors: Array[Array] = []
## The routes of the course: route 0 and its branches.
var _route_count: int = 1
var _scales: PackedFloat64Array = PackedFloat64Array()
var _limit_ticks: int = 0
var _report: StepReport = StepReport.new()
var _no_input: InputFrame = InputFrame.new()
var _flow: FlowEconomy = null
var _validator: SkillActionValidator = null
## The ramps of the marked launches of the course for the movement; null without a launch.
var _ground: GroundProfile = null
## True on a course with a rail or a technical connector: the grind of every racer is kept in
## step and judged (TD-058). On every other course the movement and the bytes of a racer are the
## ones of a course without rails.
var _grinds: bool = false
## The input of a racer for its movement in a tick in which a window of its launch took the
## JUMP_CONTEXT press: the input without that press.
var _air_input: InputFrame = InputFrame.new()
var _skill_log: SkillLog = SkillLog.new(1)
## The slipstream of the race (TD-059); null in a race of one racer, which has no rival: nothing
## of it then runs in a step and nothing of it is in the bytes.
var _slipstream: SlipstreamJudge = null
## The motions of the racers that still race at the end of the tick being stepped: the sources
## of a draft. Filled by the loop of the racers of a race with a slipstream.
var _draft_sources: Array[MotionState] = []
## The position along its route of each source, after its movement of the tick, and the two
## bounds of the forward gap of the tunables: `_judge_drafts` asks the judge only for a racer
## with a source inside that gap.
var _source_s: PackedFloat64Array = PackedFloat64Array()
var _draft_min_gap: float = 0.0
var _draft_max_gap: float = 0.0
## The first value of the bytes of this race: `snapshot_version_of` its number of racers.
var _version: int = SNAPSHOT_VERSION
## The place in `RaceEvents.ORDER` of the type of each `FlowChange.Kind`.
var _flow_order: PackedInt32Array = PackedInt32Array()
## Grants handed to `submit_skill_event` for the next step: the slot and the grant.
var _queued_slots: PackedInt32Array = PackedInt32Array()
var _queued_events: Array[SkillEvent] = []
## One list per type of `RaceEvents.ORDER` for the events of the tick being stepped. Built once
## and emptied at the end of every step, so that a step allocates no list per type.
var _pending: Array[Array] = []
## The events in the lists of `_pending`, counted by `_event`.
var _pending_count: int = 0


## Builds the race. Returns `ERR_INVALID_PARAMETER` and stays unusable if the set-up has a
## problem (`get_setup_problems`).
func setup(race_setup: RaceSetup) -> Error:  # MUTATION PROBE
	var started: int = Time.get_ticks_usec()
	var outcome: Error = _probed_setup(race_setup)
	SimHash.probe[11] += 1
	SimHash.probe[12] += Time.get_ticks_usec() - started
	return outcome


func _probed_setup(race_setup: RaceSetup) -> Error:  # MUTATION PROBE
	_is_set_up = false
	_setup_problems = PackedStringArray(["the set-up is missing"])
	if race_setup == null:
		return ERR_INVALID_PARAMETER
	_setup_problems = race_setup.problems()
	if not _setup_problems.is_empty():
		return ERR_INVALID_PARAMETER
	var course: RaceCourse = race_setup.course
	var proxies: Array[CollisionProxy] = course.build_proxies()
	_hazards = HazardField.new(proxies, race_setup.config)
	for problem: String in _hazards.problems():
		_setup_problems.append("course: %s" % problem)
	if not _setup_problems.is_empty():
		return ERR_INVALID_PARAMETER
	_params = MovementParams.new(race_setup.movement, race_setup.config)
	# A course of one route has no graph and no network: its movement is the one of a single
	# route (TD-057).
	var graph: RouteGraph = RouteGraph.new(course) if not course.routes.is_empty() else null
	_route_count = course.route_count()
	_integrator = MovementIntegrator.new(_params,
			graph.build_network() if graph != null else null, course.build_rail_field())
	_tracker = RaceProgressTracker.new(course, graph)
	_stage_anchors.clear()
	for stage: int in _tracker.stage_count():
		var usable: Array[RecoveryAnchor] = []
		for anchor: RecoveryAnchor in course.anchors:
			if (anchor.s <= _tracker.gate_s(stage) if anchor.route_id == 0 or graph == null
					else graph.anchor_usable(anchor, stage)):
				usable.append(RecoveryAnchor.create(anchor.route_id, anchor.s, anchor.lane))
		_stage_anchors.append(usable)
	_limit_ticks = race_setup.config.seconds_to_ticks(course.time_limit_seconds)
	var flow_config: FlowConfig = (race_setup.flow if race_setup.flow != null
			else FlowConfig.new())
	_skill_log = SkillLog.new(flow_config.skill_log_capacity)
	_flow = FlowEconomy.new(flow_config, race_setup.config, race_setup.race_id, _skill_log)
	_validator = SkillActionValidator.new(course.opportunity_set, _hazards, _params, _flow,
			race_setup.config, race_setup.race_id, course.rails, course.rail_transfers,
			course.connectors)
	_ground = _validator.ground()
	_grinds = _validator.judges_rails()
	var racer_count: int = race_setup.racer_slots.size()
	_version = snapshot_version_of(racer_count)
	_slipstream = null
	if RaceState.writes_drafts(racer_count):
		_slipstream = SlipstreamJudge.new(_flow, race_setup.config, race_setup.race_id, proxies,
				_hazards)
	_draft_sources.clear()
	_source_s.clear()
	_draft_min_gap = flow_config.draft_min_gap_m
	_draft_max_gap = flow_config.draft_max_gap_m
	_flow_order = PackedInt32Array()
	for type: StringName in RaceEvents.FLOW_TYPES:
		_flow_order.append(RaceEvents.order_of(type))
	_queued_slots = PackedInt32Array()
	_queued_events.clear()
	_pending.clear()
	for index: int in RaceEvents.ORDER.size():
		_pending.append([])
	_pending_count = 0
	_scales = PackedFloat64Array()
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
		_scales.append(1.0 if race_setup.speed_scales.is_empty()
				else race_setup.speed_scales[index])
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


## The first value of the bytes of a snapshot of a race of this many racers: `SNAPSHOT_VERSION`
## with rivals, `SOLO_SNAPSHOT_VERSION` for one racer (TD-059).
static func snapshot_version_of(racer_count: int) -> int:
	return SNAPSHOT_VERSION if RaceState.writes_drafts(racer_count) else SOLO_SNAPSHOT_VERSION


## The tunables of the FLOW economy of this race (a copy made at set-up); null before it.
func get_flow_config() -> FlowConfig:
	return _flow.get_config() if _flow != null else null


## Copies of the records of the skill log, oldest first (docs/FLOW_SYSTEM.md). The log is part
## of no state and no hash; a restore discards the records of the ticks that it undoes.
func get_skill_log() -> Array[SkillLogEntry]:
	return _skill_log.entries()


## Records of the skill log that newer ones have replaced because the log was full.
func get_skill_log_dropped() -> int:
	return _skill_log.dropped_count()


## The test entry point of the FLOW economy (docs/FLOW_SYSTEM.md): queues a grant for the racer
## of `slot`, which the next `step` decides after the movement of that racer, in the order of
## submission. It is refused there if the race is not racing, the racer has finished or the race
## has no such racer. The skill sources of Phase 02 decide their grants inside the step; no
## request of a client reaches this function.
func submit_skill_event(slot: int, event: SkillEvent) -> void:
	if not _is_set_up:
		return
	_queued_slots.append(slot)
	_queued_events.append(event)


## Advances exactly one tick. `inputs[slot]` is the input of that racer for the tick being
## simulated; a missing entry, null, or a frame of another tick is no input. Returns the
## events of this tick in the order of `RaceEvents.ORDER`.
func step(inputs: Array[InputFrame]) -> Array[RaceEvent]:  # MUTATION PROBE
	var started: int = Time.get_ticks_usec()
	var stepped: Array[RaceEvent] = _probed_step(inputs)
	var slot: int = 3 if _state.racers.size() == 1 else 18
	SimHash.probe[slot] += 1
	SimHash.probe[slot + 1] += Time.get_ticks_usec() - started
	return stepped


func _probed_step(inputs: Array[InputFrame]) -> Array[RaceEvent]:  # MUTATION PROBE
	var events: Array[RaceEvent] = []
	if not _is_set_up:
		return events
	var tick: int = _state.tick
	if _state.phase == RaceState.Phase.ENDED or tick < _state.start_tick:
		_refuse_queued(tick, SkillLog.REASON_NOT_RACING)
		if _state.phase != RaceState.Phase.ENDED:
			_state.tick = tick + 1
		return events
	var racing_tick: int = tick - _state.start_tick
	# One list per type of `RaceEvents.ORDER`, empty here; the ids are given when the tick is
	# complete.
	var pending: Array[Array] = _pending
	if racing_tick == 0:
		_state.phase = RaceState.Phase.RACING
		pending[0].append(_event(RaceEvents.RACE_STARTED, tick, -1))
	var finishers: Array[RacerState] = []
	var unfinished: int = 0
	var drafting: bool = _slipstream != null
	if drafting:
		_draft_sources.clear()
		_source_s.clear()
	for index: int in _state.racers.size():
		var racer: RacerState = _state.racers[index]
		var motion: MotionState = racer.motion
		var flow: FlowComponent = racer.flow
		var input: InputFrame = _no_input
		# A racer that has finished takes no input, has no FLOW turn and runs out to a stop.
		var racing: bool = not racer.finished
		var multiplier: float = 0.0
		_flow.begin(tick, racer.slot)
		if racing:
			if racer.slot < inputs.size():
				var given: InputFrame = inputs[racer.slot]
				if given != null and given.tick == tick:
					input = given
			_flow.before_movement(flow, input, motion.recovery_ticks_left > 0)
			multiplier = _scales[index] * _flow.speed_multiplier(flow)
			# 01 "Inputs": in the air after a marked launch a JUMP_CONTEXT press goes to the
			# windows of the launch first; a press that one of them took does not reach the
			# movement, so it buffers no jump. The grind hop comes before both: the press of a
			# racer on a rail is not offered to the windows and reaches the movement, which
			# hops (TD-058).
			if (racer.launch.launch_id != LaunchState.NONE
					and (input.pressed & InputFrame.JUMP_CONTEXT) != 0
					and motion.mode != MotionState.Mode.GRINDING):
				if _validator.take_air_press(tick, racer.slot, racer.launch, flow):
					_air_input.tick = input.tick
					_air_input.pressed = input.pressed & ~InputFrame.JUMP_CONTEXT
					_air_input.held = input.held
					input = _air_input
				_add_flow_events(pending, tick, racer.slot, _validator.launch_changes())
		var s0: float = motion.s
		# What the validator needs of the motion before the tick (`MotionState.is_protected()`,
		# inlined: this runs for every racer in every tick).
		var lateral0: float = motion.lateral
		var protected0: bool = motion.recovery_ticks_left > 0 or motion.protection_ticks_left > 0
		var recovery_before: MotionState.Recovery = motion.recovery
		var anchors: Array[RecoveryAnchor] = _stage_anchors[racer.stage_index]
		var bits: int = _integrator.step_on_course(motion, input, multiplier, racing_tick,
				_hazards, anchors, _report, _ground, racer.grind if _grinds else null)
		if (bits & MovementIntegrator.ROUTE_CHANGED) != 0:
			# The start of the tick in the frame of the route that the racer is on now, for
			# everything below that measures the movement of the tick (TD-057).
			s0 = _report.mapped_start_s
			lateral0 += _integrator.get_network().lateral_shift_at(_report.connector_index)
		if (bits & _HARM) != 0:
			_add_harm(pending, bits, tick, racer.slot)
			if racing:
				_flow.crash(flow, _crash_cause(bits))
		if (bits & MovementIntegrator.RECOVERY_ENDED) != 0:
			var recovered: RaceEvent = _event(RaceEvents.RECOVERED, tick, racer.slot)
			recovered.magnitude = float(_report.proxy_id)
			recovered.context_tags.append(_recovery_tag(recovery_before))
			pending[4].append(recovered)
		var judged: bool = (racing and ((bits & _ACTIONS) != 0
				or racer.skills.resolved.has(0)))
		if judged:
			_validator.after_movement(tick, racing_tick, racer.slot, racer.skills, flow, motion,
					bits, s0, lateral0, protected0)
		if racing and (racer.launch.launch_id != LaunchState.NONE
				or (bits & MovementIntegrator.LAUNCHED) != 0):
			_validator.after_launch(tick, racer.slot, racer.launch, flow, motion, bits, s0,
					lateral0)
			_add_flow_events(pending, tick, racer.slot, _validator.launch_changes())
		# The rail and the route transition of the racer, on a course that has one (TD-058): a
		# finished racer keeps its grind in step and is paid nothing.
		if _grinds:
			_validator.after_grind(tick, racer.slot, racer.grind, flow, motion, bits, _report,
					racing)
			_add_flow_events(pending, tick, racer.slot, _validator.grind_changes())
		# The calls below that find nothing to do are not made: this runs for every racer in
		# every tick, and most ticks have no queued grant, no gate and no FLOW change.
		if not _queued_slots.is_empty():
			_decide_queued(racer, racing)
		if racing:
			_flow.after_movement(flow)
			var crossed: int = _tracker.advance(racer, s0, tick)
			var checkpoints: int = crossed - 1 if racer.finished else crossed
			for back: int in range(checkpoints, 0, -1):
				var passed: RaceEvent = _event(RaceEvents.CHECKPOINT_PASSED, tick, racer.slot)
				passed.magnitude = float(racer.checkpoints_passed - back + 1)
				pending[1].append(passed)
			if racer.finished:
				_flow.finish(flow)
				if racer.launch.launch_id != LaunchState.NONE:
					_validator.finish_launch(tick, racer.slot, racer.launch, flow)
					_add_flow_events(pending, tick, racer.slot, _validator.launch_changes())
				if _grinds:
					_validator.finish_grind(tick, racer.slot, racer.grind, flow)
					_add_flow_events(pending, tick, racer.slot, _validator.grind_changes())
				# Finish order inside a tick: the smaller crossing fraction first, then the slot.
				var place: int = finishers.size()
				while place > 0 and racer.finish_fraction < finishers[place - 1].finish_fraction:
					place -= 1
				finishers.insert(place, racer)
			else:
				unfinished += 1
				if drafting:
					_draft_sources.append(motion)
					_source_s.append(motion.s)
		var flow_changes: Array[FlowChange] = _flow.changes()
		if not flow_changes.is_empty():
			_add_flow_events(pending, tick, racer.slot, flow_changes)
		if judged:
			_add_flow_events(pending, tick, racer.slot, _validator.changes())
	if not _queued_slots.is_empty():
		_refuse_queued(tick, SkillLog.REASON_NO_SUCH_RACER)
	if drafting:
		_judge_drafts(pending, tick, racing_tick + 1)
	# A race of one racer ranks it first in every tick: its ranking, which set-up and every
	# restore make the slot of that racer, stays as it is.
	var ranking: PackedInt32Array = _state.ranking
	if (_state.racers.size() != 1 or ranking.size() != 1
			or ranking[0] != _state.racers[0].slot):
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
	# Most ticks have no event: then no list is looked at.
	if _pending_count > 0:
		for of_type: Array in pending:
			if of_type.is_empty():
				continue
			for event: RaceEvent in of_type:
				event.event_id = _state.next_event_id
				_state.next_event_id += 1
				events.append(event)
			of_type.clear()
		_pending_count = 0
	_state.tick = tick + 1
	return events


## Copies the state after the last step into an object that the caller owns.
func copy_state_to(target: RaceState) -> void:
	var started: int = Time.get_ticks_usec()  # MUTATION PROBE
	target.copy_from(_state)
	SimHash.probe[9] += 1  # MUTATION PROBE
	SimHash.probe[10] += Time.get_ticks_usec() - started  # MUTATION PROBE


## Copies the slot, the motion and the progress of the racer of `slot` after the last step into
## `target` (`RacerState.copy_progress_from`); its `flow` and `skills` keep what they held. For a
## reader of the motion and the progress alone, such as `CleanFinishChecker` in every tick: a
## fraction of the work of `copy_state_to`. Returns false, and changes nothing, if the race has
## no racer of that slot.
func copy_racer_to(slot: int, target: RacerState) -> bool:
	var racer: RacerState = _state.racer_of_slot(slot)
	if racer == null:
		return false
	target.copy_progress_from(racer)
	return true


## The phase of the race after the last step.
func get_phase() -> RaceState.Phase:
	return _state.phase


## The complete state in a canonical byte layout: equal states give equal bytes. The bytes
## start with the version of the layout: `SNAPSHOT_VERSION` for a race with more than one racer,
## whose bytes end with the slipstream of each racer; `SOLO_SNAPSHOT_VERSION` for a race of one
## racer (`snapshot_version_of`).
func snapshot() -> PackedByteArray:
	var started: int = Time.get_ticks_usec()  # MUTATION PROBE
	var writer: CanonicalWriter = CanonicalWriter.new()
	writer.write_s32(_version)
	_state.write_to(writer)
	var written: PackedByteArray = writer.to_bytes()  # MUTATION PROBE
	SimHash.probe[5] += 1  # MUTATION PROBE
	SimHash.probe[6] += Time.get_ticks_usec() - started  # MUTATION PROBE
	return written  # MUTATION PROBE (was: return writer.to_bytes())


## Takes the state of a snapshot of a race with the same set-up. Returns `ERR_UNCONFIGURED`
## before a set-up, and `ERR_INVALID_DATA` for bytes that are not a snapshot of this race:
## another version than the one that this race writes (snapshots of versions 1 to 6 included,
## TD-047 to TD-050, TD-057 and TD-058; version 7 for a race with more than one racer and version
## 8 for a race of one racer, TD-059), a slipstream that the rule cannot reach in this race
## (`SlipstreamJudge.belongs`; `DraftState.read_from` refuses one that no step can reach),
## another match or race, another countdown, other racers, a stage or a route that the course
## does not have, a ranking that is not every racer once, a phase that does not fit the tick, a
## negative tick or event id, a FLOW meter above the maximum, a paid key of another race or
## racer, a skill attempt of an opportunity that the course does not have or that starts after
## the tick, a Powerstep charge other than its chain up to `powerstep_max_transitions`, a
## mini-turbo of a tier that does not exist, a last qualified transition at or after the tick or
## of an opportunity that the course does not have, an open launch of a ramp that the course does
## not have or whose take-off or press lies at or after the tick (`LaunchState.read_from` refuses
## a launch that the validator cannot reach), a grind that does not fit the course or the motion
## of its racer (`_grind_belongs`; `GrindState.read_from` refuses one that no step can reach),
## or bytes that end early or go on. The state is then unchanged. The motion of a racer is taken
## as it is (section 4.10 of the architecture). The skill log drops its records of the restored
## tick and later.
func restore(snapshot_bytes: PackedByteArray) -> Error:  # MUTATION PROBE
	var started: int = Time.get_ticks_usec()
	var outcome: Error = _probed_restore(snapshot_bytes)
	SimHash.probe[7] += 1
	SimHash.probe[8] += Time.get_ticks_usec() - started
	return outcome


func _probed_restore(snapshot_bytes: PackedByteArray) -> Error:  # MUTATION PROBE
	if not _is_set_up:
		return ERR_UNCONFIGURED
	var reader: CanonicalReader = CanonicalReader.new(snapshot_bytes)
	var restored: RaceState = RaceState.new()
	if reader.read_s32() != _version or not restored.read_from(reader):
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
				or racer.motion.route_id < 0 or racer.motion.route_id >= _route_count
				or restored.ranking.count(racer.slot) != 1
				or racer.flow.meter > _flow.get_config().meter_max_flow):
			return ERR_INVALID_DATA
		for key: int in racer.flow.ledger_keys:
			var id: SkillActionId = SkillActionId.from_key(key)
			if id.race_id != restored.race_id or id.racer_slot != racer.slot:
				return ERR_INVALID_DATA
		var skills: SkillState = racer.skills
		for entry: int in skills.size():
			if (_validator.index_of(skills.opportunity_ids[entry]) < 0
					or skills.start_ticks[entry] > restored.tick):
				return ERR_INVALID_DATA
		if (not _powerstep_belongs(racer.flow.powerstep, restored.tick)
				or not _launch_belongs(racer.launch, restored.tick)
				or not _grind_belongs(racer.grind, racer.motion, restored.tick)):
			return ERR_INVALID_DATA
		if _slipstream != null and not _slipstream.belongs(racer.draft, racer.finished,
				maxi(0, restored.tick - restored.start_tick)):
			return ERR_INVALID_DATA
	_state = restored
	_skill_log.discard_from_tick(_state.tick)
	return OK


## Project-owned integer hash of the bytes of `snapshot()`; the determinism tests compare it.
func state_hash() -> int:
	SimHash.probe[17] += 1  # MUTATION PROBE
	return SimHash.hash_bytes(snapshot())


## A new event of the tick being stepped. Every event made here goes into a list of `_pending`.
func _event(type: StringName, tick: int, actor_slot: int) -> RaceEvent:
	_pending_count += 1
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


## The recovery that the hit or the fall of this tick starts, as a reason of the skill log.
func _crash_cause(bits: int) -> StringName:
	if (bits & MovementIntegrator.FELL) != 0:
		return SkillLog.REASON_FALL
	if (bits & MovementIntegrator.HIT_MAJOR) != 0:
		return SkillLog.REASON_MAJOR
	return SkillLog.REASON_MINOR


## Decides the queued grants of one racer, in the order of submission, and takes them from the
## queue: the economy decides them for a racing racer; a finished one refuses them.
func _decide_queued(racer: RacerState, racing: bool) -> void:
	if _queued_slots.is_empty():
		return
	var kept_slots: PackedInt32Array = PackedInt32Array()
	var kept_events: Array[SkillEvent] = []
	for index: int in _queued_slots.size():
		var event: SkillEvent = _queued_events[index]
		if _queued_slots[index] != racer.slot:
			kept_slots.append(_queued_slots[index])
			kept_events.append(event)
		elif racing:
			_flow.grant(racer.flow, event)
		else:
			_flow.refuse(event, SkillLog.REASON_FINISHED, racer.flow)
	_queued_slots = kept_slots
	_queued_events = kept_events


## Refuses every grant still in the queue with the reason, and empties the queue.
func _refuse_queued(tick: int, reason: StringName) -> void:
	if _queued_slots.is_empty():
		return
	for index: int in _queued_slots.size():
		_flow.begin(tick, _queued_slots[index])
		var racer: RacerState = _state.racer_of_slot(_queued_slots[index])
		_flow.refuse(_queued_events[index], reason, racer.flow if racer != null else null)
	_queued_slots = PackedInt32Array()
	_queued_events.clear()


## The events of FLOW changes of one racer in this tick.
func _add_flow_events(pending: Array[Array], tick: int, slot: int,
		changes: Array[FlowChange]) -> void:
	if changes.is_empty():
		return
	for change: FlowChange in changes:
		var event: RaceEvent = _event(RaceEvents.FLOW_TYPES[change.kind], tick, slot)
		event.magnitude = float(change.amount)
		event.context_tags.append(change.cause)
		if change.detail != &"":
			event.context_tags.append(change.detail)
		pending[_flow_order[change.kind]].append(event)


## The slipstream of every racer in this tick (TD-059), decided after all of them have moved:
## `end_tick` is the race time at the end of the tick. A racer that still races is judged
## against the racers that still race; one that finished in this tick ends its draft. The judge
## is asked only for a racer with a source inside the forward gap, by the same comparison that
## `SlipstreamJudge.verdict_among` starts with: for every other racer its answer is `NONE`, and
## most racers in most ticks have no rival there. A racer with that answer and with nothing open
## changes nothing.
func _judge_drafts(pending: Array[Array], tick: int, end_tick: int) -> void:
	for racer: RacerState in _state.racers:
		var draft: DraftState = racer.draft
		if racer.finished:
			if draft.verdict != DraftState.Verdict.NONE or draft.encounter_flow > 0:
				_slipstream.finish(tick, racer.slot, draft, racer.flow)
				_add_draft_events(pending, tick, racer.slot, _slipstream.changes())
			continue
		var verdict: DraftState.Verdict = DraftState.Verdict.NONE
		var s: float = racer.motion.s
		for source_s: float in _source_s:
			var gap: float = source_s - s
			if not (gap < _draft_min_gap or gap > _draft_max_gap):
				verdict = _slipstream.verdict_among(racer.motion, _draft_sources, end_tick)
				break
		if (verdict == DraftState.Verdict.NONE and draft.verdict == DraftState.Verdict.NONE
				and draft.encounter_flow == 0):
			continue
		_slipstream.advance(tick, racer.slot, draft, racer.flow, verdict)
		_add_draft_events(pending, tick, racer.slot, _slipstream.changes())


## The events of the slipstream changes of one racer in this tick. They are decided after the
## loop of the racers, so each event goes behind the last event of its type of a racer that is
## not later in the order of the racers: inside one type the events still follow the racer slot,
## and the events of one racer the order in which they happened.
func _add_draft_events(pending: Array[Array], tick: int, slot: int,
		changes: Array[FlowChange]) -> void:
	for change: FlowChange in changes:
		var event: RaceEvent = _event(RaceEvents.FLOW_TYPES[change.kind], tick, slot)
		event.magnitude = float(change.amount)
		event.context_tags.append(change.cause)
		if change.detail != &"":
			event.context_tags.append(change.detail)
		var of_type: Array = pending[_flow_order[change.kind]]
		var place: int = of_type.size()
		while place > 0 and (of_type[place - 1] as RaceEvent).actor_slot > slot:
			place -= 1
		of_type.insert(place, event)


## True if a restored Powerstep state fits this race: its charge is its chain up to the most
## transitions of a tier, its mini-turbo has a tier of the data, and its last qualified transition
## lies before `tick` and names an opportunity of the course.
func _powerstep_belongs(powerstep: PowerstepState, tick: int) -> bool:
	var most: int = _flow.get_config().powerstep_max_transitions
	if powerstep.charge != mini(powerstep.chain_count, most) or powerstep.turbo_tier > most:
		return false
	if not powerstep.has_chain():
		return true
	return (powerstep.last_qualified_tick < tick
			and _validator.index_of(powerstep.last_qualified_id) >= 0)


## True if a restored launch fits this race: none is open, or it is the launch of a ramp of the
## course whose take-off and taken or missed presses lie before `tick`. Its contact tick may lie
## ahead.
func _launch_belongs(launch: LaunchState, tick: int) -> bool:
	if launch.launch_id == LaunchState.NONE:
		return true
	if _validator.launch_index_of(launch.launch_id) < 0:
		return false
	for past: int in [launch.take_off_tick, launch.trick_tick, launch.landing_tick,
			launch.missed_tick]:
		if past >= tick:
			return false
	return true


## True if a restored grind fits this race and the motion of its racer (TD-058). On a course
## without a rail and without a technical connector nothing of it is set and the racer does not
## grind. Else the racer grinds exactly if it is on a rail, and that rail is one of its route; a
## transfer that runs leaves that rail; the rail of an undecided exit and an open transition are
## ones of the course; the entry tick and the last take-off lie before `tick`.
func _grind_belongs(grind: GrindState, motion: MotionState, tick: int) -> bool:
	var grinding: bool = motion.mode == MotionState.Mode.GRINDING
	if not _grinds:
		return grind.is_idle() and grind.jump_tick == GrindState.NONE and not grinding
	if grinding != grind.is_grinding():
		return false
	if grinding and _validator.rail_route(grind.rail_id) != motion.route_id:
		return false
	if (grind.transfer_id != GrindState.NONE
			and _validator.transfer_rail(grind.transfer_id) != grind.rail_id):
		return false
	if grind.exit_rail_id != GrindState.NONE and not _validator.has_rail(grind.exit_rail_id):
		return false
	if (grind.transition_id != GrindState.NONE
			and not _validator.has_transition(grind.transition_id)):
		return false
	return grind.entry_tick < tick and grind.jump_tick < tick
