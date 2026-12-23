class_name GroundProfile
extends RefCounted
## Where a route has a surface to run on, for the free movement (`MovementIntegrator.step`).
## This base class is an unbroken surface; a test extends it to end the ground. The integrator
## asks it once per racer and tick with a track-local position (TD-005) and it answers from that
## position alone. On a course (`step_on_course`) the missing ground is data instead: the
## collision proxies with the tag `gap` (docs/ARCHITECTURE.md section 4.14).


func has_ground(_route_id: int, _s: float, _lateral: float) -> bool:
	return true
