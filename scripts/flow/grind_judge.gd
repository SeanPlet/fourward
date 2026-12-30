class_name GrindJudge
extends RefCounted
## The rail grind and the perfect route transition of a course (01 "Perfect actions": the rows
## "Rail grind" and "Perfect route transition"; 01 "Rail grinding and parkour";
## docs/FLOW_SYSTEM.md section 20; docs/TECHNICAL_PLAN.md TD-058). Owned by
## `SkillActionValidator`, which hands it the calls of `RaceSimulation.step`; its outcomes and
## reasons are the validator's. No node, no clock, no random source.
##
## The movement decides what a racer does on a rail (`MovementIntegrator`); the judge reads the
## events of the tick and the `StepReport` and decides the rewards. A rail grind is paid once per
## rail id when the racer is safe after leaving the rail: at once if it left at the designated end
## on to the ground or by a completed transfer; when it lands unharmed, or snaps on to a rail, if
## it left at an end above the surface or by a hop (a clean exit). A hit or a fall before that
## pays nothing. A perfect route transition is paid once per id for a rail transfer that
## completed, and for a technical connector (`RouteConnector.technical`) that the racer crossed in
## the air from a jump or a hop that began inside the window of the connector, when it lands
## unharmed. Every outcome is a record of the skill log with its reason.

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## A take-off that the window of a technical connector is measured from.
const _TAKE_OFF: int = MovementIntegrator.JUMP_STARTED | MovementIntegrator.GRIND_HOPPED
## The racer is on a surface again: the ground, or a rail.
const _SAFE: int = MovementIntegrator.LANDED | MovementIntegrator.GRIND_STARTED
const _RAIL: int = (MovementIntegrator.GRIND_STARTED | MovementIntegrator.GRIND_ENDED
		| MovementIntegrator.GRIND_HOPPED | MovementIntegrator.TRANSFER_STARTED
		| MovementIntegrator.GRIND_TRANSFERRED | MovementIntegrator.GRIND_LOST
		| MovementIntegrator.TRANSFER_MISSED)

## The tag of a `grind_started` event: the racer snapped on from the air, or from the ground, or
## a rail transfer brought it there.
const TAG_JUMP: StringName = &"jump"
const TAG_ROUTE: StringName = &"route"
const TAG_TRANSFER: StringName = &"transfer"
## The tag of a `grind_ended` event: the designated end, a hop, a transfer (`TAG_TRANSFER`), or
## the hit that knocked the racer off (`minor` or `major`, the reasons of `SkillLog`).
const TAG_COMPLETED: StringName = &"completed"
const TAG_HOP: StringName = &"hop"
## The tag of a `transfer_started` event.
const TAG_LEFT: StringName = &"left"
const TAG_RIGHT: StringName = &"right"

var _params: MovementParams = null
var _economy: FlowEconomy = null
var _race_id: int = 0
var _meter_max: int = 100
var _grind_flow: int = 0
var _transition_flow: int = 0
## Per rail id: its reward group, and its route.
var _rail_groups: Dictionary[int, int] = {}
var _rail_routes: Dictionary[int, int] = {}
## Per transfer id: its reward group, the rail that it leaves, and true if it leads to the right.
var _transfer_groups: Dictionary[int, int] = {}
var _transfer_rails: Dictionary[int, int] = {}
var _transfer_right: Dictionary[int, bool] = {}
## The connectors of the course in its order, and the window of each in ticks (0: not technical).
var _connectors: Array[RouteConnector] = []
var _windows: PackedInt32Array = PackedInt32Array()
## Per transition id of a technical connector: its reward group.
var _transition_groups: Dictionary[int, int] = {}
var _changes: Array[FlowChange] = []
var _paid: int = 0
var _multiplier: int = 0


## The rails, the rail transfers and the connectors of the course (null entries are left out);
## `economy` is the economy of the race, through which the judge pays and into whose log it
## writes.
func _init(rails: Array[GrindRail], transfers: Array[RailTransfer],
		connectors: Array[RouteConnector], params: MovementParams, economy: FlowEconomy,
		simulation: SimulationConfig, race_id: int) -> void:
	_params = params
	_economy = economy
	_race_id = race_id
	var config: FlowConfig = economy.get_config()
	_meter_max = config.meter_max_flow
	_grind_flow = config.rail_grind_flow
	_transition_flow = config.route_transition_flow
	var lanes: Dictionary[int, int] = {}
	for rail: GrindRail in rails:
		if rail == null:
			continue
		_rail_groups[rail.id] = rail.group_id
		_rail_routes[rail.id] = rail.route_id
		lanes[rail.id] = rail.lane
	for transfer: RailTransfer in transfers:
		if (transfer == null or not lanes.has(transfer.from_rail_id)
				or not lanes.has(transfer.to_rail_id)):
			continue
		_transfer_groups[transfer.id] = transfer.group_id
		_transfer_rails[transfer.id] = transfer.from_rail_id
		_transfer_right[transfer.id] = lanes[transfer.to_rail_id] > lanes[transfer.from_rail_id]
	_connectors = connectors
	for connector: RouteConnector in connectors:
		if connector == null or not connector.technical:
			_windows.append(0)
			continue
		_windows.append(simulation.seconds_to_ticks(connector.transition_window_seconds))
		_transition_groups[connector.transition_id] = connector.transition_group_id


## True if the course has something to judge: a rail or a technical connector.
func is_active() -> bool:
	return not _rail_groups.is_empty() or not _transition_groups.is_empty()


func has_rail(rail_id: int) -> bool:
	return _rail_groups.has(rail_id)


## The route of a rail; -1 for a rail that the course does not have.
func rail_route(rail_id: int) -> int:
	return _rail_routes.get(rail_id, -1)


## The rail that a transfer leaves; `GrindState.NONE` for a transfer that the course does not have.
func transfer_rail(transfer_id: int) -> int:
	return _transfer_rails.get(transfer_id, GrindState.NONE)


## True if a technical connector of the course has this transition id.
func has_transition(transition_id: int) -> bool:
	return _transition_groups.has(transition_id)


## The window of the connector at `index` of the course in ticks for the rate of the race (nearest
## tick, at least one); 0 for a connector that is not technical.
func transition_ticks(index: int) -> int:
	return _windows[index] if index >= 0 and index < _windows.size() else 0


## The changes of the last `after_movement` or `finish`: `grind_started`, `grind_ended`,
## `transfer_started`, and one `perfect_action` per accepted grant. The list is the judge's own and
## is emptied by the next of those calls.
func changes() -> Array[FlowChange]:
	return _changes


## One tick of a racer after its movement and the crash rules. `bits` are the events of the
## movement and `report` its report of this tick; `tick` is the race tick. A racer that has
## finished (`racing` false) keeps the entry tick of its grind in step with its rail and gets no
## record, no event and no grant.
func after_movement(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		motion: MotionState, bits: int, report: StepReport, racing: bool) -> void:
	_changes.clear()
	if (bits & _TAKE_OFF) != 0:
		grind.jump_tick = tick
	var harm: StringName = &""
	if (bits & MovementIntegrator.FELL) != 0:
		harm = SkillActionValidator.REASON_FELL
	elif (bits & _HARM) != 0:
		harm = SkillActionValidator.REASON_HIT
	# What an earlier tick left open resolves first: unpaid by the hit or the fall of this tick,
	# paid by a landing or a snap without one.
	if grind.exit_rail_id != GrindState.NONE or grind.transition_id != GrindState.NONE:
		if harm != &"":
			_close_open(tick, slot, grind, flow, harm)
		elif (bits & _SAFE) != 0:
			_pay_open(tick, slot, grind, flow)
	if (bits & _RAIL) != 0:
		if racing:
			_judge_rail(tick, slot, grind, flow, motion, bits, report, harm)
		elif (bits & (MovementIntegrator.GRIND_STARTED
				| MovementIntegrator.GRIND_TRANSFERRED)) != 0:
			grind.entry_tick = tick
		elif grind.rail_id == GrindState.NONE:
			grind.entry_tick = GrindState.NONE
	if racing and (bits & MovementIntegrator.ROUTE_CHANGED) != 0:
		_judge_crossing(tick, slot, grind, flow, bits, report, harm)


## The racer finished: an undecided exit and an open transition close unpaid (`finished`), and so
## does the grind of a racer that is still on its rail. It stays on the rail.
func finish(tick: int, slot: int, grind: GrindState, flow: FlowComponent) -> void:
	_changes.clear()
	_close_open(tick, slot, grind, flow, SkillLog.REASON_FINISHED)
	if grind.rail_id == GrindState.NONE:
		return
	_record_rail(tick, slot, grind.rail_id, SkillLog.REASON_FINISHED, flow, grind.entry_tick)
	if grind.transfer_id != GrindState.NONE:
		_record_transition(tick, slot, grind.transfer_id, SkillLog.REASON_FINISHED, flow,
				GrindState.NONE)


## The rail events of one tick of a racing racer, in the order in which they can happen.
func _judge_rail(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		motion: MotionState, bits: int, report: StepReport, harm: StringName) -> void:
	if (bits & MovementIntegrator.GRIND_STARTED) != 0:
		grind.entry_tick = tick
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_STARTED, report.rail_id,
				TAG_JUMP if report.airborne else TAG_ROUTE))
	if (bits & MovementIntegrator.TRANSFER_STARTED) != 0:
		_changes.append(FlowChange.create(FlowChange.Kind.TRANSFER_STARTED, report.transfer_id,
				TAG_RIGHT if _transfer_right.get(report.transfer_id, false) else TAG_LEFT))
	if (bits & MovementIntegrator.TRANSFER_MISSED) != 0:
		# The missed transfer has its own field: in a tick in which the racer also leaves the rail
		# (its end, a hit), `report.transfer_id` is the transfer that it was in, which is none.
		_clear_amounts()
		_record_transition(tick, slot, report.transfer_id,  # MUTATION
				SkillActionValidator.REASON_OUTSIDE_WINDOW, flow, tick)
	if (bits & MovementIntegrator.GRIND_TRANSFERRED) != 0:
		# The rail that the racer left is exited cleanly; then the transfer is the transition.
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_ENDED, report.rail_id,
				TAG_TRANSFER))
		_decide_rail(tick, slot, report.rail_id, flow, grind.entry_tick)
		_decide_transition(tick, slot, report.transfer_id, _transfer_groups, flow,
				tick - _params.lane_change_ticks + 1)
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_STARTED, grind.rail_id,
				TAG_TRANSFER))
		grind.entry_tick = tick
	if (bits & MovementIntegrator.GRIND_HOPPED) != 0:
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_ENDED, report.rail_id, TAG_HOP))
		_clear_amounts()
		if report.transfer_id != GrindState.NONE:
			_record_transition(tick, slot, report.transfer_id,
					SkillActionValidator.REASON_NOT_CLEARED, flow, GrindState.NONE)
		if harm != &"":
			_record_rail(tick, slot, report.rail_id, harm, flow, grind.entry_tick)
			grind.entry_tick = GrindState.NONE
		else:
			grind.exit_rail_id = report.rail_id
			grind.exit_kind = GrindState.EXIT_HOP
	if (bits & MovementIntegrator.GRIND_ENDED) != 0:
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_ENDED, report.rail_id,
				TAG_COMPLETED))
		if motion.mode == MotionState.Mode.GROUNDED:
			_decide_rail(tick, slot, report.rail_id, flow, grind.entry_tick)
			grind.entry_tick = GrindState.NONE
		else:
			grind.exit_rail_id = report.rail_id
			grind.exit_kind = GrindState.EXIT_END
	if (bits & MovementIntegrator.GRIND_LOST) != 0:
		_changes.append(FlowChange.create(FlowChange.Kind.GRIND_ENDED, report.rail_id,
				SkillLog.REASON_MAJOR if (bits & MovementIntegrator.HIT_MAJOR) != 0
				else SkillLog.REASON_MINOR))
		_clear_amounts()
		_record_rail(tick, slot, report.rail_id, SkillActionValidator.REASON_HIT, flow,
				grind.entry_tick)
		if report.transfer_id != GrindState.NONE:
			_record_transition(tick, slot, report.transfer_id, SkillActionValidator.REASON_HIT,
					flow, GrindState.NONE)
		grind.entry_tick = GrindState.NONE


## A racer that crossed a connector in this tick. A technical connector that it crossed in the air,
## from a take-off inside the window of the connector, is an open transition until it lands (paid
## at once if it lands in this tick). Crossed on the ground it is `not_airborne`, from an earlier
## take-off `outside_window`, in a tick with a hit or a fall `hit` or `fell`: no bonus, and the
## racer is on the other route all the same.
func _judge_crossing(tick: int, slot: int, grind: GrindState, flow: FlowComponent, bits: int,
		report: StepReport, harm: StringName) -> void:
	var index: int = report.connector_index
	if index < 0 or index >= _windows.size() or _windows[index] <= 0:
		return
	var id: int = _connectors[index].transition_id
	_clear_amounts()
	if harm != &"":
		_record_transition(tick, slot, id, harm, flow, grind.jump_tick)
	elif not report.airborne:
		_record_transition(tick, slot, id, SkillActionValidator.REASON_NOT_AIRBORNE, flow,
				GrindState.NONE)
	elif grind.jump_tick == GrindState.NONE or tick - grind.jump_tick >= _windows[index]:
		_record_transition(tick, slot, id, SkillActionValidator.REASON_OUTSIDE_WINDOW, flow,
				grind.jump_tick)
	elif (bits & MovementIntegrator.LANDED) != 0:
		_decide_transition(tick, slot, id, _transition_groups, flow, grind.jump_tick)
	else:
		if grind.transition_id != GrindState.NONE:
			# It crossed a second technical connector before it landed beyond the first.
			_record_transition(tick, slot, grind.transition_id,
					SkillActionValidator.REASON_NOT_CLEARED, flow, grind.jump_tick)
		grind.transition_id = id


## A landing or a snap without a hit: the undecided exit is a clean exit, and the open transition
## is completed.
func _pay_open(tick: int, slot: int, grind: GrindState, flow: FlowComponent) -> void:
	if grind.exit_rail_id != GrindState.NONE:
		_decide_rail(tick, slot, grind.exit_rail_id, flow, grind.entry_tick)
		grind.exit_rail_id = GrindState.NONE
		grind.exit_kind = GrindState.EXIT_NONE
		grind.entry_tick = GrindState.NONE
	if grind.transition_id != GrindState.NONE:
		_decide_transition(tick, slot, grind.transition_id, _transition_groups, flow,
				grind.jump_tick)
		grind.transition_id = GrindState.NONE


## Closes the undecided exit and the open transition without a payment, each with a record of
## the reason.
func _close_open(tick: int, slot: int, grind: GrindState, flow: FlowComponent,
		reason: StringName) -> void:
	_clear_amounts()
	if grind.exit_rail_id != GrindState.NONE:
		_record_rail(tick, slot, grind.exit_rail_id, reason, flow, grind.entry_tick)
		grind.exit_rail_id = GrindState.NONE
		grind.exit_kind = GrindState.EXIT_NONE
		grind.entry_tick = GrindState.NONE
	if grind.transition_id != GrindState.NONE:
		_record_transition(tick, slot, grind.transition_id, reason, flow, grind.jump_tick)
		grind.transition_id = GrindState.NONE


func _clear_amounts() -> void:
	_paid = 0
	_multiplier = 0


## Pays the rail grind of a rail through the economy and records the outcome.
func _decide_rail(tick: int, slot: int, rail_id: int, flow: FlowComponent,
		start_tick: int) -> void:
	_clear_amounts()
	var reason: StringName = _grant(slot, rail_id, GrindRail.ACTION_CODE,
			_rail_groups.get(rail_id, FlowComponent.NO_GROUP), _grind_flow,
			SkillActionValidator.OUTCOME_RAIL_GRIND, flow)
	_record_rail(tick, slot, rail_id, reason, flow, start_tick)


## Pays the perfect route transition of a rail transfer or of a technical connector (`groups` is
## the table of its kind) through the economy and records the outcome.
func _decide_transition(tick: int, slot: int, id: int, groups: Dictionary[int, int],
		flow: FlowComponent, start_tick: int) -> void:
	_clear_amounts()
	var reason: StringName = _grant(slot, id, RailTransfer.ACTION_CODE,
			groups.get(id, FlowComponent.NO_GROUP), _transition_flow,
			SkillActionValidator.OUTCOME_ROUTE_TRANSITION, flow)
	_record_transition(tick, slot, id, reason, flow, start_tick)


## A grant through the economy, in the reward group as a hazard group. Returns the reason of the
## record.
func _grant(slot: int, id: int, action_code: int, group_id: int, base: int, outcome: StringName,
		flow: FlowComponent) -> StringName:
	var key: int = SkillActionId.create(_race_id, slot, id, action_code).key()
	var had_key: bool = flow.has_key(key)
	var ledger_full: bool = flow.ledger_keys.size() >= FlowComponent.MAX_LEDGER_ENTRIES
	var full: bool = flow.meter >= _meter_max
	_paid = _economy.grant(flow, SkillEvent.skill(key, group_id, RewardGroup.Kind.HAZARD, base))
	if had_key:
		return SkillActionValidator.REASON_DUPLICATE
	if not flow.has_key(key):
		return SkillLog.REASON_LEDGER_FULL if ledger_full else SkillLog.REASON_INVALID
	var group: RewardGroup = flow.group_of(group_id)
	_multiplier = group.multiplier if group != null else 0
	_changes.append(FlowChange.create(FlowChange.Kind.PERFECT_ACTION, id, outcome, key))
	if _paid == 0 and full:
		return SkillActionValidator.REASON_METER_FULL_COMBO_ONLY
	return SkillActionValidator.REASON_GRANTED


func _record_rail(tick: int, slot: int, rail_id: int, reason: StringName, flow: FlowComponent,
		start_tick: int) -> void:
	_record(tick, slot, rail_id, GrindRail.ACTION_CODE,
			_rail_groups.get(rail_id, FlowComponent.NO_GROUP), _grind_flow,
			SkillActionValidator.OUTCOME_RAIL_GRIND, reason, flow, start_tick)


func _record_transition(tick: int, slot: int, id: int, reason: StringName, flow: FlowComponent,
		start_tick: int) -> void:
	var group_id: int = _transfer_groups.get(id, _transition_groups.get(id,
			FlowComponent.NO_GROUP))
	_record(tick, slot, id, RailTransfer.ACTION_CODE, group_id, _transition_flow,
			SkillActionValidator.OUTCOME_ROUTE_TRANSITION, reason, flow, start_tick)


## A record of the skill log; `start_tick` is the race tick in which the grind, the transfer or
## the take-off that it judges began, or `GrindState.NONE`.
func _record(tick: int, slot: int, id: int, action_code: int, group_id: int, base: int,
		outcome: StringName, reason: StringName, flow: FlowComponent, start_tick: int) -> void:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.key = SkillActionId.create(_race_id, slot, id, action_code).key()
	entry.group_id = group_id
	entry.outcome = outcome
	entry.reason = reason
	entry.base_flow = base
	entry.multiplier = _multiplier
	entry.flow_change = _paid
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	entry.opportunity_id = id
	entry.start_tick = start_tick
	_economy.get_log().append(entry)
