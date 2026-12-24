class_name DampedSpring
extends RefCounted
## One value that follows a target like a critically damped spring: no overshoot after a step
## of the target. `follow` is the exact solution for a target that moves in a straight line
## from its last value to the new one during the interval, so the path does not depend on how
## the time is cut into frames (docs/plans/PHASE_01.md section 4.3, V4): two short frames give
## what one long frame gives, as long as the target moves evenly through both.

var position: float = 0.0
var speed: float = 0.0
## The target of the last call.
var target: float = 0.0


## Puts the value at rest on the target.
func snap(to: float) -> void:
	position = to
	speed = 0.0
	target = to


## Advances the value by `seconds` while the target moves evenly from its last value to `to`.
## `rate` is the natural frequency of the spring per second. Without time nothing moves.
func follow(to: float, rate: float, seconds: float) -> void:
	if not (seconds > 0.0 and rate > 0.0) or not is_finite(seconds):
		target = to
		return
	# Behind a target that moves with the speed `slope` the value rests `2 * slope / rate` back.
	var slope: float = (to - target) / seconds
	var rest_lag: float = 2.0 * slope / rate
	var error: float = position - target + rest_lag
	var error_speed: float = speed - slope
	var blend: float = error_speed + rate * error
	var decay: float = exp(-rate * seconds)
	position = to - rest_lag + (error + blend * seconds) * decay
	speed = slope + (error_speed - rate * blend * seconds) * decay
	target = to
