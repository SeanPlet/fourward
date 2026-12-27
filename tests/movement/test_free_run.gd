extends "res://tests/harness/suite.gd"
## Determinism of the free movement of one racer (docs/TECHNICAL_PLAN.md TD-004 item 5: "The
## same build, seed and inputs give the same state hash on one machine"). A scripted run of 60
## seconds is compared with hashes that are pinned per tick rate, the hashes of a run of an
## earlier process; the long run (`tools/dev/run_tests -- --long`) also makes it a second time
## in one process and compares the two (`LONG_TESTS`, task 02-test-time-budget).
##
## The script is generated once from a seeded stream and holds seconds, not ticks
## (docs/plans/PHASE_01.md section 3, item 2): the same script is converted for each rate.
##
## Re-pinning (docs/TESTING_GUIDE.md section 9.3): a pinned hash changes only when the movement
## rules, a tunable of resources/movement, the byte layout of `MotionState` or the script below
## changes on purpose. The task that makes such a change replaces the values of `PINNED` with
## the ones that the failing check prints, and says so in its evidence. A hash that changes for
## any other reason is a defect.

const Fixture := preload("res://tests/movement/movement_fixture.gd")

const SCRIPT_SEED: int = 20261223
const RUN_SECONDS: float = 60.0
## The script presses something about every quarter of a second, from this time on.
const FIRST_PRESS_SECONDS: float = 0.5
const PRESS_INTERVAL_SECONDS: float = 0.23
## A second lane press this long after a first one is queued behind it.
const QUEUE_DELAY_SECONDS: float = 0.06
## The strongest speed multiplier changes this often.
const MULTIPLIER_INTERVAL_SECONDS: float = 3.7
const MULTIPLIERS: PackedFloat64Array = [1.0, 1.5, 1.25, 0.5, 2.0, 1.0, 0.0, 1.1]

## Per tick rate: the hash of the last state, and the hash of the bytes of the state and of
## the events of every tick.
const PINNED: Dictionary[int, Dictionary] = {
	60: {"final": "477bd7901aae55e3", "trace": "530a9920231b10be"},
	120: {"final": "1d1b7fcefaba5b31", "trace": "415ae01b6d9b0f4d"},
}
## The bytes of a state as task 01-sim-core-movement wrote them: the fields of the free
## movement. Task 01-collision-recovery appended the fields of the recoveries behind them, and
## that changed `PINNED`. The same two hashes over these first bytes alone still have the
## values that the earlier task pinned, which shows that the free movement itself is unchanged.
## They change only for a reason of the list above that concerns the free movement.
const FREE_MOVEMENT_BYTE_SIZE: int = 122
const PINNED_FREE_MOVEMENT: Dictionary[int, Dictionary] = {
	60: {"final": "561dfafe82fa13c7", "trace": "30befea423589cf7"},
	120: {"final": "10d5c091e793cfee", "trace": "08678627d3b3a8c5"},
}


## Tests of the long run alone (`tools/dev/run_tests -- --long`; docs/TESTING_GUIDE.md section 5).
const LONG_TESTS: PackedStringArray = [
	"test_a_second_run_of_the_scripted_minute_gives_the_same_hashes",
]


## The run of the unchanged script at each rate, made once for the tests of this suite that read
## it: every test runs on a new instance of the suite, so the runs are kept by the script.
static var _plain_runs: Dictionary[int, Dictionary] = {}


## Two runs of 7200 ticks with a hash over every state take about a second.
func get_timeout_msec() -> int:
	return 30000


func test_every_rate_of_the_suites_has_pinned_hashes() -> void:
	var pinned_rates: PackedInt32Array = PackedInt32Array(PINNED.keys())
	check_eq(pinned_rates, Fixture.RATES, "rates with pinned hashes")
	check_eq(PackedInt32Array(PINNED_FREE_MOVEMENT.keys()), Fixture.RATES,
			"rates with pinned hashes of the fields of the free movement")
	check(FREE_MOVEMENT_BYTE_SIZE < MotionState.BYTE_SIZE,
			"the fields of the free movement are a part of the state")


func test_a_scripted_minute_gives_the_pinned_hashes_at_60_ticks_per_second() -> void:
	check_run(60)


func test_a_scripted_minute_gives_the_pinned_hashes_at_120_ticks_per_second() -> void:
	check_run(120)


## The long run (`LONG_TESTS`): a second run of the unchanged script in this process gives the
## hashes of the first one, at both rates.
func test_a_second_run_of_the_scripted_minute_gives_the_same_hashes() -> void:
	for rate: int in Fixture.RATES:
		var first: Dictionary = plain_run(rate)
		var second: Dictionary = run_once(rate, build_script())
		var note: String = "at %d ticks per second" % rate
		check_eq(second["final"], first["final"], "hash of the last state, second run, %s" % note)
		check_eq(second["trace"], first["trace"], "hash of all ticks, second run, %s" % note)


func test_the_script_is_the_same_on_every_call() -> void:
	var first: Array[Dictionary] = build_script()
	var second: Array[Dictionary] = build_script()
	check_eq(first, second, "two builds of the script")
	check(first.size() > 250, "entries of the script: %d" % first.size())
	var last_seconds: float = first[first.size() - 1]["seconds"]
	check(last_seconds < RUN_SECONDS, "the last entry lies inside the run: %s s" % last_seconds)


func test_another_script_gives_another_hash() -> void:
	# The pinned hashes would be worthless if the run ignored its inputs.
	var changed_script: Array[Dictionary] = build_script()
	var changed_entries: int = 0
	for index: int in range(changed_script.size() - 1, -1, -1):
		var entry: Dictionary = changed_script[index]
		if entry.has("pressed"):
			# The last press of the script gains or loses a slide.
			entry["pressed"] = int(entry["pressed"]) ^ InputFrame.SLIDE
			changed_entries += 1
			break
	check_eq(changed_entries, 1, "presses of the script that were changed")
	for rate: int in Fixture.RATES:
		var plain: Dictionary = plain_run(rate)
		check_eq(plain["kept_tick"], Fixture.new(rate).ticks(last_press_seconds(changed_script)),
				"the plain run kept its state at the tick of the changed press, %d Hz" % rate)
		# Resumed with the unchanged script, the run gives the trace hash of the whole plain run.
		check_eq(trace_from(rate, build_script(), plain), plain["trace"],
				"the plain script resumed at the kept tick, at %d ticks per second" % rate)
		var changed_trace: String = trace_from(rate, changed_script, plain)
		check_ne(changed_trace, plain["trace"],
				"trace hash after one press was changed, at %d ticks per second" % rate)


## The first run of one rate against its pins and against what it must exercise. Its second run
## in this process is the test of the long run.
func check_run(rate: int) -> void:
	var first: Dictionary = plain_run(rate)
	var note: String = "at %d ticks per second" % rate
	var pinned: Dictionary = PINNED.get(rate, {})
	check_eq(first["final"], pinned.get("final", "<no pin>"), "pinned final hash, %s" % note)
	check_eq(first["trace"], pinned.get("trace", "<no pin>"), "pinned trace hash, %s" % note)
	var pinned_free: Dictionary = PINNED_FREE_MOVEMENT.get(rate, {})
	check_eq(first["free_final"], pinned_free.get("final", "<no pin>"),
			"pinned final hash of the fields of the free movement, %s" % note)
	check_eq(first["free_trace"], pinned_free.get("trace", "<no pin>"),
			"pinned trace hash of the fields of the free movement, %s" % note)
	check_eq(first["recoveries"], 0, "ticks in a recovery or protected, %s" % note)
	# The run must have exercised what it pins.
	var counts: Dictionary = first["counts"]
	check(int(counts[MovementIntegrator.JUMP_STARTED]) >= 40, "jumps: %d, %s"
			% [counts[MovementIntegrator.JUMP_STARTED], note])
	check(int(counts[MovementIntegrator.LANDED]) >= 40, "landings: %d, %s"
			% [counts[MovementIntegrator.LANDED], note])
	check(int(counts[MovementIntegrator.SLIDE_STARTED]) >= 25, "slides: %d, %s"
			% [counts[MovementIntegrator.SLIDE_STARTED], note])
	check(int(counts[MovementIntegrator.SLIDE_ENDED]) >= 25, "slide ends: %d, %s"
			% [counts[MovementIntegrator.SLIDE_ENDED], note])
	check(int(counts[MovementIntegrator.LANE_CHANGE_STARTED]) >= 80, "lane changes: %d, %s"
			% [counts[MovementIntegrator.LANE_CHANGE_STARTED], note])
	check_eq(counts[MovementIntegrator.LANE_CHANGE_COMPLETED],
			counts[MovementIntegrator.LANE_CHANGE_STARTED], "lane changes completed, %s" % note)
	check_eq(counts[MovementIntegrator.LEFT_GROUND], 0, "the ground never ends, %s" % note)
	check_eq(first["ticks"], Fixture.new(rate).ticks(RUN_SECONDS), "ticks of the run, %s" % note)
	check_eq(first["highest_speed"], Fixture.load_movement_config().speed_cap_mps,
			"the speed cap was reached and not exceeded, %s" % note)
	var metres: float = first["s"]
	check(metres > 400.0 and metres < 18.0 * RUN_SECONDS, "metres covered: %s, %s"
			% [metres, note])


## The first run of the unchanged script at one rate, made once per rate. It keeps its state at
## the tick of the last press of the script (`run_once`, `keep_tick`) for `trace_from`.
func plain_run(rate: int) -> Dictionary:
	if not _plain_runs.has(rate):
		var script: Array[Dictionary] = build_script()
		_plain_runs[rate] = run_once(rate, script,
				Fixture.new(rate).ticks(last_press_seconds(script)))
	return _plain_runs[rate]


## The time of the last entry of the script that presses something.
func last_press_seconds(script: Array[Dictionary]) -> float:
	for index: int in range(script.size() - 1, -1, -1):
		if script[index].has("pressed"):
			return script[index]["seconds"]
	return -1.0


## The trace hash of a run of `script` that has the presses and the multipliers of the plain run
## before the tick that the plain run kept (task 03-test-time-budget). Those ticks had the same
## inputs, so the run takes their bytes and the state after them from the plain run (the bytes of
## the trace up to that tick, a copy of the motion state, the multiplier, the tick) and steps on
## from there with the same loop as `run_once`; a whole new run gives the same bytes, since the
## movement depends on nothing but its state and its inputs (the long-run test of a second run).
func trace_from(rate: int, script: Array[Dictionary], plain: Dictionary) -> String:
	var fx: Fixture = Fixture.new(rate)
	var keep: int = plain["kept_tick"]
	fx.state.copy_from(plain["kept_state"])
	fx.multiplier = plain["kept_multiplier"]
	fx.tick = keep
	var presses: Dictionary[int, int] = {}
	var multipliers: Dictionary[int, float] = {}
	for entry: Dictionary in script:
		var at_tick: int = fx.ticks(entry["seconds"])
		if at_tick < keep:
			continue
		if entry.has("pressed"):
			presses[at_tick] = presses.get(at_tick, 0) | int(entry["pressed"])
		else:
			multipliers[at_tick] = entry["multiplier"]
	var trace: PackedByteArray = (plain["kept_trace"] as PackedByteArray).duplicate()
	for index: int in range(keep, fx.ticks(RUN_SECONDS)):
		if multipliers.has(index):
			fx.multiplier = multipliers[index]
		var events: int = fx.step(presses.get(index, 0))
		trace.append_array(fx.state.to_bytes())
		trace.append(events & 0xFF)
	return SimHash.to_hex(SimHash.hash_bytes(trace))


## The script of the run: entries `{seconds, pressed}` and `{seconds, multiplier}`, in order of
## time. Nothing in it depends on a tick rate.
func build_script() -> Array[Dictionary]:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SCRIPT_SEED
	var entries: Array[Dictionary] = []
	var seconds: float = FIRST_PRESS_SECONDS
	while seconds < RUN_SECONDS - 0.2:
		var pressed: int = random_press(generator)
		if pressed != 0:
			entries.append({"seconds": seconds, "pressed": pressed})
		var lane_bits: int = pressed & (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT)
		if lane_bits != 0 and generator.randi_range(0, 3) == 0:
			entries.append({"seconds": seconds + QUEUE_DELAY_SECONDS, "pressed": lane_bits})
		seconds += PRESS_INTERVAL_SECONDS
	seconds = MULTIPLIER_INTERVAL_SECONDS
	while seconds < RUN_SECONDS:
		var multiplier: float = MULTIPLIERS[generator.randi_range(0, MULTIPLIERS.size() - 1)]
		entries.append({"seconds": seconds, "multiplier": multiplier})
		seconds += MULTIPLIER_INTERVAL_SECONDS
	return entries


func random_press(generator: RandomNumberGenerator) -> int:
	var draw: int = generator.randi_range(0, 99)
	if draw < 22:
		return InputFrame.LANE_LEFT
	if draw < 44:
		return InputFrame.LANE_RIGHT
	if draw < 58:
		return InputFrame.JUMP
	if draw < 64:
		return InputFrame.JUMP_CONTEXT
	if draw < 78:
		return InputFrame.SLIDE
	if draw < 80:
		return InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
	if draw < 83:
		return InputFrame.JUMP | InputFrame.SLIDE
	if draw < 88:
		return InputFrame.JUMP | InputFrame.LANE_RIGHT
	if draw < 93:
		return InputFrame.SLIDE | InputFrame.LANE_LEFT
	return 0


## One run from rest. Returns the two hashes as text, the same two over the fields of the free
## movement alone, the number of ticks, how often each event happened, the ticks in a recovery
## or protected, the highest speed and the metres covered.
## With `keep_tick` at or above 0 it also returns, as they are before that tick is stepped, a copy
## of the motion state, the multiplier and the bytes of the trace (`kept_*`, for `trace_from`).
func run_once(rate: int, script: Array[Dictionary], keep_tick: int = -1) -> Dictionary:
	var fx: Fixture = Fixture.new(rate)
	fx.place(fx.params.middle_lane(), false)
	# Seconds become ticks here, once, for this rate.
	var presses: Dictionary[int, int] = {}
	var multipliers: Dictionary[int, float] = {}
	for entry: Dictionary in script:
		var at_tick: int = fx.ticks(entry["seconds"])
		if entry.has("pressed"):
			presses[at_tick] = presses.get(at_tick, 0) | int(entry["pressed"])
		else:
			multipliers[at_tick] = entry["multiplier"]
	var counts: Dictionary[int, int] = {}
	for bit_index: int in 7:
		counts[1 << bit_index] = 0
	# Per tick the bytes of the state and one byte of events: all of them, and the first
	# `FREE_MOVEMENT_BYTE_SIZE` of them.
	var trace: PackedByteArray = PackedByteArray()
	var free_trace: PackedByteArray = PackedByteArray()
	var recoveries: int = 0
	var highest_speed: float = 0.0
	var total: int = fx.ticks(RUN_SECONDS)
	var kept: Dictionary = {"kept_tick": -1}
	for index: int in total:
		if index == keep_tick:
			var copy: MotionState = MotionState.new()
			copy.copy_from(fx.state)
			kept = {"kept_tick": index, "kept_state": copy, "kept_multiplier": fx.multiplier,
					"kept_trace": trace.duplicate()}
		if multipliers.has(index):
			fx.multiplier = multipliers[index]
		var events: int = fx.step(presses.get(index, 0))
		for bit: int in counts:
			if (events & bit) != 0:
				counts[bit] += 1
		highest_speed = maxf(highest_speed, fx.state.forward_speed)
		if fx.state.is_protected() or events > 0xFF:
			recoveries += 1
		var bytes: PackedByteArray = fx.state.to_bytes()
		trace.append_array(bytes)
		trace.append(events & 0xFF)
		free_trace.append_array(bytes.slice(0, FREE_MOVEMENT_BYTE_SIZE))
		free_trace.append(events & 0xFF)
	var last: PackedByteArray = fx.state.to_bytes()
	var result: Dictionary = {
		"final": SimHash.to_hex(fx.state.state_hash()),
		"trace": SimHash.to_hex(SimHash.hash_bytes(trace)),
		"free_final": SimHash.to_hex(SimHash.hash_bytes(last.slice(0, FREE_MOVEMENT_BYTE_SIZE))),
		"free_trace": SimHash.to_hex(SimHash.hash_bytes(free_trace)),
		"ticks": fx.tick,
		"counts": counts,
		"recoveries": recoveries,
		"highest_speed": highest_speed,
		"s": fx.state.s,
	}
	result.merge(kept)
	return result
