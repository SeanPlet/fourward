class_name GroundProfile
extends RefCounted
## Where a route has a surface to run on. This base class is an unbroken surface; a course with
## gaps extends it. It is set-up data of a race: the integrator asks it once per racer and tick
## with a track-local position (TD-005) and it answers from that position alone.


func has_ground(_route_id: int, _s: float, _lateral: float) -> bool:
	return true
