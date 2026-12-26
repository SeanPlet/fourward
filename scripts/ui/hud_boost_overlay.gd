class_name HudBoostOverlay
extends Control
## The screen-space feedback of a boost and of an Overdrive (01 "HUD and audiovisual feedback";
## MASTER section 14: "Reduced flashes, effects, speed lines, camera shake"; task
## 02-flow-hud-feedback, TD-053): speed lines in the outer band of the picture while a boost
## (cyan) or an Overdrive (gold) of the local racer runs, and a brief gold edge flash when its
## Overdrive starts. It lies under the panels of the HUD.
##
## A line runs outwards along a fixed direction `a` of its own, between the shares
## `speed_line_inner` and `speed_line_outer`: the point of share `r` lies at the centre plus
## (cos a × width, sin a × height) × r / 2, so r = 1 is the inscribed ellipse of the picture.
## From r = 0.8 on every point lies outside the centre corridor (x 0.25 to 0.75, y 0.20 to
## 0.80), so `HudConfig.problems` refuses an inner share below that. The number of lines
## is fixed by `speed_line_count` (at most `HudConfig.SPEED_LINES_MAX`): nothing is spawned, a
## line only moves. Where a line stands is a function of the frame time since the race began, so
## the picture does not depend on how the time is cut into frames. With the reduced flag (reduced
## effects or reduced motion) neither the lines nor the flash are drawn.

## The seed of the directions and the phases of the lines: the same picture in every race.
const LINE_SEED: int = 20261226

var _config: HudConfig = null
var _angles: PackedFloat64Array = PackedFloat64Array()
var _phases: PackedFloat64Array = PackedFloat64Array()
var _local_slot: int = 0
var _kind: BoostState.Kind = BoostState.Kind.NONE
var _seconds: float = 0.0
var _flash_left: float = 0.0
var _reduced: bool = false
var _drawn_lines: int = 0
var _flash: Panel = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash = Panel.new()
	_flash.name = "Flash"
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.add_theme_stylebox_override(&"panel", UiTheme.style(&"overdrive_flash"))
	_flash.visible = false
	add_child(_flash)


## The tunables of the lines and of the flash (`HudConfig`); called before the first race.
func configure(config: HudConfig) -> void:
	_config = config
	_angles = PackedFloat64Array()
	_phases = PackedFloat64Array()
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = LINE_SEED
	var count: int = clampi(config.speed_line_count, 0, HudConfig.SPEED_LINES_MAX)
	for index: int in count:
		_angles.append(TAU * (float(index) + generator.randf_range(0.15, 0.85)) / float(count))
		_phases.append(generator.randf())
	queue_redraw()


## A new race of the local racer in `local_slot`: no line and no flash until its state shows one.
func begin_race(local_slot: int) -> void:
	_local_slot = local_slot
	_kind = BoostState.Kind.NONE
	_seconds = 0.0
	_set_flash(0.0)
	queue_redraw()


## A confirmed event of the race: the start of an Overdrive of the local racer starts the flash.
func observe_event(event: RaceEvent) -> void:
	if (event.type == RaceEvents.OVERDRIVE_STARTED and event.actor_slot == _local_slot
			and _config != null and not _reduced):
		_set_flash(_config.flash_seconds)


## A copy of the race state: the boost of the local racer decides the lines.
func show_state(state: RaceState) -> void:
	var racer: RacerState = state.racer_of_slot(_local_slot)
	var kind: BoostState.Kind = racer.flow.boost.kind if racer != null else BoostState.Kind.NONE
	if kind != _kind:
		_kind = kind
		queue_redraw()


## One frame of `frame_seconds`: the lines move on and the flash runs down.
func advance(frame_seconds: float) -> void:
	if not is_finite(frame_seconds) or frame_seconds <= 0.0:
		return
	_seconds += frame_seconds
	if _flash_left > 0.0:
		_set_flash(maxf(0.0, _flash_left - frame_seconds))
	if is_running():
		queue_redraw()


## True: no lines and no flash (reduced effects or reduced motion).
func set_reduced(reduced: bool) -> void:
	if reduced == _reduced:
		return
	_reduced = reduced
	if reduced:
		_set_flash(0.0)
	queue_redraw()


func is_reduced() -> bool:
	return _reduced


## True while lines are drawn: a boost or an Overdrive runs and the flag is off.
func is_running() -> bool:
	return (not _reduced and _kind != BoostState.Kind.NONE and _config != null
			and not _angles.is_empty())


## The lines that the next draw shows, as pairs of points in pixels (inner end, outer end).
func line_segments() -> PackedVector2Array:
	var segments: PackedVector2Array = PackedVector2Array()
	if not is_running():
		return segments
	var span: float = _config.speed_line_outer - _config.speed_line_inner
	var period: float = maxf(_config.speed_line_seconds, 0.001)
	for index: int in _angles.size():
		var travel: float = fposmod(_phases[index] + _seconds / period, 1.0)
		var head: float = _config.speed_line_inner + span * travel
		var tail: float = maxf(_config.speed_line_inner, head - span * _config.speed_line_length)
		var along: Vector2 = Vector2(cos(_angles[index]), sin(_angles[index])) * 0.5 * size
		segments.append(0.5 * size + along * tail)
		segments.append(0.5 * size + along * head)
	return segments


## The number of lines of the last draw.
func get_drawn_line_count() -> int:
	return _drawn_lines


## The flash panel; shown while a flash runs.
func get_flash() -> Panel:
	return _flash


func get_flash_left() -> float:
	return _flash_left


func _draw() -> void:
	var segments: PackedVector2Array = line_segments()
	_drawn_lines = segments.size() >> 1
	if _drawn_lines == 0:
		return
	var overdrive: bool = _kind == BoostState.Kind.OVERDRIVE
	var tint: Color = UiTheme.color(&"yellow" if overdrive else &"cyan")
	tint.a = _config.overdrive_line_alpha if overdrive else _config.boost_line_alpha
	draw_multiline(segments, tint, float(UiTheme.measure(&"speed_line_width")), true)


func _set_flash(seconds: float) -> void:
	_flash_left = seconds
	var shown: bool = seconds > 0.0 and _config != null and _config.flash_seconds > 0.0
	if shown:
		_flash.modulate.a = _config.flash_alpha * seconds / _config.flash_seconds
	if _flash.visible != shown:
		_flash.visible = shown
