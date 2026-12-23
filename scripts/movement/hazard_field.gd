class_name HazardField
extends RefCounted
## The collision proxies of a course, prepared once for one tick rate (docs/ARCHITECTURE.md
## section 4.14; docs/TECHNICAL_PLAN.md TD-004 and TD-031). A race builds one at set-up from
## its proxies; nothing writes to it afterwards, and every racer of the race reads the same
## one. Its answers depend on its proxies, the tick and the arguments alone.
##
## Within one tick everything moves in a straight line: a racer volume from its position before
## the move to its position after it, a proxy from its box at `tick` to its box at `tick + 1`.
## Two boxes meet when their open ranges overlap on all three axes, so boxes that only touch
## do not meet. `sweep_entry` gives the share of the tick after which that first happens.
##
## The proxies keep the order in which they were given: an index into the field is an index
## into that list. Queries visit only the proxies whose reach along the route (their range
## along the route, widened by their schedule) touches the range that the query covers.

## The index that names no proxy.
const NONE: int = -1
## What `sweep_entry` returns when the volumes do not meet in the tick.
const NO_ENTRY: float = -1.0
## The bounds of a box, as the second argument of `bound_at` and as the places in the array
## that `box_at` returns.
const S_MIN: int = 0
const S_MAX: int = 1
const LATERAL_MIN: int = 2
const LATERAL_MAX: int = 3
const HEIGHT_MIN: int = 4
const HEIGHT_MAX: int = 5
const BOUND_COUNT: int = 6

const _AXIS_COUNT: int = 3

var _count: int = 0
var _ids: PackedInt64Array = PackedInt64Array()
var _index_by_id: Dictionary[int, int] = {}
var _route_ids: PackedInt64Array = PackedInt64Array()
var _kind_tags: Array[StringName] = []
var _gaps: PackedByteArray = PackedByteArray()
var _majors: PackedByteArray = PackedByteArray()
## `BOUND_COUNT` values per proxy: the authored box.
var _boxes: PackedFloat64Array = PackedFloat64Array()
## `_AXIS_COUNT` values per proxy: the displacement of its schedule.
var _deltas: PackedFloat64Array = PackedFloat64Array()
var _start_ticks: PackedInt64Array = PackedInt64Array()
## Ticks of one way of the schedule; 0 for a proxy that does not move.
var _way_ticks: PackedInt64Array = PackedInt64Array()
var _moves_back: PackedByteArray = PackedByteArray()
## The proxies in the order of where their reach along the route starts, with that start, and
## the furthest end of the reach of all proxies up to each place of that order.
var _order: PackedInt32Array = PackedInt32Array()
var _reach_starts: PackedFloat64Array = PackedFloat64Array()
var _reach_ends_so_far: PackedFloat64Array = PackedFloat64Array()
var _problems: PackedStringArray = PackedStringArray()


func _init(proxies: Array[CollisionProxy], simulation: SimulationConfig) -> void:
	var reach_starts: PackedFloat64Array = PackedFloat64Array()
	var reach_ends: PackedFloat64Array = PackedFloat64Array()
	for proxy: CollisionProxy in proxies:
		if proxy == null:
			_problems.append("entry %d of the list is empty" % _count)
			continue
		for problem: String in proxy.problems():
			_problems.append("proxy %d: %s" % [proxy.id, problem])
		if _index_by_id.has(proxy.id):
			_problems.append("the id %d stands twice" % proxy.id)
		else:
			_index_by_id[proxy.id] = _count
		_ids.append(proxy.id)
		_route_ids.append(proxy.route_id)
		_kind_tags.append(proxy.kind_tag())
		_gaps.append(1 if proxy.is_gap() else 0)
		_majors.append(1 if proxy.is_major() else 0)
		_boxes.append(proxy.s_min)
		_boxes.append(proxy.s_max)
		_boxes.append(proxy.lateral_min)
		_boxes.append(proxy.lateral_max)
		_boxes.append(proxy.height_min)
		_boxes.append(proxy.height_max)
		var schedule: ProxySchedule = proxy.schedule
		var delta_s: float = 0.0
		if schedule == null:
			_deltas.append(0.0)
			_deltas.append(0.0)
			_deltas.append(0.0)
			_start_ticks.append(0)
			_way_ticks.append(0)
			_moves_back.append(0)
		else:
			delta_s = schedule.delta_s
			_deltas.append(schedule.delta_s)
			_deltas.append(schedule.delta_lateral)
			_deltas.append(schedule.delta_height)
			_start_ticks.append(schedule.start_tick(simulation))
			_way_ticks.append(schedule.travel_ticks(simulation))
			_moves_back.append(1 if schedule.returns else 0)
		reach_starts.append(proxy.s_min + minf(delta_s, 0.0))
		reach_ends.append(proxy.s_max + maxf(delta_s, 0.0))
		_count += 1
	var order: Array[int] = []
	for index: int in _count:
		order.append(index)
	order.sort_custom(func(first: int, second: int) -> bool:
		if reach_starts[first] != reach_starts[second]:
			return reach_starts[first] < reach_starts[second]
		return first < second)
	var furthest: float = -INF
	for index: int in order:
		furthest = maxf(furthest, reach_ends[index])
		_order.append(index)
		_reach_starts.append(reach_starts[index])
		_reach_ends_so_far.append(furthest)


## Reasons why a race cannot use these proxies: the problems of every proxy, an empty entry,
## an id that two proxies share. Empty when it can.
func problems() -> PackedStringArray:
	return _problems.duplicate()


## The number of proxies.
func size() -> int:
	return _count


func id_at(index: int) -> int:
	return _ids[index]


## The index of the proxy with the given id, or `NONE`.
func index_of(proxy_id: int) -> int:
	return _index_by_id.get(proxy_id, NONE)


## The tag of `CollisionProxy.KIND_TAGS` that the proxy has.
func kind_tag_at(index: int) -> StringName:
	return _kind_tags[index]


## True for missing ground; false for a solid box.
func is_gap(index: int) -> bool:
	return _gaps[index] != 0


## True if a hit of this solid proxy is a major impact.
func is_major(index: int) -> bool:
	return _majors[index] != 0


## The share of its displacement that a proxy has at the start of `tick`, 0 to 1.
func shift_at(index: int, tick: int) -> float:
	var way_ticks: int = _way_ticks[index]
	if way_ticks <= 0:
		return 0.0
	return ProxySchedule.fraction_at(tick, _start_ticks[index], way_ticks,
			_moves_back[index] != 0)


## One bound (`S_MIN` to `HEIGHT_MAX`) of the box of a proxy at the start of `tick`.
func bound_at(index: int, bound: int, tick: int) -> float:
	return (_boxes[index * BOUND_COUNT + bound]
			+ _deltas[index * _AXIS_COUNT + (bound >> 1)] * shift_at(index, tick))


## The six bounds of the box of a proxy at the start of `tick`, in the order `S_MIN` to
## `HEIGHT_MAX`.
func box_at(index: int, tick: int) -> PackedFloat64Array:
	var box: PackedFloat64Array = PackedFloat64Array()
	for bound: int in BOUND_COUNT:
		box.append(bound_at(index, bound, tick))
	return box


## The share of tick `tick`, 0 to 1, after which a moving racer volume first meets the moving
## box of one proxy, or `NO_ENTRY` if they do not meet in that tick. The volume is a box
## centred on the racer along and across the route that stands on its height; it moves in a
## straight line from (`s0`, `lateral0`, `height0`) to (`s1`, `lateral1`, `height1`). Volumes
## that already overlap at the start of the tick meet at 0.
func sweep_entry(index: int, tick: int, s0: float, lateral0: float, height0: float,
		s1: float, lateral1: float, height1: float, half_length: float, half_width: float,
		body_height: float) -> float:
	var shift0: float = 0.0
	var shift1: float = 0.0
	var way_ticks: int = _way_ticks[index]
	if way_ticks > 0:
		var moves_back: bool = _moves_back[index] != 0
		shift0 = ProxySchedule.fraction_at(tick, _start_ticks[index], way_ticks, moves_back)
		shift1 = ProxySchedule.fraction_at(tick + 1, _start_ticks[index], way_ticks, moves_back)
	var base: int = index * BOUND_COUNT
	var axis: int = index * _AXIS_COUNT
	# The open range of the tick in which the boxes overlap on every axis looked at so far.
	var enter: float = -INF
	var leave: float = INF
	# Per axis: `speed` is the motion of the racer against the proxy in this tick, `ahead`
	# what the racer may still move before its low side passes the high side of the proxy,
	# `behind` how far its high side is already past the low side of the proxy.
	var delta: float = _deltas[axis]
	var moved: float = delta * shift0
	var speed: float = (s1 - s0) - (delta * shift1 - moved)
	var ahead: float = (_boxes[base + S_MAX] + moved) - (s0 - half_length)
	var behind: float = (s0 + half_length) - (_boxes[base + S_MIN] + moved)
	if speed > 0.0:
		enter = maxf(enter, -behind / speed)
		leave = minf(leave, ahead / speed)
	elif speed < 0.0:
		enter = maxf(enter, ahead / speed)
		leave = minf(leave, -behind / speed)
	elif ahead <= 0.0 or behind <= 0.0:
		return NO_ENTRY
	delta = _deltas[axis + 1]
	moved = delta * shift0
	speed = (lateral1 - lateral0) - (delta * shift1 - moved)
	ahead = (_boxes[base + LATERAL_MAX] + moved) - (lateral0 - half_width)
	behind = (lateral0 + half_width) - (_boxes[base + LATERAL_MIN] + moved)
	if speed > 0.0:
		enter = maxf(enter, -behind / speed)
		leave = minf(leave, ahead / speed)
	elif speed < 0.0:
		enter = maxf(enter, ahead / speed)
		leave = minf(leave, -behind / speed)
	elif ahead <= 0.0 or behind <= 0.0:
		return NO_ENTRY
	delta = _deltas[axis + 2]
	moved = delta * shift0
	speed = (height1 - height0) - (delta * shift1 - moved)
	ahead = (_boxes[base + HEIGHT_MAX] + moved) - height0
	behind = (height0 + body_height) - (_boxes[base + HEIGHT_MIN] + moved)
	if speed > 0.0:
		enter = maxf(enter, -behind / speed)
		leave = minf(leave, ahead / speed)
	elif speed < 0.0:
		enter = maxf(enter, ahead / speed)
		leave = minf(leave, -behind / speed)
	elif ahead <= 0.0 or behind <= 0.0:
		return NO_ENTRY
	if enter >= leave or enter >= 1.0 or leave <= 0.0:
		return NO_ENTRY
	return maxf(enter, 0.0)


## The index of the solid proxy of route `route_id` that the moving racer volume meets first
## in tick `tick` (the arguments of `sweep_entry`), or `NONE`. Of two proxies that are met at
## the same moment, the one with the lower index is returned. The proxy with the id `skip_id`
## is left out.
func first_solid_hit(route_id: int, tick: int, s0: float, lateral0: float, height0: float,
		s1: float, lateral1: float, height1: float, half_length: float, half_width: float,
		body_height: float, skip_id: int) -> int:
	var low: float = minf(s0, s1) - half_length
	var place: int = _reach_starts.bsearch(maxf(s0, s1) + half_length, true) - 1
	var best: int = NONE
	var best_entry: float = INF
	while place >= 0 and _reach_ends_so_far[place] > low:
		var index: int = _order[place]
		place -= 1
		if _gaps[index] != 0 or _route_ids[index] != route_id or _ids[index] == skip_id:
			continue
		var entry: float = sweep_entry(index, tick, s0, lateral0, height0, s1, lateral1, height1,
				half_length, half_width, body_height)
		if entry == NO_ENTRY:
			continue
		if entry < best_entry or (entry == best_entry and index < best):
			best = index
			best_entry = entry
	return best


## The index of the gap of route `route_id` inside whose footprint the point lies at the start
## of `tick`, or `NONE`; of several, the lowest index. A point on the edge of a footprint has
## ground. The proxy with the id `skip_id` is left out.
func gap_at(route_id: int, tick: int, s: float, lateral: float, skip_id: int) -> int:
	var place: int = _reach_starts.bsearch(s, true) - 1
	var best: int = NONE
	while place >= 0 and _reach_ends_so_far[place] > s:
		var index: int = _order[place]
		place -= 1
		if _gaps[index] == 0 or _route_ids[index] != route_id or _ids[index] == skip_id:
			continue
		if (best == NONE or index < best) and _holds_point(index, tick, s, lateral):
			best = index
	return best


## The index of a proxy of route `route_id` that a resting racer volume overlaps at the start
## of `tick`, or `NONE`; of several, the lowest index. A solid proxy is overlapped by the
## volume, a gap by the point (`s`, `lateral`) alone.
func overlap_at(route_id: int, tick: int, s: float, lateral: float, height: float,
		half_length: float, half_width: float, body_height: float) -> int:
	var low: float = s - half_length
	var place: int = _reach_starts.bsearch(s + half_length, true) - 1
	var best: int = NONE
	while place >= 0 and _reach_ends_so_far[place] > low:
		var index: int = _order[place]
		place -= 1
		if _route_ids[index] != route_id or (best != NONE and index > best):
			continue
		if _gaps[index] != 0:
			if _holds_point(index, tick, s, lateral):
				best = index
		elif _overlaps_resting(index, tick, s, lateral, height, half_length, half_width,
				body_height):
			best = index
	return best


## True if the point lies inside the open footprint that the proxy has at the start of `tick`.
func _holds_point(index: int, tick: int, s: float, lateral: float) -> bool:
	var shift: float = shift_at(index, tick)
	var base: int = index * BOUND_COUNT
	var axis: int = index * _AXIS_COUNT
	var moved: float = _deltas[axis] * shift
	if s <= _boxes[base + S_MIN] + moved or s >= _boxes[base + S_MAX] + moved:
		return false
	moved = _deltas[axis + 1] * shift
	return (lateral > _boxes[base + LATERAL_MIN] + moved
			and lateral < _boxes[base + LATERAL_MAX] + moved)


## True if the resting volume overlaps the box that the proxy has at the start of `tick`.
func _overlaps_resting(index: int, tick: int, s: float, lateral: float, height: float,
		half_length: float, half_width: float, body_height: float) -> bool:
	var shift: float = shift_at(index, tick)
	var base: int = index * BOUND_COUNT
	var axis: int = index * _AXIS_COUNT
	var moved: float = _deltas[axis] * shift
	if (s + half_length <= _boxes[base + S_MIN] + moved
			or s - half_length >= _boxes[base + S_MAX] + moved):
		return false
	moved = _deltas[axis + 1] * shift
	if (lateral + half_width <= _boxes[base + LATERAL_MIN] + moved
			or lateral - half_width >= _boxes[base + LATERAL_MAX] + moved):
		return false
	moved = _deltas[axis + 2] * shift
	return (height + body_height > _boxes[base + HEIGHT_MIN] + moved
			and height < _boxes[base + HEIGHT_MAX] + moved)
