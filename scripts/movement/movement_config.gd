class_name MovementConfig
extends Resource
## Tunables of the movement of one racer (docs/TECHNICAL_PLAN.md TD-007).
## Data: resources/movement/movement_config.tres. Durations are in seconds and lengths in
## metres, as the pack gives them; `MovementParams` converts them once for one tick rate.
## tests/data/test_movement_defaults.gd compares every value with a table that cites its source.

## Largest cap of queued lane shifts that the motion state can hold.
const QUEUED_LANE_SHIFTS_LIMIT: int = 8

@export_group("Pack values (01 Baseline movement; MASTER 6)")
## Base forward speed.
@export var base_speed_mps: float = 12.0
## Global supported speed cap: the effective forward speed never exceeds it.
@export var speed_cap_mps: float = 18.0
@export var lane_width_m: float = 2.2
## Time of one lane change.
@export var lane_change_seconds: float = 0.16
## Normal jump apex.
@export var jump_apex_m: float = 1.5
## Slide duration.
@export var slide_seconds: float = 0.7
## A jump press this long before a landing still jumps.
@export var jump_buffer_seconds: float = 0.10
## A jump press this long after the ground has ended still jumps.
@export var coyote_seconds: float = 0.08
## MASTER 6: "Five lanes as default".
@export var lane_count: int = 5
## Minor hit: a short stumble in which no action starts.
@export var minor_recovery_seconds: float = 0.35
## Major hit: the crash before the safe placement.
@export var major_recovery_seconds: float = 1.2
## Fall: the wait at the recovery anchor.
@export var fall_recovery_seconds: float = 1.5
## Protection after a recovery; it lasts longer while the racer overlaps a proxy.
@export var recovery_protection_seconds: float = 0.75

@export_group("Plan values (docs/plans/PHASE_01.md), not pack values")
## 01 asks for "queued adjacent shifts with cap" and gives no number; the plan fixes one.
@export var max_queued_lane_shifts: int = 1
## Time in the air of a normal jump on level ground. With the apex it fixes gravity.
@export var jump_air_seconds: float = 0.6
## Eased acceleration: share of the gap to the target speed that is closed per second, as the
## rate of an exponential approach.
@export var acceleration_ease_rate: float = 4.0
## Smallest acceleration while a gap to the target speed remains, so that the target is reached.
@export var min_acceleration_mps2: float = 3.0
## A slide press this long before the racer can slide still slides.
@export var slide_buffer_seconds: float = 0.10
## Racer volume: a box that stands on the track-local position of the racer.
@export var racer_width_m: float = 0.6
@export var racer_length_m: float = 0.6
@export var standing_height_m: float = 1.8
## Height of the volume while the low profile of a slide is on.
@export var sliding_height_m: float = 0.7
## Momentum loss of a minor hit: the share of the forward speed that the racer keeps.
@export var minor_hit_speed_factor: float = 0.5


## Reasons why these values cannot run a race. Empty when they can. A value that is not a
## finite number is reported alone: no comparison with such a value means anything.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"base_speed_mps": base_speed_mps,
		"speed_cap_mps": speed_cap_mps,
		"lane_width_m": lane_width_m,
		"lane_change_seconds": lane_change_seconds,
		"jump_apex_m": jump_apex_m,
		"slide_seconds": slide_seconds,
		"jump_buffer_seconds": jump_buffer_seconds,
		"coyote_seconds": coyote_seconds,
		"minor_recovery_seconds": minor_recovery_seconds,
		"major_recovery_seconds": major_recovery_seconds,
		"fall_recovery_seconds": fall_recovery_seconds,
		"recovery_protection_seconds": recovery_protection_seconds,
		"jump_air_seconds": jump_air_seconds,
		"acceleration_ease_rate": acceleration_ease_rate,
		"min_acceleration_mps2": min_acceleration_mps2,
		"slide_buffer_seconds": slide_buffer_seconds,
		"racer_width_m": racer_width_m,
		"racer_length_m": racer_length_m,
		"standing_height_m": standing_height_m,
		"sliding_height_m": sliding_height_m,
		"minor_hit_speed_factor": minor_hit_speed_factor,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	if not found.is_empty():
		return found
	if base_speed_mps <= 0.0:
		found.append("base_speed_mps must be positive")
	if speed_cap_mps < base_speed_mps:
		found.append("speed_cap_mps must be at least base_speed_mps")
	if lane_width_m <= 0.0:
		found.append("lane_width_m must be positive")
	if lane_change_seconds <= 0.0:
		found.append("lane_change_seconds must be positive")
	if jump_apex_m <= 0.0:
		found.append("jump_apex_m must be positive")
	if slide_seconds <= 0.0:
		found.append("slide_seconds must be positive")
	if jump_buffer_seconds < 0.0:
		found.append("jump_buffer_seconds must not be negative")
	if coyote_seconds < 0.0:
		found.append("coyote_seconds must not be negative")
	if lane_count < 1:
		found.append("lane_count must be at least 1")
	if minor_recovery_seconds <= 0.0:
		found.append("minor_recovery_seconds must be positive")
	if major_recovery_seconds <= 0.0:
		found.append("major_recovery_seconds must be positive")
	if fall_recovery_seconds <= 0.0:
		found.append("fall_recovery_seconds must be positive")
	if recovery_protection_seconds <= 0.0:
		found.append("recovery_protection_seconds must be positive")
	if max_queued_lane_shifts < 0 or max_queued_lane_shifts > QUEUED_LANE_SHIFTS_LIMIT:
		found.append("max_queued_lane_shifts must be 0 to %d" % QUEUED_LANE_SHIFTS_LIMIT)
	if jump_air_seconds <= 0.0:
		found.append("jump_air_seconds must be positive")
	if acceleration_ease_rate < 0.0:
		found.append("acceleration_ease_rate must not be negative")
	if min_acceleration_mps2 <= 0.0:
		found.append("min_acceleration_mps2 must be positive")
	if slide_buffer_seconds < 0.0:
		found.append("slide_buffer_seconds must not be negative")
	if racer_width_m <= 0.0 or racer_width_m > lane_width_m:
		found.append("racer_width_m must be positive and at most lane_width_m")
	if racer_length_m <= 0.0:
		found.append("racer_length_m must be positive")
	if sliding_height_m <= 0.0 or sliding_height_m >= standing_height_m:
		found.append("sliding_height_m must be positive and below standing_height_m")
	if minor_hit_speed_factor < 0.0 or minor_hit_speed_factor > 1.0:
		found.append("minor_hit_speed_factor must be 0 to 1")
	return found
