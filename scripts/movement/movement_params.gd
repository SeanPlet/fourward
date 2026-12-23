class_name MovementParams
extends RefCounted
## The tunables of `MovementConfig` converted once for one tick rate (docs/TECHNICAL_PLAN.md
## TD-002 item 5 and TD-007). A race builds one at set-up and nothing writes to it afterwards,
## so a later change of the resources cannot reach a running race. Its tick counts are the
## effective values that a debug read-out shows.

var ticks_per_second: int = 0
var tick_seconds: float = 0.0

## Whole ticks: nearest tick, at least one (`SimulationConfig.seconds_to_ticks`).
var lane_change_ticks: int = 0
var slide_ticks: int = 0
var jump_buffer_ticks: int = 0
var slide_buffer_ticks: int = 0
var coyote_ticks: int = 0
var jump_air_ticks: int = 0
## Ticks of the three recoveries, and of the protection after a recovery.
var minor_recovery_ticks: int = 0
var major_recovery_ticks: int = 0
var fall_recovery_ticks: int = 0
var protection_ticks: int = 0

## Metres per second.
var base_speed: float = 0.0
var speed_cap: float = 0.0
## Share of the gap to the target speed that one tick closes.
var ease_fraction: float = 0.0
## Smallest change of the forward speed in one tick while a gap remains.
var min_speed_step: float = 0.0

## Vertical speed at the start of a jump, and gravity in metres per second squared. Both follow
## from the apex and from the air time in whole ticks, so the samples of a jump lie on one
## parabola that returns to the surface after exactly `jump_air_ticks` ticks.
var jump_speed: float = 0.0
var gravity: float = 0.0
## What gravity takes from the vertical speed, and from the height, in one tick.
var gravity_speed_step: float = 0.0
var gravity_height_step: float = 0.0

var lane_count: int = 0
var lane_width: float = 0.0
var max_queued_lane_shifts: int = 0

var racer_width: float = 0.0
var racer_length: float = 0.0
var standing_height: float = 0.0
var sliding_height: float = 0.0

## Share of the forward speed that a racer keeps after a minor hit.
var minor_hit_speed_factor: float = 0.0


func _init(config: MovementConfig, simulation: SimulationConfig) -> void:
	ticks_per_second = simulation.ticks_per_second
	tick_seconds = simulation.tick_seconds()
	lane_change_ticks = simulation.seconds_to_ticks(config.lane_change_seconds)
	slide_ticks = simulation.seconds_to_ticks(config.slide_seconds)
	jump_buffer_ticks = simulation.seconds_to_ticks(config.jump_buffer_seconds)
	slide_buffer_ticks = simulation.seconds_to_ticks(config.slide_buffer_seconds)
	coyote_ticks = simulation.seconds_to_ticks(config.coyote_seconds)
	jump_air_ticks = simulation.seconds_to_ticks(config.jump_air_seconds)
	minor_recovery_ticks = simulation.seconds_to_ticks(config.minor_recovery_seconds)
	major_recovery_ticks = simulation.seconds_to_ticks(config.major_recovery_seconds)
	fall_recovery_ticks = simulation.seconds_to_ticks(config.fall_recovery_seconds)
	protection_ticks = simulation.seconds_to_ticks(config.recovery_protection_seconds)
	base_speed = config.base_speed_mps
	speed_cap = config.speed_cap_mps
	ease_fraction = 1.0 - exp(-config.acceleration_ease_rate * tick_seconds)
	min_speed_step = config.min_acceleration_mps2 * tick_seconds
	var air_seconds: float = float(jump_air_ticks) * tick_seconds
	jump_speed = 4.0 * config.jump_apex_m / air_seconds
	gravity = 8.0 * config.jump_apex_m / (air_seconds * air_seconds)
	gravity_speed_step = gravity * tick_seconds
	gravity_height_step = 0.5 * gravity * tick_seconds * tick_seconds
	lane_count = config.lane_count
	lane_width = config.lane_width_m
	max_queued_lane_shifts = clampi(config.max_queued_lane_shifts, 0,
			MovementConfig.QUEUED_LANE_SHIFTS_LIMIT)
	racer_width = config.racer_width_m
	racer_length = config.racer_length_m
	standing_height = config.standing_height_m
	sliding_height = config.sliding_height_m
	minor_hit_speed_factor = clampf(config.minor_hit_speed_factor, 0.0, 1.0)


## True if the lane exists. Lanes are numbered from 0 on the left.
func is_lane(lane: int) -> bool:
	return lane >= 0 and lane < lane_count


## Metres from the centreline to the centre of the lane; positive is to the right.
func lane_center(lane: int) -> float:
	return (float(lane) - 0.5 * float(lane_count - 1)) * lane_width


## The lane whose centre is nearest to a lateral position; halfway between two lanes, the one
## on the right.
func nearest_lane(lateral: float) -> int:
	var lane: int = roundi(lateral / lane_width + 0.5 * float(lane_count - 1))
	return clampi(lane, 0, lane_count - 1)


## The middle lane; with an even number of lanes, the one left of the centreline.
func middle_lane() -> int:
	return (lane_count - 1) >> 1


## Height of the racer volume above the track-local position of the racer.
func body_height(low_profile: bool) -> float:
	return sliding_height if low_profile else standing_height
