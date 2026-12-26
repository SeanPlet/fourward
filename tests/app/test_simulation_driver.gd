extends "res://tests/harness/suite.gd"
## The simulation driver (scripts/app/simulation_driver.gd; docs/ARCHITECTURE.md section 4.7;
## TD-002): frame time to whole ticks. Every frame interval here is a number that the test
## passes to `advance`; no test reads a clock, and all but one wait on no frame. Tick counts
## come from `SimulationConfig` (docs/plans/PHASE_01.md section 3, item 2): the suite runs at
## every rate of the race kit.

const Kit := preload("res://tests/race/race_kit.gd")
const CameraKit := preload("res://tests/camera/camera_kit.gd")

## KI-056 (TD-055): lane changes on the open course, the first `LANE_LEAD_TICKS` after the start
## and then one every `LANE_PRESS_SECONDS` plus one tick (so that they start at both parities of
## the ticks of a frame of two ticks).
const LANE_PRESSES: int = 4
const LANE_LEAD_TICKS: int = 10
const LANE_PRESS_SECONDS: float = 0.25
## Below this the drawn lateral counts as unchanged; below `ZERO_FRACTION` of a tick a fraction is
## a boundary of the frame time (the rest of a sum of binary fractions; 1.7 microseconds at 60
## ticks per second), at which the first tick moves the drawn racer by less than that.
const DRAWN_EPSILON_M: float = 0.000001
const ZERO_FRACTION: float = 0.0001

var _driver: SimulationDriver = null
var _provided: PackedInt32Array = PackedInt32Array()
var _completed: PackedInt32Array = PackedInt32Array()
var _bytes_after: Dictionary[int, PackedByteArray] = {}
## True while `tick_completed` keeps the canonical bytes of the state after each tick.
var _keep_bytes: bool = false
var _confirmed: Array[RaceEvent] = []
var _press_tick: int = -1
## The ticks of the lane presses of the KI-056 test, and the lateral position before each.
var _lane_presses: PackedInt32Array = PackedInt32Array()
var _lateral_before: Dictionary[int, float] = {}


func set_up() -> void:
	_driver = SimulationDriver.new()
	_driver.auto_advance = false
	_driver.tick_completed.connect(_on_tick_completed)


func tear_down() -> void:
	_driver.free()
	_driver = null


func test_frames_of_half_a_tick_step_one_tick_every_second_frame() -> void:
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		_start(_race(rate), config)
		# 1/120 s at 60 ticks per second, 1/240 s at 120.
		var delta: float = 1.0 / float(2 * rate)
		var wrong_frames: int = 0
		var ticks: int = 300
		var frames: int = 2 * ticks
		for frame: int in frames:
			var stepped: int = _driver.advance(delta)
			if stepped != frame % 2:
				wrong_frames += 1
		check_eq(wrong_frames, 0, "%d Hz: frames that did not follow the pattern 0, 1, 0, 1" % rate)
		check_eq(_driver.get_tick_count(), ticks, "%d Hz: ticks of %d frames" % [rate, frames])
		check_eq(_driver.get_frame_count(), frames, "%d Hz: frames counted" % rate)
		check_eq(_driver.get_max_frame_ticks(), 1, "%d Hz: most ticks in one frame" % rate)
		check_eq(_driver.get_dropped_ticks(), 0, "%d Hz: dropped ticks" % rate)
		check_eq(_driver.get_simulation().get_tick(), ticks, "%d Hz: tick of the race" % rate)


func test_frames_of_one_tick_step_one_tick_each() -> void:
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		_start(_race(rate), config)
		var wrong_frames: int = 0
		for frame: int in 3 * rate:
			if _driver.advance(config.tick_seconds()) != 1:
				wrong_frames += 1
		check_eq(wrong_frames, 0, "%d Hz: frames of one tick that did not step one tick" % rate)
		check_eq(_driver.get_dropped_ticks(), 0, "%d Hz: dropped ticks" % rate)


func test_a_frame_of_one_second_steps_the_cap_and_drops_the_rest() -> void:
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var cap: int = config.max_ticks_per_frame
		check(cap < rate, "%d Hz: the cap of %d ticks is below one second of ticks" % [rate, cap])
		_start(_race(rate), config)
		check_eq(_driver.advance(1.0), cap, "%d Hz: ticks stepped by a frame of 1 s" % rate)
		check_eq(_driver.get_last_frame_ticks(), cap, "%d Hz: ticks of the last frame" % rate)
		check_eq(_driver.get_max_frame_ticks(), cap, "%d Hz: most ticks in one frame" % rate)
		check_eq(_driver.get_dropped_ticks(), rate - cap, "%d Hz: dropped ticks" % rate)
		check_eq(_driver.get_tick_count(), cap, "%d Hz: ticks stepped" % rate)
		check_near(_driver.get_interpolation_fraction(), 0.0, 0.000001,
				"%d Hz: nothing of the stall is left in the accumulator" % rate)
		check_eq(_driver.advance(0.0), 0, "%d Hz: the dropped ticks never come back" % rate)
		check_eq(_driver.advance(config.tick_seconds()), 1,
				"%d Hz: the next frame is normal" % rate)
		check_eq(_driver.get_last_frame_ticks(), 1, "%d Hz: ticks of that frame" % rate)
		check_eq(_driver.get_max_frame_ticks(), cap,
				"%d Hz: the largest frame is remembered" % rate)


func test_a_frame_of_several_ticks_steps_them_all_up_to_the_cap() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	_start(_race(config.ticks_per_second), config)
	check_eq(_driver.advance(2.5 * config.tick_seconds()), 2, "ticks of a frame of 2.5 ticks")
	check_near(_driver.get_interpolation_fraction(), 0.5, 0.000001, "the half tick is kept")
	check_eq(_driver.advance(0.5 * config.tick_seconds()), 1, "the kept half and a new half")
	check_near(_driver.get_interpolation_fraction(), 0.0, 0.000001, "nothing is left")
	var cap: int = config.max_ticks_per_frame
	check_eq(_driver.advance(float(cap) * config.tick_seconds()), cap, "a frame of the cap")
	check_eq(_driver.get_dropped_ticks(), 0, "a frame of exactly the cap drops nothing")
	check_eq(_driver.advance(float(cap + 2) * config.tick_seconds()), cap, "a frame beyond it")
	check_eq(_driver.get_dropped_ticks(), 2, "ticks dropped by the frame beyond the cap")


func test_the_fraction_stays_between_0_and_1_and_follows_the_accumulator() -> void:
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var tick_seconds: float = config.tick_seconds()
		_start(_race(rate), config)
		check_eq(_driver.get_interpolation_fraction(), 0.0, "%d Hz: before the first frame" % rate)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = 20261224 + rate
		var total: float = 0.0
		var out_of_range: int = 0
		var off_the_accumulator: int = 0
		for frame: int in 900:
			# From a 480th of a second to two ticks and a half, with a stall now and then.
			var delta: float = generator.randf_range(1.0 / 480.0, 2.5 * tick_seconds)
			if frame % 300 == 299:
				delta = 0.25
			_driver.advance(delta)
			total += delta
			var fraction: float = _driver.get_interpolation_fraction()
			if fraction < 0.0 or fraction > 1.0:
				out_of_range += 1
			var used: float = float(_driver.get_tick_count() + _driver.get_dropped_ticks())
			if absf(fraction - (total / tick_seconds - used)) > 0.00001:
				off_the_accumulator += 1
		check_eq(out_of_range, 0, "%d Hz: frames with a fraction outside 0 to 1" % rate)
		check_eq(off_the_accumulator, 0,
				"%d Hz: frames whose fraction is not the time left over, in ticks" % rate)
		check(_driver.get_dropped_ticks() > 0, "%d Hz: the stalls dropped ticks" % rate)


func test_previous_and_current_state_are_the_last_two_ticks() -> void:
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var simulation: RaceSimulation = _race(rate)
		var before: PackedByteArray = Kit.read_state(simulation).to_bytes()
		_keep_bytes = true
		_start(simulation, config)
		check_eq(_driver.get_current_state().to_bytes(), before,
				"%d Hz: current at the start" % rate)
		check_eq(_driver.get_previous_state().to_bytes(), before,
				"%d Hz: previous at the start" % rate)
		check(_driver.get_current_state() != _driver.get_previous_state(),
				"%d Hz: the two states are two objects" % rate)
		_bytes_after[-1] = before
		var wrong: int = 0
		# Through the countdown and into the race, in frames of one, two and three ticks.
		var frames: int = simulation.get_start_tick()
		for frame: int in frames:
			var stepped: int = _driver.advance(float(1 + frame % 3) * config.tick_seconds())
			var last: int = simulation.get_tick() - 1
			if (stepped != 1 + frame % 3
					or _driver.get_current_state().tick != last + 1
					or _driver.get_previous_state().tick != last
					or _driver.get_current_state().to_bytes() != _bytes_after[last]
					or _driver.get_previous_state().to_bytes() != _bytes_after[last - 1]):
				wrong += 1
		check_eq(wrong, 0, "%d Hz: frames after which the two states were not the last two ticks"
				% rate)
		check(_driver.get_current_state().racers[0].motion.s > 10.0,
				"%d Hz: the racer has moved, so the states differed" % rate)
		_keep_bytes = false
		_bytes_after.clear()


func test_the_provider_is_asked_once_per_tick_and_its_frame_reaches_the_step() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	var simulation: RaceSimulation = _race(config.ticks_per_second)
	var bus: RaceEventBus = RaceEventBus.new()
	bus.event_confirmed.connect(_on_event_confirmed)
	_driver.start(simulation, config, _provide, bus)
	var start_tick: int = simulation.get_start_tick()
	_press_tick = start_tick + 5
	for frame: int in start_tick + 6:
		_driver.advance(config.tick_seconds())
	var expected: PackedInt32Array = PackedInt32Array()
	for tick: int in start_tick + 6:
		expected.append(tick)
	check_eq(_provided, expected, "ticks that the provider was asked for, in order")
	check_eq(_completed, expected, "ticks of tick_completed, in order")
	var racer: RacerState = _driver.get_current_state().racers[0]
	check(racer.motion.is_changing_lane(),
			"the frame of tick %d started a lane change" % _press_tick)
	check(not _driver.get_previous_state().racers[0].motion.is_changing_lane(),
			"and no tick before it did")
	check_eq(_confirmed.size(), 1, "events published on the bus")
	if _confirmed.size() == 1:
		check_eq(_confirmed[0].type, RaceEvents.RACE_STARTED, "the event")
		check_eq(_confirmed[0].tick, start_tick, "its tick")
	check_eq(_driver.get_tick_events().size(), 0, "events of the last tick")


func test_a_race_that_has_ended_is_no_longer_stepped() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	var race_setup: RaceSetup = Kit.make_setup(config.ticks_per_second, PackedInt32Array([0]))
	race_setup.course = Kit.load_open_course(PackedFloat64Array([3.0]), 8.0)
	race_setup.course.countdown_seconds = 0.1
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if not check_not_null(simulation, "a short race is set up"):
		return
	_start(simulation, config)
	check(_driver.is_running(), "running after the start")
	var frames: int = 0
	while _driver.is_running() and frames < 10 * config.ticks_per_second:
		_driver.advance(config.tick_seconds())
		frames += 1
	check(not _driver.is_running(), "the race ended after %d frames" % frames)
	check_eq(_driver.get_current_state().phase, RaceState.Phase.ENDED, "phase of the last state")
	check(_driver.get_current_state().racers[0].finished, "the racer has finished")
	var last_events: Array[RaceEvent] = _driver.get_tick_events()
	check_eq(last_events[last_events.size() - 1].type, RaceEvents.RACE_ENDED,
			"the last event of the last tick")
	var ticks: int = _driver.get_tick_count()
	check_eq(_driver.advance(1.0), 0, "ticks of a frame after the end")
	check_eq(_driver.get_tick_count(), ticks, "ticks stepped")
	check_eq(_driver.get_frame_count(), frames, "frames counted: none after the end")
	check_eq(_driver.get_interpolation_fraction(), 1.0, "the last state is drawn as it is")
	_driver.stop()
	check_null(_driver.get_simulation(), "the race after stop")
	check_eq(_driver.get_current_state().phase, RaceState.Phase.ENDED, "the state stays readable")
	check_eq(_driver.advance(1.0), 0, "ticks of a frame without a race")


func test_start_takes_a_new_race_with_every_counter_at_zero() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	_start(_race(config.ticks_per_second), config)
	_driver.advance(1.0)
	_driver.advance(0.4 * config.tick_seconds())
	var second: RaceSimulation = _race(config.ticks_per_second)
	_start(second, config)
	check_eq(_driver.get_simulation(), second, "the race of the driver")
	check_eq(_driver.get_frame_count(), 0, "frames")
	check_eq(_driver.get_tick_count(), 0, "ticks")
	check_eq(_driver.get_last_frame_ticks(), 0, "ticks of the last frame")
	check_eq(_driver.get_max_frame_ticks(), 0, "most ticks in one frame")
	check_eq(_driver.get_dropped_ticks(), 0, "dropped ticks")
	check_eq(_driver.get_interpolation_fraction(), 0.0, "fraction")
	check_eq(_driver.get_current_state().tick, 0, "tick of the current state")
	check_eq(_driver.get_previous_state().tick, 0, "tick of the previous state")


func test_a_frame_time_that_is_no_time_steps_nothing() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	_start(_race(config.ticks_per_second), config)
	check_eq(_driver.advance(-1.0), 0, "a negative frame time")
	check_eq(_driver.advance(NAN), 0, "a frame time that is not a number")
	check_eq(_driver.advance(INF), 0, "an infinite frame time")
	check_eq(_driver.get_tick_count(), 0, "ticks stepped")
	check_eq(_driver.get_interpolation_fraction(), 0.0, "fraction")


func test_in_the_tree_the_driver_advances_itself_only_with_auto_advance() -> void:
	var config: SimulationConfig = Kit.load_simulation()
	_start(_race(config.ticks_per_second), config)
	scene_tree().root.add_child(_driver)
	await wait_frames(3)
	check_eq(_driver.get_frame_count(), 0, "frames while the owner advances the driver")
	_driver.auto_advance = true
	await wait_frames(3)
	check(_driver.get_frame_count() >= 2, "frames with auto_advance: %d"
			% _driver.get_frame_count())
	scene_tree().root.remove_child(_driver)


## KI-056, decided by TD-055: the racer stays drawn between the states of the last two ticks at
## the fraction of the frame, and no tick is drawn before the frame time has reached it. A frame
## drawn at fraction 0 shows the state before its last tick, so a lane change whose first tick is
## the last tick of such a frame is seen in the next frame; a frame whose time ends further into
## a tick, or that steps another tick after the first one, draws it at once. Never later: the next
## frame has time left over in the accumulator. Synthetic frame sequences of the camera kit (1/60,
## 1/120, 1/165 s and the seeded irregular one) at both tick rates; the racer is drawn by the
## drawing code of the race screen (`RacerStandIn.show_motion`). The feel is judged with KI-007.
func test_ki_056_a_lane_change_is_drawn_in_the_frame_of_its_first_tick_or_the_next() -> void:
	var stand_in: RacerStandIn = RacerStandIn.new()
	# One open course and one set of tunables for every run; the races only read them.
	var course: RaceCourse = Kit.load_open_course(PackedFloat64Array([40.0]), 80.0)
	course.countdown_seconds = 0.1
	var movement: MovementConfig = Kit.load_movement()
	# Per rate and sequence: the lane changes drawn one frame after the frame of their first tick.
	var later: Dictionary[String, int] = {}
	var at_once: int = 0
	for rate: int in Kit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		for sequence: String in CameraKit.SEQUENCES:
			var note: String = "%d Hz, %s" % [rate, sequence]
			var race_setup: RaceSetup = RaceSetup.new()
			race_setup.match_id = Kit.MATCH_ID
			race_setup.race_id = Kit.RACE_ID
			race_setup.race_seed = Kit.RACE_SEED
			race_setup.config = config
			race_setup.movement = movement
			race_setup.course = course
			race_setup.racer_slots = PackedInt32Array([0])
			var lags: PackedInt32Array = _lane_change_lags(stand_in, race_setup, sequence, note)
			check_eq(lags.size(), LANE_PRESSES, "%s: lane changes that were drawn" % note)
			later[note] = lags.count(1)
			at_once += lags.count(0)
	var total_later: int = 0
	for note: String in later:
		total_later += later[note]
	print("KI_056_LANE_FRAMES lane_changes=%d seen_at_once=%d one_frame_later=%d by_sequence=%s"
			% [at_once + total_later, at_once, total_later, str(later)])
	# Both cases occur: a frame of exactly one tick is drawn at fraction 0, one of 1/165 s seldom.
	check(at_once > 0 and total_later > 0, "both cases were met: %d and %d" % [at_once,
			total_later])
	stand_in.free()


## Plays the open course with `LANE_PRESSES` lane presses in frames of `sequence` and gives, for
## each lane change, the frames between the frame that stepped its first tick and the first frame
## that draws it away from where it was; checks every frame against the rule of TD-055.
func _lane_change_lags(stand_in: RacerStandIn, race_setup: RaceSetup, sequence: String,
		note: String) -> PackedInt32Array:
	var lags: PackedInt32Array = PackedInt32Array()
	var config: SimulationConfig = race_setup.config
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	if not check_not_null(simulation, "%s: the open race is set up" % note):
		return lags
	_lane_presses.clear()
	_lateral_before.clear()
	var spacing: int = config.seconds_to_ticks(LANE_PRESS_SECONDS) + 1
	for press: int in LANE_PRESSES:
		_lane_presses.append(simulation.get_start_tick() + LANE_LEAD_TICKS + press * spacing)
	_driver.start(simulation, config, _provide_lane_presses)
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = CameraKit.IRREGULAR_SEED
	var stepped_in: Dictionary[int, int] = {}
	var stepped_fraction: Dictionary[int, float] = {}
	var stepped_last: Dictionary[int, bool] = {}
	var seen_in: Dictionary[int, int] = {}
	var zero_frames_off: int = 0
	var last_press: int = _lane_presses[_lane_presses.size() - 1]
	var frame: int = 0
	while (seen_in.size() < LANE_PRESSES and _driver.is_running()
			and simulation.get_tick() < last_press + 4 * spacing):
		var first_tick: int = simulation.get_tick()
		_driver.advance(CameraKit.next_interval(sequence, generator))
		var previous: MotionState = _driver.get_previous_state().racers[0].motion
		var current: MotionState = _driver.get_current_state().racers[0].motion
		var fraction: float = _driver.get_interpolation_fraction()
		stand_in.show_motion(race_setup.course, previous, current, fraction)
		var drawn: float = stand_in.get_drawn_lateral()
		if fraction == 0.0 and absf(drawn - previous.lateral) > DRAWN_EPSILON_M:
			zero_frames_off += 1
		for press: int in _lane_presses:
			if press >= first_tick and press < simulation.get_tick():
				stepped_in[press] = frame
				stepped_fraction[press] = fraction
				stepped_last[press] = press == simulation.get_tick() - 1
			if (stepped_in.has(press) and not seen_in.has(press)
					and absf(drawn - _lateral_before.get(press, drawn)) > DRAWN_EPSILON_M):
				seen_in[press] = frame
		frame += 1
	check_eq(zero_frames_off, 0, "%s: frames at fraction 0 that drew past the tick before" % note)
	for press: int in _lane_presses:
		if not check(seen_in.has(press) and stepped_in.has(press),
				"%s: the lane change of tick %d was drawn" % [note, press]):
			continue
		var lag: int = seen_in[press] - stepped_in[press]
		var at_boundary: bool = stepped_last[press] and stepped_fraction[press] < ZERO_FRACTION
		var what: String = ("%s: the lane change of tick %d, stepped as the last tick: %s, at the"
				+ " fraction %.12f, drawn %d frames later") % [note, press, stepped_last[press],
				stepped_fraction[press], lag]
		check(lag == 0 or (lag == 1 and at_boundary), what)
		if stepped_last[press] and stepped_fraction[press] == 0.0:
			check_eq(lag, 1, what)
		lags.append(lag)
	return lags


func _provide_lane_presses(tick: int, inputs: Array[InputFrame]) -> void:
	if not _lane_presses.has(tick):
		return
	var motion: MotionState = _driver.get_current_state().racers[0].motion
	_lateral_before[tick] = motion.lateral
	var button: int = (InputFrame.LANE_RIGHT
			if motion.lane_from < _driver.get_simulation().get_params().lane_count - 1
			else InputFrame.LANE_LEFT)
	inputs.append(InputFrame.create(tick, button, button))


func _race(rate: int) -> RaceSimulation:
	return Kit.make_race(Kit.make_setup(rate, PackedInt32Array([0])))


func _start(simulation: RaceSimulation, config: SimulationConfig) -> void:
	_provided.clear()
	_completed.clear()
	_driver.start(simulation, config, _provide)


func _provide(tick: int, inputs: Array[InputFrame]) -> void:
	_provided.append(tick)
	if tick == _press_tick:
		inputs.append(InputFrame.create(tick, InputFrame.LANE_RIGHT, InputFrame.LANE_RIGHT))


func _on_tick_completed(tick: int) -> void:
	_completed.append(tick)
	if _keep_bytes:
		var state: RaceState = RaceState.new()
		_driver.get_simulation().copy_state_to(state)
		_bytes_after[tick] = state.to_bytes()


func _on_event_confirmed(event: RaceEvent) -> void:
	_confirmed.append(event)
