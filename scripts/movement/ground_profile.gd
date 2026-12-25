class_name GroundProfile
extends RefCounted
## Where a route has a surface to run on, for the free movement (`MovementIntegrator.step`), and
## the ramps of its marked launches (docs/TECHNICAL_PLAN.md TD-050). This base class is an
## unbroken surface; a test extends it to end the ground. The integrator asks it once per racer
## and tick with a track-local position (TD-005) and it answers from that position alone. On a
## course (`step_on_course`) the missing ground is data instead: the collision proxies with the
## tag `gap` (docs/ARCHITECTURE.md section 4.14); a course with launches hands a profile with its
## ramps to `step_on_course`, which asks it about the ramps only.
##
## The ramps (`LaunchRamp`) lie between `ramps_from_s` and `ramps_to_s`. Outside that span the
## surface is flat at height 0 and the integrator asks nothing about ramps, so a route without
## ramps moves exactly as before.

## The least start and the greatest lip of the ramps; `INF` and `-INF` without a ramp. Set by
## `set_ramps`, read by the integrator in every tick (a field, not a call).
var ramps_from_s: float = INF
var ramps_to_s: float = -INF
var _ramps: Array[LaunchRamp] = []


func has_ground(_route_id: int, _s: float, _lateral: float) -> bool:
	return true


## Gives the profile its ramps: a copy of the list, in its order; null entries are left out.
## The ramps themselves are shared and are not to be changed.
func set_ramps(ramps: Array[LaunchRamp]) -> void:
	_ramps.clear()
	ramps_from_s = INF
	ramps_to_s = -INF
	for ramp: LaunchRamp in ramps:
		if ramp == null:
			continue
		_ramps.append(ramp)
		ramps_from_s = minf(ramps_from_s, ramp.start_s)
		ramps_to_s = maxf(ramps_to_s, ramp.lip_s)


## A copy of the list of the ramps.
func get_ramps() -> Array[LaunchRamp]:
	return _ramps.duplicate()


## The first ramp on which a racer at `s` on route `route_id`, nearest to `lane`, stands
## (`LaunchRamp.covers`), or null.
func ramp_under(route_id: int, s: float, lane: int) -> LaunchRamp:
	for ramp: LaunchRamp in _ramps:
		if ramp.covers(route_id, s, lane):
			return ramp
	return null
