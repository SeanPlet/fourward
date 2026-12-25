class_name SkillActionValidator
extends RefCounted
## Perfect dodge and perfect slide (01 "Perfect actions"; docs/FLOW_SYSTEM.md section 14;
## docs/TECHNICAL_PLAN.md TD-048). Inside `RaceSimulation.step`, after the movement of a racer and
## the crash rules, it matches the lane changes and slides that the racer started in the tick to
## the live skill opportunities of the course, judges each matched action once against its last
## safe initiation, and resolves every open attempt of the racer: a hit or a fall ends it unpaid;
## the clearance boundary pays an action that started inside the perfect window through
## `FlowEconomy.grant`. Every outcome is a record of the skill log with its reason. No node, no
## clock, no random source.
##
## The last safe initiation is computed, not fixed: from the racer's position at the start of the
## first tick of the action and its forward speed after that tick, held constant, the validator
## sweeps the racer volume of the action started 0, 1, 2 ... ticks later against the proxies of
## the opportunity with `HazardField.sweep_entry`, at the race ticks of their schedules. The last
## start that meets no proxy before the clearance boundary is the last safe initiation; the perfect
## window is the `seconds_to_ticks(perfect_window_seconds)` ticks up to and including it.

## The verdict of a matched action. Appended to, never renumbered: `SkillState` holds it.
enum Verdict { IN_WINDOW, EARLY, LATE }

const NO_TICK: int = -1
## The outcome of a record, and the tag of a `perfect_action` event, for each
## `SkillOpportunity.Action`.
const OUTCOME_PERFECT_DODGE: StringName = &"perfect_dodge"
const OUTCOME_PERFECT_SLIDE: StringName = &"perfect_slide"
const OUTCOMES: Array[StringName] = [OUTCOME_PERFECT_DODGE, OUTCOME_PERFECT_SLIDE]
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

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## A delay that no hypothetical lane change reaches: the racer waits in its lane.
const _NEVER: int = 1 << 30

var _hazards: HazardField = null
var _params: MovementParams = null
var _economy: FlowEconomy = null
var _race_id: int = 0
var _window_ticks: int = 1
var _horizon_ticks: int = 1
var _meter_max: int = 100
## Base FLOW of each `SkillOpportunity.Action`.
var _bases: PackedInt32Array = PackedInt32Array()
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


## `economy` is the economy of the race; the validator pays through it and writes into its log.
## A null set means a course without opportunities.
func _init(opportunity_set: SkillOpportunitySet, hazards: HazardField, params: MovementParams,
		economy: FlowEconomy, simulation: SimulationConfig, race_id: int) -> void:
	_hazards = hazards
	_params = params
	_economy = economy
	_race_id = race_id
	var config: FlowConfig = economy.get_config()
	_meter_max = config.meter_max_flow
	_window_ticks = simulation.seconds_to_ticks(config.perfect_window_seconds)
	# A start further away than the window plus a whole lane change and a whole slide is early
	# whatever lies beyond, so the hypothetical motion never needs to look further.
	_horizon_ticks = _window_ticks + params.lane_change_ticks + params.slide_ticks + 1
	_bases = PackedInt32Array([config.perfect_dodge_flow, config.perfect_slide_flow])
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
## in ticks.
func after_movement(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, bits: int, s0: float, lateral0: float,
		protected0: bool) -> void:
	_changes.clear()
	if _opportunities.is_empty():
		return
	# An action in the tick of a hit or a fall is part of that collision, not an attempt.
	if (bits & _HARM) == 0:
		if (bits & MovementIntegrator.SLIDE_STARTED) != 0 and not protected0:
			_start_slide(tick, racing_tick, slot, skills, flow, motion, s0, lateral0)
		if (bits & MovementIntegrator.LANE_CHANGE_STARTED) != 0:
			_start_dodge(tick, racing_tick, slot, skills, flow, motion, bits, s0, lateral0,
					protected0)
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
	_add(skills, index, tick, judged)


## A lane change on the ground that started in this tick (pressed) or that will make its first
## move in the next one (a queued shift that started when the change before it completed).
func _start_dodge(tick: int, racing_tick: int, slot: int, skills: SkillState,
		flow: FlowComponent, motion: MotionState, bits: int, s0: float, lateral0: float,
		protected0: bool) -> void:
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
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
	if queued:
		if motion.is_protected():
			return
		start_tick = tick + 1
		start_racing_tick = racing_tick + 1
		s = motion.s
		from_lane = motion.lane_from
		low_until = motion.slide_ticks_left if motion.low_profile else 0
	elif protected0:
		return
	var index: int = _match(SkillOpportunity.Action.DODGE, s, from_lane, to_lane,
			motion.route_id, skills)
	if index < 0:
		return
	if _matched_duplicate:
		_record_duplicate(tick, slot, index, flow, start_tick)
		return
	_dodge_profile(from_lane, to_lane)
	var judged: Vector2i = _judge(index, start_racing_tick, s, motion.forward_speed, low_until,
			motion.spent_proxy_id, _horizon_ticks)
	_add(skills, index, start_tick, judged)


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


## Keeps the judged attempt in the state of the racer.
func _add(skills: SkillState, index: int, start_tick: int, judged: Vector2i) -> void:
	var last_safe: int = start_tick + judged.y if judged.y >= 0 else NO_TICK
	skills.add(_opportunities[index].id, start_tick, last_safe, judged.x)


## Resolves the open attempts of the racer after its movement.
func _resolve(tick: int, slot: int, skills: SkillState, flow: FlowComponent,
		motion: MotionState, bits: int) -> void:
	var rear: float = motion.s - 0.5 * _params.racer_length
	var entry: int = skills.resolved.find(0)
	while entry >= 0:
		var index: int = index_of(skills.opportunity_ids[entry])
		if index >= 0:
			var opportunity: SkillOpportunity = _opportunities[index]
			var reason: StringName = &""
			_paid = 0
			_multiplier = 0
			if (bits & _HARM) != 0:
				reason = REASON_HIT
			elif rear >= opportunity.clearance_s:
				reason = (_grant(slot, opportunity, flow)
						if skills.verdicts[entry] == Verdict.IN_WINDOW else REASON_OUTSIDE_WINDOW)
			elif opportunity.action == SkillOpportunity.Action.SLIDE:
				if not motion.low_profile:
					reason = REASON_NOT_CLEARED
			elif opportunity.lanes.has(motion.lane_to):
				reason = REASON_NOT_CLEARED
			if reason != &"":
				skills.resolved[entry] = 1
				_record(tick, slot, opportunity, reason, flow, skills.start_ticks[entry],
						skills.last_safe_ticks[entry])
		entry = skills.resolved.find(0, entry + 1)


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
