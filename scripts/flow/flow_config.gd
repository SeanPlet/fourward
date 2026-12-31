class_name FlowConfig
extends Resource
## Tunables of the FLOW economy of a race (01 "FLOW economy", "Boost and Overdrive", "Perfect
## actions", "Powerstep", "Slipstream / overtaking"; docs/TECHNICAL_PLAN.md TD-007, TD-044,
## TD-048, TD-049, TD-059). Data:
## resources/flow/flow_config.tres. FLOW is a whole number of points. Durations are in seconds;
## `FlowEconomy` and `SkillActionValidator` convert them once for one tick rate.
## tests/data/test_flow_defaults.gd compares every value with a table that cites its source;
## docs/FLOW_SYSTEM.md says where each value is used.

## What a Powerstep cashout gives (01 "Powerstep"; 06 experiment 2): the mini-turbo of the tier of
## the chain, or FLOW instead of a mini-turbo. Appended to, never renumbered.
enum CashoutVariant { MINI_TURBO_AND_FLOW, FLOW_ONLY }

## Largest number of records that a skill log may be given.
const SKILL_LOG_CAPACITY_LIMIT: int = 65536
const CASHOUT_VARIANT_COUNT: int = 2

@export_group("Pack values (01 FLOW economy; Boost and Overdrive; Perfect actions)")
## One race-local meter, from 0 to this value.
@export var meter_max_flow: int = 100
## Where each combo tier starts, as a number of prior qualifying events: x1 from the first
## entry, x2 from the second, and so on.
@export var combo_tier_starts: PackedInt32Array = PackedInt32Array([0, 3, 6, 9, 12])
## The highest combo multiplier. 01 names x3 and x2 as the safer fallbacks.
@export var combo_multiplier_cap: int = 5
## A combo expires this long after its last qualifying event, in race time.
@export var combo_grace_seconds: float = 5.0
## The per-hazard total after the multiplier: the most that one reward group pays.
@export var group_cap_flow: int = 40
## The shared base gain of a launch/landing group, before the multiplier.
@export var launch_group_base_cap_flow: int = 25
## A normal boost needs this much FLOW and spends `boost_spend_flow`.
@export var boost_threshold_flow: int = 40
@export var boost_spend_flow: int = 40
## Speed multiplier of a normal boost, and how long it lasts.
@export var boost_multiplier: float = 1.2
@export var boost_seconds: float = 1.5
## Overdrive needs a meter this full and spends `overdrive_spend_flow`.
@export var overdrive_threshold_flow: int = 100
@export var overdrive_spend_flow: int = 100
## Speed multiplier of Overdrive, and how long it lasts.
@export var overdrive_multiplier: float = 1.25
@export var overdrive_seconds: float = 1.8
## The common cooldown after a boost or an Overdrive ends.
@export var boost_cooldown_seconds: float = 0.5
## The share of the current FLOW, in percent, that a crash removes.
@export var crash_deduction_percent: int = 50
## FLOW of one token. No token exists before Phase 04.
@export var token_flow: int = 2
## Base FLOW of a perfect dodge and of a perfect slide (01 "Perfect actions").
@export var perfect_dodge_flow: int = 15
@export var perfect_slide_flow: int = 15
## The perfect window: the race time up to and including the last safe initiation of an action
## (01 "Perfect actions"; TD-048).
@export var perfect_window_seconds: float = 0.2
## Base FLOW of the aerial trick and of the perfect landing of a marked launch (01 "Perfect
## actions"; TD-050).
@export var trick_flow: int = 10
@export var perfect_landing_flow: int = 15
## The trick window: the race time from the start of the window of a launch
## (`LaunchOpportunity.trick_offset_seconds` after its take-off) in which one press is the trick.
@export var trick_window_seconds: float = 0.3
## The landing window: the race time up to and including the tick of the contact with the
## eligible landing surface in which a press is the perfect landing.
@export var landing_window_seconds: float = 0.15
## Base FLOW of a rail grind and of a perfect route transition (01 "Perfect actions"; TD-058).
@export var rail_grind_flow: int = 10
@export var route_transition_flow: int = 20

@export_group("Pack values (01 Powerstep; the Powerstep row of Perfect actions)")
## Base FLOW of each unique qualified transition.
@export var powerstep_flow: int = 10
## A qualified transition within this race time of the previous one extends the chain; a longer
## gap discards the chain and its charge.
@export var powerstep_chain_gap_seconds: float = 1.8
## The qualified transitions that raise the tier of a chain; a further one raises nothing.
@export var powerstep_max_transitions: int = 3
## The speed multiplier of the mini-turbo of a chain of 1, 2 and 3 qualified transitions
## (Powerstep, Hyperstep, Gold Step), and how long it lasts.
@export var powerstep_tier_multipliers: PackedFloat64Array = PackedFloat64Array([1.08, 1.15, 1.25])
@export var powerstep_tier_seconds: PackedFloat64Array = PackedFloat64Array([0.8, 1.2, 1.8])
## A cashout is refused for this race time after the previous mini-turbo ends.
@export var powerstep_lockout_seconds: float = 1.5

@export_group("Pack values (01 Slipstream / overtaking)")
## The eligible range of a draft (docs/FLOW_SYSTEM.md section 21; TD-059): the rival is ahead on
## the same route by a forward gap of `draft_min_gap_m` to `draft_max_gap_m`, both included, and
## the lateral offset between the two is at most `draft_lateral_tolerance_m`.
@export var draft_min_gap_m: float = 2.0
@export var draft_max_gap_m: float = 8.0
@export var draft_lateral_tolerance_m: float = 0.8
## A draft earns this much FLOW per second of race time once it has lasted
## `draft_delay_seconds` without a break.
@export var draft_flow_per_second: int = 3
@export var draft_delay_seconds: float = 0.5
## The most that one continuous encounter earns. A new encounter begins only after the racer
## has been outside the eligible range for `draft_renewal_seconds` without a break.
@export var draft_encounter_cap_flow: int = 12
@export var draft_renewal_seconds: float = 2.0

@export_group("Plan values (TD-044, TD-049, TD-050, TD-059), not pack values")
## Records that the skill log of a race keeps; when it is full the oldest record goes.
@export var skill_log_capacity: int = 512
## The challenge window of a Powerstep: a lane change with E held qualifies only if it starts in
## this race time up to and including the last safe initiation of the dodge. At least
## `perfect_window_seconds`, so that every perfect dodge lies inside it.
@export var powerstep_challenge_window_seconds: float = 0.4
## The forward speed commitment of a skid: the strongest speed multiplier is multiplied by this
## factor for `powerstep_commitment_seconds` after the lane change of the skid has completed.
@export var powerstep_commitment_factor: float = 0.97
@export var powerstep_commitment_seconds: float = 0.3
## What a cashout gives. The default, the tables of 01, is provisional until the A/B of task
## 02-skilled-vs-safe (docs/FLOW_SYSTEM.md section 15).
@export var powerstep_cashout_variant: CashoutVariant = CashoutVariant.MINI_TURBO_AND_FLOW
## The FLOW that a `FLOW_ONLY` cashout of 1, 2 and 3 qualified transitions grants.
@export var powerstep_flow_only_cashout_flow: PackedInt32Array = PackedInt32Array([8, 24, 60])
## The small landing penalty of a marked drop (01 "Perfect actions"): a racer that lands on the
## eligible landing surface of a launch without a perfect landing keeps this share of its forward
## speed; a perfect landing keeps all of it.
@export var landing_penalty_speed_factor: float = 0.85
## Two racers whose heights above the surface of their route differ by more than this are on
## different levels: the one behind does not draft the other (01 "Slipstream / overtaking":
## "around incompatible branch levels"; TD-059).
@export var draft_level_tolerance_m: float = 1.8


## Reasons why these values cannot run a race. Empty when they can. A duration that is not a
## finite number is reported alone: no comparison with such a value means anything.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"combo_grace_seconds": combo_grace_seconds,
		"boost_multiplier": boost_multiplier,
		"boost_seconds": boost_seconds,
		"overdrive_multiplier": overdrive_multiplier,
		"overdrive_seconds": overdrive_seconds,
		"boost_cooldown_seconds": boost_cooldown_seconds,
		"perfect_window_seconds": perfect_window_seconds,
		"powerstep_chain_gap_seconds": powerstep_chain_gap_seconds,
		"powerstep_lockout_seconds": powerstep_lockout_seconds,
		"powerstep_challenge_window_seconds": powerstep_challenge_window_seconds,
		"powerstep_commitment_factor": powerstep_commitment_factor,
		"powerstep_commitment_seconds": powerstep_commitment_seconds,
		"trick_window_seconds": trick_window_seconds,
		"landing_window_seconds": landing_window_seconds,
		"landing_penalty_speed_factor": landing_penalty_speed_factor,
		"draft_min_gap_m": draft_min_gap_m,
		"draft_max_gap_m": draft_max_gap_m,
		"draft_lateral_tolerance_m": draft_lateral_tolerance_m,
		"draft_delay_seconds": draft_delay_seconds,
		"draft_renewal_seconds": draft_renewal_seconds,
		"draft_level_tolerance_m": draft_level_tolerance_m,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	for value: float in powerstep_tier_multipliers + powerstep_tier_seconds:
		if not is_finite(value):
			found.append("powerstep_tier_multipliers and powerstep_tier_seconds must be finite "
					+ "numbers")
			break
	if not found.is_empty():
		return found
	if meter_max_flow < 1:
		found.append("meter_max_flow must be at least 1")
	if combo_tier_starts.is_empty() or combo_tier_starts[0] != 0:
		found.append("combo_tier_starts must start with 0")
	for index: int in range(1, combo_tier_starts.size()):
		if combo_tier_starts[index] <= combo_tier_starts[index - 1]:
			found.append("combo_tier_starts must rise")
			break
	if combo_multiplier_cap < 1 or combo_multiplier_cap > combo_tier_starts.size():
		found.append("combo_multiplier_cap must be 1 to the number of tiers")
	if combo_grace_seconds <= 0.0:
		found.append("combo_grace_seconds must be positive")
	if group_cap_flow < 0:
		found.append("group_cap_flow must not be negative")
	if launch_group_base_cap_flow < 0:
		found.append("launch_group_base_cap_flow must not be negative")
	if boost_threshold_flow < 1 or boost_threshold_flow > meter_max_flow:
		found.append("boost_threshold_flow must be 1 to meter_max_flow")
	if boost_spend_flow < 1 or boost_spend_flow > boost_threshold_flow:
		found.append("boost_spend_flow must be 1 to boost_threshold_flow")
	if (overdrive_threshold_flow <= boost_threshold_flow
			or overdrive_threshold_flow > meter_max_flow):
		found.append("overdrive_threshold_flow must be above boost_threshold_flow and at most "
				+ "meter_max_flow")
	if overdrive_spend_flow < 1 or overdrive_spend_flow > overdrive_threshold_flow:
		found.append("overdrive_spend_flow must be 1 to overdrive_threshold_flow")
	if boost_multiplier < 1.0 or overdrive_multiplier < 1.0:
		found.append("boost_multiplier and overdrive_multiplier must be at least 1")
	if boost_seconds <= 0.0 or overdrive_seconds <= 0.0 or boost_cooldown_seconds <= 0.0:
		found.append("boost_seconds, overdrive_seconds and boost_cooldown_seconds must be "
				+ "positive")
	if crash_deduction_percent < 0 or crash_deduction_percent > 100:
		found.append("crash_deduction_percent must be 0 to 100")
	if token_flow < 0:
		found.append("token_flow must not be negative")
	if perfect_dodge_flow < 0 or perfect_slide_flow < 0:
		found.append("perfect_dodge_flow and perfect_slide_flow must not be negative")
	if perfect_window_seconds <= 0.0:
		found.append("perfect_window_seconds must be positive")
	if skill_log_capacity < 1 or skill_log_capacity > SKILL_LOG_CAPACITY_LIMIT:
		found.append("skill_log_capacity must be 1 to %d" % SKILL_LOG_CAPACITY_LIMIT)
	found.append_array(_powerstep_problems())
	found.append_array(_launch_problems())
	found.append_array(_draft_problems())
	return found


## The problems of the slipstream values; their numbers are finite here.
func _draft_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if draft_min_gap_m <= 0.0 or draft_max_gap_m < draft_min_gap_m:
		found.append("draft_min_gap_m must be positive and at most draft_max_gap_m")
	if draft_lateral_tolerance_m < 0.0 or draft_level_tolerance_m < 0.0:
		found.append("draft_lateral_tolerance_m and draft_level_tolerance_m must not be negative")
	if draft_flow_per_second < 0 or draft_encounter_cap_flow < 0:
		found.append("draft_flow_per_second and draft_encounter_cap_flow must not be negative")
	if draft_delay_seconds <= 0.0 or draft_renewal_seconds <= 0.0:
		found.append("draft_delay_seconds and draft_renewal_seconds must be positive")
	return found


## The problems of the values of a marked launch; their numbers are finite here.
func _launch_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if trick_flow < 0 or perfect_landing_flow < 0:
		found.append("trick_flow and perfect_landing_flow must not be negative")
	if rail_grind_flow < 0 or route_transition_flow < 0:
		found.append("rail_grind_flow and route_transition_flow must not be negative")
	if trick_window_seconds <= 0.0 or landing_window_seconds <= 0.0:
		found.append("trick_window_seconds and landing_window_seconds must be positive")
	if landing_penalty_speed_factor <= 0.0 or landing_penalty_speed_factor > 1.0:
		found.append("landing_penalty_speed_factor must be above 0 and at most 1")
	return found


## The problems of the Powerstep values; their numbers are finite here.
func _powerstep_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if powerstep_flow < 0:
		found.append("powerstep_flow must not be negative")
	if powerstep_chain_gap_seconds <= 0.0 or powerstep_lockout_seconds <= 0.0:
		found.append("powerstep_chain_gap_seconds and powerstep_lockout_seconds must be positive")
	if powerstep_max_transitions < 1:
		found.append("powerstep_max_transitions must be at least 1")
	if (powerstep_tier_multipliers.size() != powerstep_max_transitions
			or powerstep_tier_seconds.size() != powerstep_max_transitions
			or powerstep_flow_only_cashout_flow.size() != powerstep_max_transitions):
		found.append("powerstep_tier_multipliers, powerstep_tier_seconds and "
				+ "powerstep_flow_only_cashout_flow need one value per tier")
	for value: float in powerstep_tier_multipliers:
		if value < 1.0:
			found.append("powerstep_tier_multipliers must be at least 1")
			break
	for value: float in powerstep_tier_seconds:
		if value <= 0.0:
			found.append("powerstep_tier_seconds must be positive")
			break
	for value: int in powerstep_flow_only_cashout_flow:
		if value < 0:
			found.append("powerstep_flow_only_cashout_flow must not be negative")
			break
	if powerstep_challenge_window_seconds < perfect_window_seconds:
		found.append("powerstep_challenge_window_seconds must be at least perfect_window_seconds")
	if powerstep_commitment_factor <= 0.0 or powerstep_commitment_factor > 1.0:
		found.append("powerstep_commitment_factor must be above 0 and at most 1")
	if powerstep_commitment_seconds <= 0.0:
		found.append("powerstep_commitment_seconds must be positive")
	if powerstep_cashout_variant < 0 or powerstep_cashout_variant >= CASHOUT_VARIANT_COUNT:
		found.append("powerstep_cashout_variant does not exist")
	return found
