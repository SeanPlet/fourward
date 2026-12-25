class_name FlowConfig
extends Resource
## Tunables of the FLOW economy of a race (01 "FLOW economy", "Boost and Overdrive", "Perfect
## actions"; docs/TECHNICAL_PLAN.md TD-007, TD-044, TD-048). Data:
## resources/flow/flow_config.tres. FLOW is a whole number of points. Durations are in seconds;
## `FlowEconomy` and `SkillActionValidator` convert them once for one tick rate.
## tests/data/test_flow_defaults.gd compares every value with a table that cites its source;
## docs/FLOW_SYSTEM.md says where each value is used.

## Largest number of records that a skill log may be given.
const SKILL_LOG_CAPACITY_LIMIT: int = 65536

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

@export_group("Plan values (TD-044), not pack values")
## Records that the skill log of a race keeps; when it is full the oldest record goes.
@export var skill_log_capacity: int = 512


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
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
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
	return found
