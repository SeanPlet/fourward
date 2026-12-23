extends GroundProfile
## Stub ground profile of the movement suites: an unbroken surface with one gap across every
## lane, from `gap_start` (included) to `gap_end` (excluded), in metres along the route.
## Bound by path: `preload("res://tests/movement/gap_ground.gd")`.

var gap_start: float = 0.0
var gap_end: float = 0.0


func _init(start_s: float, end_s: float) -> void:
	gap_start = start_s
	gap_end = end_s


func has_ground(_route_id: int, s: float, _lateral: float) -> bool:
	return s < gap_start or s >= gap_end
