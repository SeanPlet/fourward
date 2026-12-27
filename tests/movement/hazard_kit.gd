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


## One copy of each shape file, made at its first use and never handed out (task
## 03-test-time-budget): a `load` of a shape that nothing holds parsed the file again, about
## 0.7 ms per call, against about 10 us for a copy (COMMANDS.md of that task).
static var _masters: Dictionary[String, CollisionProxy] = {}


## A copy of a shape of resources/obstacles/ that a test may change, with its own tags and its
## own schedule, made from the master copy of the file.
static func shape(path: String) -> CollisionProxy:
	if not _masters.has(path):
		_masters[path] = _own_copy(load(path) as CollisionProxy)
	return _own_copy(_masters[path])


## A copy of a proxy with its own tags and its own schedule: nothing that it holds is shared with
## `proxy` or with a file that is loaded again.
static func _own_copy(proxy: CollisionProxy) -> CollisionProxy:
	var copy: CollisionProxy = proxy.duplicate() as CollisionProxy
	copy.tags = copy.tags.duplicate()
	if copy.schedule != null:
		copy.schedule = copy.schedule.duplicate() as ProxySchedule
	return copy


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
## Each bound of a scheduled proxy is its authored bound plus its share of the displacement of its
## axis (written out without a loop by task 03-test-time-budget: the same sums in the same order).
static func own_box(proxy: CollisionProxy, simulation: SimulationConfig,
		tick: int) -> PackedFloat64Array:
	var plan: ProxySchedule = proxy.schedule
	if plan == null:
		return PackedFloat64Array([proxy.s_min, proxy.s_max, proxy.lateral_min,
				proxy.lateral_max, proxy.height_min, proxy.height_max])
	var share: float = own_share(plan, simulation, tick)
	var along: float = plan.delta_s * share
	var across: float = plan.delta_lateral * share
	var upward: float = plan.delta_height * share
	return PackedFloat64Array([proxy.s_min + along, proxy.s_max + along,
			proxy.lateral_min + across, proxy.lateral_max + across,
			proxy.height_min + upward, proxy.height_max + upward])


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
##
## Written out by task 03-test-time-budget, with the same arithmetic as before: the moment at which
## two faces pass is (second_from - first_from) / closing for the closing speed
## (first_to - first_from) - (second_to - second_from), kept if it lies strictly inside the tick;
## a bound at a share of the tick is from + (to - from) * share, and the boxes at the middle of a
## piece overlap unless on some axis one low bound is at or beyond the other high bound
## (`boxes_overlap`), axis by axis without building the boxes of the moment.
static func reference_entry(racer_from: PackedFloat64Array, racer_to: PackedFloat64Array,
		proxy_from: PackedFloat64Array, proxy_to: PackedFloat64Array) -> float:
	var moments: PackedFloat64Array = PackedFloat64Array([0.0, 1.0])
	for axis: int in AXES:
		var low: int = 2 * axis
		var high: int = low + 1
		# The low face of the racer and the high face of the proxy, then the other two.
		var closing: float = ((racer_to[low] - racer_from[low])
				- (proxy_to[high] - proxy_from[high]))
		if closing != 0.0:
			var moment: float = (proxy_from[high] - racer_from[low]) / closing
			if moment > 0.0 and moment < 1.0:
				moments.append(moment)
		closing = (racer_to[high] - racer_from[high]) - (proxy_to[low] - proxy_from[low])
		if closing != 0.0:
			var moment: float = (proxy_from[low] - racer_from[high]) / closing
			if moment > 0.0 and moment < 1.0:
				moments.append(moment)
	moments.sort()
	for index: int in moments.size() - 1:
		if moments[index + 1] <= moments[index]:
			continue
		var middle: float = 0.5 * (moments[index] + moments[index + 1])
		if _overlap_at(racer_from, racer_to, proxy_from, proxy_to, middle):
			return moments[index]
	return NO_ENTRY


## True if the two moving boxes overlap at the given share of the tick, as `boxes_overlap` decides
## for the boxes of that moment.
static func _overlap_at(racer_from: PackedFloat64Array, racer_to: PackedFloat64Array,
		proxy_from: PackedFloat64Array, proxy_to: PackedFloat64Array, share: float) -> bool:
	for axis: int in AXES:
		var low: int = 2 * axis
		var high: int = low + 1
		var racer_low: float = racer_from[low] + (racer_to[low] - racer_from[low]) * share
		var racer_high: float = racer_from[high] + (racer_to[high] - racer_from[high]) * share
		var proxy_low: float = proxy_from[low] + (proxy_to[low] - proxy_from[low]) * share
		var proxy_high: float = proxy_from[high] + (proxy_to[high] - proxy_from[high]) * share
		if racer_low >= proxy_high or proxy_low >= racer_high:
			return false
	return true
