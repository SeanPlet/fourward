extends "res://tests/harness/suite.gd"
## The simulation driver (scripts/app/simulation_driver.gd; docs/ARCHITECTURE.md section 4.7;
## TD-002): frame time to whole ticks. Every frame interval here is a number that the test
## passes to `advance`; no test reads a clock, and all but one wait on no frame. Tick counts
## come from `SimulationConfig` (docs/plans/PHASE_01.md section 3, item 2): the suite runs at
## every rate of the race kit.

const Kit := preload("res://tests/race/race_kit.gd")

var _driver: SimulationDriver = null
var _provided: PackedInt32Array = PackedInt32Array()
var _completed: PackedInt32Array = PackedInt32Array()
var _bytes_after: Dictionary[int, PackedByteArray] = {}
## True while `tick_completed` keeps the canonical bytes of the state after each tick.
var _keep_bytes: bool = false
var _confirmed: Array[RaceEvent] = []
var _press_tick: int = -1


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
