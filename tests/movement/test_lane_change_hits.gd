extends "res://tests/harness/suite.gd"
## Lane changes against proxies (01 "Baseline movement": "lane change sweeps physical collision,
## never teleports through hazards"; docs/TECHNICAL_PLAN.md TD-031): a change into a wall beside
## the racer, across a thin plate between two lanes, and a queued second shift into a wall two
## lanes over. Each is hit during the change, in the tick and at the place that the geometry
## gives, in both directions and at both tick rates; the racer never overlaps the proxy before
## the hit and never moves further in one tick than a lane change moves it.
##
## A lane change started in tick p moves the racer by the share (t - p) / C of the lane width
## after t - p of its C ticks. A face that lies the share f of the lane width beyond the side
## of the racer is therefore reached at p + f * C: in tick p + floor(f * C), after the share
## frac(f * C) of it, with the racer f lane widths from its lane centre.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const DIRECTIONS: PackedInt32Array = [-1, 1]
## The racer runs this long beside the proxy before the press.
const PRESS_SECONDS: float = 1.0
const RUN_SECONDS: float = 4.0
## The share of a lane change after which the side of the racer reaches the wall, and the
## plate. Times the ticks of a lane change, neither is near a whole tick at 60 or at 120 ticks
## per second; the suite checks that.
const WALL_SHARE: float = 0.45
const PLATE_SHARE: float = 0.35
const PLATE_WIDTH: float = 0.05
const WALL_ID: int = 31
const EPSILON: float = 0.000001
const BLOCKS: StringName = CollisionProxy.TAG_BLOCKS
const MAJOR: StringName = CollisionProxy.TAG_MAJOR
const HIT: int = MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR


func get_timeout_msec() -> int:
	return 20000


func test_a_change_into_a_wall_beside_the_racer_is_hit_at_the_swept_position() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in DIRECTIONS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			fx.set_proxies([wall(fx, lane, direction, WALL_SHARE, 2.0, [BLOCKS])])
			var press_tick: int = fx.ticks(PRESS_SECONDS)
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			var run: Dictionary = run_presses(fx, {press_tick: press(direction)})
			check_one_hit(run, press_tick, WALL_SHARE * float(change), note)
			check_near(run["contact_lateral"],
					fx.lane_center(lane) + float(direction) * WALL_SHARE * fx.config.lane_width_m,
					EPSILON, "lateral position of the racer at the contact, %s" % note)
			check_eq(run["event"], MovementIntegrator.HIT_MINOR, "kind of the hit, %s" % note)
			check_steps(fx, run, note)
			# The wall stands in the lane that the change led to: the change turns back.
			check_eq(fx.state.lane_from, lane, "lane at the end, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane), "lateral at the end, %s" % note)
			check(not fx.state.is_changing_lane(), "no change is running at the end, %s" % note)
			check_eq(run["completed"], 1, "lane changes completed: the one back, %s" % note)
			check_eq(run["started"], 1, "lane changes started, %s" % note)


func test_a_major_wall_stops_the_racer_at_the_contact() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in DIRECTIONS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			var proxy: CollisionProxy = wall(fx, lane, direction, WALL_SHARE, 2.0, [BLOCKS, MAJOR])
			fx.set_proxies([proxy])
			var press_tick: int = fx.ticks(PRESS_SECONDS)
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			var hit_tick: int = press_tick + floori(WALL_SHARE * float(change))
			var before: MotionState = MotionState.new()
			for tick: int in hit_tick + 1:
				before.copy_from(fx.state)
				fx.step(press(direction) if tick == press_tick else 0)
			check(fx.happened(MovementIntegrator.HIT_MAJOR), "the hit is in tick %d, %s"
					% [hit_tick, note])
			var contact: float = (fx.lane_center(lane)
					+ float(direction) * WALL_SHARE * fx.config.lane_width_m)
			check_near(fx.report.contact_lateral, contact, EPSILON, "contact lateral, %s" % note)
			# The racer is put where its volume touched the wall, not where the tick ended.
			check_eq(fx.state.lateral, fx.report.contact_lateral, "lateral of the racer, %s" % note)
			check_eq(fx.state.s, fx.report.contact_s, "s of the racer, %s" % note)
			var way: float = fx.params.base_speed * fx.params.tick_seconds
			check(fx.state.s > before.s and fx.state.s < before.s + way,
					"the contact lies inside the way of the tick, %s" % note)
			check_eq(fx.state.mode, MotionState.Mode.RECOVERING, "mode, %s" % note)
			check_eq(fx.state.forward_speed, 0.0, "forward speed, %s" % note)
			check(not fx.state.is_changing_lane(), "the lane change is over, %s" % note)
			check_eq(fx.state.lane_from, lane, "the lane nearest to the contact, %s" % note)
			var racer: PackedFloat64Array = Kit.volume([fx.state.s, fx.state.lateral,
					fx.state.height], fx.params, false)
			check(not Kit.boxes_overlap(racer, Kit.own_box(proxy, fx.simulation, fx.tick)),
					"the racer rests against the wall and not in it, %s" % note)
			# Safe placement: back in the centre of its lane, and no second hit.
			var seen: int = fx.run(fx.ticks(RUN_SECONDS))
			check_eq(seen & HIT, 0, "hits after the crash, %s" % note)
			check(seen & MovementIntegrator.PROTECTION_ENDED != 0, "the protection ends, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane), "lateral at the end, %s" % note)
			check_eq(fx.state.forward_speed, fx.params.base_speed, "speed at the end, %s" % note)


func test_a_change_across_a_thin_plate_is_hit_when_the_side_of_the_racer_reaches_it() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in DIRECTIONS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			fx.set_proxies([wall(fx, lane, direction, PLATE_SHARE, PLATE_WIDTH, [BLOCKS])])
			var press_tick: int = fx.ticks(PRESS_SECONDS)
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			var run: Dictionary = run_presses(fx, {press_tick: press(direction)})
			check_one_hit(run, press_tick, PLATE_SHARE * float(change), note)
			check_near(run["contact_lateral"],
					fx.lane_center(lane) + float(direction) * PLATE_SHARE * fx.config.lane_width_m,
					EPSILON, "lateral position of the racer at the contact, %s" % note)
			check_steps(fx, run, note)
			# The plate stands between the lanes, not in the lane that the change leads to: the
			# change goes on, and the racer passes the plate in its stumble.
			check_eq(fx.state.lane_from, lane + direction, "lane at the end, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane + direction), "lateral at the end, %s"
					% note)
			check_eq(run["completed"], 1, "lane changes completed, %s" % note)


func test_a_queued_second_shift_into_a_wall_is_hit_during_that_shift() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in DIRECTIONS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			# The wall stands two lanes over: the first change is free, the queued one is not.
			fx.set_proxies([wall(fx, lane + direction, direction, WALL_SHARE, 2.0, [BLOCKS])])
			var press_tick: int = fx.ticks(PRESS_SECONDS)
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			var run: Dictionary = run_presses(fx, {press_tick: press(direction),
					press_tick + fx.moment(): press(direction)})
			check(fx.moment() < change, "the second press comes while the first change runs, %s"
					% note)
			check_eq(run["most_queued"], 1, "shifts that waited, %s" % note)
			check_one_hit(run, press_tick + change, WALL_SHARE * float(change), note)
			check_near(run["contact_lateral"], fx.lane_center(lane + direction)
					+ float(direction) * WALL_SHARE * fx.config.lane_width_m, EPSILON,
					"lateral position of the racer at the contact, %s" % note)
			check_steps(fx, run, note)
			# The first change was made; the second turned back to where it started.
			check_eq(fx.state.lane_from, lane + direction, "lane at the end, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane + direction), "lateral at the end, %s"
					% note)
			check_eq(run["started"], 2, "lane changes started, %s" % note)
			check_eq(run["completed"], 2, "lane changes completed, %s" % note)


func test_a_hit_in_the_last_tick_of_a_change_sends_the_racer_all_the_way_back() -> void:
	for rate: int in Fixture.RATES:
		for direction: int in DIRECTIONS:
			var fx: Fixture = Fixture.new(rate)
			var note: String = "to the %s, %s" % ["right" if direction > 0 else "left", fx.label()]
			var lane: int = fx.params.middle_lane()
			var change: int = fx.ticks(fx.config.lane_change_seconds)
			# The side of the racer reaches the wall in the middle of the last tick of the change.
			var share: float = (float(change) - 0.5) / float(change)
			fx.set_proxies([wall(fx, lane, direction, share, 2.0, [BLOCKS])])
			var press_tick: int = fx.ticks(PRESS_SECONDS)
			# A second press is queued behind the change; the hit drops it.
			var run: Dictionary = run_presses(fx, {press_tick: press(direction),
					press_tick + fx.moment(): press(direction)})
			check_one_hit(run, press_tick, share * float(change), note)
			check_eq(run["hit_tick"], press_tick + change - 1, "the hit is in the tick in which "
					+ "the change completes, %s" % note)
			var both: int = (MovementIntegrator.LANE_CHANGE_COMPLETED
					| MovementIntegrator.LANE_CHANGE_STARTED | MovementIntegrator.HIT_MINOR)
			check_eq(int(run["hit_events"]) & both, both,
					"the change completes and the change back starts with the hit, %s" % note)
			check_steps(fx, run, note)
			check_eq(fx.state.lane_from, lane, "lane at the end, %s" % note)
			check_eq(fx.state.lateral, fx.lane_center(lane), "lateral at the end, %s" % note)
			check_eq(fx.state.queued_shift_count, 0, "shifts that still wait, %s" % note)
			check_eq(run["started"], 2, "lane changes started: there and back, %s" % note)
			check_eq(run["completed"], 2, "lane changes completed: there and back, %s" % note)


func test_the_shares_of_this_suite_do_not_sit_on_a_whole_tick() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var change: float = float(fx.ticks(fx.config.lane_change_seconds))
		for share: float in [WALL_SHARE, PLATE_SHARE]:
			var moment: float = share * change
			check(absf(moment - roundf(moment)) >= 0.15, "a share of %s is %s ticks, %s"
					% [share, moment, fx.label()])
		# The wall leaves the racer room in its own lane, and the plate lies between the lanes.
		var free: float = fx.config.lane_width_m - fx.config.racer_width_m
		check(WALL_SHARE * fx.config.lane_width_m < free, "the wall stands in the next lane")
		check((PLATE_SHARE * fx.config.lane_width_m + PLATE_WIDTH) < free,
				"the plate does not reach into the next lane's racer")


func press(direction: int) -> int:
	return InputFrame.LANE_RIGHT if direction > 0 else InputFrame.LANE_LEFT


## A blocker along the whole run beside lane `lane`, on the side `direction`: its near face
## lies the share `share` of a lane width beyond the side of a racer in the centre of that lane,
## and it is `width` wide.
func wall(fx: Fixture, lane: int, direction: int, share: float, width: float,
		tags: Array[StringName]) -> CollisionProxy:
	var near: float = (fx.lane_center(lane) + float(direction)
			* (0.5 * fx.config.racer_width_m + share * fx.config.lane_width_m))
	var far: float = near + float(direction) * width
	return Kit.box(WALL_ID, tags, [-10.0, 400.0, minf(near, far), maxf(near, far), 0.0, 3.0])


## Runs `RUN_SECONDS` with the given presses per tick. Returns the first hit as the report
## gave it, the number of hits, how often a lane change started and completed, the most
## shifts that waited at once, the largest lateral step of one tick, and the ticks before the
## hit at whose end the racer overlapped the proxy.
func run_presses(fx: Fixture, presses: Dictionary) -> Dictionary:
	var run: Dictionary = {"hits": 0, "hit_tick": -1, "fraction": -1.0, "contact_lateral": 0.0,
			"event": 0, "hit_events": 0, "started": 0, "completed": 0, "most_queued": 0,
			"largest_step": 0.0, "overlaps_before": 0, "lateral_after_hit": 0.0}
	var proxy_count: int = fx.hazards.size()
	for tick: int in fx.ticks(RUN_SECONDS):
		var lateral_before: float = fx.state.lateral
		var events: int = fx.step(presses.get(tick, 0))
		run["largest_step"] = maxf(run["largest_step"], absf(fx.state.lateral - lateral_before))
		run["most_queued"] = maxi(run["most_queued"], fx.state.queued_shift_count)
		if (events & MovementIntegrator.LANE_CHANGE_STARTED) != 0:
			run["started"] = int(run["started"]) + 1
		if (events & MovementIntegrator.LANE_CHANGE_COMPLETED) != 0:
			run["completed"] = int(run["completed"]) + 1
		if (events & HIT) != 0:
			run["hits"] = int(run["hits"]) + 1
			if int(run["hits"]) == 1:
				run["hit_tick"] = fx.report.tick
				run["fraction"] = fx.report.contact_fraction
				run["contact_lateral"] = fx.report.contact_lateral
				run["event"] = events & HIT
				run["hit_events"] = events
				run["lateral_after_hit"] = fx.state.lateral
		elif int(run["hits"]) == 0:
			var racer: PackedFloat64Array = Kit.volume([fx.state.s, fx.state.lateral,
					fx.state.height], fx.params, fx.state.low_profile)
			for index: int in proxy_count:
				if Kit.boxes_overlap(racer, fx.hazards.box_at(index, fx.tick)):
					run["overlaps_before"] = int(run["overlaps_before"]) + 1
	return run


## One hit, in the tick and at the share of it that `moment` gives: the time in ticks from
## the start of tick `from_tick` after which the side of the racer reaches the proxy.
func check_one_hit(run: Dictionary, from_tick: int, moment: float, note: String) -> void:
	check_eq(run["hits"], 1, "hits of the run, %s" % note)
	check_eq(run["hit_tick"], from_tick + floori(moment), "tick of the hit, %s" % note)
	check_near(run["fraction"], moment - floorf(moment), EPSILON,
			"share of the tick after which the volumes met, %s" % note)
	check_eq(run["overlaps_before"], 0,
			"ticks before the hit that ended with the racer in the proxy, %s" % note)


## The racer never moves further across the route in one tick than a lane change moves it,
## and the tick of the hit ends no further than that beyond the contact.
func check_steps(fx: Fixture, run: Dictionary, note: String) -> void:
	var change: int = fx.ticks(fx.config.lane_change_seconds)
	var one_step: float = fx.config.lane_width_m / float(change)
	check(float(run["largest_step"]) <= one_step + EPSILON,
			"largest lateral step of a tick: %s of %s m, %s"
			% [run["largest_step"], one_step, note])
	var beyond: float = absf(float(run["lateral_after_hit"]) - float(run["contact_lateral"]))
	check(beyond <= one_step + EPSILON,
			"way of the racer beyond the contact at the end of that tick: %s m, %s"
			% [beyond, note])
