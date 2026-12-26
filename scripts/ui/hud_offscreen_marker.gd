class_name HudOffscreenMarker
extends Control
## One offscreen indicator of `HudOffscreenMarkers`: a small arrow in the colour of the athlete,
## outlined in ink, that points from the centre of the picture towards the rival, and the name of
## the athlete on the side of the arrow that faces the centre. The athlete colour stays the
## identity of the rival (01: "Local character colour remains identity"); the name says the same
## without the colour. The arrow is drawn again only when its direction or its colour changed.

## How far apart two directions must be for the arrow to be drawn again (radians).
const TURN_EPSILON: float = 0.01

var _direction: Vector2 = Vector2.DOWN
var _fill: Color
var _outline: Color
var _label: Label = null
var _side: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_side = float(UiTheme.measure(&"marker_size"))
	size = Vector2(_side, _side)
	_outline = UiTheme.color(&"ink")
	_label = Label.new()
	_label.name = "Name"
	UiTheme.prepare_label(_label, UiTheme.TYPE_MARKER)
	add_child(_label)


## The athlete whom the marker shows: its colour and its name.
func set_athlete(fill: Color, athlete_name: String) -> void:
	_fill = fill
	_label.text = athlete_name
	_label.reset_size()
	_place_label()
	queue_redraw()


## Shows the marker with the centre of its arrow at `center` (pixels of the layer), pointing
## along `direction`. Returns true if something was assigned: the place, the direction or the
## visibility.
func show_at(center: Vector2, direction: Vector2) -> bool:
	var changed: bool = false
	var wanted: Vector2 = (center - 0.5 * size).round()
	if not visible:
		visible = true
		changed = true
	if not position.is_equal_approx(wanted):
		position = wanted
		changed = true
	var turned: Vector2 = Vector2.DOWN
	if direction.length_squared() > 0.0:
		turned = direction.normalized()
	if absf(turned.angle_to(_direction)) > TURN_EPSILON:
		_direction = turned
		_place_label()
		queue_redraw()
		changed = true
	return changed


## Hides the marker. Returns true if it was shown.
func hide_marker() -> bool:
	if not visible:
		return false
	visible = false
	return true


func get_direction() -> Vector2:
	return _direction


func get_fill() -> Color:
	return _fill


func get_name_label() -> Label:
	return _label


## The centre of the arrow in the coordinates of the parent layer.
func get_center() -> Vector2:
	return position + 0.5 * size


## The three corners of the arrow in the coordinates of the marker.
func arrow_points() -> PackedVector2Array:
	var center: Vector2 = 0.5 * size
	var reach: float = 0.5 * _side
	var across: Vector2 = Vector2(-_direction.y, _direction.x)
	return PackedVector2Array([
		center + _direction * reach,
		center - _direction * (0.55 * reach) + across * (0.75 * reach),
		center - _direction * (0.55 * reach) - across * (0.75 * reach),
	])


func _draw() -> void:
	var points: PackedVector2Array = arrow_points()
	draw_colored_polygon(points, _fill)
	var outline: PackedVector2Array = points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, _outline, 2.0, true)


## The name stands beyond the base of the arrow, towards the centre of the picture.
func _place_label() -> void:
	var extent: Vector2 = _label.size
	var reach: float = (0.5 * _side + float(UiTheme.measure(&"space_s"))
			+ 0.5 * (absf(_direction.x) * extent.x + absf(_direction.y) * extent.y))
	_label.position = (0.5 * size - _direction * reach - 0.5 * extent).round()
