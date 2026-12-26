class_name HudOffscreenMarkers
extends Control
## The offscreen indicators of the rivals (MASTER section 6: "unobtrusive offscreen indicators";
## 08 section 3: "On-screen indicator arrows for offscreen racers as needed ... compact, visible
## and not obstructive"; task 02-flow-hud-feedback). The race screen computes where each rival's
## indicator stands (`OffscreenIndicators.locate`) from the camera and the rival states; this
## layer only shows them: one small arrow per rival outside the view, on the edge of the picture
## inside the margin of the theme, and none for a rival in the view.
##
## The markers (`MARKER_COUNT`, one per rival of a race of four) are made once; marker `i` shows
## the `i`-th rival of the list that the race screen hands over. A marker is moved only when its
## place changed by a pixel or more, and its colour and name are set only when its rival changed.
## A marker keeps out of the corner panels (`set_keep_out`): it is moved along its edge until it
## stands beside them, towards the middle of that edge. Markers on the same edge are spread along
## it (`spread`) so that no two arrows and names lie on each other: rivals behind the camera all
## point down to nearly the same place of the bottom edge.

const MARKER_COUNT: int = 3
## The edges of the picture, as `edge_of` names them.
enum Edge { LEFT, RIGHT, TOP, BOTTOM }

var _markers: Array[HudOffscreenMarker] = []
var _slots: PackedInt32Array = PackedInt32Array()
var _roster: HudRoster = null
var _log: HudAssignmentLog = HudAssignmentLog.new()
var _keep_out: Array[Rect2] = []
## Measures of the theme, read once (KI-071: `keep_clear` runs twice per shown marker and frame):
## half the side of a marker, and the small space of the theme.
var _half_side: float = 0.0
var _space: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_half_side = 0.5 * float(UiTheme.measure(&"marker_size"))
	_space = float(UiTheme.measure(&"space_s"))
	for index: int in MARKER_COUNT:
		var marker: HudOffscreenMarker = HudOffscreenMarker.new()
		marker.name = "Marker%d" % index
		_markers.append(marker)
		_slots.append(-1)
		add_child(marker)


func bind(log: HudAssignmentLog) -> void:
	_log = log


## The athletes: a new roster sets the colour and the name of every marker again.
func set_roster(roster: HudRoster) -> void:
	_roster = roster
	for index: int in MARKER_COUNT:
		_slots[index] = -1


## The rects (in the coordinates of this layer) that the markers keep out of: the corner panels.
func set_keep_out(rects: Array[Rect2]) -> void:
	_keep_out = rects


## Shows the indicators: `placements[i]` of the rival in slot `slots[i]`, for the first
## `MARKER_COUNT` rivals; a placement that is not shown, and every marker beyond the list, hides.
func show_placements(slots: PackedInt32Array,
		placements: Array[OffscreenIndicators.Placement]) -> void:
	var shown: Array[int] = []
	var centres: Array[Vector2] = []
	for index: int in MARKER_COUNT:
		var marker: HudOffscreenMarker = _markers[index]
		var placement: OffscreenIndicators.Placement = (placements[index]
				if index < slots.size() and index < placements.size() else null)
		if placement == null or not placement.shown:
			if marker.hide_marker():
				_log.count(&"marker_visible")
			continue
		if slots[index] != _slots[index] and _roster != null:
			_slots[index] = slots[index]
			marker.set_athlete(_roster.color_of(slots[index]), _roster.name_of(slots[index]))
			_log.count(&"marker_athlete")
		shown.append(index)
		centres.append(keep_clear(placement.position * size))
	var spread_centres: Array[Vector2] = spread(shown, centres)
	for at: int in shown.size():
		var index: int = shown[at]
		if _markers[index].show_at(keep_clear(spread_centres[at]), placements[index].direction):
			_log.count(&"marker_place")


## Hides every marker (a race without rivals, or the end of a race).
func clear() -> void:
	for marker: HudOffscreenMarker in _markers:
		if marker.hide_marker():
			_log.count(&"marker_visible")


func get_marker(index: int) -> HudOffscreenMarker:
	return _markers[index]


## The markers shown now.
func get_shown_markers() -> Array[HudOffscreenMarker]:
	var shown: Array[HudOffscreenMarker] = []
	for marker: HudOffscreenMarker in _markers:
		if marker.visible:
			shown.append(marker)
	return shown


## A place of a marker (pixels) moved out of the keep-out rects: along the top and the bottom edge
## across, along the side edges up or down, to the side of the rect that faces the middle.
func keep_clear(center: Vector2) -> Vector2:
	var placed: Vector2 = center
	var gap: float = _half_side + _space
	var middle: Vector2 = 0.5 * size
	var on_side: bool = (absf(placed.x - middle.x) * size.y
			> absf(placed.y - middle.y) * size.x)
	for rect: Rect2 in _keep_out:
		var grown: Rect2 = rect.grow(gap)
		if not grown.has_point(placed):
			continue
		if on_side:
			placed.y = grown.end.y if rect.get_center().y < middle.y else grown.position.y
		else:
			placed.x = grown.end.x if rect.get_center().x < middle.x else grown.position.x
	return placed


## The edge of the picture that a place (pixels) stands on: the side edges where the place lies
## further across than up or down, in shares of the size (the test of `keep_clear`).
func edge_of(center: Vector2) -> Edge:
	var middle: Vector2 = 0.5 * size
	if absf(center.x - middle.x) * size.y > absf(center.y - middle.y) * size.x:
		return Edge.LEFT if center.x < middle.x else Edge.RIGHT
	return Edge.TOP if center.y < middle.y else Edge.BOTTOM


## The places `centres` (pixels) of the markers `indices` moved apart along their edges: markers
## on the same edge are put in order along it and pushed apart until the pictures of two
## neighbours (arrow and name: their width along the top and the bottom edge, their height along
## the side edges) keep the small space of the theme between them; then each group moves back as
## a whole so that its middle stays where it was, and inside the layer. One marker on an edge,
## or markers already apart, keep their places.
func spread(indices: Array[int], centres: Array[Vector2]) -> Array[Vector2]:
	var placed: Array[Vector2] = centres.duplicate()
	var gap: float = _space
	for edge: int in Edge.values():
		var members: Array[int] = []
		for at: int in placed.size():
			if edge_of(placed[at]) == edge:
				members.append(at)
		if members.size() < 2:
			continue
		var across: bool = edge == Edge.TOP or edge == Edge.BOTTOM
		var axis: int = Vector2.AXIS_X if across else Vector2.AXIS_Y
		members.sort_custom(func(first: int, second: int) -> bool:
			return (placed[first][axis] < placed[second][axis]
					or (placed[first][axis] == placed[second][axis] and first < second)))
		var before: float = 0.0
		for at: int in members:
			before += placed[at][axis]
		var after: float = placed[members[0]][axis]
		for order: int in range(1, members.size()):
			var previous: int = members[order - 1]
			var current: int = members[order]
			var least: float = (placed[previous][axis] + gap + 0.5
					* (extent_of(indices[previous], axis) + extent_of(indices[current], axis)))
			if placed[current][axis] < least:
				var moved: Vector2 = placed[current]
				moved[axis] = least
				placed[current] = moved
			after += placed[current][axis]
		var shift: float = (before - after) / float(members.size())
		var low: float = (placed[members[0]][axis] + shift
				- 0.5 * extent_of(indices[members[0]], axis))
		var high: float = (placed[members[-1]][axis] + shift
				+ 0.5 * extent_of(indices[members[-1]], axis))
		if low < 0.0:
			shift -= low
		elif high > size[axis]:
			shift -= high - size[axis]
		for at: int in members:
			var shifted: Vector2 = placed[at]
			shifted[axis] += shift
			placed[at] = shifted
	return placed


## The extent of marker `index` along `axis` (pixels): its arrow, or its name where that is wider
## (along x) or taller (along y).
func extent_of(index: int, axis: int) -> float:
	var marker: HudOffscreenMarker = _markers[index]
	return maxf(marker.size[axis], marker.get_name_label().size[axis])
