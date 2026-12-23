extends GroundProfile
## Stub ground profile of the movement suites: an unbroken surface that keeps every question it
## is asked, in order. Bound by path: `preload("res://tests/movement/recording_ground.gd")`.

## One entry per call of `has_ground`: `{"route_id": int, "s": float, "lateral": float}`.
var questions: Array[Dictionary] = []


func has_ground(route_id: int, s: float, lateral: float) -> bool:
	questions.append({"route_id": route_id, "s": s, "lateral": lateral})
	return true
