extends "res://tests/harness/suite.gd"
## "Every hazard leaves a safe option at 12 and at 18 m/s" (task `01-race-simulation`, item 2),
## shown on the greybox course by running into every hazard: for each proxy of the course a
## racer starts `APPROACH_SECONDS` before it, in its lane and at full speed, and is driven past
## it by the recording pilot (tests/race/recording_pilot.gd) with its plain settings: jump a
## low barricade and the gap, slide under an overhead sign, change lane for a blocker. The
## verdict is the one of the integrator: no hit and no fall on the way, in any of the runs.
##
## A racer that runs through the reach of the scheduled blocker meets it at another place in
## every race, so the runs that touch that reach are made from `PHASES` different ticks of its
## schedule. The speed is the base speed of the tunables, set to 12 and to 18 m/s; every run
## is made at 60 and at 120 ticks per second.
##
## The suite also checks the facts of the course that the runs rest on: every row leaves a
## lane free, and the rows lie so far apart that a racer at the speed cap has the time for two
## lane changes between two of them.
##
## The marked launch (docs/TECHNICAL_PLAN.md TD-050) is part of the ground of every run, as in
## a race, and it gets runs of its own: in each lane of its ramp a racer starts
## `APPROACH_SECONDS` before the ramp, takes off at the lip, lands, and is driven past the first
## proxy of that lane beyond the lip, with no press for the launch.

const Kit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")

const APPROACH_SECONDS: float = 1.0
## A run ends when the racer is this far beyond the reach of its proxy.
const BEYOND_M: float = 3.0
const PHASES: int = 8
const PILOT_SEED: int = 20261224
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## A run that has not passed its proxy after this many times the expected ticks has failed.
const PATIENCE: int = 3


## About 420 short runs with the pilot.
func get_timeout_msec() -> int:
	return 30000


func test_every_hazard_can_be_passed_from_its_own_lane_at_the_base_speed() -> void:
	var movement: MovementConfig = Kit.load_movement()
	check_eq(movement.base_speed_mps, 12.0, "the base speed of the tunables")
	check_every_hazard(movement.base_speed_mps)


func test_every_hazard_can_be_passed_from_its_own_lane_at_the_speed_cap() -> void:
	var movement: MovementConfig = Kit.load_movement()
	check_eq(movement.speed_cap_mps, 18.0, "the speed cap of the tunables")
	check_every_hazard(movement.speed_cap_mps)


func test_the_rows_leave_room_for_two_lane_changes_at_the_speed_cap() -> void:
	var course: RaceCourse = Kit.load_course()
	var movement: MovementConfig = Kit.load_movement()
	var proxies: Array[CollisionProxy] = course.build_proxies()
	# Per row: where the reach of its proxies starts and ends.
	var starts: Dictionary[int, float] = {}
	var ends: Dictionary[int, float] = {}
	for proxy: CollisionProxy in proxies:
		var row: int = proxy.id / RaceCourse.ROW_ID_STEP - 1
		starts[row] = minf(starts.get(row, INF), proxy.s_min)
		ends[row] = maxf(ends.get(row, -INF), proxy.s_max)
	var needed: float = (2.0 * movement.lane_change_seconds * movement.speed_cap_mps
			+ movement.racer_length_m)
	var scheduled_rows: int = 0
	for row: int in course.row_s.size():
		check(course.row_cells[row].contains(RaceCourse.FREE_CELL),
				"row %d leaves a lane free" % row)
		if row == 0:
			continue
		var room: float = float(starts[row]) - float(ends[row - 1])
		if course.row_cells[row].contains("T") or course.row_cells[row - 1].contains("T"):
			# The scheduled blocker rests 4 m behind the row before it and moves through that
			# row and the one before: its lane is left before its reach starts.
			scheduled_rows += 1
			continue
		check(room >= needed, "room between row %d and row %d: %s m, needed %s m"
				% [row - 1, row, room, needed])
	check_eq(scheduled_rows, 2, "rows next to the scheduled blocker that were left out")


## Runs into every proxy of the course and over every marked launch at the given speed, at both
## tick rates.
func check_every_hazard(speed: float) -> void:
	for rate: int in Kit.RATES:
		var course: RaceCourse = Kit.load_course()
		var simulation: SimulationConfig = Kit.load_simulation(rate)
		var params: MovementParams = MovementParams.new(Kit.load_movement(speed), simulation)
		var integrator: MovementIntegrator = MovementIntegrator.new(params)
		var proxies: Array[CollisionProxy] = course.build_proxies()
		var field: HazardField = HazardField.new(proxies, simulation)
		var pilot: Pilot = Pilot.new(course, params, PILOT_SEED)
		var ground: GroundProfile = course_ground(course)
		var scheduled: Array[CollisionProxy] = []
		for proxy: CollisionProxy in proxies:
			if proxy.schedule != null:
				scheduled.append(proxy)
		var runs: int = 0
		var phased: int = 0
		var failures: PackedStringArray = PackedStringArray()
		for proxy: CollisionProxy in proxies:
			var from_s: float = RaceCourse.reach_start(proxy) - speed * APPROACH_SECONDS
			var to_s: float = RaceCourse.reach_end(proxy) + BEYOND_M
			# The ticks from which the run starts: one, or `PHASES` spread over the schedule
			# of a moving proxy whose reach the run touches.
			var first_ticks: PackedInt32Array = PackedInt32Array([0])
			for mover: CollisionProxy in scheduled:
				if RaceCourse.reach_start(mover) < to_s and RaceCourse.reach_end(mover) > from_s:
					var period: int = 2 * mover.schedule.travel_ticks(simulation)
					first_ticks = PackedInt32Array()
					for phase: int in PHASES:
						first_ticks.append(mover.schedule.start_tick(simulation)
								+ phase * period / PHASES)
					phased += 1
			var lane: int = params.nearest_lane(0.5 * (proxy.lateral_min + proxy.lateral_max))
			for first_tick: int in first_ticks:
				runs += 1
				var harm: String = run_past(course, params, integrator, field, pilot, ground,
						lane, from_s, to_s, first_tick)
				if harm != "":
					failures.append("proxy %d (%s) from tick %d: %s" % [proxy.id,
							proxy.kind_tag(), first_tick, harm])
		var launch_runs: int = 0
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			var ramp: LaunchRamp = launch.ramp
			for lane: int in ramp.lanes:
				var from_s: float = ramp.start_s - speed * APPROACH_SECONDS
				var to_s: float = maxf(launch.landing_end_s,
						first_reach_end_beyond(course, params, lane, ramp.lip_s)) + BEYOND_M
				launch_runs += 1
				var harm: String = run_past(course, params, integrator, field, pilot, ground,
						lane, from_s, to_s, 0, ramp.id)
				if harm != "":
					failures.append("launch %d in lane %d: %s" % [ramp.id, lane, harm])
		var note: String = "at %s m/s and %d ticks per second" % [speed, rate]
		for failure: String in failures:
			fail("%s, %s" % [failure, note])
		check_eq(failures.size(), 0, "hazards without a safe option, %s" % note)
		check(phased >= 3, "proxies whose runs touch the scheduled blocker: %d" % phased)
		check_eq(runs, proxies.size() + phased * (PHASES - 1), "runs, %s" % note)
		check_eq(launch_runs, 1, "runs over the one marked launch of the greybox, %s" % note)


## The ramps of the marked launches of the course in a profile, as a race hands them to the
## movement.
func course_ground(course: RaceCourse) -> GroundProfile:
	var ramps: Array[LaunchRamp] = []
	for launch: LaunchOpportunity in course.opportunity_set.launches:
		ramps.append(launch.ramp)
	var ground: GroundProfile = GroundProfile.new()
	ground.set_ramps(ramps)
	return ground


## Where the reach of the first proxy of `lane` that starts beyond `s` ends; `s` if there is
## none.
func first_reach_end_beyond(course: RaceCourse, params: MovementParams, lane: int,
		s: float) -> float:
	var first_start: float = INF
	var end: float = s
	for proxy: CollisionProxy in course.build_proxies():
		var start: float = RaceCourse.reach_start(proxy)
		if (params.nearest_lane(0.5 * (proxy.lateral_min + proxy.lateral_max)) == lane
				and start > s and start < first_start):
			first_start = start
			end = RaceCourse.reach_end(proxy)
	return end


## One racer from `from_s` in `lane` to `to_s`, driven by the pilot, which starts anew for the
## run, over the ground of the course with its ramps. Returns what went wrong; an empty text if
## the racer passed without a hit and without a fall. With `launch_id` at or above 0 (the run
## over that launch, the only ramp in its lane) the racer must take off on the way.
func run_past(course: RaceCourse, params: MovementParams, integrator: MovementIntegrator,
		field: HazardField, pilot: Pilot, ground: GroundProfile, lane: int, from_s: float,
		to_s: float, first_tick: int, launch_id: int = -1) -> String:
	var state: MotionState = MotionState.new()
	state.reset_to_lane(lane, params.lane_center(lane))
	state.s = from_s
	state.forward_speed = params.base_speed
	if field.overlap_at(0, first_tick, state.s, state.lateral, 0.0, 0.5 * params.racer_length,
			0.5 * params.racer_width, params.standing_height) != HazardField.NONE:
		return "the run starts inside a proxy"
	pilot.restart(PILOT_SEED)
	var report: StepReport = StepReport.new()
	var expected_ticks: int = ceili((to_s - from_s) / (params.base_speed * params.tick_seconds))
	var launched: bool = false
	for index: int in PATIENCE * expected_ticks:
		var tick: int = first_tick + index
		var input: InputFrame = InputFrame.create(tick, pilot.decide(state), 0)
		var events: int = integrator.step_on_course(state, input, 1.0, tick, field,
				course.anchors, report, ground)
		if (events & HARM) != 0:
			return "harmed by proxy %d at %s m in tick %d" % [report.proxy_id, state.s, tick]
		launched = launched or (events & MovementIntegrator.LAUNCHED) != 0
		if state.s >= to_s:
			if launch_id >= 0 and not launched:
				return "the racer passed without taking off from the ramp"
			return ""
	return "the racer did not get past it: it stands at %s m" % state.s
