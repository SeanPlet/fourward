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
## stands beside them, towards the middle of that edge.

const MARKER_COUNT: int = 3

var _markers: Array[HudOffscreenMarker] = []
var _slots: PackedInt32Array = PackedInt32Array()
var _roster: HudRoster = null
var _log: HudAssignmentLog = HudAssignmentLog.new()
var _keep_out: Array[Rect2] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
		if marker.show_at(keep_clear(placement.position * size), placement.direction):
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
	var half: float = 0.5 * float(UiTheme.measure(&"marker_size"))
	var gap: float = half + float(UiTheme.measure(&"space_s"))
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
