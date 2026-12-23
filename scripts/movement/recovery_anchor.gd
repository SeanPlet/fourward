class_name RecoveryAnchor
extends Resource
## A place where a racer is put back on the course after a fall (docs/ARCHITECTURE.md section
## 4.14): a position along a route and a lane. A course authors and validates its anchors; the
## race passes the integrator the ones that a racer may use (the checkpoint rule of TD-005 is
## applied there), and the integrator picks the last of them that does not lie ahead of the
## place where the racer lost the ground.

@export var route_id: int = 0
## Metres along the centreline of the route.
@export var s: float = 0.0
## The lane in whose centre the racer is placed.
@export var lane: int = 0


## A new anchor with the given values.
static func create(new_route_id: int, new_s: float, new_lane: int) -> RecoveryAnchor:
	var anchor: RecoveryAnchor = RecoveryAnchor.new()
	anchor.route_id = new_route_id
	anchor.s = new_s
	anchor.lane = new_lane
	return anchor


## Reasons why a race with `lane_count` lanes cannot use this anchor. Empty when it can.
func problems(lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not is_finite(s):
		found.append("s must be a finite number")
	if lane < 0 or lane >= lane_count:
		found.append("lane must be 0 to %d" % (lane_count - 1))
	return found
