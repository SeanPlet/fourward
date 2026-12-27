extends RefCounted
## Helper of the movement suites: one racer, its integrator and the tunables of the data files
## for one tick rate. Bound by path: `preload("res://tests/movement/movement_fixture.gd")`.
##
## The suites run at every rate of `RATES` and take every tick count from `ticks(seconds)`
## (docs/plans/PHASE_01.md section 3, item 2): no suite holds a tick count of its own. A wait
## that has no duration of the tunables behind it is `moment()`.
##
## Without proxies the racer moves freely (`MovementIntegrator.step`). After `set_proxies` it
## runs on a course (`step_on_course`): `report` then holds what the last step reported.

## The proposed rate and the recorded alternative (docs/TECHNICAL_PLAN.md TD-002 item 7).
const RATES: PackedInt32Array = [60, 120]
## A short time without a meaning of its own: a wait before a press, or the ticks that a test
## steps on after the thing it looks at. It is not a tunable of the game. It is shorter than
## every duration of the starting values, and a suite that needs that says so with a check.
const MOMENT_SECONDS: float = 0.05
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"

## One copy of each data file, made at its first use (`_master_of`).
static var _masters: Dictionary[String, Resource] = {}

var simulation: SimulationConfig = null
var config: MovementConfig = null
var params: MovementParams = null
var integrator: MovementIntegrator = null
var state: MotionState = null
var ground: GroundProfile = null
## The proxies of the course; null while the racer moves freely.
var hazards: HazardField = null
## The recovery anchors that the next steps pass on.
var anchors: Array[RecoveryAnchor] = []
## What the last step on a course reported.
var report: StepReport = StepReport.new()
## Number of ticks stepped so far. The next step is tick `tick`.
var tick: int = 0
## What the last step returned (bits of `MovementIntegrator`).
var events: int = 0
## The strongest speed multiplier that the next steps pass on.
var multiplier: float = 1.0
## The input frame of the next step, made once and filled for each tick (task
## 03-test-time-budget): `MovementIntegrator` reads only its pressed bits and keeps no frame.
var _input: InputFrame = InputFrame.new()


## The racer starts on the ground in the middle lane, already at the base speed.
func _init(ticks_per_second: int, ground_profile: GroundProfile = null,
		movement_config: MovementConfig = null) -> void:
	simulation = load_simulation_config()
	simulation.ticks_per_second = ticks_per_second
	config = movement_config if movement_config != null else load_movement_config()
	params = MovementParams.new(config, simulation)
	integrator = MovementIntegrator.new(params)
	ground = ground_profile if ground_profile != null else GroundProfile.new()
	state = MotionState.new()
	place(params.middle_lane(), true)


## A copy of the movement tunables of the data file that a test may change, made from one copy
## that this helper keeps: `load` parses the file again whenever nothing holds what it returned.
static func load_movement_config() -> MovementConfig:
	return _master_of(MOVEMENT_CONFIG_PATH).duplicate() as MovementConfig


## A copy of the tick settings of the data file that a test may change (as above).
static func load_simulation_config() -> SimulationConfig:
	return _master_of(SIMULATION_CONFIG_PATH).duplicate() as SimulationConfig


## The copy of the data file at `path` that the copies of this helper are made from; it is never
## handed out.
static func _master_of(path: String) -> Resource:
	if not _masters.has(path):
		_masters[path] = (load(path) as Resource).duplicate()
	return _masters[path]


## Puts the racer on the ground at the start of the route, in the centre of `lane`.
func place(lane: int, at_base_speed: bool) -> void:
	state.reset_to_lane(lane, params.lane_center(lane))
	if at_base_speed:
		state.forward_speed = params.base_speed


## Puts the racer on a course with these proxies, for the tick rate of this fixture.
func set_proxies(proxies: Array[CollisionProxy]) -> void:
	hazards = HazardField.new(proxies, simulation)


## The racer moves at `speed` from now on, without easing: it has the speed already and the
## multiplier holds it. `speed` is at most the speed cap.
func hold_speed(speed: float) -> void:
	state.forward_speed = speed
	multiplier = speed / params.base_speed


## A duration of the data in whole ticks of this rate.
func ticks(seconds: float) -> int:
	return simulation.seconds_to_ticks(seconds)


## `MOMENT_SECONDS` in whole ticks of this rate.
func moment() -> int:
	return ticks(MOMENT_SECONDS)


## One tick with the given presses. Returns the events of the tick.
func step(pressed: int = 0, held: int = 0) -> int:
	_input.tick = tick
	_input.pressed = pressed
	_input.held = held
	if hazards != null:
		events = integrator.step_on_course(state, _input, multiplier, tick, hazards, anchors,
				report)
	else:
		events = integrator.step(state, _input, multiplier, ground)
	tick += 1
	return events


## `count` ticks without input. Returns every event that happened in them.
func run(count: int) -> int:
	var seen: int = 0
	for index: int in count:
		seen |= step()
	return seen


## Ticks without input until the next step is tick `target_tick`. Returns the events seen.
func run_to(target_tick: int) -> int:
	return run(target_tick - tick)


## True if the last step returned the given event.
func happened(event_bit: int) -> bool:
	return (events & event_bit) != 0


func lane_center(lane: int) -> float:
	return params.lane_center(lane)


## A name of the rate for check messages.
func label() -> String:
	return "at %d ticks per second" % simulation.ticks_per_second
