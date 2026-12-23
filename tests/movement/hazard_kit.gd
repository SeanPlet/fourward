extends RefCounted
## Helper of the collision suites: builds proxies, loads the shapes of resources/obstacles/, and
## holds the geometry that the suites compute on their own to check `HazardField` and
## `MovementIntegrator` against. Bound by path:
## `preload("res://tests/movement/hazard_kit.gd")`.
##
## Nothing here calls the code under test for a result: the box of a proxy at a tick comes
## from the fields of its resources, and `reference_entry` decides whether two moving boxes
## meet by testing resting boxes between their critical moments, which is another method than
## the one of `HazardField.sweep_entry`.

const LOW_BARRICADE: String = "res://resources/obstacles/low_barricade.tres"
const OVERHEAD_SIGN: String = "res://resources/obstacles/overhead_sign.tres"
const FULL_BLOCKER: String = "res://resources/obstacles/full_blocker.tres"
const GAP: String = "res://resources/obstacles/gap.tres"
const SCHEDULED_BLOCKER: String = "res://resources/obstacles/scheduled_blocker.tres"
const SHAPE_PATHS: PackedStringArray = [
	LOW_BARRICADE, OVERHEAD_SIGN, FULL_BLOCKER, GAP, SCHEDULED_BLOCKER,
]
## What `reference_entry` returns when the boxes do not meet.
const NO_ENTRY: float = -1.0
const AXES: int = 3


## A proxy built in code. `bounds` holds s, lateral and height, each as low and high value.
static func box(id: int, tags: Array[StringName], bounds: PackedFloat64Array) -> CollisionProxy:
	var proxy: CollisionProxy = CollisionProxy.new()
	proxy.id = id
	proxy.tags = tags.duplicate()
	proxy.s_min = bounds[0]
	proxy.s_max = bounds[1]
	proxy.lateral_min = bounds[2]
	proxy.lateral_max = bounds[3]
	proxy.height_min = bounds[4]
	proxy.height_max = bounds[5]
	return proxy


## A copy of a shape of resources/obstacles/ that a test may change, with its own schedule.
static func shape(path: String) -> CollisionProxy:
	var proxy: CollisionProxy = (load(path) as CollisionProxy).duplicate() as CollisionProxy
	proxy.tags = proxy.tags.duplicate()
	if proxy.schedule != null:
		proxy.schedule = proxy.schedule.duplicate() as ProxySchedule
	return proxy


static func schedule(start_seconds: float, travel_seconds: float, delta: PackedFloat64Array,
		returns: bool) -> ProxySchedule:
	var made: ProxySchedule = ProxySchedule.new()
	made.start_seconds = start_seconds
	made.travel_seconds = travel_seconds
	made.delta_s = delta[0]
	made.delta_lateral = delta[1]
	made.delta_height = delta[2]
	made.returns = returns
	return made


## A list of proxies with the element type that `HazardField` takes.
static func listed(proxies: Array) -> Array[CollisionProxy]:
	var typed: Array[CollisionProxy] = []
	for proxy: CollisionProxy in proxies:
		typed.append(proxy)
	return typed


## The share of its displacement that a scheduled proxy has at the start of `tick`, from the
## values of the schedule and the tick rate alone.
static func own_share(plan: ProxySchedule, simulation: SimulationConfig, tick: int) -> float:
	var rate: float = float(simulation.ticks_per_second)
	var first: int = maxi(0, roundi(plan.start_seconds * rate))
	var way: int = maxi(1, roundi(plan.travel_seconds * rate))
	if tick <= first:
		return 0.0
	var moved: int = tick - first
	if not plan.returns:
		return 1.0 if moved >= way else float(moved) / float(way)
	var within: int = posmod(moved, 2 * way)
	if within <= way:
		return float(within) / float(way)
	return float(2 * way - within) / float(way)


## The six bounds of a proxy at the start of `tick`: s, lateral and height, each low and high.
static func own_box(proxy: CollisionProxy, simulation: SimulationConfig,
		tick: int) -> PackedFloat64Array:
	var bounds: PackedFloat64Array = [proxy.s_min, proxy.s_max, proxy.lateral_min,
			proxy.lateral_max, proxy.height_min, proxy.height_max]
	if proxy.schedule == null:
		return bounds
	var share: float = own_share(proxy.schedule, simulation, tick)
	var delta: PackedFloat64Array = [proxy.schedule.delta_s, proxy.schedule.delta_lateral,
			proxy.schedule.delta_height]
	for index: int in bounds.size():
		bounds[index] += delta[index >> 1] * share
	return bounds


## The six bounds of a racer volume: `place` holds s, lateral and height of the racer.
static func volume(place: PackedFloat64Array, params: MovementParams,
		low_profile: bool) -> PackedFloat64Array:
	var half_length: float = 0.5 * params.racer_length
	var half_width: float = 0.5 * params.racer_width
	return PackedFloat64Array([place[0] - half_length, place[0] + half_length,
			place[1] - half_width, place[1] + half_width,
			place[2], place[2] + params.body_height(low_profile)])


## True if two resting boxes overlap. Boxes that only touch do not.
static func boxes_overlap(first: PackedFloat64Array, second: PackedFloat64Array) -> bool:
	for axis: int in AXES:
		if first[2 * axis] >= second[2 * axis + 1] or second[2 * axis] >= first[2 * axis + 1]:
			return false
	return true


## True if the point lies inside the footprint of the box: its ranges along and across the route.
static func footprint_holds(bounds: PackedFloat64Array, s: float, lateral: float) -> bool:
	return s > bounds[0] and s < bounds[1] and lateral > bounds[2] and lateral < bounds[3]


## The share of a tick, 0 to 1, after which two boxes that each move in a straight line first
## overlap, or `NO_ENTRY`. Each box is given by its six bounds at the start and at the end of
## the tick. Method: the moments at which two faces of the boxes pass each other cut the tick
## into pieces; inside a piece the boxes overlap either all the time or never, so one test of
## the resting boxes in the middle of each piece decides it.
static func reference_entry(racer_from: PackedFloat64Array, racer_to: PackedFloat64Array,
		proxy_from: PackedFloat64Array, proxy_to: PackedFloat64Array) -> float:
	var moments: Array[float] = [0.0, 1.0]
	for axis: int in AXES:
		var low: int = 2 * axis
		var high: int = low + 1
		_add_passing(moments, racer_from[low], racer_to[low], proxy_from[high], proxy_to[high])
		_add_passing(moments, racer_from[high], racer_to[high], proxy_from[low], proxy_to[low])
	moments.sort()
	for index: int in moments.size() - 1:
		if moments[index + 1] <= moments[index]:
			continue
		var middle: float = 0.5 * (moments[index] + moments[index + 1])
		if boxes_overlap(_between(racer_from, racer_to, middle),
				_between(proxy_from, proxy_to, middle)):
			return moments[index]
	return NO_ENTRY


## Adds the moment inside the tick at which two faces that move in a straight line pass.
static func _add_passing(moments: Array[float], first_from: float, first_to: float,
		second_from: float, second_to: float) -> void:
	var closing: float = (first_to - first_from) - (second_to - second_from)
	if closing == 0.0:
		return
	var moment: float = (second_from - first_from) / closing
	if moment > 0.0 and moment < 1.0:
		moments.append(moment)


static func _between(from: PackedFloat64Array, to: PackedFloat64Array,
		share: float) -> PackedFloat64Array:
	var bounds: PackedFloat64Array = PackedFloat64Array()
	for index: int in from.size():
		bounds.append(from[index] + (to[index] - from[index]) * share)
	return bounds
