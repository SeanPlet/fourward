class_name SimulationDriver
extends Node
## Implemented by task `01-playable-race-loop`. Owns the tick accumulator (TD-002). The frame
## time enters the game here and nowhere else.
##
## `advance` adds the time of one rendered frame to the accumulator and steps every whole tick
## that is due, at most `SimulationConfig.max_ticks_per_frame` of them: after a stall the rest
## is dropped and the race runs late instead of freezing a frame. For every tick the driver
## asks the input provider for the `InputFrame`s, steps the race, keeps the states of the last
## two ticks, publishes the events of the tick and emits `tick_completed`.

signal tick_completed(tick: int)

## What the division of the accumulator by the tick length may miss, in ticks: a frame time
## that is a whole number of ticks stays one after it was added up in binary fractions.
const TICK_EPSILON: float = 0.000000001

## True: `_process` advances the driver with the frame time of the engine. False: the owner
## calls `advance` itself (tests and capture fixtures, with frame times of their own).
var auto_advance: bool = true

var _simulation: RaceSimulation = null
var _tick_seconds: float = 0.0
var _max_ticks_per_frame: int = 1
var _input_provider: Callable = Callable()
var _event_bus: RaceEventBus = null
var _previous: RaceState = RaceState.new()
var _current: RaceState = RaceState.new()
var _inputs: Array[InputFrame] = []
var _tick_events: Array[RaceEvent] = []
var _accumulator: float = 0.0
var _frames: int = 0
var _ticks: int = 0
var _last_frame_ticks: int = 0
var _max_frame_ticks: int = 0
var _dropped_ticks: int = 0


func _process(delta: float) -> void:
	if auto_advance:
		advance(delta)


## Takes a race that is set up and starts with it: both kept states are its present state and
## every counter is zero. `input_provider` is called before each step as
## `provider(tick: int, inputs: Array[InputFrame])` and puts the frame of each racer at the
## place of its slot. The events of each tick are published on `event_bus` if one is given.
func start(simulation: RaceSimulation, config: SimulationConfig, input_provider: Callable,
		event_bus: RaceEventBus = null) -> void:
	_simulation = simulation
	_tick_seconds = config.tick_seconds()
	_max_ticks_per_frame = maxi(1, config.max_ticks_per_frame)
	_input_provider = input_provider
	_event_bus = event_bus
	_simulation.copy_state_to(_previous)
	_simulation.copy_state_to(_current)
	_inputs.clear()
	_tick_events = []
	_accumulator = 0.0
	_frames = 0
	_ticks = 0
	_last_frame_ticks = 0
	_max_frame_ticks = 0
	_dropped_ticks = 0


## Lets go of the race. The two kept states stay readable.
func stop() -> void:
	_simulation = null
	_input_provider = Callable()
	_event_bus = null
	_accumulator = 0.0


## True while the driver has a race that has not ended.
func is_running() -> bool:
	return _simulation != null and _current.phase != RaceState.Phase.ENDED


## One rendered frame of `delta_seconds`. Returns the number of ticks that it stepped.
func advance(delta_seconds: float) -> int:
	_last_frame_ticks = 0
	if not is_running():
		return 0
	_frames += 1
	if is_finite(delta_seconds) and delta_seconds > 0.0:
		_accumulator += delta_seconds
	var due: int = floori(_accumulator / _tick_seconds + TICK_EPSILON)
	var wanted: int = mini(due, _max_ticks_per_frame)
	_dropped_ticks += due - wanted
	_accumulator = maxf(0.0, _accumulator - float(due) * _tick_seconds)
	while _last_frame_ticks < wanted and is_running():
		_step_one_tick()
	_max_frame_ticks = maxi(_max_frame_ticks, _last_frame_ticks)
	return _last_frame_ticks


## State of the tick before the last one, and of the last one. Racers and camera are drawn
## between the two.
func get_previous_state() -> RaceState:
	return _previous


func get_current_state() -> RaceState:
	return _current


## 0.0 to 1.0: position of the frame being drawn between the two states.
func get_interpolation_fraction() -> float:
	if not is_running() or _tick_seconds <= 0.0:
		return 1.0
	return clampf(_accumulator / _tick_seconds, 0.0, 1.0)


## The race that the driver steps, or null.
func get_simulation() -> RaceSimulation:
	return _simulation


## The events of the tick that was stepped last.
func get_tick_events() -> Array[RaceEvent]:
	return _tick_events


## The input frames that the provider gave for the tick that was stepped last, by slot. The
## list is used again for the next tick: read it before that tick is stepped.
func get_tick_inputs() -> Array[InputFrame]:
	return _inputs


## Frames advanced and ticks stepped since `start`.
func get_frame_count() -> int:
	return _frames


func get_tick_count() -> int:
	return _ticks


## Ticks stepped by the last frame, and the most that one frame stepped since `start`.
func get_last_frame_ticks() -> int:
	return _last_frame_ticks


func get_max_frame_ticks() -> int:
	return _max_frame_ticks


## Whole ticks that were due and not stepped because a frame was longer than the cap allows.
func get_dropped_ticks() -> int:
	return _dropped_ticks


func _step_one_tick() -> void:
	var tick: int = _simulation.get_tick()
	_inputs.clear()
	if _input_provider.is_valid():
		_input_provider.call(tick, _inputs)
	_tick_events = _simulation.step(_inputs)
	var oldest: RaceState = _previous
	_previous = _current
	_current = oldest
	_simulation.copy_state_to(_current)
	_ticks += 1
	_last_frame_ticks += 1
	if _event_bus != null:
		_event_bus.publish_all(_tick_events)
	tick_completed.emit(tick)
