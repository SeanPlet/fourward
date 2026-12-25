class_name SkillOpportunity
extends Resource
## One authored skill opportunity of a course (01 "Perfect actions": "Track authors mark valid
## opportunities with unique IDs, expected action, approach trigger, clearance boundary,
## direction, route and eligible surfaces"; docs/FLOW_SYSTEM.md section 14; TD-048). Data: the
## opportunity set of a course under resources/maps/. `SkillActionValidator` judges the actions
## that racers start while it is live.

## The expected action. Appended to, never renumbered.
enum Action { DODGE, SLIDE }

const ACTION_COUNT: int = 2
## The action codes of `SkillActionId` for the reward of each action.
const ACTION_CODES: PackedInt32Array = [1, 2]
## The action code of the Powerstep reward of a dodge opportunity, and of the FLOW of a
## `flow_only` cashout keyed by the last qualified opportunity of its chain (TD-049).
const POWERSTEP_ACTION_CODE: int = 3
const CASHOUT_ACTION_CODE: int = 4
const SURFACE_GROUND: StringName = &"ground"

## Stable id, unique in the course; part of the reward key.
@export var id: int = 0
@export var action: Action = Action.DODGE
## The route of the opportunity (one route in Phase 02).
@export var route_id: int = 0
## The approach trigger: the opportunity is live for a racer whose position along the route is
## at least this, in metres.
@export var approach_s: float = 0.0
## The clearance boundary: the racer has fully cleared it when the rear of its volume
## (`s - racer_length / 2`) is at or beyond this, in metres.
@export var clearance_s: float = 0.0
## The lanes of the hazard: an action is matched when it starts in one of them.
@export var lanes: PackedInt32Array = PackedInt32Array()
## The direction of a dodge: the lanes that its lane change must lead into. Empty for a slide.
@export var target_lanes: PackedInt32Array = PackedInt32Array()
## The surfaces on which the action may start.
@export var surfaces: Array[StringName] = [SURFACE_GROUND]
## The collision proxies of the hazard.
@export var proxy_ids: PackedInt32Array = PackedInt32Array()
## The reward group of the hazard clear (01 "Prevent double-dipping").
@export var group_id: int = 0


## The action code of the reward key.
func action_code() -> int:
	return ACTION_CODES[action]


## Reasons why a race cannot use this opportunity on a course with these proxy ids and lanes.
func problems(proxy_ids_of_course: PackedInt64Array, lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if id < 0 or id >= (1 << SkillActionId.OPPORTUNITY_ID_BITS):
		found.append("the id must fit a reward key")
	if action < 0 or action >= ACTION_COUNT:
		found.append("the action does not exist")
	if group_id < 0:
		found.append("the reward group must not be negative")
	if not is_finite(approach_s) or not is_finite(clearance_s) or approach_s >= clearance_s:
		found.append("the approach must lie before the clearance boundary")
	if lanes.is_empty():
		found.append("it needs at least one lane")
	if action == Action.DODGE and target_lanes.is_empty():
		found.append("a dodge needs a target lane")
	for lane: int in lanes + target_lanes:
		if lane < 0 or lane >= lane_count:
			found.append("the lane %d does not exist" % lane)
	for lane: int in target_lanes:
		if lanes.has(lane):
			found.append("the target lane %d is a lane of the hazard" % lane)
	if proxy_ids.is_empty():
		found.append("it needs at least one proxy")
	for proxy_id: int in proxy_ids:
		if not proxy_ids_of_course.has(proxy_id):
			found.append("the proxy %d does not exist" % proxy_id)
	if surfaces.size() != 1 or surfaces[0] != SURFACE_GROUND:
		found.append("the only surface of Phase 02 is ground")
	return found
