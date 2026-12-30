class_name LaunchJudge
extends RefCounted
## The aerial trick and the perfect landing of the marked launches of a course (01 "Perfect
## actions": the rows "Aerial trick" and "Perfect landing" and the paragraph below the table; 01
## "Inputs": the airborne priority of Space; docs/FLOW_SYSTEM.md section 16; docs/TECHNICAL_PLAN.md
## TD-050). Owned by `SkillActionValidator`, which hands it the calls of `RaceSimulation.step`; its
## outcomes and reasons are the validator's. No node, no clock, no random source.
##
## A racer that runs over the lip of a ramp on the ground takes off (`MovementIntegrator.LAUNCHED`)
## and its launch opens: the race tick T of the take-off, and the tick C in which the parabola of
## the movement brings it down on the route surface, computed once at the take-off by the air step
## of the integrator. The trick window is `trick_ticks()` ticks from T + `trick_offset_ticks`, the
## landing window the last `landing_ticks()` ticks up to and including C. A JUMP_CONTEXT press
## before the movement of a tick is taken by the landing window if it is open and free, else by the
## trick window if it is open and free (one action per press; the grind hop of a racer on a rail
## comes before both, so the race does not ask the windows then: TD-058; the card jump of Phase 06
## does not exist yet). A taken press does not reach the movement. A landing
## without a hit or a fall pays the trick (one per launch) and, on the eligible landing surface,
## the perfect landing (one per launch); there a landing without a press in the landing window
## keeps `FlowConfig.landing_penalty_speed_factor` of the forward speed. A racer that comes down
## on a rail (`MovementIntegrator.GRIND_STARTED`) has landed under control, and not on the eligible
## landing surface: the trick is paid, the landing is `not_eligible`, no penalty. A hit or a fall
## closes the launch unpaid.

const _HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## The longest flight that the prediction of the contact follows, in seconds of race time.
const _CONTACT_LIMIT_SECONDS: float = 10.0

var _params: MovementParams = null
var _economy: FlowEconomy = null
var _race_id: int = 0
var _meter_max: int = 100
var _trick_flow: int = 0
var _landing_flow: int = 0
var _penalty_factor: float = 1.0
var _trick_ticks: int = 1
var _landing_ticks: int = 1
var _contact_limit: int = 1
var _launches: Array[LaunchOpportunity] = []
## The trick offset of each launch in ticks.
var _offsets: PackedInt32Array = PackedInt32Array()
var _index_by_trick: Dictionary[int, int] = {}
## The ramps of the launches for the movement; null without a launch.
var _ground: GroundProfile = null
var _changes: Array[FlowChange] = []
var _paid: int = 0
var _multiplier: int = 0


## `launches` are the launches of the course (null entries are left out); `economy` is the
## economy of the race, through which the judge pays and into whose log it writes.
func _init(launches: Array[LaunchOpportunity], params: MovementParams, economy: FlowEconomy,
		simulation: SimulationConfig, race_id: int) -> void:
	_params = params
	_economy = economy
	_race_id = race_id
	var config: FlowConfig = economy.get_config()
	_meter_max = config.meter_max_flow
	_trick_flow = config.trick_flow
	_landing_flow = config.perfect_landing_flow
	_penalty_factor = config.landing_penalty_speed_factor
	_trick_ticks = simulation.seconds_to_ticks(config.trick_window_seconds)
	_landing_ticks = simulation.seconds_to_ticks(config.landing_window_seconds)
	_contact_limit = simulation.seconds_to_ticks(_CONTACT_LIMIT_SECONDS)
	var ramps: Array[LaunchRamp] = []
	for launch: LaunchOpportunity in launches:
		if launch == null or launch.ramp == null:
			continue
		_index_by_trick[launch.trick_id()] = _launches.size()
		_launches.append(launch)
		_offsets.append(simulation.seconds_to_ticks(launch.trick_offset_seconds))
		ramps.append(launch.ramp)
	if not ramps.is_empty():
		_ground = GroundProfile.new()
		_ground.set_ramps(ramps)


## The ramps of the launches, for `MovementIntegrator.step_on_course`; null without a launch.
func ground() -> GroundProfile:
	return _ground


func launch_count() -> int:
	return _launches.size()


func launch_at(index: int) -> LaunchOpportunity:
	return _launches[index]


## The place of the launch with this trick id in the list, or -1.
func index_of(trick_id: int) -> int:
	return _index_by_trick.get(trick_id, -1)


## The windows in ticks for the rate of the race: nearest tick, at least one.
func trick_ticks() -> int:
	return _trick_ticks


func landing_ticks() -> int:
	return _landing_ticks


## The ticks from the take-off to the first tick of the trick window of the launch at `index`.
func trick_offset_ticks(index: int) -> int:
	return _offsets[index]


## The changes of the last call of `take_air_press`, `after_launch` or `finish_launch`: one
## `perfect_action` per accepted grant, `skill_missed` and `landing_penalty`. The list is the
## judge's own and is emptied by the next of those calls.
func changes() -> Array[FlowChange]:
	return _changes


## The race tick in which a racer that is airborne after the movement of tick `tick` at `height`
## with `vertical_speed` comes down on the route surface, by the air step of the integrator; NONE
## if it does not within `_CONTACT_LIMIT_SECONDS`.
func predict_contact(tick: int, height: float, vertical_speed: float) -> int:
	var h: float = height
	var v: float = vertical_speed
	for ahead: int in range(1, _contact_limit + 1):
		var start: float = h
		h += v * _params.tick_seconds - _params.gravity_height_step
		v -= _params.gravity_speed_step
		if v <= 0.0 and start >= 0.0 and h <= MovementIntegrator.LANDING_TOLERANCE:
			return tick + ahead
	return LaunchState.NONE


## A JUMP_CONTEXT press of a racer whose launch is open, in race tick `tick`, before the movement
## (01 "Inputs": "valid pre-landing technique, valid trick window ... only consume one action per
## press"). Returns true if a window took the press; the race then keeps it from the movement. A
## press in a window that has taken one already is a `duplicate`; a press outside both windows is
## `outside_window` (outcome `trick` up to the end of the trick window, `perfect_landing` after it)
## with a `skill_missed` change. Neither is taken.
func take_air_press(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> bool:
	_changes.clear()
	var index: int = index_of(launch.launch_id)
	if index < 0:
		return false
	var opportunity: LaunchOpportunity = _launches[index]
	var trick_first: int = launch.take_off_tick + _offsets[index]
	var trick_last: int = trick_first + _trick_ticks - 1
	var in_trick: bool = tick >= trick_first and tick <= trick_last
	var in_landing: bool = (launch.contact_tick != LaunchState.NONE
			and tick > launch.contact_tick - _landing_ticks and tick <= launch.contact_tick)
	if in_landing and launch.landing_tick == LaunchState.NONE:
		launch.landing_tick = tick
		return true
	if in_trick and launch.trick_tick == LaunchState.NONE:
		launch.trick_tick = tick
		return true
	_paid = 0
	_multiplier = 0
	if in_landing or in_trick:
		var outcome: StringName = (SkillActionValidator.OUTCOME_PERFECT_LANDING if in_landing
				else SkillActionValidator.OUTCOME_TRICK)
		_record(tick, slot, opportunity, outcome, SkillActionValidator.REASON_DUPLICATE, flow,
				tick)
		return false
	launch.missed_tick = tick
	var landing: bool = tick > trick_last
	var missed: StringName = (SkillActionValidator.OUTCOME_PERFECT_LANDING if landing
			else SkillActionValidator.OUTCOME_TRICK)
	_record(tick, slot, opportunity, missed, SkillActionValidator.REASON_OUTSIDE_WINDOW, flow,
			tick)
	_changes.append(FlowChange.create(FlowChange.Kind.SKILL_MISSED,
			opportunity.landing_id if landing else opportunity.trick_id(), missed))
	return false


## One tick of a racer after its movement and the crash rules. `bits` are the events of the
## movement; `s0` and `lateral0` its position along and across the route at the start of the
## tick. A hit or a fall closes an open launch unpaid (`hit`); a landing, on the ground or on a
## rail, resolves it; a take-off without a hit opens the launch of the ramp that the racer stood
## on.
func after_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		motion: MotionState, bits: int, s0: float, lateral0: float) -> void:
	_changes.clear()
	var harmed: bool = (bits & _HARM) != 0
	if launch.is_open():
		if harmed:
			_close(tick, slot, launch, flow, SkillActionValidator.REASON_HIT)
		elif (bits & (MovementIntegrator.LANDED | MovementIntegrator.GRIND_STARTED)) != 0:
			_land(tick, slot, launch, flow, motion,
					(bits & MovementIntegrator.GRIND_STARTED) != 0)
	if (bits & MovementIntegrator.LAUNCHED) != 0 and not harmed and _ground != null:
		var ramp: LaunchRamp = _ground.ramp_under(motion.route_id, s0,
				_params.nearest_lane(lateral0))
		if ramp != null and index_of(ramp.id) >= 0:
			launch.clear()
			launch.launch_id = ramp.id
			launch.take_off_tick = tick
			launch.contact_tick = predict_contact(tick, motion.height, motion.vertical_speed)


## The racer finished while its launch was open: the launch closes unpaid (`finished`).
func finish_launch(tick: int, slot: int, launch: LaunchState, flow: FlowComponent) -> void:
	_changes.clear()
	if launch.is_open():
		_close(tick, slot, launch, flow, SkillLog.REASON_FINISHED)


## The landing of an open launch without a hit or a fall: the controlled landing of 01. The trick
## is credited first, then the landing is judged on the eligible landing surface. A rail
## (`on_rail`) is never that surface.
func _land(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		motion: MotionState, on_rail: bool) -> void:
	var opportunity: LaunchOpportunity = _launches[index_of(launch.launch_id)]
	var reason: StringName = SkillActionValidator.REASON_NO_PRESS
	_paid = 0
	_multiplier = 0
	if launch.trick_tick != LaunchState.NONE:
		reason = _grant(slot, opportunity, true, flow)
	_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_TRICK, reason, flow,
			launch.trick_tick)
	_paid = 0
	_multiplier = 0
	var lane: int = _params.nearest_lane(motion.lateral)
	var pressed: bool = (launch.landing_tick != LaunchState.NONE and launch.landing_tick <= tick
			and tick - launch.landing_tick < _landing_ticks)
	if on_rail or not opportunity.lands_on(motion.route_id, motion.s, lane):
		_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_PERFECT_LANDING,
				SkillActionValidator.REASON_NOT_ELIGIBLE, flow, launch.landing_tick)
	elif pressed:
		reason = _grant(slot, opportunity, false, flow)
		_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_PERFECT_LANDING, reason,
				flow, launch.landing_tick)
	else:
		# 01: "Perfect landings preserve momentum where marked drops would otherwise apply a
		# small landing penalty". A press that came before the window is `outside_window`.
		motion.forward_speed *= _penalty_factor
		reason = SkillActionValidator.REASON_NO_PRESS
		if launch.missed_tick != LaunchState.NONE and launch.missed_tick > _trick_last(launch):
			reason = SkillActionValidator.REASON_OUTSIDE_WINDOW
		_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_LANDING_PENALTY, reason,
				flow, launch.missed_tick)
		_changes.append(FlowChange.create(FlowChange.Kind.LANDING_PENALTY, opportunity.landing_id,
				reason))
	launch.clear()


## Closes an open launch without a payment: one `trick` and one `perfect_landing` record with
## the reason.
func _close(tick: int, slot: int, launch: LaunchState, flow: FlowComponent,
		reason: StringName) -> void:
	var opportunity: LaunchOpportunity = _launches[index_of(launch.launch_id)]
	_paid = 0
	_multiplier = 0
	_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_TRICK, reason, flow,
			launch.trick_tick)
	_record(tick, slot, opportunity, SkillActionValidator.OUTCOME_PERFECT_LANDING, reason, flow,
			launch.landing_tick)
	launch.clear()


func _trick_last(launch: LaunchState) -> int:
	return (launch.take_off_tick + _offsets[index_of(launch.launch_id)] + _trick_ticks - 1)


## Pays the trick (`trick`) or the perfect landing through the economy, in the launch group of
## the launch. Returns the reason of the record.
func _grant(slot: int, opportunity: LaunchOpportunity, trick: bool,
		flow: FlowComponent) -> StringName:
	var key: int = _key(slot, opportunity, trick)
	var had_key: bool = flow.has_key(key)
	var ledger_full: bool = flow.ledger_keys.size() >= FlowComponent.MAX_LEDGER_ENTRIES
	var full: bool = flow.meter >= _meter_max
	_paid = _economy.grant(flow, SkillEvent.skill(key, opportunity.group_id,
			RewardGroup.Kind.LAUNCH, _trick_flow if trick else _landing_flow))
	if had_key:
		return SkillActionValidator.REASON_DUPLICATE
	if not flow.has_key(key):
		return SkillLog.REASON_LEDGER_FULL if ledger_full else SkillLog.REASON_INVALID
	var group: RewardGroup = flow.group_of(opportunity.group_id)
	_multiplier = group.multiplier if group != null else 0
	_changes.append(FlowChange.create(FlowChange.Kind.PERFECT_ACTION,
			opportunity.trick_id() if trick else opportunity.landing_id,
			SkillActionValidator.OUTCOME_TRICK if trick
			else SkillActionValidator.OUTCOME_PERFECT_LANDING, key))
	if _paid == 0 and full:
		return SkillActionValidator.REASON_METER_FULL_COMBO_ONLY
	return SkillActionValidator.REASON_GRANTED


func _key(slot: int, opportunity: LaunchOpportunity, trick: bool) -> int:
	if trick:
		return SkillActionId.create(_race_id, slot, opportunity.trick_id(),
				LaunchOpportunity.TRICK_ACTION_CODE).key()
	return SkillActionId.create(_race_id, slot, opportunity.landing_id,
			LaunchOpportunity.LANDING_ACTION_CODE).key()


## A record of the skill log for the trick or the landing of `opportunity`; `press_tick` is the
## tick of the press that it judges (its `start_tick`), or NONE.
func _record(tick: int, slot: int, opportunity: LaunchOpportunity, outcome: StringName,
		reason: StringName, flow: FlowComponent, press_tick: int) -> void:
	var trick: bool = outcome == SkillActionValidator.OUTCOME_TRICK
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = tick
	entry.slot = slot
	entry.key = _key(slot, opportunity, trick)
	entry.group_id = opportunity.group_id
	entry.outcome = outcome
	entry.reason = reason
	entry.base_flow = _trick_flow if trick else _landing_flow
	if outcome == SkillActionValidator.OUTCOME_LANDING_PENALTY:
		entry.base_flow = 0
	entry.multiplier = _multiplier
	entry.flow_change = _paid
	entry.meter_after = flow.meter
	entry.combo_after = flow.combo_count
	entry.opportunity_id = opportunity.trick_id() if trick else opportunity.landing_id
	entry.start_tick = press_tick
	_economy.get_log().append(entry)
