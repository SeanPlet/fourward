extends "res://tests/harness/suite.gd"
## The ramp of a marked launch in the free movement (docs/TECHNICAL_PLAN.md TD-050; task
## `02-trick-landing` items 1 and 2): a racer on the ground follows the surface of the ramp, takes
## off at its lip on one parabola at both tick rates and in every run, leaves the ground when it
## leaves the ramp sideways, jumps an ordinary jump when it jumps on the ramp, and lands on the
## ramp when it comes down on it. A racer beside the ramp, and a profile without ramps, move as in
## Phase 01. Every case runs at 60 and at 120 ticks per second, at 12 and at 18 m/s.

const MOVEMENT_PATH: String = "res://resources/movement/movement_config.tres"
const RATES: PackedInt32Array = [60, 120]
const SPEEDS: PackedFloat64Array = [12.0, 18.0]
## No tick of the suites ends exactly at the lip from here, so rounding cannot move the take-off.
const START_S: float = 10.05
const RAMP_START: float = 20.0
const RAMP_LIP: float = 26.0
const LIP_HEIGHT: float = 0.8
const LAUNCH_SPEED: float = 10.0
const EXACT: float = 0.000000000001
const SAME_ARC: float = 0.000001
const MAX_TICKS: int = 600


func test_a_racer_on_the_ground_climbs_the_ramp_and_takes_off_at_the_lip() -> void:
	for rate: int in RATES:
		for speed: float in SPEEDS:
			var run: Dictionary = _run(rate, speed, 0, {})
			var label: String = "%d ticks/s, %s m/s" % [rate, speed]
			var dt: float = 1.0 / float(rate)
			var launch: int = run["launch"]
			check(launch >= 0, "%s: the racer took off" % label)
			check_eq(launch, ceili((RAMP_LIP - START_S) / (speed * dt)) - 1,
					"%s: the take-off tick is the first that reaches the lip" % label)
			var on_ramp: int = 0
			var params: MovementParams = run["params"]
			var lip_time: float = (RAMP_LIP - START_S) / speed
			for tick: int in run["s"].size():
				var s: float = run["s"][tick]
				var height: float = run["height"][tick]
				if tick < launch:
					var expected: float = 0.0
					if s >= RAMP_START:
						expected = LIP_HEIGHT * (s - RAMP_START) / (RAMP_LIP - RAMP_START)
						on_ramp += 1
					check(absf(height - expected) <= EXACT, "%s: tick %d stands on the surface"
							% [label, tick])
				elif tick < run["land"]:
					var after: float = float(tick + 1) * dt - lip_time
					var arc: float = (LIP_HEIGHT + LAUNCH_SPEED * after
							- 0.5 * params.gravity * after * after)
					check(absf(height - arc) <= SAME_ARC, "%s: tick %d lies on the parabola"
							% [label, tick])
			check(on_ramp >= 1, "%s: ticks on the ramp: %d" % [label, on_ramp])
			var land: int = run["land"]
			check(land > launch, "%s: the racer landed after the take-off" % label)
			check_eq(run["height"][land], 0.0, "%s: it lands on the route surface" % label)
			var air: float = float(land - launch) * dt
			var flight: float = ((LAUNCH_SPEED + sqrt(LAUNCH_SPEED * LAUNCH_SPEED
					+ 2.0 * params.gravity * LIP_HEIGHT)) / params.gravity)
			check(absf(air - flight) <= 1.5 * dt, "%s: the flight lasts %s s against %s s"
					% [label, air, flight])


func test_the_launch_arc_is_the_same_at_both_rates_and_in_two_runs() -> void:
	for speed: float in SPEEDS:
		var low: Dictionary = _run(60, speed, 0, {})
		var high: Dictionary = _run(120, speed, 0, {})
		check_eq(_run(60, speed, 0, {})["hashes"], low["hashes"],
				"a second run at 60 ticks/s, %s m/s" % speed)
		check_eq(_run(120, speed, 0, {})["hashes"], high["hashes"],
				"a second run at 120 ticks/s, %s m/s" % speed)
		var compared: int = 0
		for tick: int in range(low["launch"] + 1, low["land"]):
			var other: int = 2 * tick + 1
			if other < high["launch"] or other >= high["land"]:
				continue
			compared += 1
			check(absf(low["height"][tick] - high["height"][other]) <= SAME_ARC,
					"%s m/s: the heights at %s s agree" % [speed, float(tick + 1) / 60.0])
		check(compared >= 30, "%s m/s: samples compared: %d" % [speed, compared])
		var low_landing: float = float(low["land"] + 1) / 60.0
		var high_landing: float = float(high["land"] + 1) / 120.0
		check(absf(low_landing - high_landing) <= 1.0 / 60.0,
				"%s m/s: the landings at %s s and %s s lie within one tick of 60" % [speed,
				low_landing, high_landing])


func test_leaving_the_ramp_sideways_is_a_drop_and_a_jump_on_it_is_no_launch() -> void:
	for rate: int in RATES:
		for speed: float in SPEEDS:
			var label: String = "%d ticks/s, %s m/s" % [rate, speed]
			var dt: float = 1.0 / float(rate)
			# On the ramp, 4 m before the lip: a lane change to the right, or a jump.
			var press: int = floori((RAMP_LIP - 4.0 - START_S) / (speed * dt))
			var side: Dictionary = _run(rate, speed, 0, {press: InputFrame.LANE_RIGHT})
			check_eq(side["launch"], -1, "%s: no launch after a lane change off the ramp" % label)
			check(side["left"] > press, "%s: the racer left the ground beside the ramp" % label)
			check(side["land"] > side["left"], "%s: and came down on the route surface" % label)
			var jump: Dictionary = _run(rate, speed, 0, {press: InputFrame.JUMP_CONTEXT})
			check_eq(jump["launch"], -1, "%s: a jump on the ramp is no launch" % label)
			check_eq(jump["jump"], press, "%s: the jump started in the tick of the press" % label)
			check(jump["s"][jump["land"]] > RAMP_LIP, "%s: it lands beyond the lip" % label)


func test_a_racer_that_comes_down_on_the_ramp_lands_on_its_surface_and_then_takes_off() -> void:
	for rate: int in RATES:
		var label: String = "%d ticks/s" % rate
		var dt: float = 1.0 / float(rate)
		# At 12 m/s a jump covers 7.2 m: from 15 m it comes down on the ramp near 22.2 m.
		var press: int = floori((15.0 - START_S) / (12.0 * dt))
		var run: Dictionary = _run(rate, 12.0, 0, {press: InputFrame.JUMP})
		var land: int = run["land"]
		check(land > press, "%s: the racer landed" % label)
		var s: float = run["s"][land]
		check(s > RAMP_START and s < RAMP_LIP, "%s: on the ramp, at %s m" % [label, s])
		var surface: float = LIP_HEIGHT * (s - RAMP_START) / (RAMP_LIP - RAMP_START)
		check(absf(run["height"][land] - surface) <= EXACT, "%s: on its surface" % label)
		check(run["launch"] > land, "%s: and then took off at the lip" % label)


func test_a_racer_beside_the_ramp_and_a_profile_without_ramps_stay_flat() -> void:
	for rate: int in RATES:
		var beside: Dictionary = _run(rate, 18.0, 1, {})
		check_eq(beside["launch"], -1, "%d: no launch in lane 1" % rate)
		for height: float in beside["height"]:
			if height != 0.0:
				fail("%d: a racer in lane 1 left the route surface: %s" % [rate, height])
				break
	var profile: GroundProfile = GroundProfile.new()
	check_eq(profile.ramps_from_s, INF, "without ramps the span starts at INF")
	check_eq(profile.ramps_to_s, -INF, "and ends at -INF")
	check_eq(profile.ramp_under(0, 22.0, 0), null, "no ramp under any place")
	var ramps: Array[LaunchRamp] = [null, _ramp()]
	profile.set_ramps(ramps)
	check_eq(profile.get_ramps().size(), 1, "a null entry is left out")
	check_eq(profile.ramps_from_s, RAMP_START, "the span starts at the ramp")
	check_eq(profile.ramps_to_s, RAMP_LIP, "and ends at its lip")
	check_not_null(profile.ramp_under(0, RAMP_START, 0), "the start is on the ramp")
	check_eq(profile.ramp_under(0, RAMP_LIP, 0), null, "the lip is not")
	check_eq(profile.ramp_under(1, 22.0, 0), null, "another route has no ramp")
	check_eq(profile.ramp_under(0, 22.0, 1), null, "another lane has no ramp")
	profile.get_ramps().clear()
	check_eq(profile.get_ramps().size(), 1, "the list is a copy")


func test_a_ramp_with_a_problem_names_it() -> void:
	check_eq(_ramp().problems(5), PackedStringArray(), "problems of the ramp of this suite")
	var cases: Dictionary[String, String] = {
		"id": "the id must fit a reward key",
		"lip": "the lip must lie beyond the start",
		"height": "the lip must lie above the route surface",
		"speed": "the launch speed must point upward",
		"lanes": "it needs at least one lane",
		"lane": "the lane 7 does not exist",
		"nan": "must be finite numbers",
	}
	for case: String in cases:
		var ramp: LaunchRamp = _ramp()
		match case:
			"id":
				ramp.id = -1
			"lip":
				ramp.lip_s = ramp.start_s
			"height":
				ramp.lip_height_m = 0.0
			"speed":
				ramp.launch_speed_mps = 0.0
			"lanes":
				ramp.lanes = PackedInt32Array()
			"lane":
				ramp.lanes = PackedInt32Array([0, 7])
			"nan":
				ramp.lip_s = NAN
		var found: bool = false
		for problem: String in ramp.problems(5):
			found = found or problem.contains(cases[case])
		check(found, "%s: reported as '%s' in %s" % [case, cases[case], str(ramp.problems(5))])


func _ramp() -> LaunchRamp:
	var ramp: LaunchRamp = LaunchRamp.new()
	ramp.id = 1
	ramp.lanes = PackedInt32Array([0])
	ramp.start_s = RAMP_START
	ramp.lip_s = RAMP_LIP
	ramp.lip_height_m = LIP_HEIGHT
	ramp.launch_speed_mps = LAUNCH_SPEED
	return ramp


## One run of free movement from `START_S` in `lane` at a steady `speed` over a profile with the
## ramp of this suite, with presses at given ticks, until the first landing after the ramp or
## `MAX_TICKS`. Returns the positions and heights after each tick, the hashes, the params and the
## ticks of the first take-off (`launch`), jump, loss of ground and landing beyond them (-1: none).
func _run(rate: int, speed: float, lane: int, presses: Dictionary) -> Dictionary:
	var config: MovementConfig = ((load(MOVEMENT_PATH) as MovementConfig).duplicate()
			as MovementConfig)
	config.base_speed_mps = speed
	var simulation: SimulationConfig = SimulationConfig.new()
	simulation.ticks_per_second = rate
	var params: MovementParams = MovementParams.new(config, simulation)
	var integrator: MovementIntegrator = MovementIntegrator.new(params)
	var profile: GroundProfile = GroundProfile.new()
	var ramps: Array[LaunchRamp] = [_ramp()]
	profile.set_ramps(ramps)
	var state: MotionState = MotionState.new()
	state.reset_to_lane(lane, params.lane_center(lane))
	state.s = START_S
	state.forward_speed = speed
	# Packed arrays are values: they are filled here and put into the result at the end.
	var places: PackedFloat64Array = PackedFloat64Array()
	var heights: PackedFloat64Array = PackedFloat64Array()
	var hashes: PackedInt64Array = PackedInt64Array()
	var result: Dictionary = {"params": params, "launch": -1, "jump": -1, "left": -1, "land": -1}
	for tick: int in MAX_TICKS:
		var input: InputFrame = InputFrame.create(tick, presses.get(tick, 0))
		var events: int = integrator.step(state, input, 1.0, profile)
		places.append(state.s)
		heights.append(state.height)
		hashes.append(state.state_hash())
		for entry: Array in [["launch", MovementIntegrator.LAUNCHED],
				["jump", MovementIntegrator.JUMP_STARTED],
				["left", MovementIntegrator.LEFT_GROUND]]:
			if (events & entry[1]) != 0 and result[entry[0]] < 0:
				result[entry[0]] = tick
		var airborne_before: bool = (result["launch"] >= 0 or result["jump"] >= 0
				or result["left"] >= 0)
		if (events & MovementIntegrator.LANDED) != 0 and airborne_before:
			result["land"] = tick
			if result["launch"] >= 0 or state.s >= RAMP_LIP or presses.is_empty():
				break
			# A landing on the ramp: go on to the take-off; its landing is not needed.
			if result["launch"] < 0 and state.height > 0.0:
				_run_to_launch(integrator, state, profile, tick, result)
				break
	result["s"] = places
	result["height"] = heights
	result["hashes"] = hashes
	return result


func _run_to_launch(integrator: MovementIntegrator, state: MotionState, profile: GroundProfile,
		tick: int, result: Dictionary) -> void:
	for next: int in range(tick + 1, MAX_TICKS):
		var events: int = integrator.step(state, InputFrame.create(next), 1.0, profile)
		if (events & MovementIntegrator.LAUNCHED) != 0:
			result["launch"] = next
			return
