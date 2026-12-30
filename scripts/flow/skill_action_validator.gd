class_name SkillActionValidator
extends RefCounted
## Perfect dodge, perfect slide and the qualified transition of a Powerstep (01 "Perfect actions",
## "Powerstep"; docs/FLOW_SYSTEM.md sections 14 and 15; docs/TECHNICAL_PLAN.md TD-048, TD-049).
## Inside `RaceSimulation.step`, after the movement of a racer and the crash rules, it matches the
## lane changes and slides that the racer started in the tick to the live skill opportunities of
## the course, judges each matched action once against its last safe initiation, and resolves
## every open attempt of the racer: a hit or a fall ends it unpaid; the clearance boundary pays an
## action that started inside the perfect window through `FlowEconomy.grant`. A lane change on the
## ground with E held is a skid (`FlowEconomy.start_skid`); matched to a dodge opportunity, it
## qualifies once its lane change has completed and the racer has cleared the hazard, if it
## started inside the challenge window and E has stayed down since it started (01 "Perfect
## actions": "Complete qualified transition while modifier held"): the Powerstep grant shares the
## reward group of the dodge and the chain gains one charge
## (`FlowEconomy.add_qualified_transition`). A release of E before that ends the Powerstep of the
## attempt, not its dodge. Every outcome is a record of the skill log with its reason. No node, no
## clock, no random source.
##
## The last safe initiation is computed, not fixed: from the racer's position at the start of the
## first tick of the action and its forward speed after that tick, held constant, the validator
## sweeps the racer volume of the action started 0, 1, 2 ... ticks later against the proxies of
## the opportunity with `HazardField.sweep_entry`, at the race ticks of their schedules. The last
## start that meets no proxy before the clearance boundary is the last safe initiation; the perfect
## window is the `seconds_to_ticks(perfect_window_seconds)` ticks up to and including it, the
## challenge window of a Powerstep the `seconds_to_ticks(powerstep_challenge_window_seconds)`.
##
## The aerial trick and the perfect landing of the marked launches (`SkillOpportunitySet.launches`;
## docs/FLOW_SYSTEM.md section 16; TD-050) are judged by a `LaunchJudge` that the validator owns:
## `take_air_press` before the movement, `after_launch` after it and `finish_launch` at the finish,
## with the outcomes `trick`, `perfect_landing` and `landing_penalty`.
##
## The rail grind of the rails and the perfect route transition of the rail transfers and of the
## technical connectors of the course (docs/FLOW_SYSTEM.md section 20; TD-058) are judged by a
## `GrindJudge` that the validator owns: `after_grind` after the launch of the tick and
## `finish_grind` at the finish, with the outcomes `rail_grind` and `route_transition`.

## The verdict of a matched action. Appended to, never renumbered: `SkillState` holds it.
enum Verdict { IN_WINDOW, EARLY, LATE }

const NO_TICK: int = -1
## The outcome of a record, and the tag of a `perfect_action` event, for each
## `SkillOpportunity.Action`.
const OUTCOME_PERFECT_DODGE: StringName = &"perfect_dodge"
const OUTCOME_PERFECT_SLIDE: StringName = &"perfect_slide"
const OUTCOMES: Array[StringName] = [OUTCOME_PERFECT_DODGE, OUTCOME_PERFECT_SLIDE]
## The outcome of a record of a lane change with E held (TD-049).
const OUTCOME_POWERSTEP: StringName = &"powerstep"
## Reasons of a record: paid (`granted`); accepted at a full meter, combo progress only; a second
## action on the opportunity, or a key already paid; safe outside the window; harmed (a hit or a
## fall) before the clearance boundary; no longer low, or back in a lane of the hazard, before it.
## A grant that the economy refuses for a full ledger or as invalid keeps the economy's reason.
const REASON_GRANTED: StringName = &"granted"
const REASON_METER_FULL_COMBO_ONLY: StringName = &"meter_full_combo_only"
const REASON_DUPLICATE: StringName = &"duplicate"
const REASON_OUTSIDE_WINDOW: StringName = &"outside_window"
const REASON_HIT: StringName = &"hit"
const REASON_NOT_CLEARED: StringName = &"not_cleared"
## Reasons of a Powerstep record only: qualified, its grant paying nothing because the perfect
## dodge of the same hazard paid the group (01 "Prevent double-dipping"); no live dodge
## opportunity matches the lane change; it started in the air; it started while the racer was
## protected after a recovery; E was released after the lane change started and before the
## transition qualified (TD-049 item 3). A qualified transition is `granted` (or
## `meter_full_combo_only`); `hit` also stands for a lane change that started in the tick of a
## hit or a fall.
const REASON_SHARED: StringName = &"shared"
const REASON_NO_OPPORTUNITY: StringName = &"no_opportunity"
const REASON_AIRBORNE: StringName = &"airborne"
const REASON_PROTECTED: StringName = &"protected"
const REASON_RELEASED: StringName = &"released"
## The outcomes of the records of a marked launch (TD-050), and the tags of its `perfect_action`
## events: the aerial trick, the perfect landing, and the landing penalty of a landing on the
## eligible landing surface without a perfect landing.
const OUTCOME_TRICK: StringName = &"trick"
const OUTCOME_PERFECT_LANDING: StringName = &"perfect_landing"
const OUTCOME_LANDING_PENALTY: StringName = &"landing_penalty"
## Reasons of the records of a launch beside `granted`, `meter_full_combo_only`, `duplicate`
## (a second press in a used window, or a key already paid), `outside_window` (a press outside
## both windows; for a penalty: the last such press came after the trick window), `hit` (a hit or
## a fall closed the launch) and `finished` (`SkillLog`): the launch resolved without a press in
## that window; the racer came down outside the eligible landing surface (no penalty).
const REASON_NO_PRESS: StringName = &"no_press"
const REASON_NOT_ELIGIBLE: StringName = &"not_eligible"
## The outcomes of the records of a rail and of a route transition (TD-058; `GrindJudge`), and the
## tags of their `perfect_action` events: the rail grind of a rail, and the perfect route
## transition of a rail transfer or of a technical connector.
const OUTCOME_RAIL_GRIND: StringName = &"rail_grind"
const OUTCOME_ROUTE_TRANSITION: StringName = &"route_transition"
## Reasons of those records beside `granted`, `meter_full_combo_only`, `duplicate`, `hit` (a hit
## knocked the racer off its rail, or came before it had landed), `finished`, `outside_window` (a
## lane press towards a rail transfer outside its window; a technical connector crossed in the air
## from a take-off before its window) and `not_cleared` (a hop cut a rail transfer short; a second
## technical connector was crossed before the landing): the racer fell before it had landed; it
## crossed a technical connector on the ground.
const REASON_FELL: StringName = &"fell"
const REASON_NOT_AIRBORNE: StringName = &"not_airborne"

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## A delay that no hypothetical lane change reaches: the racer waits in its lane.
const _NEVER: int = 1 << 30

var _hazards: HazardField = null
var _params: MovementParams = null
var _economy: FlowEconomy = null
var _race_id: int = 0
var _window_ticks: int = 1
var _challenge_ticks: int = 1
var _horizon_ticks: int = 1
var _meter_max: int = 100
## Base FLOW of each `SkillOpportunity.Action`, and of a qualified transition.
var _bases: PackedInt32Array = PackedInt32Array()
var _powerstep_flow: int = 0
## The opportunities in the order of their clearance boundary, and the field indices of the
## proxies of each.
var _opportunities: Array[SkillOpportunity] = []
var _proxies: Array[PackedInt32Array] = []
var _index_by_id: Dictionary[int, int] = {}
var _changes: Array[FlowChange] = []
var _matched_duplicate: bool = false
var _paid: int = 0
var _multiplier: int = 0
# The hypothetical motion of one judgement: the positions along the route at the tick boundaries,
# the race tick of boundary 0, the proxy to leave out, and the lateral profile: a lane change from
# `_from_center` to `_to_center` with `_moves_done` moves at boundary 0, and with
# `_has_lateral0` the actual lateral place at boundary 0.
var _s: PackedFloat64Array = PackedFloat64Array()
var _count: int = 0
var _tick0: int = 0
var _skip_id: int = MotionState.NO_PROXY
var _from_center: float = 0.0
var _to_center: float = 0.0
var _moves_done: int = 0
var _has_lateral0: bool = false
var _lateral0: float = 0.0
## The trick and the landing of the marked launches.
var _launch_judge: LaunchJudge = null
## The rail grind and the perfect route transition of the rails and connectors.
var _grind_judge: GrindJudge = null


## `economy` is the economy of the race; the validator pays through it and writes into its log.
## A null set means a course without opportunities and without launches. `rails`, `transfers` and
## `connectors` are the rails, the rail transfers and the connectors of the course (TD-058).
func _init(opportunity_set: SkillOpportunitySet, hazards: HazardField, params: MovementParams,
		economy: FlowEconomy, simulation: SimulationConfig, race_id: int,
		rails: Array[GrindRail] = [], transfers: Array[RailTransfer] = [],
		connectors: Array[RouteConnector] = []) -> void:
	_hazards = hazards
	_params = params
	_economy = economy
	_race_id = race_id
	var launches: Array[LaunchOpportunity] = []
	if opportunity_set != null:
		launches = opportunity_set.launches
	_launch_judge = LaunchJudge.new(launches, params, economy, simulation, race_id)
	_grind_judge = GrindJudge.new(rails, transfers, connectors, params, economy, simulation,
			race_id)
	var config: FlowConfig = economy.get_config()
	_meter_max = config.meter_max_flow
	_window_ticks = simulation.seconds_to_ticks(config.perfect_window_seconds)
	_challenge_ticks = simulation.seconds_to_ticks(config.powerstep_challenge_window_seconds)
	# A start further away than the wider window plus a whole lane change and a whole slide is
	# outside both windows whatever lies beyond, so the hypothetical motion never needs to look
	# further.
	_horizon_ticks = (maxi(_window_ticks, _challenge_ticks) + params.lane_change_ticks
			+ params.slide_ticks + 1)
	_bases = PackedInt32Array([config.perfect_dodge_flow, config.perfect_slide_flow])
	_powerstep_flow = config.powerstep_flow
	if opportunity_set == null:
		return
	var listed: Array[SkillOpportunity] = []
	for opportunity: SkillOpportunity in opportunity_set.opportunities:
		if opportunity != null:
			listed.append(opportunity)
	listed.sort_custom(func(first: SkillOpportunity, second: SkillOpportunity) -> bool:
		if first.clearance_s != second.clearance_s:
			return first.clearance_s < second.clearance_s
		return first.id < second.id)
	for opportunity: SkillOpportunity in listed:
		var indices: PackedInt32Array = PackedInt32Array()
		for proxy_id: int in opportunity.proxy_ids:
			var index: int = hazards.index_of(proxy_id)
			if index != HazardField.NONE:
				indices.append(index)
		_index_by_id[opportunity.id] = _opportunities.size()
		_opportunities.append(opportunity)
		_proxies.append(indices)


## The perfect window in ticks for the rate of the race: nearest tick, at least one.
func window_ticks() -> int:
	return _window_ticks


## The challenge window of a Powerstep in ticks: nearest tick, at least one (TD-049).
func challenge_ticks() -> int:
	return _challenge_ticks


## How many ticks ahead a judgement in the race looks at most.
func horizon_ticks() -> int:
	return _horizon_ticks


func opportunity_count() -> int:
	return _opportunities.size()


## The opportunity at `index` of the order of the clearance boundaries.
func opportunity_at(index: int) -> SkillOpportunity:
	return _opportunities[index]


## The place of an opportunity in the order of the clearance boundaries, or -1.
func index_of(opportunity_id: int) -> int:
	return _index_by_id.get(opportunity_id, -1)


## The `perfect_action` changes of the last `after_movement`, one per accepted grant. The list is
## the validator's own and is emptied by the next `after_movement`.
func changes() -> Array[FlowChange]:
	return _changes


## The ramps of the marked launches of the course, which the race hands to the movement; null
## without a launch.
func ground() -> GroundProfile:
	return _launch_judge.ground()


func launch_count() -> int:
	return _launch_judge.launch_count()


## The launch at `index` of the order of the set.
func launch_at(index: int) -> LaunchOpportunity:
	return _launch_judge.launch_at(index)


## The place of the launch with this trick id (the id of its ramp), or -1.
func launch_index_of(trick_id: int) -> int:
	return _launch_judge.index_of(trick_id)


## The trick window and the landing window in ticks for the rate of the race (nearest tick, at
## least one), and the ticks from the take-off to the first tick of the trick window of a launch.
func trick_ticks() -> int:
	return _launch_judge.trick_ticks()


func landing_ticks() -> int:
	return _launch_judge.landing_ticks()


func trick_offset_ticks(index: int) -> int:
	return _launch_judge.trick_offset_ticks(index)


## A JUMP_CONTEXT press of a racer whose launch is open, before the movement of race tick `tick`
## (01 "Inputs": the airborne priority of Space; `LaunchJudge.take_air_press`). Returns true if
## the landing window or the trick window took it; the race then keeps it from the movement.
func take_air_press(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> bool:
	return _launch_judge.take_air_press(tick, slot, launch, flow)


## The launch of a racer after its movement and the crash rules of race tick `tick`
## (`LaunchJudge.after_launch`): a take-off opens it, a hit or a fall closes it unpaid, a landing
## pays the trick and the perfect landing or applies the landing penalty to `motion`.
func after_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		motion: MotionState, bits: int, s0: float, lateral0: float) -> void:
	_launch_judge.after_launch(tick, slot, launch, flow, motion, bits, s0, lateral0)


## The racer finished: an open launch closes unpaid.
func finish_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> void:
	_launch_judge.finish_launch(tick, slot, launch, flow)


## The changes of the last `take_air_press`, `after_launch` or `finish_launch`. The list is the
## validator's own and is emptied by the next of those calls.
func launch_changes() -> Array[FlowChange]:
	return _launch_judge.changes()


## True if the course has a rail or a technical connector: the race then keeps a `GrindState` per
## racer in step and calls `after_grind` in every tick (TD-058).
func judges_rails() -> bool:
	return _grind_judge.is_active()


func has_rail(rail_id: int) -> bool:
	return _grind_judge.has_rail(rail_id)


## The route of a rail; -1 for a rail that the course does not have.
func rail_route(rail_id: int) -> int:
	return _grind_judge.rail_route(rail_id)


## The rail that a rail transfer leaves; `GrindState.NONE` for a transfer that the course does
## not have.
func transfer_rail(transfer_id: int) -> int:
	return _grind_judge.transfer_rail(transfer_id)


## True if a technical connector of the course has this transition id.
func has_transition(transition_id: int) -> bool:
	return _grind_judge.has_transition(transition_id)


## The window of the connector at `index` of the course in ticks for the rate of the race (nearest
## tick, at least one); 0 for a connector that is not technical.
func transition_ticks(index: int) -> int:
	return _grind_judge.transition_ticks(index)


## The rail and the route transition of a racer after its movement, the crash rules and its launch
## of race tick `tick` (`GrindJudge.after_movement`): `bits` are the events of the movement and
## `report` its report. A racer that has finished (`racing` false) gets no record and no grant.
func after_grind(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		motion: MotionState, bits: int, report: StepReport, racing: bool) -> void:
	_grind_judge.after_movement(tick, slot, grind, flow, motion, bits, report, racing)


## The racer finished: an undecided exit from a rail, an open transition and a grind that still
## runs close unpaid.
func finish_grind(tick: int, slot: int, grind: GrindState, flow: FlowComponent) -> void:
	_grind_judge.finish(tick, slot, grind, flow)


## The changes of the last `after_grind` or `finish_grind`. The list is the validator's own and
## is emptied by the next of those calls.
func grind_changes() -> Array[FlowChange]:
	return _grind_judge.changes()


## The last safe initiation of the action of an opportunity, as ticks from `racing_tick`, for a
## racer that stands on the ground at `s` at the start of race tick `racing_tick`, in the centre
## of `lane` and not changing lane, at `speed` held constant; a dodge changes into `target_lane`.
## `NO_TICK` if no start is safe, or if the hazard is not met within `horizon` ticks. An action
## that starts in `racing_tick` is in the window for 0 to `window_ticks() - 1`.
func last_safe_offset(opportunity_id: int, racing_tick: int, s: float, speed: float, lane: int,
		target_lane: int, horizon: int) -> int:
	var index: int = index_of(opportunity_id)
	if index < 0:
		return NO_TICK
	if _opportunities[index].action == SkillOpportunity.Action.DODGE:
		_dodge_profile(lane, target_lane)
	else:
		_set_profile(_params.lane_center(lane), lane, lane, 0)
	return _judge(index, racing_tick, s, speed, 0, MotionState.NO_PROXY, horizon).y


## One tick of one racer, after its movement and the crash rules. `bits` are the events of the
## movement; `s0`, `lateral0` and `protected0` are its position along and across the route and
## its protection at the start of the tick. `tick` is the race tick, `racing_tick` the race time
## in ticks. E counts as held when `flow.powerstep.modifier_held` is, as the economy set it before
## the movement of this tick; a release that the economy judged before the movement
## (`FlowEconomy.released`) ends the Powerstep of the attempts that started in earlier ticks.
func after_movement(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, bits: int, s0: float, lateral0: float,
		protected0: bool) -> void:
	_changes.clear()
	# Before the attempts of this tick are added: their lane changes started after the release.
	if _economy.released():
		_release_attempts(tick, slot, skills, flow)
	var lane_change: bool = (bits & MovementIntegrator.LANE_CHANGE_STARTED) != 0
	var skid: bool = lane_change and flow.powerstep.modifier_held
	# An action in the tick of a hit or a fall is part of that collision, not an attempt.
	if (bits & _HARM) != 0:
		if skid:
			_reject_powerstep(tick, slot, flow, REASON_HIT, tick)
	else:
		if ((bits & MovementIntegrator.SLIDE_STARTED) != 0 and not protected0
				and not _opportunities.is_empty()):
			_start_slide(tick, racing_tick, slot, skills, flow, motion, s0, lateral0)
		if lane_change:
			_start_dodge(tick, racing_tick, slot, skills, flow, motion, bits, s0, lateral0,
					protected0, skid)
	if not _opportunities.is_empty():
		_resolve(tick, slot, skills, flow, motion, bits)


## A slide that started in this tick. Its lateral path is the one of the lane change that runs
## beside it, as the state after the tick shows it.
func _start_slide(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, s0: float, lateral0: float) -> void:
	var lane: int = _params.nearest_lane(lateral0)
	var index: int = _match(SkillOpportunity.Action.SLIDE, s0, lane, motion.lane_to,
			motion.route_id, skills)
	if index < 0:
		return
	if _matched_duplicate:
		_record_duplicate(tick, slot, index, flow, tick)
		return
	var moves: int = motion.lane_change_ticks_done - 1 if motion.is_changing_lane() else 0
	_set_profile(lateral0, motion.lane_from, motion.lane_to, moves)
	var judged: Vector2i = _judge(index, racing_tick, s0, motion.forward_speed, 0,
			motion.spent_proxy_id, _horizon_ticks)
	_add(skills, index, tick, judged, false)


## A lane change on the ground that started in this tick (pressed) or that will make its first
## move in the next one (a queued shift that started when the change before it completed). With
## E held (`skid`) it is a skid, whatever it is matched to, and every outcome of it that is no
## attempt is a Powerstep record with its reason.
func _start_dodge(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, bits: int, s0: float, lateral0: float,
		protected0: bool, skid: bool) -> void:
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		if skid:
			_reject_powerstep(tick, slot, flow, REASON_AIRBORNE, tick)
		return
	var queued: bool = ((bits & MovementIntegrator.LANE_CHANGE_COMPLETED) != 0
			and motion.is_changing_lane())
	var start_tick: int = tick
	var start_racing_tick: int = racing_tick
	var s: float = s0
	var from_lane: int = _params.nearest_lane(lateral0)
	var to_lane: int = motion.lane_to if motion.is_changing_lane() else motion.lane_from
	# The ticks from the first move on in which the racer is low.
	var low_until: int = motion.slide_ticks_left + 1 if motion.low_profile else 0
	var protected: bool = protected0
	if queued:
		protected = motion.is_protected()
		start_tick = tick + 1
		start_racing_tick = racing_tick + 1
		s = motion.s
		from_lane = motion.lane_from
		low_until = motion.slide_ticks_left if motion.low_profile else 0
	if skid:
		# The lane change completes in its `lane_change_ticks`-th move, from `start_tick` on.
		_economy.start_skid(flow, start_tick - tick + _params.lane_change_ticks, to_lane, queued)
	if protected:
		if skid:
			_reject_powerstep(tick, slot, flow, REASON_PROTECTED, start_tick)
		return
	var index: int = -1
	if not _opportunities.is_empty():
		index = _match(SkillOpportunity.Action.DODGE, s, from_lane, to_lane, motion.route_id,
				skills)
	if index < 0:
		if skid:
			_reject_powerstep(tick, slot, flow, REASON_NO_OPPORTUNITY, start_tick)
		return
	if _matched_duplicate:
		_record_duplicate(tick, slot, index, flow, start_tick)
		if skid:
			_record_powerstep(tick, slot, _opportunities[index], REASON_DUPLICATE, flow,
					start_tick, NO_TICK)
		return
	_dodge_profile(from_lane, to_lane)
	var judged: Vector2i = _judge(index, start_racing_tick, s, motion.forward_speed, low_until,
			motion.spent_proxy_id, _horizon_ticks)
	_add(skills, index, start_tick, judged, skid)


## The live opportunity of an action: its route and its action fit, the action starts in a lane
## of the hazard (a slide: also one that it is changing into) and a dodge leads into one of its
## target lanes, and the racer is at or beyond its approach trigger and has not cleared it. The
## first in the order of the clearance boundaries without an attempt of the racer; else the
## first with one, as a duplicate. -1 if none is live.
func _match(action: SkillOpportunity.Action, s: float, lane: int, other_lane: int,
		route_id: int, skills: SkillState) -> int:
	_matched_duplicate = false
	var rear: float = s - 0.5 * _params.racer_length
	var duplicate: int = -1
	for index: int in _opportunities.size():
		var opportunity: SkillOpportunity = _opportunities[index]
		if (opportunity.clearance_s <= rear or opportunity.approach_s > s
				or opportunity.action != action or opportunity.route_id != route_id):
			continue
		if action == SkillOpportunity.Action.DODGE:
			if not opportunity.lanes.has(lane) or not opportunity.target_lanes.has(other_lane):
				continue
		elif not opportunity.lanes.has(lane) and not opportunity.lanes.has(other_lane):
			continue
		if skills.index_of(opportunity.id) < 0:
			return index
		if duplicate < 0:
			duplicate = index
	_matched_duplicate = duplicate >= 0
	return duplicate


func _dodge_profile(from_lane: int, to_lane: int) -> void:
	_has_lateral0 = false
	_from_center = _params.lane_center(from_lane)
	_to_center = _params.lane_center(to_lane)
	_moves_done = 0


func _set_profile(lateral0: float, from_lane: int, to_lane: int, moves: int) -> void:
	_has_lateral0 = true
	_lateral0 = lateral0
	_from_center = _params.lane_center(from_lane)
	_to_center = _params.lane_center(to_lane)
	_moves_done = moves


## The verdict and the last safe offset (`NO_TICK` if none) of an action of the opportunity at
## `index` whose first tick is race tick `racing_tick`, from `s` at the start of that tick, with
## the lateral profile set before. A dodge is low in its first `low_until` ticks.
func _judge(index: int, racing_tick: int, s: float, speed: float, low_until: int, skip_id: int,
		horizon: int) -> Vector2i:
	var opportunity: SkillOpportunity = _opportunities[index]
	_tick0 = racing_tick
	_skip_id = skip_id
	# The boundaries of the ticks, added up as the integrator adds them at a steady speed.
	var step: float = clampf(speed, 0.0, _params.speed_cap) * _params.tick_seconds
	var half_length: float = 0.5 * _params.racer_length
	_s.resize(1)
	_s[0] = s
	_count = 0
	while _count < horizon and _s[_count] - half_length < opportunity.clearance_s:
		_s.append(_s[_count] + step)
		_count += 1
	var dodge: bool = opportunity.action == SkillOpportunity.Action.DODGE
	var top: int = (_first_contact(index, 0, _NEVER, 0, low_until) if dodge
			else _first_contact(index, 0, 0, 0, 0))
	if top < 0:
		return Vector2i(Verdict.EARLY, NO_TICK)
	for start: int in range(top, -1, -1):
		var contact: int = (_first_contact(index, start, start, 0, low_until) if dodge
				else _first_contact(index, start, 0, start, start + _params.slide_ticks))
		if contact < 0:
			return Vector2i(Verdict.IN_WINDOW if start < _window_ticks else Verdict.EARLY, start)
	return Vector2i(Verdict.LATE, NO_TICK)


## The first tick from `first` on in which the hypothetical racer meets a proxy of the
## opportunity, or -1. The lane change of the profile makes its moves from tick `delay` on; the
## racer is low in the ticks from `low_from` to `low_to` - 1. The ticks before `first` are those
## of the racer that waits, which met nothing there.
func _first_contact(index: int, first: int, delay: int, low_from: int, low_to: int) -> int:
	var proxies: PackedInt32Array = _proxies[index]
	var half_length: float = 0.5 * _params.racer_length
	var half_width: float = 0.5 * _params.racer_width
	var lateral_now: float = _lateral_at(first, delay)
	for tick: int in range(first, _count):
		var lateral_next: float = _lateral_at(tick + 1, delay)
		var body: float = _params.body_height(tick >= low_from and tick < low_to)
		for proxy: int in proxies:
			if _hazards.id_at(proxy) == _skip_id:
				continue
			if _hazards.sweep_entry(proxy, _tick0 + tick, _s[tick], lateral_now, 0.0,
					_s[tick + 1], lateral_next, 0.0, half_length, half_width,
					body) != HazardField.NO_ENTRY:
				return tick
		lateral_now = lateral_next
	return -1


## The lateral position at a tick boundary, by the formula of the integrator.
func _lateral_at(boundary: int, delay: int) -> float:
	if boundary == 0 and _has_lateral0:
		return _lateral0
	var moves: int = _moves_done + maxi(0, boundary - delay)
	if moves >= _params.lane_change_ticks:
		return _to_center
	return (_from_center + (_to_center - _from_center)
			* (float(moves) / float(_params.lane_change_ticks)))


## Keeps the judged attempt in the state of the racer; `skid` if E was held when it started (its
## Powerstep is then open until it resolves or E is released).
func _add(skills: SkillState, index: int, start_tick: int, judged: Vector2i, skid: bool) -> void:
	var last_safe: int = start_tick + judged.y if judged.y >= 0 else NO_TICK
	skills.add(_opportunities[index].id, start_tick, last_safe, judged.x, skid)


## E was released in this tick: every open attempt whose Powerstep is still open loses it (01
## "Perfect actions": "Complete qualified transition while modifier held"; TD-049 item 3). Each
## has its Powerstep record `released` in this tick, which pays and charges nothing; its flag is
## cleared, so from now on the attempt is resolved as a dodge without E, and its perfect dodge is
## judged and paid as before.
func _release_attempts(tick: int, slot: int, skills: SkillState, flow: FlowComponent) -> void:
	_paid = 0
	_multiplier = 0
	var entry: int = skills.resolved.find(0)
	while entry >= 0:
		if skills.powerstep[entry] != 0:
			skills.powerstep[entry] = 0
			var index: int = index_of(skills.opportunity_ids[entry])
			if index >= 0:
				_record_powerstep(tick, slot, _opportunities[index], REASON_RELEASED, flow,
						skills.start_ticks[entry], skills.last_safe_ticks[entry])
		entry = skills.resolved.find(0, entry + 1)


## Resolves the open attempts of the racer after its movement. An attempt whose Powerstep is open
## (E held since it started) waits at the clearance boundary until its lane change has completed
## (01 "Powerstep": "completes a legitimate lane change"); its perfect dodge and its Powerstep are
## then decided in one tick, the dodge first, so that the shared reward group pays the higher base
## once.
func _resolve(tick: int, slot: int, skills: SkillState, flow: FlowComponent,
		motion: MotionState, bits: int) -> void:
	var rear: float = motion.s - 0.5 * _params.racer_length
	var entry: int = skills.resolved.find(0)
	while entry >= 0:
		var index: int = index_of(skills.opportunity_ids[entry])
		if index >= 0:
			var opportunity: SkillOpportunity = _opportunities[index]
			var reason: StringName = &""
			var cleared: bool = false
			var skid: bool = skills.powerstep[entry] != 0
			_paid = 0
			_multiplier = 0
			if (bits & _HARM) != 0:
				reason = REASON_HIT
			elif rear >= opportunity.clearance_s or motion.route_id != opportunity.route_id:
				# A racer on another route left the route of the opportunity through a connector,
				# and every connector end lies beyond the clearance boundary (TD-057).
				if not skid or tick >= skills.start_ticks[entry] + _params.lane_change_ticks - 1:
					cleared = true
					reason = REASON_OUTSIDE_WINDOW
					if skills.verdicts[entry] == Verdict.IN_WINDOW:
						reason = _grant(slot, opportunity, flow)
			elif opportunity.action == SkillOpportunity.Action.SLIDE:
				if not motion.low_profile:
					reason = REASON_NOT_CLEARED
			elif opportunity.lanes.has(motion.lane_to):
				reason = REASON_NOT_CLEARED
			if reason != &"":
				skills.resolved[entry] = 1
				_record(tick, slot, opportunity, reason, flow, skills.start_ticks[entry],
						skills.last_safe_ticks[entry])
				if skid:
					_resolve_powerstep(tick, slot, skills, entry, opportunity, flow,
							reason if not cleared else &"")
		entry = skills.resolved.find(0, entry + 1)


## The Powerstep of a resolved attempt with E held since its start: `harm` is the reason that
## ended it before the clearance boundary (`hit` or `not_cleared`), or "" if the racer cleared the
## hazard after the lane change completed. Then it qualifies if it started inside the challenge
## window (TD-049); E is down in this tick, for a release would have ended it first.
func _resolve_powerstep(tick: int, slot: int, skills: SkillState, entry: int,
		opportunity: SkillOpportunity, flow: FlowComponent, harm: StringName) -> void:
	var start: int = skills.start_ticks[entry]
	var last_safe: int = skills.last_safe_ticks[entry]
	_paid = 0
	_multiplier = 0
	var reason: StringName = harm
	if reason == &"":
		if last_safe == NO_TICK or last_safe - start >= _challenge_ticks:
			reason = REASON_OUTSIDE_WINDOW
		else:
			reason = _qualify(slot, opportunity, flow)
	_record_powerstep(tick, slot, opportunity, reason, flow, start, last_safe)


## The grant of a qualified transition (01: +10 base FLOW, in the reward group of the hazard),
## and its charge. Returns the reason of the record.
func _qualify(slot: int, opportunity: SkillOpportunity, flow: FlowComponent) -> StringName:
	var key: int = _powerstep_key(slot, opportunity)
	var had_key: bool = flow.has_key(key)
	var ledger_full: bool = flow.ledger_keys.size() >= FlowComponent.MAX_LEDGER_ENTRIES
	var full: bool = flow.meter >= _meter_max
	var shared: bool = flow.group_of(opportunity.group_id) != null
	_paid = _economy.grant(flow, SkillEvent.skill(key, opportunity.group_id,
			RewardGroup.Kind.HAZARD, _powerstep_flow))
	if had_key:
		return REASON_DUPLICATE
	if not flow.has_key(key):
		return SkillLog.REASON_LEDGER_FULL if ledger_full else SkillLog.REASON_INVALID
	var group: RewardGroup = flow.group_of(opportunity.group_id)
	_multiplier = group.multiplier if group != null else 0
	_economy.add_qualified_transition(flow, opportunity.id)
	if shared:
		return REASON_SHARED
	return REASON_METER_FULL_COMBO_ONLY if _paid == 0 and full else REASON_GRANTED


func _powerstep_key(slot: int, opportunity: SkillOpportunity) -> int:
	return SkillActionId.create(_race_id, slot, opportunity.id,
			SkillOpportunity.POWERSTEP_ACTION_CODE).key()


## The Powerstep record of an attempt or of a lane change with E held matched to `opportunity`.
## Its tier is the charge after it.
func _record_powerstep(tick: int, slot: int, opportunity: SkillOpportunity, reason: StringName,
		flow: FlowComponent, start_tick: int, last_safe_tick: int) -> void:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.key = _powerstep_key(slot, opportunity)
	entry.group_id = opportunity.group_id
	entry.outcome = OUTCOME_POWERSTEP
	entry.reason = reason
	entry.base_flow = _powerstep_flow
	entry.multiplier = _multiplier
	entry.flow_change = _paid
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	entry.opportunity_id = opportunity.id
	entry.start_tick = start_tick
	entry.last_safe_tick = last_safe_tick
	entry.tier = flow.powerstep.charge
	_economy.get_log().append(entry)


## The Powerstep record of a lane change with E held that matches no opportunity.
func _reject_powerstep(tick: int, slot: int, flow: FlowComponent, reason: StringName,
		start_tick: int) -> void:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.outcome = OUTCOME_POWERSTEP
	entry.reason = reason
	entry.base_flow = _powerstep_flow
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	entry.start_tick = start_tick
	entry.tier = flow.powerstep.charge
	_economy.get_log().append(entry)


## Pays the attempt through the economy. Returns the reason of the record.
func _grant(slot: int, opportunity: SkillOpportunity, flow: FlowComponent) -> StringName:
	var key: int = _key(slot, opportunity)
	var had_key: bool = flow.has_key(key)
	var ledger_full: bool = flow.ledger_keys.size() >= FlowComponent.MAX_LEDGER_ENTRIES
	var full: bool = flow.meter >= _meter_max
	_paid = _economy.grant(flow, SkillEvent.skill(key, opportunity.group_id,
			RewardGroup.Kind.HAZARD, _bases[opportunity.action]))
	if had_key:
		return REASON_DUPLICATE
	if not flow.has_key(key):
		return SkillLog.REASON_LEDGER_FULL if ledger_full else SkillLog.REASON_INVALID
	var group: RewardGroup = flow.group_of(opportunity.group_id)
	_multiplier = group.multiplier if group != null else 0
	_changes.append(FlowChange.create(FlowChange.Kind.PERFECT_ACTION, opportunity.id,
			OUTCOMES[opportunity.action], key))
	return REASON_METER_FULL_COMBO_ONLY if _paid == 0 and full else REASON_GRANTED


func _key(slot: int, opportunity: SkillOpportunity) -> int:
	return SkillActionId.create(_race_id, slot, opportunity.id, opportunity.action_code()).key()


func _record_duplicate(tick: int, slot: int, index: int, flow: FlowComponent,
		start_tick: int) -> void:
	_paid = 0
	_multiplier = 0
	_record(tick, slot, _opportunities[index], REASON_DUPLICATE, flow, start_tick, NO_TICK)


func _record(tick: int, slot: int, opportunity: SkillOpportunity, reason: StringName,
		flow: FlowComponent, start_tick: int, last_safe_tick: int) -> void:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.key = _key(slot, opportunity)
	entry.group_id = opportunity.group_id
	entry.outcome = OUTCOMES[opportunity.action]
	entry.reason = reason
	entry.base_flow = _bases[opportunity.action]
	entry.multiplier = _multiplier
	entry.flow_change = _paid
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	entry.opportunity_id = opportunity.id
	entry.start_tick = start_tick
	entry.last_safe_tick = last_safe_tick
	_economy.get_log().append(entry)
