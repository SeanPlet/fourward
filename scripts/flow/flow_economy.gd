class_name FlowEconomy
extends RefCounted
## The rules of the FLOW economy (01 "FLOW economy", "Boost and Overdrive"; docs/FLOW_SYSTEM.md;
## docs/TECHNICAL_PLAN.md TD-044 to TD-047): grants, the combo and its grace, boost and
## Overdrive, the strongest speed multiplier, the crash rules and the finish. It changes the
## `FlowComponent` of one racer at a time inside `RaceSimulation.step`, keeps a record of every
## grant, refusal, BOOST press, crash and expiry in the skill log, and lists the changes that the
## race publishes as events. No node, no clock, no random source. A race builds one at set-up,
## with the durations converted once for its tick rate.
##
## One tick of one racer: `begin`; `before_movement` (the grace runs down, then the cooldown,
## then a BOOST press is judged); `speed_multiplier` for its movement; `crash` if the movement
## reported a hit or a fall; `grant` for each grant of the tick; `after_movement` (the running
## boost counts down and may end); `finish` if the racer crossed the finish gate; `changes`.

## Causes of a change that are no reason of the log: the combo stepped, a boost ran out.
const CAUSE_STEP: StringName = &"step"
const CAUSE_EXPIRED: StringName = &"expired"

var _config: FlowConfig = null
var _race_id: int = 0
var _log: SkillLog = null
var _grace_ticks: int = 1
var _boost_ticks: int = 1
var _overdrive_ticks: int = 1
var _cooldown_ticks: int = 1
var _tick: int = 0
var _slot: int = 0
var _changes: Array[FlowChange] = []


## `config` must have no problems; the economy keeps a copy, so a later change of it does not
## reach the race. Without `skill_log` the economy keeps a log of its own.
func _init(config: FlowConfig, simulation: SimulationConfig, race_id: int,
		skill_log: SkillLog = null) -> void:
	_config = config.duplicate() as FlowConfig
	_race_id = race_id
	_log = skill_log if skill_log != null else SkillLog.new(config.skill_log_capacity)
	_grace_ticks = simulation.seconds_to_ticks(config.combo_grace_seconds)
	_boost_ticks = simulation.seconds_to_ticks(config.boost_seconds)
	_overdrive_ticks = simulation.seconds_to_ticks(config.overdrive_seconds)
	_cooldown_ticks = simulation.seconds_to_ticks(config.boost_cooldown_seconds)


func get_config() -> FlowConfig:
	return _config


func get_log() -> SkillLog:
	return _log


## The durations in ticks for the rate of the race: nearest tick, at least one.
func grace_ticks() -> int:
	return _grace_ticks


func boost_ticks() -> int:
	return _boost_ticks


func overdrive_ticks() -> int:
	return _overdrive_ticks


func cooldown_ticks() -> int:
	return _cooldown_ticks


## Starts the FLOW part of the tick of one racer: what follows is recorded for this tick and
## slot, and `changes` lists only what follows.
func begin(tick: int, slot: int) -> void:
	_tick = tick
	_slot = slot
	_changes.clear()


## The changes since `begin`, in the order in which they happened. The list is the economy's
## own and is emptied by the next `begin`: read it before.
func changes() -> Array[FlowChange]:
	return _changes


## Before the movement of the tick. The grace of the combo runs down and the combo expires when
## it reaches 0; the cooldown runs down; then a BOOST press starts a boost or an Overdrive, or is
## refused: while a boost or an Overdrive runs, in a tick that began in the cooldown, in a
## recovery (TD-045) and below the threshold.
func before_movement(flow: FlowComponent, boost_pressed: bool, recovering: bool) -> void:
	if flow.grace_ticks_left > 0:
		flow.grace_ticks_left -= 1
		if flow.grace_ticks_left == 0:
			var expired: int = flow.combo_count
			flow.combo_count = 0
			_changes.append(FlowChange.create(FlowChange.Kind.COMBO_EXPIRED, expired,
					CAUSE_EXPIRED))
			_record(SkillLog.OUTCOME_COMBO_EXPIRED, SkillLog.REASON_GRACE_ENDED, flow, 0)
	var cooling: bool = flow.boost.cooldown_ticks_left > 0
	if cooling:
		flow.boost.cooldown_ticks_left -= 1
	if boost_pressed:
		_press(flow, cooling, recovering)


## The multipliers of the FLOW speed sources of the racer that are active now. Task
## 02-powerstep-chain adds the mini-turbo.
func active_multipliers(flow: FlowComponent) -> PackedFloat64Array:
	var active: PackedFloat64Array = PackedFloat64Array()
	if flow.boost.kind == BoostState.Kind.BOOST:
		active.append(_config.boost_multiplier)
	elif flow.boost.kind == BoostState.Kind.OVERDRIVE:
		active.append(_config.overdrive_multiplier)
	return active


## The strongest active speed multiplier of the racer (01): 1.0 without one. The movement caps
## the effective speed. Equal to `strongest_multiplier(active_multipliers(flow))`, without the
## list.
func speed_multiplier(flow: FlowComponent) -> float:
	if flow.boost.kind == BoostState.Kind.NONE:
		return 1.0
	var active: float = (_config.boost_multiplier if flow.boost.kind == BoostState.Kind.BOOST
			else _config.overdrive_multiplier)
	return active if active > 1.0 else 1.0


## The strongest of the multipliers, and 1.0 if none is above it. A value that is not a finite
## number counts as none. Sources never multiply with each other (01).
static func strongest_multiplier(active: PackedFloat64Array) -> float:
	var strongest: float = 1.0
	for value: float in active:
		if is_finite(value) and value > strongest:
			strongest = value
	return strongest


## The combo multiplier for this many prior qualifying events: the tier of 01, at most the cap.
func tier_multiplier(prior_events: int) -> int:
	var tier: int = 0
	for start: int in _config.combo_tier_starts:
		if prior_events >= start:
			tier += 1
	return clampi(tier, 1, _config.combo_multiplier_cap)


## A hit or a fall (docs/plans/PHASE_02.md section 4.3): the combo is reset, a running boost or
## Overdrive ends and its cooldown starts, and the meter keeps
## `floor(meter * (100 - crash_deduction_percent) / 100)` (TD-046). The race calls it once per
## recovery, in the tick in which the movement reports the hit or the fall. `cause` is
## `SkillLog.REASON_MINOR`, `REASON_MAJOR` or `REASON_FALL`.
func crash(flow: FlowComponent, cause: StringName) -> void:
	if flow.combo_count > 0:
		flow.combo_count = 0
		_changes.append(FlowChange.create(FlowChange.Kind.COMBO_CHANGED, 0, cause))
	flow.grace_ticks_left = 0
	if flow.boost.is_active():
		_end_boost(flow, cause)
	@warning_ignore("integer_division")
	var kept: int = flow.meter * (100 - _config.crash_deduction_percent) / 100
	var lost: int = flow.meter - kept
	flow.meter = kept
	if lost > 0:
		_changes.append(FlowChange.create(FlowChange.Kind.FLOW_LOST, lost, cause))
	_record(SkillLog.OUTCOME_CRASH, cause, flow, -lost)


## One grant of the current tick (01 "FLOW economy"). Returns the FLOW that it paid. A grant is
## refused, and pays nothing, if it is malformed, names another race or racer, has a key that the
## ledger holds, or finds the ledger full. A skill grant is multiplied by the tier of its group,
## limited by the caps of its group and clipped at the top of the meter; the first grant of a
## group steps the combo and restarts its grace, also when the meter is full. A passive grant is
## clipped at the top of the meter and changes neither the combo nor its grace.
func grant(flow: FlowComponent, event: SkillEvent) -> int:
	if event == null:
		_record(SkillLog.OUTCOME_REFUSED, SkillLog.REASON_INVALID, flow, 0)
		return 0
	var refusal: StringName = _refusal(flow, event)
	if refusal != &"":
		refuse(event, refusal, flow)
		return 0
	if event.kind == SkillEvent.Kind.PASSIVE:
		return _grant_passive(flow, event)
	return _grant_skill(flow, event)


## Records a grant that pays nothing for a reason that the caller decided (the race: not
## racing, finished, no such racer). `flow` may be null.
func refuse(event: SkillEvent, reason: StringName, flow: FlowComponent) -> void:
	var entry: SkillLogEntry = _entry(SkillLog.OUTCOME_REFUSED, reason, flow, 0)
	if event != null:
		entry.key = event.key
		entry.group_id = event.group_id
		entry.base_flow = event.base_flow
	_log.append(entry)


## After the movement and the grants of the tick: a running boost or Overdrive counts down, and
## in its last tick it ends and its cooldown starts.
func after_movement(flow: FlowComponent) -> void:
	if not flow.boost.is_active():
		return
	flow.boost.ticks_left -= 1
	if flow.boost.ticks_left <= 0:
		_end_boost(flow, CAUSE_EXPIRED)


## The racer crossed the finish gate (TD-046): the combo, its grace, the boost and the cooldown
## are reset; the meter keeps its value.
func finish(flow: FlowComponent) -> void:
	if flow.combo_count > 0:
		flow.combo_count = 0
		_changes.append(FlowChange.create(FlowChange.Kind.COMBO_CHANGED, 0,
				SkillLog.REASON_FINISHED))
	flow.grace_ticks_left = 0
	if flow.boost.is_active():
		_end_boost(flow, SkillLog.REASON_FINISHED)
	flow.boost.cooldown_ticks_left = 0


## A passive grant of one token of `FlowConfig.token_flow` (no token exists before Phase 04).
func token_event(reward_key: int) -> SkillEvent:
	return SkillEvent.passive(reward_key, _config.token_flow)


func _press(flow: FlowComponent, cooling: bool, recovering: bool) -> void:
	var refusal: StringName = &""
	if flow.boost.kind == BoostState.Kind.BOOST:
		refusal = SkillLog.REASON_BOOST_ACTIVE
	elif flow.boost.kind == BoostState.Kind.OVERDRIVE:
		refusal = SkillLog.REASON_OVERDRIVE_ACTIVE
	elif cooling:
		refusal = SkillLog.REASON_COOLDOWN
	elif recovering:
		refusal = SkillLog.REASON_RECOVERING
	elif flow.meter >= _config.overdrive_threshold_flow:
		_start(flow, BoostState.Kind.OVERDRIVE, _config.overdrive_spend_flow, _overdrive_ticks)
		return
	elif flow.meter >= _config.boost_threshold_flow:
		_start(flow, BoostState.Kind.BOOST, _config.boost_spend_flow, _boost_ticks)
		return
	else:
		refusal = SkillLog.REASON_NOT_ENOUGH_FLOW
	_record(SkillLog.OUTCOME_REFUSED, refusal, flow, 0)


## Spends the FLOW and starts the boost. Overdrive also consumes the combo (01).
func _start(flow: FlowComponent, kind: BoostState.Kind, spend: int, ticks: int) -> void:
	var spent: int = mini(spend, flow.meter)
	flow.meter -= spent
	flow.boost.kind = kind
	flow.boost.ticks_left = ticks
	var overdrive: bool = kind == BoostState.Kind.OVERDRIVE
	var reason: StringName = SkillLog.REASON_OVERDRIVE if overdrive else SkillLog.REASON_BOOST
	_changes.append(FlowChange.create(FlowChange.Kind.OVERDRIVE_STARTED if overdrive
			else FlowChange.Kind.BOOST_STARTED, spent, reason))
	if overdrive and flow.combo_count > 0:
		flow.combo_count = 0
		flow.grace_ticks_left = 0
		_changes.append(FlowChange.create(FlowChange.Kind.COMBO_CHANGED, 0, reason))
	_record(SkillLog.OUTCOME_ACTIVATED, reason, flow, -spent)


func _end_boost(flow: FlowComponent, cause: StringName) -> void:
	var ended: FlowChange.Kind = (FlowChange.Kind.OVERDRIVE_ENDED
			if flow.boost.kind == BoostState.Kind.OVERDRIVE else FlowChange.Kind.BOOST_ENDED)
	flow.boost.kind = BoostState.Kind.NONE
	flow.boost.ticks_left = 0
	flow.boost.cooldown_ticks_left = _cooldown_ticks
	_changes.append(FlowChange.create(ended, 0, cause))


## Why a grant is refused before anything is paid, or "" if it is not.
func _refusal(flow: FlowComponent, event: SkillEvent) -> StringName:
	var id: SkillActionId = SkillActionId.from_key(event.key)
	var skill: bool = event.kind == SkillEvent.Kind.SKILL
	if (id == null or event.base_flow < 0 or event.kind >= SkillEvent.KIND_COUNT
			or (skill and (event.group_id < 0 or event.group_kind >= RewardGroup.KIND_COUNT))):
		return SkillLog.REASON_INVALID
	if id.race_id != _race_id or id.racer_slot != _slot:
		return SkillLog.REASON_WRONG_RACER
	if flow.has_key(event.key):
		return SkillLog.REASON_DUPLICATE
	if skill:
		var group: RewardGroup = flow.group_of(event.group_id)
		if group != null and group.kind != event.group_kind:
			return SkillLog.REASON_INVALID
	if flow.ledger_keys.size() >= FlowComponent.MAX_LEDGER_ENTRIES:
		return SkillLog.REASON_LEDGER_FULL
	return &""


func _grant_passive(flow: FlowComponent, event: SkillEvent) -> int:
	var paid: int = mini(event.base_flow, _config.meter_max_flow - flow.meter)
	flow.meter += paid
	flow.ledger_keys.append(event.key)
	flow.ledger_groups.append(FlowComponent.NO_GROUP)
	var reason: StringName = (SkillLog.REASON_PAID if paid == event.base_flow
			else SkillLog.REASON_METER_FULL)
	_changes.append(FlowChange.create(FlowChange.Kind.GRANTED, paid, reason, event.key))
	_record_grant(event, FlowComponent.NO_GROUP, reason, 1, paid, flow)
	return paid


## The group pays its target once: the highest base (hazard) or the capped sum of the bases
## (launch), times its multiplier, at most `group_cap_flow`. A grant pays what the target exceeds
## the credit of the group by, clipped at the top of the meter. The reason names the last rule
## that made the payment smaller than base times multiplier.
func _grant_skill(flow: FlowComponent, event: SkillEvent) -> int:
	var group: RewardGroup = flow.group_of(event.group_id)
	var first: bool = group == null
	if first:
		group = RewardGroup.create(event.group_id, event.group_kind,
				tier_multiplier(flow.combo_count))
		flow.groups.append(group)
	var multiplier: int = group.multiplier
	var reason: StringName = SkillLog.REASON_PAID
	if group.kind == RewardGroup.Kind.LAUNCH:
		group.base_flow += event.base_flow
	else:
		group.base_flow = maxi(group.base_flow, event.base_flow)
	var due: int = maxi(0, group.base_flow * multiplier - group.credited_flow)
	if due < event.base_flow * multiplier:
		reason = SkillLog.REASON_SHARED
	if (group.kind == RewardGroup.Kind.LAUNCH
			and group.base_flow > _config.launch_group_base_cap_flow):
		var launch_due: int = maxi(0, _config.launch_group_base_cap_flow * multiplier
				- group.credited_flow)
		if launch_due < due:
			due = launch_due
			reason = SkillLog.REASON_CAPPED
	var group_room: int = maxi(0, _config.group_cap_flow - group.credited_flow)
	if due > group_room:
		due = group_room
		reason = SkillLog.REASON_CAPPED
	group.credited_flow += due
	var paid: int = mini(due, _config.meter_max_flow - flow.meter)
	if paid < due:
		reason = SkillLog.REASON_METER_FULL
	flow.meter += paid
	flow.ledger_keys.append(event.key)
	flow.ledger_groups.append(event.group_id)
	_changes.append(FlowChange.create(FlowChange.Kind.GRANTED, paid, reason, event.key))
	if first:
		flow.combo_count += 1
		flow.grace_ticks_left = _grace_ticks
		_changes.append(FlowChange.create(FlowChange.Kind.COMBO_CHANGED, flow.combo_count,
				CAUSE_STEP))
	_record_grant(event, event.group_id, reason, multiplier, paid, flow)
	return paid


func _record(outcome: StringName, reason: StringName, flow: FlowComponent, change: int) -> void:
	_log.append(_entry(outcome, reason, flow, change))


func _record_grant(event: SkillEvent, group_id: int, reason: StringName, multiplier: int,
		paid: int, flow: FlowComponent) -> void:
	var entry: SkillLogEntry = _entry(SkillLog.OUTCOME_GRANTED, reason, flow, paid)
	entry.key = event.key
	entry.group_id = group_id
	entry.base_flow = event.base_flow
	entry.multiplier = multiplier
	_log.append(entry)


func _entry(outcome: StringName, reason: StringName, flow: FlowComponent,
		change: int) -> SkillLogEntry:
	var entry: SkillLogEntry = SkillLogEntry.new()
	entry.tick = _tick
	entry.slot = _slot
	entry.outcome = outcome
	entry.reason = reason
	entry.flow_change = change
	if flow != null:
		entry.meter_after = flow.meter
		entry.combo_after = flow.combo_count
	return entry
