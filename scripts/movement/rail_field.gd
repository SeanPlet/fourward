class_name RailField
extends RefCounted
## The rails and the rail transfers of a course as the movement needs them (docs/TECHNICAL_PLAN.md
## TD-058): converted once at set-up from `GrindRail` and `RailTransfer`, like `HazardField` from
## the proxies. The integrator asks it in every tick whether a racer snaps on to a rail and, for a
## racer on a rail, for the line, the height, the speed cap, the end and the transfers of that
## rail; nothing writes to it afterwards. A rail and a transfer are named by their place in the
## lists that the field was given (an index); `NONE` names none.

const NONE: int = -1

var _ids: PackedInt64Array = PackedInt64Array()
var _routes: PackedInt32Array = PackedInt32Array()
var _lanes: PackedInt32Array = PackedInt32Array()
## The lateral line of each rail: the centre of its lane on its route.
var _laterals: PackedFloat64Array = PackedFloat64Array()
var _starts: PackedFloat64Array = PackedFloat64Array()
var _ends: PackedFloat64Array = PackedFloat64Array()
var _entries: PackedFloat64Array = PackedFloat64Array()
var _s_tolerances: PackedFloat64Array = PackedFloat64Array()
var _lateral_tolerances: PackedFloat64Array = PackedFloat64Array()
var _height_tolerances: PackedFloat64Array = PackedFloat64Array()
var _min_speeds: PackedFloat64Array = PackedFloat64Array()
var _caps: PackedFloat64Array = PackedFloat64Array()
var _height_s: Array[PackedFloat64Array] = []
var _height_m: Array[PackedFloat64Array] = []
var _index_by_id: Dictionary[int, int] = {}
## Per route: the indices of its rails.
var _of_route: Array[PackedInt32Array] = []
var _transfer_ids: PackedInt64Array = PackedInt64Array()
## The rails that a transfer joins (indices), the stretch of its window on the rail that the
## racer leaves, and its direction: 1 to the right, -1 to the left.
var _transfer_from: PackedInt32Array = PackedInt32Array()
var _transfer_to: PackedInt32Array = PackedInt32Array()
var _transfer_opens: PackedFloat64Array = PackedFloat64Array()
var _transfer_closes: PackedFloat64Array = PackedFloat64Array()
var _transfer_directions: PackedInt32Array = PackedInt32Array()
var _transfer_index_by_id: Dictionary[int, int] = {}
## Per rail: the indices of the transfers that leave it.
var _leaving: Array[PackedInt32Array] = []


## `lane_counts[r]` is the number of lanes of route r. The rails and transfers are the ones that
## the checks of the course accepted; an empty entry, and a transfer that names a rail that the
## field does not have, is left out.
func _init(rails: Array[GrindRail], transfers: Array[RailTransfer],
		lane_counts: PackedInt32Array, lane_width: float) -> void:
	for _route: int in lane_counts.size():
		_of_route.append(PackedInt32Array())
	for rail: GrindRail in rails:
		if rail == null:
			continue
		var index: int = _ids.size()
		var lanes: int = (lane_counts[rail.route_id]
				if rail.route_id >= 0 and rail.route_id < lane_counts.size() else 0)
		_index_by_id[rail.id] = index
		_ids.append(rail.id)
		_routes.append(rail.route_id)
		_lanes.append(rail.lane)
		_laterals.append((float(rail.lane) - 0.5 * float(lanes - 1)) * lane_width)
		_starts.append(rail.start_s)
		_ends.append(rail.end_s)
		_entries.append(rail.entry_s)
		_s_tolerances.append(rail.entry_s_tolerance_m)
		_lateral_tolerances.append(rail.entry_lateral_tolerance_m)
		_height_tolerances.append(rail.entry_height_tolerance_m)
		_min_speeds.append(rail.min_entry_speed_mps)
		_caps.append(rail.speed_cap_mps)
		_height_s.append(rail.height_s.duplicate())
		_height_m.append(rail.height_m.duplicate())
		_leaving.append(PackedInt32Array())
		if rail.route_id >= 0 and rail.route_id < _of_route.size():
			_of_route[rail.route_id].append(index)
	for transfer: RailTransfer in transfers:
		if transfer == null:
			continue
		var from: int = index_of(transfer.from_rail_id)
		var to: int = index_of(transfer.to_rail_id)
		if from == NONE or to == NONE:
			continue
		_transfer_index_by_id[transfer.id] = _transfer_ids.size()
		_leaving[from].append(_transfer_ids.size())
		_transfer_ids.append(transfer.id)
		_transfer_from.append(from)
		_transfer_to.append(to)
		_transfer_opens.append(transfer.at_s)
		_transfer_closes.append(transfer.at_s + transfer.window_length(_caps[from]))
		_transfer_directions.append(1 if _lanes[to] > _lanes[from] else -1)


func rail_count() -> int:
	return _ids.size()


func transfer_count() -> int:
	return _transfer_ids.size()


## The index of the rail with this id, or `NONE`.
func index_of(rail_id: int) -> int:
	return _index_by_id.get(rail_id, NONE)


func id_at(index: int) -> int:
	return _ids[index]


func route_at(index: int) -> int:
	return _routes[index]


func lane_at(index: int) -> int:
	return _lanes[index]


## Metres from the centreline of its route to the line of the rail.
func lateral_at(index: int) -> float:
	return _laterals[index]


func start_s_at(index: int) -> float:
	return _starts[index]


## The designated end of the rail.
func end_s_at(index: int) -> float:
	return _ends[index]


func speed_cap_at(index: int) -> float:
	return _caps[index]


## Metres of the rail above the route surface at `s`.
func height_at(index: int, s: float) -> float:
	return GrindRail.profile_at(_height_s[index], _height_m[index], s)


## The rail that a racer snaps on to after the move of a tick (01: "Snap only inside valid entry
## tolerance and with suitable velocity"), or `NONE`. The racer is on route `route_id` at `s`
## and `lateral` and moves to the lane `lane_to`; it came from `start_height` above the route
## surface to `height` in this tick, with `vertical_speed` and `forward_speed` after the move. It
## snaps on to the first rail of the route, in the order of the course, for which all of these
## hold, each boundary value included:
## - along the route it is at most the s tolerance from the centre of the entry volume;
## - it is at most the lateral tolerance beside the line of the rail, and moving to its lane;
## - it is not rising, it started the tick on or above the route surface, and the height of the
##   rail where it is lies between the height that it ended the tick at minus the height
##   tolerance and the height that it started the tick at plus the tolerance (a sweep: a fast
##   fall does not pass through the volume between two ticks);
## - its forward speed is at least the minimum entry speed.
func entry(route_id: int, s: float, lateral: float, lane_to: int, start_height: float,
		height: float, vertical_speed: float, forward_speed: float) -> int:
	if route_id < 0 or route_id >= _of_route.size():
		return NONE
	if vertical_speed > 0.0 or start_height < 0.0:
		return NONE
	for index: int in _of_route[route_id]:
		if (absf(s - _entries[index]) > _s_tolerances[index] or lane_to != _lanes[index]
				or absf(lateral - _laterals[index]) > _lateral_tolerances[index]
				or forward_speed < _min_speeds[index]):
			continue
		var rail_height: float = height_at(index, s)
		var tolerance: float = _height_tolerances[index]
		if start_height >= rail_height - tolerance and height <= rail_height + tolerance:
			return index
	return NONE


## The transfer that a lane press in `direction` (1 right, -1 left) starts for a racer that is on
## the rail at `index` at `s` at the start of the tick: the first transfer of that rail in that
## direction whose window holds `s` (from where it opens up to, not including, where it closes).
## `NONE` if there is none.
func transfer(index: int, s: float, direction: int) -> int:
	for candidate: int in _leaving[index]:
		if (_transfer_directions[candidate] == direction and s >= _transfer_opens[candidate]
				and s < _transfer_closes[candidate]):
			return candidate
	return NONE


## A transfer of the rail at `index` in `direction`, whatever its window: the one that a lane
## press outside every window missed. `NONE` if the rail has none in that direction.
func missed_transfer(index: int, direction: int) -> int:
	for candidate: int in _leaving[index]:
		if _transfer_directions[candidate] == direction:
			return candidate
	return NONE


## The index of the transfer with this id, or `NONE`.
func transfer_index_of(transfer_id: int) -> int:
	return _transfer_index_by_id.get(transfer_id, NONE)


func transfer_id_at(index: int) -> int:
	return _transfer_ids[index]


## The rail that the transfer leaves, and the rail that it leads to (indices).
func transfer_from_at(index: int) -> int:
	return _transfer_from[index]


func transfer_target_at(index: int) -> int:
	return _transfer_to[index]


## Where the window of the transfer opens, and where it closes, in metres along the route.
func transfer_opens_at(index: int) -> float:
	return _transfer_opens[index]


func transfer_closes_at(index: int) -> float:
	return _transfer_closes[index]


func transfer_direction_at(index: int) -> int:
	return _transfer_directions[index]
