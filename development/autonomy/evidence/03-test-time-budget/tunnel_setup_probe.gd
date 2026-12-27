extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Splits the set-up of a random case of
## tests/movement/test_no_tunnelling.gd into its parts, per rate over all 10,000 cases: the random
## start, the random proxy, the two `copy_from`, `set_proxies` (a new `HazardField`), and the whole
## `random_case_tally` for comparison.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_setup_probe.gd

const Suite := preload("res://tests/movement/test_no_tunnelling.gd")
const Fixture := preload("res://tests/movement/movement_fixture.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var suite: Suite = Suite.new()
	for rate: int in Fixture.RATES:
		var course: Fixture = Fixture.new(rate)
		var free: Fixture = Fixture.new(rate)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = Suite.SEED + rate
		var window: int = course.ticks(Suite.WINDOW_SECONDS)
		var start: MotionState = MotionState.new()
		var usec: Dictionary[String, int] = {"random_start": 0, "random_proxy": 0, "copy": 0,
				"set_proxies": 0}
		for case_index: int in Suite.CASES:
			var t0: int = Time.get_ticks_usec()
			var at_limits: bool = generator.randi_range(0, 9) == 0
			var case: Dictionary = suite.random_start(course, generator, start, at_limits)
			var first_tick: int = generator.randi_range(0,
					course.ticks(Suite.LIMIT_TRAVEL_SECONDS) - window)
			var t1: int = Time.get_ticks_usec()
			var proxy: CollisionProxy = suite.random_proxy(course, generator, start, first_tick,
					case)
			var t2: int = Time.get_ticks_usec()
			course.state.copy_from(start)
			free.state.copy_from(start)
			var t3: int = Time.get_ticks_usec()
			course.set_proxies([proxy])
			var t4: int = Time.get_ticks_usec()
			usec["random_start"] += t1 - t0
			usec["random_proxy"] += t2 - t1
			usec["copy"] += t3 - t2
			usec["set_proxies"] += t4 - t3
		var started: int = Time.get_ticks_usec()
		var tally: Dictionary[String, int] = suite.random_case_tally(rate)
		var whole: int = Time.get_ticks_usec() - started
		print("TUNNEL_SETUP rate=%d cases=%d whole_tally_usec=%d %s hits=%d asked=%d" % [rate,
				Suite.CASES, whole, str(usec), tally["hits"], tally["asked"]])
	quit(0)
