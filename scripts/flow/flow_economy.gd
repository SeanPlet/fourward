class_name FlowEconomy
extends RefCounted
## The rules of the FLOW economy (01 "FLOW economy", "Boost and Overdrive", "Powerstep";
## docs/FLOW_SYSTEM.md; docs/TECHNICAL_PLAN.md TD-044 to TD-047, TD-049): grants, the combo and
## its grace, boost and Overdrive, the Powerstep chain with its cashout, mini-turbo, lockout and
## skid, the strongest speed multiplier, the crash rules and the finish. It changes the
## `FlowComponent` of one racer at a time inside `RaceSimulation.step`, keeps a record of every
## grant, refusal, BOOST press, release of E, crash and expiry in the skill log, and lists the
## changes that the race publishes as events. No node, no clock, no random source. A race builds
## one at set-up, with the durations converted once for its tick rate.
##
## One tick of one racer: `begin`; `before_movement` (the grace runs down, then the cooldown and
## the lockout; a chain whose gap ran out expires; then a BOOST press and a release of E are
## judged); `speed_multiplier` for its movement; `crash` if the movement reported a hit or a
## fall; `released`, `start_skid`, `grant` and `add_qualified_transition` as the validator and
## the sources decide; `after_movement` (the skid, the mini-turbo and the boost count down and
## may end); `finish` if the racer crossed the finish gate; `changes`.

## Causes of a change that are no reason of the log: the combo stepped, a boost ran out.
const CAUSE_STEP: StringName = &"step"
const CAUSE_EXPIRED: StringName = &"expired"
## Causes of a skid: a press started its lane change in this tick, or a queued shift did, whose
## first move is in the next tick.
const CAUSE_PRESSED: StringName = &"pressed"
const CAUSE_QUEUED: StringName = &"queued"
## The tags of the chain tiers from tier 1 (01: "call the gold Powerstep tier Gold Step in UI").
const TIER_TAGS: Array[StringName] = [&"powerstep", &"hyperstep", &"gold_step"]

var _config: FlowConfig = null
var _race_id: int = 0
var _log: SkillLog = null
var _grace_ticks: int = 1
var _boost_ticks: int = 1
var _overdrive_ticks: int = 1
var _cooldown_ticks: int = 1
var _gap_ticks: int = 1
var _lockout_ticks: int = 1
var _commitment_ticks: int = 1
## The ticks of the mini-turbo of each tier, from tier 1.
var _turbo_ticks: PackedInt32Array = PackedInt32Array()
var _tick: int = 0
var _slot: int = 0
## True once `before_movement` has judged a release of E in the current tick of the racer.
var _released: bool = false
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
	_gap_ticks = simulation.seconds_to_ticks(config.powerstep_chain_gap_seconds)
	_lockout_ticks = simulation.seconds_to_ticks(config.powerstep_lockout_seconds)
	_commitment_ticks = simulation.seconds_to_ticks(config.powerstep_commitment_seconds)
	for seconds: float in config.powerstep_tier_seconds:
		_turbo_ticks.append(simulation.seconds_to_ticks(seconds))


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


## The Powerstep durations in ticks (TD-049): the chain gap, the lockout after a mini-turbo and
## the speed commitment after the lane change of a skid.
func chain_gap_ticks() -> int:
	return _gap_ticks


func lockout_ticks() -> int:
	return _lockout_ticks


func commitment_ticks() -> int:
	return _commitment_ticks


## The ticks of the mini-turbo of a chain tier (1 to `powerstep_max_transitions`); 0 for a tier
## that does not exist.
func turbo_ticks(tier: int) -> int:
	return _turbo_ticks[tier - 1] if tier >= 1 and tier <= _turbo_ticks.size() else 0


## The speed multiplier of the mini-turbo of a chain tier; 1.0 for a tier that does not exist.
func turbo_multiplier(tier: int) -> float:
	if tier < 1 or tier > _config.powerstep_tier_multipliers.size():
		return 1.0
	return _config.powerstep_tier_multipliers[tier - 1]


## The tag of a chain tier for the events: `powerstep`, `hyperstep` or `gold_step` (the last one
## also for a higher tier of other data); "" for no tier.
static func tier_tag(tier: int) -> StringName:
	if tier < 1:
		return &""
	return TIER_TAGS[mini(tier, TIER_TAGS.size()) - 1]


## Starts the FLOW part of the tick of one racer: what follows is recorded for this tick and
## slot, and `changes` lists only what follows.
func begin(tick: int, slot: int) -> void:
	_tick = tick
	_slot = slot
	_released = false
	_changes.clear()


## The changes since `begin`, in the order in which they happened. The list is the economy's
## own and is emptied by the next `begin`: read it before.
func changes() -> Array[FlowChange]:
	return _changes


## True if `before_movement` judged a release of E in the current tick of the racer (`begin`
## clears it), whatever the release cashed out or was refused: E down in the last tick and up
## now or pressed again since, or a press of E shorter than one tick. The validator then ends
## the Powerstep of every attempt of the racer that started before it (TD-049 item 3).
func released() -> bool:
	return _released


## Before the movement of the tick, with the input of the racer for it. The grace of the combo
## runs down and the combo expires when it reaches 0; the cooldown and the lockout run down; a
## chain whose last qualified transition lies more than the chain gap back expires (`gap`); then
## a BOOST press starts a boost or an Overdrive, or is refused: while a boost or an Overdrive
## runs, in a tick that began in the cooldown, in a recovery (TD-045) and below the threshold;
## then a release of E is judged (`_release`). E is released in this tick if it was down in the
## last one and is up now or was pressed again since, or if it was pressed and is up again.
func before_movement(flow: FlowComponent, input: InputFrame, recovering: bool) -> void:
	if flow.grace_ticks_left > 0:
		flow.grace_ticks_left -= 1
		if flow.grace_ticks_left == 0:
			var expired: int = flow.combo_count
			flow.combo_count = 0
			_changes.append(FlowChange.create(FlowChange.Kind.COMBO_EXPIRED, expired,
					CAUSE_EXPIRED))
			_record(SkillLog.OUTCOME_COMBO_EXPIRED, SkillLog.REASON_GRACE_ENDED, flow, 0)
	# This runs for every racer in every tick: the fields are read once, without calls.
	var boost: BoostState = flow.boost
	var cooling: bool = boost.cooldown_ticks_left > 0
	if cooling:
		boost.cooldown_ticks_left -= 1
	var powerstep: PowerstepState = flow.powerstep
	var locked: bool = powerstep.lockout_ticks_left > 0
	if locked:
		powerstep.lockout_ticks_left -= 1
	if powerstep.chain_count > 0 and _tick > powerstep.last_qualified_tick + _gap_ticks:
		_expire_chain(flow, SkillLog.REASON_GAP)
	var pressed_bits: int = input.pressed
	if (pressed_bits & InputFrame.BOOST) != 0:
		_press(flow, cooling, recovering)
	var held: bool = (input.held & InputFrame.POWERSTEP) != 0
	var pressed: bool = (pressed_bits & InputFrame.POWERSTEP) != 0
	if powerstep.modifier_held:
		if pressed or not held:
			_release(flow, locked)
		if not held:
			powerstep.modifier_held = false
	elif pressed and not held:
		_release(flow, locked)
	elif held:
		powerstep.modifier_held = true


## The multipliers of the FLOW speed sources of the racer that are active now: a boost or an
## Overdrive, and a mini-turbo.
func active_multipliers(flow: FlowComponent) -> PackedFloat64Array:
	var active: PackedFloat64Array = PackedFloat64Array()
	if flow.boost.kind == BoostState.Kind.BOOST:
		active.append(_config.boost_multiplier)
	elif flow.boost.kind == BoostState.Kind.OVERDRIVE:
		active.append(_config.overdrive_multiplier)
	if flow.powerstep.turbo_tier > 0:
		active.append(turbo_multiplier(flow.powerstep.turbo_tier))
	return active


## The strongest active speed multiplier of the racer (01), 1.0 without one, times the speed
## commitment of a skid while it applies (`commitment_factor`, TD-049). The movement caps the
## effective speed. Without a commitment equal to
## `strongest_multiplier(active_multipliers(flow))`, without the list.
func speed_multiplier(flow: FlowComponent) -> float:
	var kind: BoostState.Kind = flow.boost.kind
	var powerstep: PowerstepState = flow.powerstep
	var tier: int = powerstep.turbo_tier
	var skid: int = powerstep.skid_ticks_left
	# No source and no skid: the common tick of every racer.
	if kind == BoostState.Kind.NONE and tier == 0 and skid == 0:
		return 1.0
	var strongest: float = 1.0
	if kind == BoostState.Kind.BOOST:
		strongest = _config.boost_multiplier
	elif kind == BoostState.Kind.OVERDRIVE:
		strongest = _config.overdrive_multiplier
	if tier > 0:
		var turbo: float = turbo_multiplier(tier)
		if turbo > strongest:
			strongest = turbo
	# Below 1, or not a number: no source (as `strongest_multiplier`).
	if not (strongest > 1.0):
		strongest = 1.0
	if skid > 0 and skid <= _commitment_ticks:
		return strongest * _config.powerstep_commitment_factor
	return strongest


## The factor of the speed commitment of the racer in this tick: `powerstep_commitment_factor`
## in the `commitment_ticks()` ticks after the lane change of a skid has completed, 1.0 otherwise.
func commitment_factor(flow: FlowComponent) -> float:
	var left: int = flow.powerstep.skid_ticks_left
	if left > 0 and left <= _commitment_ticks:
		return _config.powerstep_commitment_factor
	return 1.0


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
## Overdrive ends and its cooldown starts, the meter keeps
## `floor(meter * (100 - crash_deduction_percent) / 100)` (TD-046), and the Powerstep chain and
## its charge are discarded, a running mini-turbo ends and its lockout starts, and the skid ends
## (TD-049). The race calls it once per recovery, in the tick in which the movement reports the
## hit or the fall (a fall is also the respawn). `cause` is `SkillLog.REASON_MINOR`,
## `REASON_MAJOR` or `REASON_FALL`.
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
	_end_powerstep(flow, cause)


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


## After the movement and the grants of the tick: the skid counts down; a running mini-turbo
## counts down, and in its last tick it ends and its lockout starts; a running boost or
## Overdrive counts down, and in its last tick it ends and its cooldown starts.
func after_movement(flow: FlowComponent) -> void:
	var powerstep: PowerstepState = flow.powerstep
	if powerstep.skid_ticks_left > 0:
		powerstep.skid_ticks_left -= 1
	if powerstep.turbo_tier > 0:
		powerstep.turbo_ticks_left -= 1
		if powerstep.turbo_ticks_left <= 0:
			_end_turbo(flow, CAUSE_EXPIRED)
	var boost: BoostState = flow.boost
	if boost.kind == BoostState.Kind.NONE:
		return
	boost.ticks_left -= 1
	if boost.ticks_left <= 0:
		_end_boost(flow, CAUSE_EXPIRED)


## The racer crossed the finish gate (TD-046, TD-049): the combo, its grace, the boost, the
## cooldown and the whole Powerstep state are reset; the meter keeps its value.
func finish(flow: FlowComponent) -> void:
	if flow.combo_count > 0:
		flow.combo_count = 0
		_changes.append(FlowChange.create(FlowChange.Kind.COMBO_CHANGED, 0,
				SkillLog.REASON_FINISHED))
	flow.grace_ticks_left = 0
	if flow.boost.is_active():
		_end_boost(flow, SkillLog.REASON_FINISHED)
	flow.boost.cooldown_ticks_left = 0
	_end_powerstep(flow, SkillLog.REASON_FINISHED)
	flow.powerstep.lockout_ticks_left = 0
	flow.powerstep.modifier_held = false


## A skid started (01 "Powerstep": a lane change with E held, with "slight forward speed
## commitment"): called by the validator for a lane change on the ground that started in this
## tick with E held. `lane_change_ticks_left` counts the ticks from this one to the one that
## completes the lane change, both included; the commitment applies in the
## `commitment_ticks()` ticks after it. A new skid replaces a running one: commitments never
## stack.
func start_skid(flow: FlowComponent, lane_change_ticks_left: int, target_lane: int,
		queued: bool) -> void:
	flow.powerstep.skid_ticks_left = maxi(0, lane_change_ticks_left) + _commitment_ticks
	_changes.append(FlowChange.create(FlowChange.Kind.SKID_STARTED, target_lane,
			CAUSE_QUEUED if queued else CAUSE_PRESSED))


## A qualified transition whose Powerstep grant `grant` has accepted (01 "Powerstep"; decided by
## the validator): it extends the chain, or starts one, and gains one charge, at most
## `powerstep_max_transitions` (a further transition raises no tier). The chain gap counts from
## this tick.
func add_qualified_transition(flow: FlowComponent, opportunity_id: int) -> void:
	var powerstep: PowerstepState = flow.powerstep
	powerstep.chain_count += 1
	powerstep.charge = mini(powerstep.charge + 1, _config.powerstep_max_transitions)
	powerstep.last_qualified_tick = _tick
	powerstep.last_qualified_id = opportunity_id
	_changes.append(FlowChange.create(FlowChange.Kind.POWERSTEP_QUALIFIED, powerstep.charge,
			tier_tag(powerstep.charge)))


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


## A release of E (01 "Powerstep": "Release E to cash out a qualified chain", "no empty-chain
## boosts", "On releasing E, consume charge immediately; never stack duplicate cashouts").
## Without a chain it changes nothing. While a mini-turbo runs, or in a tick that began in the
## lockout, it is refused and consumes the chain (TD-049). Otherwise it consumes the chain in this
## tick and cashes out its tier: the mini-turbo of the tier, which already drives the movement of
## this tick, or, with `FLOW_ONLY`, a passive grant of the FLOW of the tier, after which the
## lockout starts at once. Every release has its record, and `released` is true for the rest of
## the tick.
func _release(flow: FlowComponent, locked: bool) -> void:
	_released = true
	var powerstep: PowerstepState = flow.powerstep
	var tier: int = powerstep.charge
	var opportunity: int = powerstep.last_qualified_id
	var refusal: StringName = &""
	if powerstep.chain_count == 0:
		refusal = SkillLog.REASON_EMPTY_CHAIN
	elif powerstep.turbo_tier > 0:
		refusal = SkillLog.REASON_MINI_TURBO_ACTIVE
	elif locked:
		refusal = SkillLog.REASON_LOCKOUT
	if refusal != &"":
		if powerstep.chain_count > 0:
			_discard_chain(flow, refusal)
		_log.append(_powerstep_entry(SkillLog.OUTCOME_CASHOUT, refusal, flow, tier, opportunity,
				0))
		return
	_clear_chain(powerstep)
	if _config.powerstep_cashout_variant == FlowConfig.CashoutVariant.FLOW_ONLY:
		powerstep.lockout_ticks_left = _lockout_ticks
		_changes.append(FlowChange.create(FlowChange.Kind.POWERSTEP_CASHOUT, tier,
				SkillLog.REASON_FLOW_ONLY, SkillActionId.INVALID_KEY, tier_tag(tier)))
		var key: int = SkillActionId.create(_race_id, _slot, opportunity,
				SkillOpportunity.CASHOUT_ACTION_CODE).key()
		var amount: int = _config.powerstep_flow_only_cashout_flow[clampi(tier, 1,
				_config.powerstep_flow_only_cashout_flow.size()) - 1]
		var paid: int = grant(flow, SkillEvent.passive(key, amount))
		var entry: SkillLogEntry = _powerstep_entry(SkillLog.OUTCOME_CASHOUT,
				SkillLog.REASON_FLOW_ONLY, flow, tier, opportunity, paid)
		entry.key = key
		entry.base_flow = amount
		_log.append(entry)
		return
	powerstep.turbo_tier = tier
	powerstep.turbo_ticks_left = turbo_ticks(tier)
	_changes.append(FlowChange.create(FlowChange.Kind.POWERSTEP_CASHOUT, tier,
			SkillLog.REASON_MINI_TURBO, SkillActionId.INVALID_KEY, tier_tag(tier)))
	var started: SkillLogEntry = _powerstep_entry(SkillLog.OUTCOME_CASHOUT,
			SkillLog.REASON_MINI_TURBO, flow, tier, opportunity, 0)
	started.turbo_multiplier = turbo_multiplier(tier)
	started.turbo_ticks = powerstep.turbo_ticks_left
	_log.append(started)


## The end of the transient Powerstep state at a crash or a finish: the chain is discarded with
## its record, a running mini-turbo ends and its lockout starts, and the skid ends.
func _end_powerstep(flow: FlowComponent, cause: StringName) -> void:
	var powerstep: PowerstepState = flow.powerstep
	if powerstep.chain_count > 0:
		_expire_chain(flow, cause)
	if powerstep.turbo_tier > 0:
		_end_turbo(flow, cause)
	powerstep.skid_ticks_left = 0


## A chain that ends without a release (its gap ran out, a crash, a finish), with its record.
func _expire_chain(flow: FlowComponent, cause: StringName) -> void:
	var tier: int = flow.powerstep.charge
	var opportunity: int = flow.powerstep.last_qualified_id
	_discard_chain(flow, cause)
	_log.append(_powerstep_entry(SkillLog.OUTCOME_CHAIN_EXPIRED, cause, flow, tier, opportunity,
			0))


## Discards the chain and its charge ("discard charge in prototype") and lists the change.
func _discard_chain(flow: FlowComponent, cause: StringName) -> void:
	var charge: int = flow.powerstep.charge
	_clear_chain(flow.powerstep)
	_changes.append(FlowChange.create(FlowChange.Kind.CHAIN_EXPIRED, charge, cause))


static func _clear_chain(powerstep: PowerstepState) -> void:
	powerstep.chain_count = 0
	powerstep.charge = 0
	powerstep.last_qualified_tick = PowerstepState.NONE
	powerstep.last_qualified_id = PowerstepState.NONE


## Ends the running mini-turbo; its lockout starts (01: "once per 1.5 s after prior mini-turbo
## ends").
func _end_turbo(flow: FlowComponent, cause: StringName) -> void:
	var powerstep: PowerstepState = flow.powerstep
	var tier: int = powerstep.turbo_tier
	powerstep.turbo_tier = 0
	powerstep.turbo_ticks_left = 0
	powerstep.lockout_ticks_left = _lockout_ticks
	_changes.append(FlowChange.create(FlowChange.Kind.MINI_TURBO_ENDED, tier, cause))


func _powerstep_entry(outcome: StringName, reason: StringName, flow: FlowComponent, tier: int,
		opportunity: int, change: int) -> SkillLogEntry:
	var entry: SkillLogEntry = _entry(outcome, reason, flow, change)
	entry.tier = tier
	entry.opportunity_id = opportunity
	return entry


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
