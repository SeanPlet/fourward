class_name LaunchOpportunity
extends Resource
## One marked launch of a course with its eligible landing surface (01 "Perfect actions": the
## rows "Aerial trick" and "Perfect landing"; docs/FLOW_SYSTEM.md section 16; docs/TECHNICAL_PLAN.md
## TD-050). Data: `SkillOpportunitySet.launches` of a course under resources/maps/. The ramp is the
## ground that launches the racer (`LaunchRamp`, handed to the movement by `GroundProfile`); its id
## is the opportunity id of the trick. The landing surface has an id of its own, so the trick and
## the landing are two opportunities with distinct ids in one launch/landing reward group.
## `SkillActionValidator` decides both inside `RaceSimulation.step`.

## The action codes of `SkillActionId` for the reward of the trick and of the perfect landing.
const TRICK_ACTION_CODE: int = 5
const LANDING_ACTION_CODE: int = 6

## The ramp; `ramp.id` is the opportunity id of the trick.
@export var ramp: LaunchRamp = null
## Stable id of the eligible landing surface, unique in the course: the opportunity id of the
## perfect landing.
@export var landing_id: int = 0
## The eligible landing surface: a racer lands on it if the lane nearest to its centre is one of
## these lanes and its position along the route of the ramp lies from `landing_start_s` up to
## `landing_end_s`, in metres.
@export var landing_lanes: PackedInt32Array = PackedInt32Array()
@export var landing_start_s: float = 0.0
@export var landing_end_s: float = 0.0
## Where the trick window starts after the take-off, in seconds of race time; a race converts it
## with `SimulationConfig.seconds_to_ticks` (nearest tick, at least one: the window starts in the
## air). Its length is `FlowConfig.trick_window_seconds`.
@export var trick_offset_seconds: float = 0.05
## The launch/landing reward group of the trick and the landing (01 "Prevent double-dipping").
@export var group_id: int = 0


## The opportunity id of the trick: the id of the ramp, or -1 without a ramp.
func trick_id() -> int:
	return ramp.id if ramp != null else -1


## True if a racer that comes down at `s` on route `route_id`, nearest to `lane`, comes down on
## the eligible landing surface.
func lands_on(route_id: int, s: float, lane: int) -> bool:
	return (ramp != null and route_id == ramp.route_id and s >= landing_start_s
			and s <= landing_end_s and landing_lanes.has(lane))


## Reasons why a race cannot use the launch on a course with this many lanes. Empty when it can.
func problems(lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if ramp == null:
		found.append("it needs a ramp")
		return found
	for problem: String in ramp.problems(lane_count):
		found.append("ramp: %s" % problem)
	if landing_id < 0 or landing_id >= (1 << SkillActionId.OPPORTUNITY_ID_BITS):
		found.append("the landing id must fit a reward key")
	if landing_id == ramp.id:
		found.append("the landing needs an id of its own")
	if group_id < 0:
		found.append("the reward group must not be negative")
	if (not is_finite(landing_start_s) or not is_finite(landing_end_s)
			or not is_finite(trick_offset_seconds)):
		found.append("the landing surface and the trick offset must be finite numbers")
		return found
	if landing_start_s < ramp.lip_s or landing_end_s <= landing_start_s:
		found.append("the landing surface must start at or beyond the lip and have a length")
	if trick_offset_seconds < 0.0:
		found.append("the trick offset must not be negative")
	if landing_lanes.is_empty():
		found.append("the landing surface needs at least one lane")
	for lane: int in landing_lanes:
		if lane < 0 or lane >= lane_count:
			found.append("the landing lane %d does not exist" % lane)
	return found
