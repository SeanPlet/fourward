class_name BranchPreview
extends Resource
## The preview of one fork (03 "Branch preview arrows ... provide enough reaction time at maximum
## speed"; docs/plans/PHASE_03.md section 4.3, rule I4; docs/TECHNICAL_PLAN.md TD-060): where the
## marker of the fork stands, and the reaction time that the stretch from the marker to the commit
## point of the fork must leave. Data of a `TrackSegmentDefinition`; `CourseAssembly.previews`
## holds the same values in the coordinates of the assembled course. The presentation draws the
## marker; the simulation does not read it.
##
## The commit point of a fork is the last position at which a lane change can start and still
## select a route: the fork point minus the way of one lane change at the speed of the rule.

## The least `min_reaction_seconds` that the plan allows (rule I4: "at least 0.5 s").
const REACTION_FLOOR_SECONDS: float = 0.5

## The fork: an index of the connectors of the definition (of the course, in an assembly).
@export var connector: int = 0
## Where the marker stands on the route that the fork leaves, in metres along it.
@export var marker_s: float = 0.0

@export_group("Plan values (TD-060), not pack values")
## The time that a racer has left for its choice after the lane changes that the choice needs.
@export var min_reaction_seconds: float = 1.0


## A new preview with the given values and the plan value of the reaction time.
static func create(new_connector: int, new_marker_s: float) -> BranchPreview:
	var preview: BranchPreview = BranchPreview.new()
	preview.connector = new_connector
	preview.marker_s = new_marker_s
	return preview


## The most lane changes that a racer in any lane of a route of `lane_count` lanes needs to reach
## the lane range of every route of the fork: the lanes that `fork` takes, and the lanes that stay.
static func lane_changes_needed(fork: RouteConnector, lane_count: int) -> int:
	if fork == null or fork.from_lanes.is_empty():
		return 0
	var first: int = fork.from_lanes[0]
	var last: int = fork.from_lanes[fork.from_lanes.size() - 1]
	var needed: int = maxi(maxi(first, lane_count - 1 - last), 0)
	for lane: int in range(first, last + 1):
		var to_stay: int = lane_count
		if first > 0:
			to_stay = mini(to_stay, lane - first + 1)
		if last < lane_count - 1:
			to_stay = mini(to_stay, last + 1 - lane)
		if to_stay < lane_count:
			needed = maxi(needed, to_stay)
	return needed


## Where the commit point of `fork` lies, in metres along the route that it leaves.
static func commit_s(fork: RouteConnector, speed_mps: float, lane_change_seconds: float) -> float:
	return fork.from_s - speed_mps * lane_change_seconds


## The time between the marker and the commit point of `fork` at `speed_mps`, in seconds.
func preview_seconds(fork: RouteConnector, speed_mps: float, lane_change_seconds: float) -> float:
	return (commit_s(fork, speed_mps, lane_change_seconds) - marker_s) / speed_mps


## Reasons why the preview breaks rule I4 for `fork` on a route of `lane_count` lanes, with racers
## at `speed_mps` whose lane change takes `lane_change_seconds`. Empty when it holds.
func problems(fork: RouteConnector, lane_count: int, speed_mps: float,
		lane_change_seconds: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if (not is_finite(marker_s) or not is_finite(min_reaction_seconds) or not is_finite(speed_mps)
			or not is_finite(lane_change_seconds) or speed_mps <= 0.0):
		found.append("its values must be finite numbers and the speed positive")
		return found
	if min_reaction_seconds < REACTION_FLOOR_SECONDS:
		found.append("min_reaction_seconds must be at least %s s" % REACTION_FLOOR_SECONDS)
	if fork == null or fork.kind != RouteConnector.Kind.FORK:
		found.append("it must name a fork")
		return found
	if marker_s < 0.0:
		found.append("its marker must stand on the route of the fork")
	var needed: float = (min_reaction_seconds
			+ float(lane_changes_needed(fork, lane_count)) * lane_change_seconds)
	var given: float = preview_seconds(fork, speed_mps, lane_change_seconds)
	if given < needed:
		found.append(("the preview is too short: %s s from the marker to the commit point at %s"
				+ " m/s, %s s needed (reaction and %d lane changes)")
				% [given, speed_mps, needed, lane_changes_needed(fork, lane_count)])
	return found
