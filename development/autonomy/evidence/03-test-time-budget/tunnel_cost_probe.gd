extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Splits the cost of the random cases of
## tests/movement/test_no_tunnelling.gd at 120 ticks per second into its parts: the set-up of a case
## (random start, random proxy, `set_proxies`), the steps of the free and of the course fixture,
## the input frames that `MovementFixture.step` makes, and the reference geometry of hazard_kit.gd.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_cost_probe.gd

const Suite := preload("res://tests/movement/test_no_tunnelling.gd")
const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const RATE: int = 120
const CASES: int = 2000


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var suite: Suite = Suite.new()
	var course: Fixture = Fixture.new(RATE)
	var free: Fixture = Fixture.new(RATE)
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = Suite.SEED + RATE
	var window: int = course.ticks(Suite.WINDOW_SECONDS)
	var start: MotionState = MotionState.new()
	var usec: Dictionary[String, int] = {"setup": 0, "free_step": 0, "course_step": 0,
			"volume": 0, "own_box": 0, "reference": 0, "frames": 0}
	var ticks: int = 0
	for case_index: int in CASES:
		var t0: int = Time.get_ticks_usec()
		var at_limits: bool = generator.randi_range(0, 9) == 0
		var case: Dictionary = suite.random_start(course, generator, start, at_limits)
		var first_tick: int = generator.randi_range(0,
				course.ticks(Suite.LIMIT_TRAVEL_SECONDS) - window)
		var proxy: CollisionProxy = suite.random_proxy(course, generator, start, first_tick, case)
		course.state.copy_from(start)
		free.state.copy_from(start)
		course.multiplier = case["multiplier"]
		free.multiplier = case["multiplier"]
		course.tick = first_tick
		free.tick = first_tick
		course.set_proxies([proxy])
		var proxy_to: PackedFloat64Array = Kit.own_box(proxy, course.simulation, first_tick)
		usec["setup"] += Time.get_ticks_usec() - t0
		for index: int in window:
			ticks += 1
			var tick: int = first_tick + index
			var low: bool = index < int(case["low_ticks"])
			var place_from: PackedFloat64Array = [free.state.s, free.state.lateral,
					free.state.height]
			t0 = Time.get_ticks_usec()
			free.step()
			usec["free_step"] += Time.get_ticks_usec() - t0
			var place_to: PackedFloat64Array = [free.state.s, free.state.lateral,
					free.state.height]
			t0 = Time.get_ticks_usec()
			var racer_from: PackedFloat64Array = Kit.volume(place_from, free.params, low)
			var racer_to: PackedFloat64Array = Kit.volume(place_to, free.params, low)
			usec["volume"] += Time.get_ticks_usec() - t0
			t0 = Time.get_ticks_usec()
			var proxy_from: PackedFloat64Array = proxy_to
			proxy_to = Kit.own_box(proxy, course.simulation, tick + 1)
			usec["own_box"] += Time.get_ticks_usec() - t0
			t0 = Time.get_ticks_usec()
			Kit.reference_entry(racer_from, racer_to, proxy_from, proxy_to)
			usec["reference"] += Time.get_ticks_usec() - t0
			t0 = Time.get_ticks_usec()
			course.step()
			usec["course_step"] += Time.get_ticks_usec() - t0
	var frames: int = Time.get_ticks_usec()
	for index: int in ticks:
		InputFrame.create(index, 0, 0)
	usec["frames"] = Time.get_ticks_usec() - frames
	print("TUNNEL_COST rate=%d cases=%d ticks=%d %s" % [RATE, CASES, ticks, str(usec)])
	quit(0)
