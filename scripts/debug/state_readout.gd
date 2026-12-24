class_name StateReadout
extends CanvasLayer
## The read-only state read-out of the debug module (docs/TECHNICAL_PLAN.md TD-014;
## docs/plans/PHASE_01.md section 4.4, "Debug tools"; task `01-input-latency-tick-rate` item 6).
## For the race on the screen it shows:
## - the tick settings of the race: the rate, the cap of ticks per frame, the replay window;
## - every duration tunable of the movement in seconds, as the data holds it, and in the
##   effective ticks of the active rate (`MovementParams`, what the race runs with), with the
##   time that those ticks last;
## - frame statistics of the last `WINDOW_FRAMES` frames (frame time, FPS) and the tick counters
##   of the simulation driver (ticks of the last frame, most ticks in one frame, dropped ticks).
## It reads accessors and copies and writes nothing of a race (layer rules R6 and R9). The
## debug module is loaded in a debug build alone, and so is this read-out.

const LAYER: int = 90
const WINDOW_FRAMES: int = 240
## The text is written again after this many frames while it is shown.
const REFRESH_FRAMES: int = 10
## The duration tunables: the name in `MovementConfig` (seconds) and in `MovementParams` (ticks).
const DURATIONS: Dictionary[String, String] = {
	"lane_change_seconds": "lane_change_ticks",
	"slide_seconds": "slide_ticks",
	"jump_buffer_seconds": "jump_buffer_ticks",
	"slide_buffer_seconds": "slide_buffer_ticks",
	"coyote_seconds": "coyote_ticks",
	"jump_air_seconds": "jump_air_ticks",
	"minor_recovery_seconds": "minor_recovery_ticks",
	"major_recovery_seconds": "major_recovery_ticks",
	"fall_recovery_seconds": "fall_recovery_ticks",
	"recovery_protection_seconds": "protection_ticks",
}
const PANEL_MARGIN: float = 24.0
const PANEL_WIDTH: float = 620.0

var _context: AppContext = null
var _screen: RaceScreen = null
var _panel: PanelContainer = null
var _label: Label = null
var _frame_usec: PackedInt64Array = PackedInt64Array()
var _last_usec: int = 0
var _frames_since_text: int = 0


func _init() -> void:
	layer = LAYER
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.position = Vector2(PANEL_MARGIN, PANEL_MARGIN)
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	add_child(_panel)
	_label = Label.new()
	_label.name = "Text"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_label)


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	if _last_usec > 0:
		_frame_usec.append(now - _last_usec)
		if _frame_usec.size() > WINDOW_FRAMES:
			_frame_usec.remove_at(0)
	_last_usec = now
	if not visible:
		return
	_frames_since_text += 1
	if _frames_since_text >= REFRESH_FRAMES:
		refresh()


## The context of the shell: the tunables as the data holds them.
func attach(context: AppContext) -> void:
	_context = context


## The race screen whose race is read; null for a screen without a race.
func watch(screen: RaceScreen) -> void:
	_screen = screen
	refresh()


## Writes the text again from what the race and the frames show now.
func refresh() -> void:
	_frames_since_text = 0
	_label.text = compose_text()


func get_text() -> String:
	return _label.text


## The whole text of the read-out.
func compose_text() -> String:
	var lines: PackedStringArray = PackedStringArray(["STATE READ-OUT (debug build, read-only)"])
	var simulation: RaceSimulation = _screen.get_simulation() if _screen != null else null
	var params: MovementParams = simulation.get_params() if simulation != null else null
	if params == null or _context == null or _context.movement_config == null:
		lines.append("no race on the screen")
		return "\n".join(lines)
	var config: SimulationConfig = _screen.get_setup().config
	lines.append("tick rate %d per second (%.3f ms), at most %d ticks per frame" % [
			config.ticks_per_second, config.tick_seconds() * 1000.0, config.max_ticks_per_frame])
	lines.append("replay window %d ticks (%.3f s)" % [config.max_replay_ticks,
			config.ticks_to_seconds(config.max_replay_ticks)])
	lines.append("%-30s %8s %6s %8s" % ["tunable", "seconds", "ticks", "= s"])
	for row: Dictionary in duration_rows(_context.movement_config, params):
		lines.append("%-30s %8.3f %6d %8.3f" % [row["name"], row["seconds"], row["ticks"],
				row["effective_seconds"]])
	lines.append(frame_line(_frame_usec))
	var driver: SimulationDriver = _screen.get_driver()
	lines.append("ticks: last frame %d, most in one frame %d, dropped %d; %d frames and %d ticks"
			% [driver.get_last_frame_ticks(), driver.get_max_frame_ticks(),
			driver.get_dropped_ticks(), driver.get_frame_count(), driver.get_tick_count()]
			+ " since the start of the race")
	return "\n".join(lines)


## Every duration tunable: its name, its seconds in the data, its effective ticks at the rate of
## `params` and the seconds that those ticks last.
static func duration_rows(movement: MovementConfig, params: MovementParams) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for seconds_name: String in DURATIONS:
		var seconds: float = movement.get(seconds_name)
		var ticks: int = params.get(DURATIONS[seconds_name])
		rows.append({
			"name": seconds_name, "seconds": seconds, "ticks": ticks,
			"effective_seconds": float(ticks) * params.tick_seconds,
		})
	return rows


## Frame time and FPS of the frames in the window: mean, p99 (nearest rank) and max.
static func frame_line(frame_usec: PackedInt64Array) -> String:
	if frame_usec.is_empty():
		return "frames: none measured yet"
	var sorted: PackedInt64Array = frame_usec.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	var count: int = sorted.size()
	var mean_ms: float = float(total) / float(count) / 1000.0
	@warning_ignore("integer_division")
	var rank: int = (990 * count + 999) / 1000
	var p99_ms: float = float(sorted[clampi(rank, 1, count) - 1]) / 1000.0
	var max_ms: float = float(sorted[count - 1]) / 1000.0
	return "frames (last %d): %.1f FPS, mean %.2f ms, p99 %.2f ms, max %.2f ms" % [count,
			1000.0 / mean_ms if mean_ms > 0.0 else 0.0, mean_ms, p99_ms, max_ms]
