class_name HudProgressBar
extends Control
## The slim progress graphic of the top-right panel (08 section 5: "slim route/checkpoint
## progress ... Keep this region narrow; avoid a huge minimap"; MASTER 1B: "checkpoint
## progress"). A slanted track along the one route of the course, a mark at each checkpoint
## gate, the finish at the right end, and the covered share filled up to the local racer, whose
## marker has its athlete colour. Drawn from the real course and the real stage progress; it
## draws a new picture only when that progress changed.

## Height of the track, and of the gate marks, as shares of the height of the control.
const TRACK_SHARE: float = 0.42
const MARK_SHARE: float = 0.9
const MARK_WIDTH: float = 3.0
const MARKER_RADIUS_SHARE: float = 0.3

var _progress: float = 0.0
var _gates: PackedFloat64Array = PackedFloat64Array()
var _marker_color: Color
var _draws: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(float(UiTheme.measure(&"race_panel_width")),
			float(UiTheme.measure(&"progress_height")))
	_marker_color = UiTheme.color(&"white")


## The share of the course of each gate (checkpoints, then the finish) and the colour of the
## local racer.
func set_course(gates: PackedFloat64Array, marker_color: Color) -> void:
	_gates = gates.duplicate()
	_marker_color = marker_color
	queue_redraw()


func set_progress(progress: float) -> void:
	_progress = clampf(progress, 0.0, 1.0)
	queue_redraw()


func get_progress() -> float:
	return _progress


func get_gates() -> PackedFloat64Array:
	return _gates.duplicate()


## How many times the graphic was drawn.
func get_draw_count() -> int:
	return _draws


func _draw() -> void:
	_draws += 1
	var track_height: float = roundf(size.y * TRACK_SHARE)
	var track: Rect2 = Rect2(0.0, 0.5 * (size.y - track_height), size.x, track_height)
	draw_style_box(UiTheme.style(&"track"), track)
	if _progress > 0.0:
		var filled: Rect2 = Rect2(track.position, Vector2(track.size.x * _progress, track_height))
		draw_style_box(UiTheme.style(&"track_fill"), filled)
	var mark_height: float = size.y * MARK_SHARE
	var top: float = 0.5 * (size.y - mark_height)
	for index: int in _gates.size():
		var x: float = clampf(track.size.x * float(_gates[index]), MARK_WIDTH,
				track.size.x - MARK_WIDTH)
		var finish: bool = index == _gates.size() - 1
		var mark_color: Color = UiTheme.color(&"yellow" if finish else &"white")
		draw_line(Vector2(x, top), Vector2(x, top + mark_height), mark_color, MARK_WIDTH)
	var radius: float = size.y * MARKER_RADIUS_SHARE
	var center: Vector2 = Vector2(clampf(track.size.x * _progress, radius, track.size.x - radius),
			0.5 * size.y)
	draw_circle(center, radius + 2.0, UiTheme.color(&"ink"))
	draw_circle(center, radius, _marker_color)
