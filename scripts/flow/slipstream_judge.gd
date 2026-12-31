class_name SlipstreamJudge
extends RefCounted
## The slipstream of a race (01 "Slipstream / overtaking"; docs/FLOW_SYSTEM.md section 21;
## docs/TECHNICAL_PLAN.md TD-059): which racer drafts a rival, and the passive FLOW that the
## draft earns. Built by `RaceSimulation` at set-up for a race with more than one racer and asked
## inside its `step`, after every racer has moved, so that the answer does not depend on the
## order of the racers. No node, no clock, no random source.
##
## A racer drafts when a rival that still races is ahead of it on the same route by a forward
## gap of `draft_min_gap_m` to `draft_max_gap_m` with a lateral offset of at most
## `draft_lateral_tolerance_m`, on the same level (heights that differ by at most
## `draft_level_tolerance_m`) and with no solid proxy between the two in plan view. Only a racer
## is a source. A draft that has lasted `draft_delay_seconds` without a break earns
## `draft_flow_per_second`, one point at a time through the passive path of `FlowEconomy.grant`
## (no combo step, no refresh of the grace, nothing at a full meter), at most
## `draft_encounter_cap_flow` per encounter. An encounter closes when the racer has been outside
## the range for `draft_renewal_seconds` without a break. The draft changes no speed. Every
## change is a record of the skill log with its reason.

## The action code of the reward key of a draft point (`SkillActionId`); its opportunity is the
## number of the point in the race of its racer, from 1.
const ACTION_CODE: int = 9
## The second tag of the `flow_granted` event of a draft point.
const TAG_DRAFT: StringName = &"draft"
## The reason of each `DraftState.Verdict` that is not a draft, in the order of that enum.
const VERDICT_REASONS: Array[StringName] = [
	SkillLog.REASON_OUT_OF_RANGE, &"", SkillLog.REASON_OTHER_ROUTE, SkillLog.REASON_OTHER_LEVEL,
	SkillLog.REASON_WALL,
]

var _economy: FlowEconomy = null
var _hazards: HazardField = null
var _race_id: int = 0
var _min_gap: float = 0.0
var _max_gap: float = 0.0
var _lateral: float = 0.0
var _level: float = 0.0
var _rate: int = 0
var _cap: int = 0
var _ticks_per_second: int = 1
var _delay_ticks: int = 1
var _renewal_ticks: int = 1
## The solid proxies of the course in the order of where their reach along their route starts:
## the index of each in the field, its route, that start, and the furthest end of the reach of
## all of them up to each place.
var _wall_indices: PackedInt32Array = PackedInt32Array()
var _wall_routes: PackedInt64Array = PackedInt64Array()
var _wall_starts: PackedFloat64Array = PackedFloat64Array()
var _wall_ends_so_far: PackedFloat64Array = PackedFloat64Array()
var _changes: Array[FlowChange] = []


## `economy` is the economy of the race, through which the judge pays and into whose log it
## writes. `proxies` are the proxies of the course in the order of `hazards`, the field that the
## race built from them.
func _init(economy: FlowEconomy, simulation: SimulationConfig, race_id: int,
		proxies: Array[CollisionProxy], hazards: HazardField) -> void:
	_economy = economy
	_hazards = hazards
	_race_id = race_id
	var config: FlowConfig = economy.get_config()
	_min_gap = config.draft_min_gap_m
	_max_gap = config.draft_max_gap_m
	_lateral = config.draft_lateral_tolerance_m
	_level = config.draft_level_tolerance_m
	_rate = config.draft_flow_per_second
	_cap = config.draft_encounter_cap_flow
	_ticks_per_second = simulation.ticks_per_second
	_delay_ticks = simulation.seconds_to_ticks(config.draft_delay_seconds)
	_renewal_ticks = simulation.seconds_to_ticks(config.draft_renewal_seconds)
	var starts: PackedFloat64Array = PackedFloat64Array()
	var ends: PackedFloat64Array = PackedFloat64Array()
	var order: Array[int] = []
	for index: int in proxies.size():
		var proxy: CollisionProxy = proxies[index]
		var shift: float = 0.0
		if proxy != null and proxy.schedule != null:
			shift = proxy.schedule.delta_s
		starts.append(proxy.s_min + minf(shift, 0.0) if proxy != null else 0.0)
		ends.append(proxy.s_max + maxf(shift, 0.0) if proxy != null else 0.0)
		if proxy != null and not proxy.is_gap():
			order.append(index)
	order.sort_custom(func(first: int, second: int) -> bool:
		if starts[first] != starts[second]:
			return starts[first] < starts[second]
		return first < second)
	var furthest: float = -INF
	for index: int in order:
		furthest = maxf(furthest, ends[index])
		_wall_indices.append(index)
		_wall_routes.append(proxies[index].route_id)
		_wall_starts.append(starts[index])
		_wall_ends_so_far.append(furthest)


## The delay and the renewal time in ticks for the rate of the race: nearest tick, at least one.
func delay_ticks() -> int:
	return _delay_ticks


func renewal_ticks() -> int:
	return _renewal_ticks


## What the racer with the motion `motion` gets in this tick. `sources` are the motions, after
## the movement of the tick, of the racers that still race (its own may be among them: no racer
## is ahead of itself); `end_tick` is the race time at the end of the tick, at which the proxies
## are looked at. A rival is inside the gap and the lateral tolerance if it is ahead along the
## route by `draft_min_gap_m` to `draft_max_gap_m` and its lateral offset is at most
## `draft_lateral_tolerance_m`; every bound belongs to the range. `IN_RANGE` if one such rival
## passes every test. Else the test that the rival which came furthest failed, in the order
## route, level, wall; `NONE` if no rival is inside the gap and the lateral tolerance. The order
## of `sources` changes nothing.
func verdict_among(motion: MotionState, sources: Array[MotionState],
		end_tick: int) -> DraftState.Verdict:
	var s: float = motion.s
	var found: DraftState.Verdict = DraftState.Verdict.NONE
	for rival: MotionState in sources:
		var gap: float = rival.s - s
		if gap < _min_gap or gap > _max_gap:
			continue
		if absf(rival.lateral - motion.lateral) > _lateral:
			continue
		var seen: DraftState.Verdict = DraftState.Verdict.IN_RANGE
		if rival.route_id != motion.route_id:
			seen = DraftState.Verdict.OTHER_ROUTE
		elif absf(rival.height - motion.height) > _level:
			seen = DraftState.Verdict.OTHER_LEVEL
		elif _wall_between(motion, rival, end_tick):
			seen = DraftState.Verdict.WALL
		else:
			return seen
		if seen > found:
			found = seen
	return found


## The changes of the last `advance` or `finish`, in the order in which they happened:
## `DRAFT_STARTED`, one `GRANTED` with the detail `draft` per point, `DRAFT_ENDED`. The list is
## the judge's own and is emptied by the next of those calls.
func changes() -> Array[FlowChange]:
	return _changes


## One racing tick of a racer that still races, with what `verdict_among` gave for it. `tick` is
## the tick of the race, `slot` the slot of the racer, `flow` its FLOW.
func advance(tick: int, slot: int, draft: DraftState, flow: FlowComponent,
		verdict: DraftState.Verdict) -> void:
	_changes.clear()
	if verdict == DraftState.Verdict.IN_RANGE:
		_draft(tick, slot, draft, flow)
		return
	var before: DraftState.Verdict = draft.verdict
	if before == DraftState.Verdict.IN_RANGE:
		if draft.draft_ticks >= _delay_ticks and draft.encounter_flow < _cap:
			_record(tick, slot, VERDICT_REASONS[verdict], flow)
			_changes.append(FlowChange.create(FlowChange.Kind.DRAFT_ENDED, draft.encounter_flow,
					VERDICT_REASONS[verdict]))
		elif verdict != DraftState.Verdict.NONE:
			_record(tick, slot, VERDICT_REASONS[verdict], flow)
		draft.draft_ticks = 0
		draft.accrual = 0
	elif verdict != before and verdict != DraftState.Verdict.NONE:
		_record(tick, slot, VERDICT_REASONS[verdict], flow)
	draft.verdict = verdict
	if draft.encounter_flow > 0:
		draft.outside_ticks += 1
		if draft.outside_ticks >= _renewal_ticks:
			draft.encounter_flow = 0
			draft.outside_ticks = 0


## The racer finished: a draft that had started ends (`finished`), and nothing of the draft and
## of the encounter stays open. `DraftState.points_total` keeps its value.
func finish(tick: int, slot: int, draft: DraftState, flow: FlowComponent) -> void:
	_changes.clear()
	if draft.draft_ticks >= _delay_ticks and draft.encounter_flow < _cap:
		_record(tick, slot, SkillLog.REASON_FINISHED, flow)
		_changes.append(FlowChange.create(FlowChange.Kind.DRAFT_ENDED, draft.encounter_flow,
				SkillLog.REASON_FINISHED))
	draft.clear()


## True if a restored draft state is one that the rule can reach in this race: idle for a racer
## that has finished; else an encounter of at most the cap, less than the renewal time outside
## the range, less than one point of accrual and none before the delay has passed or at the cap,
## and no more ticks of draft or outside the range than the race has raced (`racing_ticks`).
func belongs(draft: DraftState, finished: bool, racing_ticks: int) -> bool:
	if finished:
		return draft.is_idle()
	if (draft.encounter_flow > _cap or draft.outside_ticks >= _renewal_ticks
			or draft.accrual >= _ticks_per_second or draft.draft_ticks > racing_ticks
			or draft.outside_ticks > racing_ticks):
		return false
	return draft.accrual == 0 or (draft.draft_ticks > _delay_ticks and draft.encounter_flow < _cap)


## One more tick of the draft of the racer.
func _draft(tick: int, slot: int, draft: DraftState, flow: FlowComponent) -> void:
	draft.verdict = DraftState.Verdict.IN_RANGE
	draft.outside_ticks = 0
	draft.draft_ticks += 1
	if draft.draft_ticks < _delay_ticks:
		return
	if draft.draft_ticks == _delay_ticks:
		# The draft has lasted the delay: it earns from the next tick on, unless the open
		# encounter already holds its cap.
		if draft.encounter_flow >= _cap:
			_record(tick, slot, SkillLog.REASON_CAPPED, flow)
			return
		_record(tick, slot, SkillLog.REASON_STARTED, flow)
		_changes.append(FlowChange.create(FlowChange.Kind.DRAFT_STARTED, draft.encounter_flow,
				SkillLog.REASON_STARTED))
		return
	if draft.encounter_flow >= _cap:
		return
	draft.accrual += _rate
	if draft.accrual < _ticks_per_second:
		return
	_economy.begin(tick, slot)
	while draft.accrual >= _ticks_per_second and draft.encounter_flow < _cap:
		draft.accrual -= _ticks_per_second
		draft.encounter_flow += 1
		draft.points_total += 1
		var listed: int = _economy.changes().size()
		_economy.grant(flow, SkillEvent.passive(SkillActionId.create(_race_id, slot,
				draft.points_total, ACTION_CODE).key(), 1))
		# The grant of a point that was accepted, also one that a full meter cut to nothing.
		var granted: Array[FlowChange] = _economy.changes()
		if granted.size() > listed:
			granted[listed].detail = TAG_DRAFT
			_changes.append(granted[listed])
	if draft.encounter_flow >= _cap:
		draft.accrual = 0
		_record(tick, slot, SkillLog.REASON_CAPPED, flow)
		_changes.append(FlowChange.create(FlowChange.Kind.DRAFT_ENDED, draft.encounter_flow,
				SkillLog.REASON_CAPPED))


## True if a solid proxy of the route of the two racers stands between them at the end of the
## tick: the straight line from `motion` to `rival` in plan view (along and across the route)
## meets the open box that the proxy has then. The height of the box is not looked at: a low
## barricade and an overhead sign between the two also end the draft. `rival` is ahead.
func _wall_between(motion: MotionState, rival: MotionState, end_tick: int) -> bool:
	var from_s: float = motion.s
	var to_s: float = rival.s
	var place: int = _wall_starts.bsearch(to_s, true) - 1
	if place < 0:
		return false
	var route_id: int = motion.route_id
	var gap: float = to_s - from_s
	var from_lateral: float = motion.lateral
	var across: float = rival.lateral - from_lateral
	while place >= 0 and _wall_ends_so_far[place] > from_s:
		var index: int = _wall_indices[place]
		var route: int = _wall_routes[place]
		place -= 1
		if route != route_id:
			continue
		# The open range of the line, as a share of it from 0 at `motion` to 1 at `rival`, that
		# lies inside the box along the route, then also across it.
		var enter: float = (_hazards.bound_at(index, HazardField.S_MIN, end_tick) - from_s) / gap
		var leave: float = (_hazards.bound_at(index, HazardField.S_MAX, end_tick) - from_s) / gap
		var low: float = _hazards.bound_at(index, HazardField.LATERAL_MIN, end_tick) - from_lateral
		var high: float = _hazards.bound_at(index, HazardField.LATERAL_MAX, end_tick) - from_lateral
		if across > 0.0:
			enter = maxf(enter, low / across)
			leave = minf(leave, high / across)
		elif across < 0.0:
			enter = maxf(enter, high / across)
			leave = minf(leave, low / across)
		elif low >= 0.0 or high <= 0.0:
			continue
		if enter < leave and enter < 1.0 and leave > 0.0:
			return true
	return false


func _record(tick: int, slot: int, reason: StringName, flow: FlowComponent) -> void:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.outcome = SkillLog.OUTCOME_DRAFT
	entry.reason = reason
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	_economy.get_log().append(entry)
