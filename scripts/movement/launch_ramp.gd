class_name LaunchRamp
extends Resource
## The ramp of one marked launch (01 "Perfect actions": "One press during a marked ramp/drop
## trick window"; docs/FLOW_SYSTEM.md section 16; docs/TECHNICAL_PLAN.md TD-050): a part of the
## ground in track-local coordinates (TD-005). Across its lanes its surface rises in a straight
## line from the route surface at `start_s` to `lip_height_m` at the lip `lip_s`; beyond the lip
## the ground drops back to the route surface. A racer that runs over the lip on the ground takes
## off with `launch_speed_mps` upward (`MovementIntegrator.LAUNCHED`); a jump that starts on the
## ramp is an ordinary jump. Data: `LaunchOpportunity.ramp` in the opportunity set of a course
## under resources/maps/; `GroundProfile.set_ramps` hands the ramps to the movement.

## Stable id, unique in the course: the opportunity id of the trick of the launch.
@export var id: int = 0
@export var route_id: int = 0
## The lanes that the ramp spans. A racer is on it while the lane nearest to its centre is one of
## them (`MovementParams.nearest_lane`).
@export var lanes: PackedInt32Array = PackedInt32Array()
## Where the ramp starts and where its lip is, in metres along the route.
@export var start_s: float = 0.0
@export var lip_s: float = 0.0
## Height of the lip above the route surface, in metres.
@export var lip_height_m: float = 0.0
## Upward speed of a racer that takes off from the lip, in metres per second.
@export var launch_speed_mps: float = 0.0


## True if a racer at `s` on route `on_route`, nearest to `lane`, stands on the ramp: from its
## start up to its lip, the lip itself not included.
func covers(on_route: int, s: float, lane: int) -> bool:
	return on_route == route_id and s >= start_s and s < lip_s and lanes.has(lane)


## Height of the surface of the ramp at `s`, in metres above the route surface: 0 at the start,
## `lip_height_m` at the lip.
func surface_height(s: float) -> float:
	return lip_height_m * (s - start_s) / (lip_s - start_s)


## Reasons why a race cannot use the ramp on a course with this many lanes. Empty when it can.
func problems(lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if id < 0 or id >= (1 << SkillActionId.OPPORTUNITY_ID_BITS):
		found.append("the id must fit a reward key")
	if (not is_finite(start_s) or not is_finite(lip_s) or not is_finite(lip_height_m)
			or not is_finite(launch_speed_mps)):
		found.append("its positions, its height and its speed must be finite numbers")
		return found
	if start_s < 0.0 or lip_s <= start_s:
		found.append("the lip must lie beyond the start, and the start on the route")
	if lip_height_m <= 0.0:
		found.append("the lip must lie above the route surface")
	if launch_speed_mps <= 0.0:
		found.append("the launch speed must point upward")
	if lanes.is_empty():
		found.append("it needs at least one lane")
	for lane: int in lanes:
		if lane < 0 or lane >= lane_count:
			found.append("the lane %d does not exist" % lane)
	return found
