class_name RailTransfer
extends Resource
## A marked transfer connector between two rails (01 "Rail grinding and parkour": "lane change
## only at marked transfer connectors"; docs/plans/PHASE_03.md section 4.4; docs/TECHNICAL_PLAN.md
## TD-058). Course data (`RaceCourse.rail_transfers`). A racer that grinds on the rail
## `from_rail_id` and presses the lane input towards the rail `to_rail_id` inside the window moves
## across to that rail with the lane change of the movement; the completed transfer is a perfect
## route transition.
##
## The window opens at `at_s` on the rail that the racer leaves and is as long as that rail's
## speed cap carries a racer in `window_seconds`: a press counts if the racer is in the stretch
## from `at_s` up to, not including, `at_s` plus that length at the start of the tick. At the cap
## the window lasts `window_seconds`; a slower racer has longer.

## The action code of a perfect route transition in a `SkillActionId`: a rail transfer, and a
## technical connector of the route graph (`RouteConnector.technical`).
const ACTION_CODE: int = 8

## The opportunity id of the perfect route transition of this transfer (one name space with the
## other opportunity ids of the course, `GrindRail.id`).
@export var id: int = 0
## The reward group of the perfect route transition.
@export var group_id: int = 0
@export var from_rail_id: int = 0
@export var to_rail_id: int = 0
## Metres along the route at which the window opens.
@export var at_s: float = 0.0

@export_group("Plan values (TD-058), not pack values")
## The length of the window in race time at the speed cap of the rail that the racer leaves.
@export var window_seconds: float = 0.3


## A new transfer with the given values and the plan value of the window.
static func create(new_id: int, new_group_id: int, new_from_rail_id: int, new_to_rail_id: int,
		new_at_s: float) -> RailTransfer:
	var transfer: RailTransfer = RailTransfer.new()
	transfer.id = new_id
	transfer.group_id = new_group_id
	transfer.from_rail_id = new_from_rail_id
	transfer.to_rail_id = new_to_rail_id
	transfer.at_s = new_at_s
	return transfer


## Metres of the window on a rail with the speed cap `speed_cap_mps`.
func window_length(speed_cap_mps: float) -> float:
	return speed_cap_mps * window_seconds


## Reasons why a race cannot use this transfer between the rails `from` and `to` (null: the course
## has no rail of that id). Empty when it can.
func problems(from: GrindRail, to: GrindRail) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not is_finite(at_s) or not is_finite(window_seconds):
		found.append("at_s and window_seconds must be finite numbers")
		return found
	if id <= 0:
		found.append("the id must be positive")
	if window_seconds <= 0.0:
		found.append("window_seconds must be positive")
	if from == null or to == null:
		found.append("it must join two rails of the course")
		return found
	if from.route_id != to.route_id or absi(from.lane - to.lane) != 1:
		found.append("it must join rails in adjacent lanes of one route")
	var window_end: float = at_s + window_length(from.speed_cap_mps)
	if (at_s < from.start_s or at_s < to.start_s or window_end > from.end_s
			or window_end > to.end_s):
		found.append("its window must lie on both rails")
	return found
