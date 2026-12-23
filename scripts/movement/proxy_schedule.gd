class_name ProxySchedule
extends Resource
## The linear motion of a moving collision proxy (docs/ARCHITECTURE.md section 4.14): from
## `start_seconds` on, the box moves in a straight line by the three `delta` values within
## `travel_seconds`, and then stays there or, with `returns`, moves back and forth for the
## rest of the race. The position is a pure function of the race tick: `fraction_at` reads no
## state and no clock, so every peer and every replay computes the same box for a tick.
##
## Times are in seconds in the data. A race converts them once for its tick rate
## (`start_tick`, `travel_ticks`); the start and every turning point then lie on a tick, so
## the motion inside one tick is always a straight line.

## Race time at which the motion starts.
@export var start_seconds: float = 0.0
## Time of one way from the authored box to the displaced box.
@export var travel_seconds: float = 1.0
## Displacement after one way: metres along the route, to the right, and upwards.
@export var delta_s: float = 0.0
@export var delta_lateral: float = 0.0
@export var delta_height: float = 0.0
## False: the box stays displaced. True: it moves back and forth without end.
@export var returns: bool = false


## Reasons why this schedule cannot run. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var numbers: Dictionary[String, float] = {
		"start_seconds": start_seconds,
		"travel_seconds": travel_seconds,
		"delta_s": delta_s,
		"delta_lateral": delta_lateral,
		"delta_height": delta_height,
	}
	for value_name: String in numbers:
		if not is_finite(numbers[value_name]):
			found.append("%s must be a finite number" % value_name)
	if not found.is_empty():
		return found
	if start_seconds < 0.0:
		found.append("start_seconds must not be negative")
	if travel_seconds <= 0.0:
		found.append("travel_seconds must be positive")
	if delta_s == 0.0 and delta_lateral == 0.0 and delta_height == 0.0:
		found.append("a schedule must move its proxy")
	return found


## The tick at which the motion starts: the nearest tick, which may be tick 0.
func start_tick(simulation: SimulationConfig) -> int:
	return maxi(0, roundi(start_seconds * float(simulation.ticks_per_second)))


## Ticks of one way: the nearest tick, at least one.
func travel_ticks(simulation: SimulationConfig) -> int:
	return simulation.seconds_to_ticks(travel_seconds)


## The share of the displacement that the box has at the start of `tick`, 0 to 1. It is
## computed from the tick alone and never accumulated.
static func fraction_at(tick: int, first_tick: int, way_ticks: int, moves_back: bool) -> float:
	var elapsed: int = tick - first_tick
	if elapsed <= 0 or way_ticks <= 0:
		return 0.0
	if moves_back:
		var phase: int = elapsed % (2 * way_ticks)
		if phase > way_ticks:
			phase = 2 * way_ticks - phase
		return float(phase) / float(way_ticks)
	if elapsed >= way_ticks:
		return 1.0
	return float(elapsed) / float(way_ticks)
