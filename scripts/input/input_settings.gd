class_name InputSettings
extends Resource
## Local preferences of the input sampler (01 "Inputs": "Digital lane changes are discrete with
## configurable repeat and dead zone; do not let stick noise repeatedly trigger";
## docs/TECHNICAL_PLAN.md TD-037). They never reach the simulation: the sampler turns devices
## into `InputFrame`s and nothing else. The settings screen of Phase 10 saves them; until then
## the defaults of this script apply. All four are proposed values, not pack values.

## An axis presses its action once its deflection reaches this share of the full deflection.
@export_range(0.05, 0.95, 0.01) var stick_dead_zone: float = 0.5
## An axis that is down releases its action only below `stick_dead_zone` times this ratio, so
## that noise across the dead zone cannot press an action again and again.
@export_range(0.1, 1.0, 0.01) var stick_release_ratio: float = 0.6
## How long a lane action must stay down before it presses again by itself; 0 switches the
## repeat off, which is the default: one press, one lane.
@export_range(0.0, 2.0, 0.01) var lane_repeat_delay_seconds: float = 0.0
## The time between two repeated presses once the repeat has started.
@export_range(0.05, 2.0, 0.01) var lane_repeat_interval_seconds: float = 0.2


## The deflection below which an axis that is down releases its action.
func stick_release_level() -> float:
	return stick_dead_zone * stick_release_ratio


func is_lane_repeat_on() -> bool:
	return lane_repeat_delay_seconds > 0.0


## Reasons why the sampler cannot use these values. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not (is_finite(stick_dead_zone) and stick_dead_zone > 0.0 and stick_dead_zone < 1.0):
		found.append("stick_dead_zone must lie between 0 and 1")
	if not (is_finite(stick_release_ratio) and stick_release_ratio > 0.0
			and stick_release_ratio <= 1.0):
		found.append("stick_release_ratio must be above 0 and at most 1")
	if not (is_finite(lane_repeat_delay_seconds) and lane_repeat_delay_seconds >= 0.0):
		found.append("lane_repeat_delay_seconds must not be negative")
	if not (is_finite(lane_repeat_interval_seconds) and lane_repeat_interval_seconds > 0.0):
		found.append("lane_repeat_interval_seconds must be positive")
	return found
