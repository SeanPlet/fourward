class_name RacerLean
extends RefCounted
## The lean of the placeholder racer on a rail (task 03-traversal-feedback; TD-064; 01 "Rail
## grinding and parkour": "visual lean and sparks"): a roll of the model about the forward axis of
## the racer at its feet, while it grinds, so that the clip that `RacerClipSelector` chooses (an
## existing clip; no new animation asset) is drawn leaning. TEMPORARY: the rig of Phase 07 replaces
## it. It reads copies of state and writes none (R6).
##
## The target roll while the racer grinds: `GRIND_LEAN_DEG` to one side (the left on a rail of an
## even id, the right on an odd one) plus a sway of `SWAY_DEG` by the way along the rail (one period
## per `SWAY_PERIOD_M`); while it moves across on a rail transfer, `MAX_LEAN_DEG` into the move; off
## a rail, 0. The drawn roll follows the target with the time constant `EASE_SECONDS` of drawn race
## time (an easing, not a spring: it never passes the target), so it never exceeds `MAX_LEAN_DEG`,
## its cap. A moment before the one drawn last (a new race, a replay) starts it upright.

## The cap of the roll, and the parts of the target (degrees).
const MAX_LEAN_DEG: float = 16.0
const GRIND_LEAN_DEG: float = 10.0
const SWAY_DEG: float = 4.0
const SWAY_PERIOD_M: float = 9.0
## The time constant of the easing towards the target (seconds of drawn race time).
const EASE_SECONDS: float = 0.12
const NO_TIME: float = -INF

var _roll: float = 0.0
var _target: float = 0.0
var _seconds: float = NO_TIME


## Upright, before the first frame of a race.
func reset() -> void:
	_roll = 0.0
	_target = 0.0
	_seconds = NO_TIME


## One frame: `drawn_seconds` is the race time of the drawn moment, `previous` and `current` the
## motion of the two ticks around it, `grind` the grind of `current`. Returns the roll (radians)
## about the forward axis: positive turns the head to the left of the racer (-x), negative to
## its right (+x).
func update(drawn_seconds: float, previous: MotionState, current: MotionState,
		grind: GrindState) -> float:
	if not is_finite(drawn_seconds):
		return _roll
	var elapsed: float = 0.0
	if _seconds == NO_TIME or drawn_seconds < _seconds:
		_roll = 0.0
	else:
		elapsed = drawn_seconds - _seconds
	_seconds = drawn_seconds
	_target = target_of(previous, current, grind)
	if elapsed > 0.0:
		_roll += (_target - _roll) * (1.0 - exp(-elapsed / EASE_SECONDS))
	var cap: float = deg_to_rad(MAX_LEAN_DEG)
	_roll = clampf(_roll, -cap, cap)
	return _roll


## The target roll of a moment (radians; see the head of the file).
static func target_of(previous: MotionState, current: MotionState, grind: GrindState) -> float:
	if current.mode != MotionState.Mode.GRINDING:
		return 0.0
	var across: float = current.lateral - previous.lateral
	if grind.transfer_id != GrindState.NONE and across != 0.0:
		# Into the move: the head towards +x (a negative roll) when the racer moves to +x.
		return -signf(across) * deg_to_rad(MAX_LEAN_DEG)
	var side: float = 1.0 if posmod(grind.rail_id, 2) == 0 else -1.0
	var sway: float = SWAY_DEG * sin(TAU * current.s / SWAY_PERIOD_M)
	return side * deg_to_rad(GRIND_LEAN_DEG + sway)


## The roll drawn last (radians) and the target of that frame.
func get_roll() -> float:
	return _roll


func get_target() -> float:
	return _target
