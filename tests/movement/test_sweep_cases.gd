extends "res://tests/harness/suite.gd"
## The swept collision against hand-computed cases (docs/TECHNICAL_PLAN.md TD-004 item 6, first
## part, and TD-032): for a low barricade, an overhead sign, a full blocker and a blocker on a
## linear schedule the suite derives from the tunables, by the formulas below, the last tick in
## which the avoiding action can start ("the last safe initiation", 01 "Perfect actions") and
## the tick of the hit that follows an action started one tick later ("Too-late attempts
## collide normally"). Then it runs both and compares. Every case runs at 12 and at 18 m/s and
## at 60 and at 120 ticks per second, with the shapes of resources/obstacles/.
##
## Time is counted in ticks from the start of tick 0, as a number with a fraction: the racer
## starts at s = 0 and moves d = speed * tick length per tick, so its front (half a racer
## length ahead of s) reaches a face at `face` after t_in = (face - L / 2) / d ticks. A hit at
## t_in happens in tick floor(t_in), after the share frac(t_in) of that tick.
##   Low barricade of height h: a jump started in tick p has the height of the parabola sample
##   j after j ticks, and moves in a straight line between two samples. It is above h from
##   p + a on, with a = j + (h - h_j) / (h_j+1 - h_j) for the j with h_j < h <= h_j+1.
##   Last safe tick: floor(t_in - a).
##   Overhead sign: the volume is low from the start of the tick of the slide press.
##   Last safe tick: floor(t_in).
##   Full blocker of half width B in the racer's lane: a lane change started in tick p moves
##   the racer G * (t - p) / C across the route (lane width G, C ticks). The racer of width W
##   is clear of the blocker after the share f = (B + W / 2) / G of the change.
##   Last safe tick: floor(t_in - f * C).
##   Blocker on a linear schedule that starts in tick T and then moves e per tick against the
##   racer: t_in = (face - L / 2 + e * T) / (d + e), and the lane change as above.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const SPEEDS: PackedFloat64Array = [12.0, 18.0]
## The racer runs this long before it reaches the proxy; a scheduled proxy has then moved for
## half of that time.
const APPROACH_SECONDS: float = 1.0
## The run goes on this long after the hit time: jump, slide and lane change have ended by
## then and the racer is past the proxy.
const AFTER_SECONDS: float = 1.0
const PROXY_ID: int = 77
## The shares of a tick at which the placement lets the racer arrive, and the least distance
## from a whole tick that the arrival and the last safe moment must keep. A case that sits on
## a whole tick would be decided by rounding errors and not by the rule.
const SHARES: PackedFloat64Array = [0.5, 0.25, 0.75]
const MARGIN: float = 0.15
const EPSILON: float = 0.000001
const HIT: int = MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR


func get_timeout_msec() -> int:
	return 20000


func test_a_low_barricade_is_cleared_by_a_jump_that_starts_in_time() -> void:
	for rate: int in Fixture.RATES:
		for speed: float in SPEEDS:
			var fx: Fixture = Fixture.new(rate)
			var shape: CollisionProxy = Kit.shape(Kit.LOW_BARRICADE)
			var rise: float = rise_ticks(fx, shape.height_max)
			var case: Dictionary = placed_case(fx, speed, shape, rise, 0.0, 0)
			case["press"] = InputFrame.JUMP
			case["started"] = MovementIntegrator.JUMP_STARTED
			case["event"] = MovementIntegrator.HIT_MINOR
			check(rise > 1.0, "the jump needs more than a tick to rise above the barricade: %s"
					% rise)
			check_case(rate, speed, case, "low barricade")


func test_an_overhead_sign_is_cleared_by_a_slide_that_starts_in_time() -> void:
	for rate: int in Fixture.RATES:
		for speed: float in SPEEDS:
			var fx: Fixture = Fixture.new(rate)
			var shape: CollisionProxy = Kit.shape(Kit.OVERHEAD_SIGN)
			check(shape.height_min > fx.params.sliding_height
					and shape.height_min < fx.params.standing_height,
					"the underside of the sign lies between the two heights of the racer")
			var case: Dictionary = placed_case(fx, speed, shape, 0.0, 0.0, 0)
			case["press"] = InputFrame.SLIDE
			case["started"] = MovementIntegrator.SLIDE_STARTED
			case["event"] = MovementIntegrator.HIT_MINOR
			check_case(rate, speed, case, "overhead sign")


func test_a_full_blocker_is_cleared_by_a_lane_change_that_starts_in_time() -> void:
	for rate: int in Fixture.RATES:
		for speed: float in SPEEDS:
			var fx: Fixture = Fixture.new(rate)
			var shape: CollisionProxy = Kit.shape(Kit.FULL_BLOCKER)
			var case: Dictionary = placed_case(fx, speed, shape, lane_lead(fx, shape), 0.0, 0)
			case["press"] = InputFrame.LANE_RIGHT
			case["started"] = MovementIntegrator.LANE_CHANGE_STARTED
			case["event"] = MovementIntegrator.HIT_MINOR
			check_case(rate, speed, case, "full blocker")


func test_a_blocker_on_a_schedule_is_cleared_by_a_lane_change_that_starts_in_time() -> void:
	for rate: int in Fixture.RATES:
		for speed: float in SPEEDS:
			var fx: Fixture = Fixture.new(rate)
			var shape: CollisionProxy = Kit.shape(Kit.SCHEDULED_BLOCKER)
			var plan: ProxySchedule = shape.schedule
			# From the tunables of the schedule: its first tick, and its way per tick.
			var first: int = roundi(plan.start_seconds * float(rate))
			var way: int = fx.ticks(plan.travel_seconds)
			var per_tick: float = -plan.delta_s / float(way)
			check(per_tick > 0.0 and plan.delta_lateral == 0.0 and plan.delta_height == 0.0,
					"the blocker of the data moves against the racer and nowhere else")
			var case: Dictionary = placed_case(fx, speed, shape, lane_lead(fx, shape), per_tick,
					first)
			case["press"] = InputFrame.LANE_LEFT
			case["started"] = MovementIntegrator.LANE_CHANGE_STARTED
			case["event"] = MovementIntegrator.HIT_MAJOR
			var arrival: float = case["arrival"]
			check(arrival > float(first) + 1.0 and arrival < float(first + way),
					"the blocker is on its way when the racer meets it: tick %s of %d to %d"
					% [arrival, first, first + way])
			check_case(rate, speed, case, "scheduled blocker")


func test_the_formula_of_the_jump_gives_the_samples_of_the_integrator() -> void:
	# The formula of this suite and the integrator must mean the same parabola.
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var air: int = fx.ticks(fx.config.jump_air_seconds)
		var worst: float = 0.0
		fx.step(InputFrame.JUMP)
		for done: int in range(1, air):
			worst = maxf(worst, absf(fx.state.height - sample(fx, done)))
			fx.step()
		check(worst < 0.000000001, "largest difference to the formula: %s m, %s"
				% [worst, fx.label()])
		check(fx.happened(MovementIntegrator.LANDED), "the jump lands after its ticks, %s"
				% fx.label())


## Runs the case twice: with the action in the last safe tick, and one tick later.
func check_case(rate: int, speed: float, case: Dictionary, what: String) -> void:
	var note: String = "%s at %s m/s and %d ticks per second" % [what, speed, rate]
	var arrival: float = case["arrival"]
	var last_safe: int = case["last_safe"]
	var hit_tick: int = floori(arrival)
	if not check(arrival > 0.0 and last_safe >= 0, "a place was found for the %s" % note):
		return
	check(distance_to_whole(arrival) >= MARGIN
			and distance_to_whole(arrival - float(case["lead"])) >= MARGIN,
			"the case does not sit on a whole tick: arrival %s, lead %s, %s"
			% [arrival, case["lead"], note])
	var in_time: Dictionary = run_case(rate, speed, case, last_safe)
	check_eq(in_time["hit_tick"], -1, "tick of a hit with the action in tick %d, the last safe "
			% last_safe + "one, %s" % note)
	check_eq(in_time["start_tick"], last_safe, "tick in which the action started, %s" % note)
	check_eq(in_time["spent"], MotionState.NO_PROXY, "proxy that the state remembers, %s" % note)
	check(in_time["past"], "the racer has passed the proxy at the end of the run, %s" % note)
	var late: Dictionary = run_case(rate, speed, case, last_safe + 1)
	check_eq(late["hit_tick"], hit_tick, "tick of the hit with the action in tick %d, %s"
			% [last_safe + 1, note])
	check_eq(late["proxy_id"], PROXY_ID, "proxy of the hit, %s" % note)
	check_eq(late["event"], case["event"], "kind of the hit, %s" % note)
	check_near(late["fraction"], arrival - float(hit_tick), EPSILON,
			"share of the tick after which the volumes met, %s" % note)
	check_near(late["contact_s"], float(case["step"]) * arrival, EPSILON,
			"position of the racer at the contact, %s" % note)


## One run of a case with the action pressed in `press_tick`. Returns the tick of the first
## hit (-1: none) with what the report said, the tick in which the action started, the proxy
## that the state remembers, and whether the racer is past the proxy at the end.
func run_case(rate: int, speed: float, case: Dictionary, press_tick: int) -> Dictionary:
	var fx: Fixture = Fixture.new(rate)
	var proxy: CollisionProxy = case["proxy"]
	fx.set_proxies([proxy])
	fx.hold_speed(speed)
	var result: Dictionary = {"hit_tick": -1, "start_tick": -1, "proxy_id": -1, "event": 0,
			"fraction": -1.0, "contact_s": -1.0}
	var total: int = floori(float(case["arrival"])) + fx.ticks(AFTER_SECONDS)
	for tick: int in total:
		var events: int = fx.step(int(case["press"]) if tick == press_tick else 0)
		if (events & int(case["started"])) != 0 and int(result["start_tick"]) < 0:
			result["start_tick"] = tick
		if (events & HIT) != 0:
			result["hit_tick"] = fx.report.tick
			result["proxy_id"] = fx.report.proxy_id
			result["event"] = events & HIT
			result["fraction"] = fx.report.contact_fraction
			result["contact_s"] = fx.report.contact_s
			break
	result["spent"] = fx.state.spent_proxy_id
	var last: PackedFloat64Array = Kit.own_box(proxy, fx.simulation, fx.tick)
	result["past"] = fx.state.s - 0.5 * fx.params.racer_length > last[1]
	return result


## Places the shape in the lane of the racer so that the front of the racer reaches its near
## face `APPROACH_SECONDS` and a share of a tick after the start. `lead` is the time in ticks
## that the avoiding action needs before that moment; `per_tick` and `first` describe a
## schedule against the racer (0 for a proxy that rests). Returns the placed proxy, the
## arrival by the formula of the header, the last safe tick, the lead, and the way of the
## racer per tick.
func placed_case(fx: Fixture, speed: float, shape: CollisionProxy, lead: float,
		per_tick: float, first: int) -> Dictionary:
	var step: float = speed * fx.simulation.tick_seconds()
	var half_length: float = 0.5 * fx.config.racer_length_m
	var lane_lateral: float = fx.lane_center(fx.params.middle_lane())
	var case: Dictionary = {"arrival": -1.0, "last_safe": -1, "lead": lead, "step": step}
	for share: float in SHARES:
		var wanted: float = float(fx.ticks(APPROACH_SECONDS)) + share
		if distance_to_whole(wanted - lead) < MARGIN:
			continue
		# Where the near face must be authored for that arrival: the racer covers step * t,
		# and the proxy comes per_tick * (t - first) towards it.
		var face: float = half_length + step * wanted + per_tick * (wanted - float(first))
		var proxy: CollisionProxy = shape.placed(PROXY_ID, face - shape.s_min, lane_lateral)
		# The formula of the header, from the proxy as it is placed.
		var arrival: float = ((proxy.s_min - half_length + per_tick * float(first))
				/ (step + per_tick))
		case["proxy"] = proxy
		case["arrival"] = arrival
		case["last_safe"] = floori(arrival - lead)
		break
	return case


## The time in ticks after which a jump has risen above `top`: the header's `a`.
func rise_ticks(fx: Fixture, top: float) -> float:
	var air: int = fx.ticks(fx.config.jump_air_seconds)
	for done: int in air:
		var low: float = sample(fx, done)
		var high: float = sample(fx, done + 1)
		if low < top and top <= high:
			return float(done) + (top - low) / (high - low)
	return -1.0


## Height of a jump after `done` ticks: the parabola through the apex of the tunables that is
## back on the surface after the air time in whole ticks.
func sample(fx: Fixture, done: int) -> float:
	var share: float = float(done) / float(fx.ticks(fx.config.jump_air_seconds))
	return 4.0 * fx.config.jump_apex_m * share * (1.0 - share)


## The time in ticks after which a lane change has moved the racer clear of a blocker that
## stands in its lane: the header's f * C.
func lane_lead(fx: Fixture, shape: CollisionProxy) -> float:
	var half_block: float = 0.5 * (shape.lateral_max - shape.lateral_min)
	var share: float = (half_block + 0.5 * fx.config.racer_width_m) / fx.config.lane_width_m
	return share * float(fx.ticks(fx.config.lane_change_seconds))


func distance_to_whole(value: float) -> float:
	return absf(value - roundf(value))
