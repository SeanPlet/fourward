class_name SegmentPort
extends RefCounted
## One route at the entrance or at the exit of a segment template (03 "Segment data and assembly":
## "entrance/exit transforms and lane indices", "branch exit/rejoin compatibility";
## docs/TECHNICAL_PLAN.md TD-060): the branch, its lanes in the lane grid of the main route and its
## height. Derived from the tracks of a `TrackSegmentDefinition` (`entrance_ports`, `exit_ports`);
## two segments are neighbours only if every exit port of the first equals the entrance port of
## the same branch of the second.

## Heights that differ by less than this are equal (a numerical tolerance, in metres).
const HEIGHT_TOLERANCE_M: float = 0.000000001

var branch: StringName = SegmentTrack.MAIN
var lane_count: int = 0
## The lane of the lane grid of the main route that lane 0 of the route lies in.
var lane_offset: int = 0
## Metres above the port of the main route on the same side of the segment.
var height_m: float = 0.0


## A new port with the given values.
static func create(new_branch: StringName, new_lane_count: int, new_lane_offset: int,
		new_height_m: float) -> SegmentPort:
	var port: SegmentPort = SegmentPort.new()
	port.branch = new_branch
	port.lane_count = new_lane_count
	port.lane_offset = new_lane_offset
	port.height_m = new_height_m
	return port


## Why a racer cannot go on from this exit port into the entrance port `entrance` of the same
## branch: the reasons name the lane count, the lane indices and the height. Empty when it can.
func mismatches(entrance: SegmentPort) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if lane_count != entrance.lane_count:
		found.append("lane count mismatch on the route '%s': %d lanes leave, %d lanes enter"
				% [branch, lane_count, entrance.lane_count])
	if lane_offset != entrance.lane_offset:
		found.append(("lane index mismatch on the route '%s': it leaves from lane %d of the lane"
				+ " grid and enters at lane %d") % [branch, lane_offset, entrance.lane_offset])
	if absf(height_m - entrance.height_m) > HEIGHT_TOLERANCE_M:
		found.append("height mismatch on the route '%s': it leaves at %s m and enters at %s m"
				% [branch, height_m, entrance.height_m])
	return found
