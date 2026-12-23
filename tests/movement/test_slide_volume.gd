extends "res://tests/harness/suite.gd"
## The volume of a sliding racer (01 "Baseline movement": slide duration 0.7 s; MASTER 6:
## "readable collision shape transitions"; docs/TECHNICAL_PLAN.md TD-031): the racer volume has
## its sliding height for exactly the ticks of the slide and its standing height in every other
## tick. The suite runs a racer under an overhead proxy that is long enough to cover the whole
## slide and checks, at both tick rates, in which ticks the proxy hits.
##
## The rule for a slide that ends under an overhead proxy is decided here: there is no hold
## rule. The racer stands up in the tick after the last slide tick, and a standing volume that
## overlaps the proxy at the start of that tick is hit at the share 0 of it. A second slide
## press inside the slide buffer starts a new slide in that tick and keeps the volume low.
##
## With S the ticks of a slide and a press in tick p, the volume is low in the ticks p to
## p + S - 1 and stands from tick p + S on. The racer runs d metres per tick from s = 0, so its
## front (half its length L ahead) is at L / 2 + d * t and its back at d * t - L / 2 after t
## ticks.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

## The racer runs this long before the slide press.
const PRESS_SECONDS: float = 1.0
## A run goes on this long after the slide: a hit that comes late would still be seen.
const AFTER_SECONDS: float = 3.0
const SIGN_ID: int = 21
const EPSILON: float = 0.000001
const HIT: int = MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR


func get_timeout_msec() -> int:
	return 20000


func test_the_volume_is_low_for_exactly_the_ticks_of_the_slide() -> void:
	for rate: int in Fixture.RATES:
		var note: String = Fixture.new(rate).label()
		var probe: Fixture = Fixture.new(rate)
		var press: int = probe.ticks(PRESS_SECONDS)
		var slide: int = probe.ticks(probe.config.slide_seconds)
		# The front reaches the sign in the middle of tick `press`; the sign ends well behind
		# the place where the slide ends.
		var sign: CollisionProxy = long_sign(probe, float(press) + 0.5,
				float(press + slide + probe.moment()) + 0.5)
		var last: int = press + slide + probe.ticks(AFTER_SECONDS)
		var no_slide: Dictionary = run_presses(Fixture.new(rate), sign, {}, last)
		check_eq(no_slide["hit_ticks"], PackedInt32Array([press]),
				"a racer that does not slide is hit when its front reaches the sign, %s" % note)
		check_near(first_fraction(no_slide), 0.5, EPSILON, "share of that tick, %s" % note)
		var in_time: Dictionary = run_presses(Fixture.new(rate), sign,
				{press: InputFrame.SLIDE}, last)
		check_eq(in_time["low_ticks"], ticks_from(press, slide),
				"ticks in which the volume was low, %s" % note)
		check_eq(in_time["under_ticks"], slide,
				"slide ticks at whose end a standing racer would be in the sign, %s" % note)
		check_eq(in_time["hit_ticks"], PackedInt32Array([press + slide]),
				"the sign hits in the first tick in which the racer stands again, %s" % note)
		check_eq(first_fraction(in_time), 0.0, "share of that tick, %s" % note)
		check_eq(in_time["contact_s"], in_time["s_before_hit"],
				"the contact is where the racer stood up, %s" % note)
		var both: int = MovementIntegrator.SLIDE_ENDED | MovementIntegrator.HIT_MINOR
		check_eq(int(in_time["hit_events"]) & both, both,
				"the slide ends and the sign hits in one tick, %s" % note)
		check_eq(in_time["proxy_id"], SIGN_ID, "proxy of the hit, %s" % note)
		# A slide that starts one tick earlier ends one tick earlier: the volume is not low
		# for a tick longer than the slide lasts.
		var early: Dictionary = run_presses(Fixture.new(rate), sign,
				{press - 1: InputFrame.SLIDE}, last)
		check_eq(early["low_ticks"], ticks_from(press - 1, slide),
				"ticks in which the volume was low after a press one tick earlier, %s" % note)
		check_eq(early["hit_ticks"], PackedInt32Array([press + slide - 1]),
				"tick of the hit after a press one tick earlier, %s" % note)
		check_eq(first_fraction(early), 0.0, "share of that tick, %s" % note)
		# A slide that starts one tick later is too late for the front of the racer.
		var late: Dictionary = run_presses(Fixture.new(rate), sign,
				{press + 1: InputFrame.SLIDE}, last)
		check_eq(late["hit_ticks"], PackedInt32Array([press]),
				"tick of the hit when the press comes one tick late, %s" % note)


func test_a_slide_that_ends_under_the_sign_is_hit_and_one_that_ends_beyond_it_is_clear() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var note: String = probe.label()
		var press: int = probe.ticks(PRESS_SECONDS)
		var slide: int = probe.ticks(probe.config.slide_seconds)
		var last: int = press + slide + probe.ticks(AFTER_SECONDS)
		var stands_up: float = float(press + slide)
		# The back of the racer leaves the sign half a tick before the racer stands up.
		var short_sign: CollisionProxy = long_sign(probe, float(press) + 0.5, stands_up - 0.5)
		var clear: Dictionary = run_presses(Fixture.new(rate), short_sign,
				{press: InputFrame.SLIDE}, last)
		check_eq(clear["hit_ticks"], PackedInt32Array(), "hits under the shorter sign, %s" % note)
		check_eq(clear["low_ticks"], ticks_from(press, slide),
				"ticks of the low volume, %s" % note)
		check_eq(clear["under_ticks"], slide - 1,
				"slide ticks at whose end a standing racer would be in the sign: all but the "
				+ "last, %s" % note)
		check_eq(clear["ended_ticks"], PackedInt32Array([press + slide]),
				"tick in which the slide ended, %s" % note)
		# Half a tick later: the racer stands up with its back still under the sign.
		var longer_sign: CollisionProxy = long_sign(probe, float(press) + 0.5, stands_up + 0.5)
		var hit: Dictionary = run_presses(Fixture.new(rate), longer_sign,
				{press: InputFrame.SLIDE}, last)
		check_eq(hit["hit_ticks"], PackedInt32Array([press + slide]),
				"tick of the hit under the longer sign, %s" % note)
		check_eq(first_fraction(hit), 0.0, "share of that tick, %s" % note)
		check_eq(hit["under_ticks"], slide, "slide ticks under the longer sign, %s" % note)


func test_a_second_slide_press_inside_the_buffer_keeps_the_volume_low() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var note: String = probe.label()
		var press: int = probe.ticks(PRESS_SECONDS)
		var slide: int = probe.ticks(probe.config.slide_seconds)
		var buffer: int = probe.ticks(probe.config.slide_buffer_seconds)
		var last: int = press + 2 * slide + probe.ticks(AFTER_SECONDS)
		# The sign covers two slides and a little more.
		var sign: CollisionProxy = long_sign(probe, float(press) + 0.5,
				float(press + 2 * slide + probe.moment()) + 0.5)
		check(buffer < slide, "the slide buffer is shorter than a slide, %s" % note)
		# The last tick whose press is still kept when the first slide ends.
		var kept: Dictionary = run_presses(Fixture.new(rate), sign,
				{press: InputFrame.SLIDE, press + slide - buffer: InputFrame.SLIDE}, last)
		check_eq(kept["low_ticks"], ticks_from(press, 2 * slide),
				"ticks of the low volume: two slides without a tick between them, %s" % note)
		check_eq(kept["started_ticks"], PackedInt32Array([press, press + slide]),
				"ticks in which a slide started, %s" % note)
		check_eq(kept["hit_ticks"], PackedInt32Array([press + 2 * slide]),
				"the sign hits when the racer stands up after the second slide, %s" % note)
		check_eq(first_fraction(kept), 0.0, "share of that tick, %s" % note)
		# One tick earlier the press has run out: the racer stands up under the sign.
		var expired: Dictionary = run_presses(Fixture.new(rate), sign,
				{press: InputFrame.SLIDE, press + slide - buffer - 1: InputFrame.SLIDE}, last)
		check_eq(expired["hit_ticks"], PackedInt32Array([press + slide]),
				"tick of the hit when the second press came one tick too early, %s" % note)
		check_eq(expired["low_ticks"], ticks_from(press, slide),
				"ticks of the low volume, %s" % note)


func test_a_jump_out_of_a_slide_under_the_sign_is_hit_in_its_first_tick() -> void:
	for rate: int in Fixture.RATES:
		var probe: Fixture = Fixture.new(rate)
		var note: String = probe.label()
		var press: int = probe.ticks(PRESS_SECONDS)
		var slide: int = probe.ticks(probe.config.slide_seconds)
		var jump: int = press + slide / 2
		var last: int = press + slide + probe.ticks(AFTER_SECONDS)
		var sign: CollisionProxy = long_sign(probe, float(press) + 0.5,
				float(press + slide + probe.moment()) + 0.5)
		var run: Dictionary = run_presses(Fixture.new(rate), sign,
				{press: InputFrame.SLIDE, jump: InputFrame.JUMP}, last)
		check_eq(run["hit_ticks"], PackedInt32Array([jump]), "tick of the hit, %s" % note)
		check_eq(first_fraction(run), 0.0, "share of that tick, %s" % note)
		var all: int = (MovementIntegrator.JUMP_STARTED | MovementIntegrator.SLIDE_ENDED
				| MovementIntegrator.HIT_MINOR)
		check_eq(int(run["hit_events"]) & all, all,
				"the jump starts, the slide ends and the sign hits in one tick, %s" % note)
		check_eq(run["low_ticks"], ticks_from(press, jump - press),
				"ticks of the low volume: up to the jump, %s" % note)


func test_the_sign_of_the_suite_lies_between_the_two_heights_of_the_racer() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var sign: CollisionProxy = long_sign(fx, 10.5, 20.5)
		check_eq(sign.problems(), PackedStringArray(), "problems of the sign")
		check(sign.height_min > fx.params.sliding_height
				and sign.height_min < fx.params.standing_height,
				"the underside of %s m lies between %s m and %s m" % [sign.height_min,
				fx.params.sliding_height, fx.params.standing_height])
		check(fx.moment() >= 2, "the sign reaches at least two ticks beyond a slide, %s"
				% fx.label())
		check_eq(fx.state.forward_speed, fx.params.base_speed, "the racer runs at the base speed")


## An overhead proxy over the lane of the racer, as wide and as high above the ground as the
## overhead sign of resources/obstacles/. The front of the racer reaches it `front_arrives`
## ticks after the start, and the back of the racer leaves it `back_leaves` ticks after the
## start.
func long_sign(fx: Fixture, front_arrives: float, back_leaves: float) -> CollisionProxy:
	var shape: CollisionProxy = Kit.shape(Kit.OVERHEAD_SIGN)
	var step: float = fx.config.base_speed_mps * fx.simulation.tick_seconds()
	var half_length: float = 0.5 * fx.config.racer_length_m
	var lane_lateral: float = fx.lane_center(fx.params.middle_lane())
	return Kit.box(SIGN_ID, [CollisionProxy.TAG_OVERHEAD], [
		half_length + step * front_arrives, step * back_leaves - half_length,
		lane_lateral + shape.lateral_min, lane_lateral + shape.lateral_max,
		shape.height_min, shape.height_max,
	])


## The ticks `first` to `first + count - 1`.
func ticks_from(first: int, count: int) -> PackedInt32Array:
	var ticks: PackedInt32Array = PackedInt32Array()
	for index: int in count:
		ticks.append(first + index)
	return ticks


func first_fraction(run: Dictionary) -> float:
	var fractions: PackedFloat64Array = run["fractions"]
	return fractions[0] if fractions.size() > 0 else -1.0


## Runs the ticks 0 to `last_tick` under the sign with the given presses per tick. Returns the
## ticks of the hits with their shares, the ticks in which the volume was low, the number of
## those at whose end a standing racer would overlap the sign, the ticks in which a slide
## started and ended, and of the first hit its events, proxy, contact and the place of the
## racer before that tick.
func run_presses(fx: Fixture, sign: CollisionProxy, presses: Dictionary,
		last_tick: int) -> Dictionary:
	fx.set_proxies([sign])
	var hit_ticks: PackedInt32Array = PackedInt32Array()
	var fractions: PackedFloat64Array = PackedFloat64Array()
	var low_ticks: PackedInt32Array = PackedInt32Array()
	var started_ticks: PackedInt32Array = PackedInt32Array()
	var ended_ticks: PackedInt32Array = PackedInt32Array()
	var under_ticks: int = 0
	var hit_events: int = 0
	var proxy_id: int = StepReport.NONE
	var contact_s: float = 0.0
	var s_before_hit: float = 0.0
	var box: PackedFloat64Array = Kit.own_box(sign, fx.simulation, 0)
	for tick: int in last_tick + 1:
		var s_before: float = fx.state.s
		var events: int = fx.step(presses.get(tick, 0))
		if (events & MovementIntegrator.SLIDE_STARTED) != 0:
			started_ticks.append(tick)
		if (events & MovementIntegrator.SLIDE_ENDED) != 0:
			ended_ticks.append(tick)
		if fx.state.low_profile:
			low_ticks.append(tick)
			var standing: PackedFloat64Array = Kit.volume([fx.state.s, fx.state.lateral,
					fx.state.height], fx.params, false)
			if Kit.boxes_overlap(standing, box):
				under_ticks += 1
		if (events & HIT) != 0:
			if hit_ticks.is_empty():
				hit_events = events
				proxy_id = fx.report.proxy_id
				contact_s = fx.report.contact_s
				s_before_hit = s_before
			hit_ticks.append(fx.report.tick)
			fractions.append(fx.report.contact_fraction)
	return {"hit_ticks": hit_ticks, "fractions": fractions, "low_ticks": low_ticks,
			"started_ticks": started_ticks, "ended_ticks": ended_ticks,
			"under_ticks": under_ticks, "hit_events": hit_events, "proxy_id": proxy_id,
			"contact_s": contact_s, "s_before_hit": s_before_hit}
