extends "res://tests/harness/suite.gd"
## No tunnelling (docs/TECHNICAL_PLAN.md TD-004 item 2, TD-031 and risk TR-01): at least 10,000
## seeded random cases per tick rate in which one racer and one proxy move for a twentieth of
## a second. The racer runs at up to the speed cap of 18 m/s, with a lane change, a jump or a
## slide in progress; the proxy is as thin as 0.05 m and moves at up to 30 m/s against the
## racer. Each case is stepped by the integrator and compared, tick by tick, with a reference
## that this suite computes on its own from the positions of a second racer that moves freely:
## `reference_entry` of hazard_kit.gd cuts the tick at the moments at which two faces pass each
## other and tests the resting boxes for overlapping ranges in the middle of every piece.
##
## Every case whose paths intersect must report a hit in the tick of the first intersection, and
## no case may report a hit without one. The suite also counts the hits in which the volumes
## overlap neither at the start nor at the end of the tick: a test of resting volumes at the
## ticks alone would miss exactly those.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")

const SEED: int = 20261223
const CASES: int = 10000
## The parts of the cases of a rate that are stepped side by side (`random_case_tally`).
const PARTS: int = 12
## The least number of cases that the task asks for per tick rate.
const REQUIRED_CASES: int = 10000
const WINDOW_SECONDS: float = 0.05
## The limits of the cases: the thinnest proxy and the fastest proxy against the racer.
const THINNEST: float = 0.05
const FASTEST: float = 30.0
## Times of one way of a schedule: each is a whole number of ticks at 60 and at 120 ticks per
## second, so the speed of the proxy is the same at both rates.
const TRAVEL_SECONDS: PackedFloat64Array = [0.05, 0.1, 0.25, 0.5, 1.0]
const START_SECONDS: PackedFloat64Array = [0.0, 0.05, 0.25]
## The first tick of a case lies in this time. The proxy of a case at the three limits moves for
## all of it, so it moves through the whole window of its case.
const LIMIT_TRAVEL_SECONDS: float = 1.0
const PROXY_ID: int = 9
const FORMULA_CASES: int = 600
## A case of the formula test whose contact lies this close to a whole tick is drawn again:
## rounding, and not the rule, would decide its tick.
const WHOLE_TICK_MARGIN: float = 0.02
const MOMENT_EPSILON: float = 0.000000001
const EPSILON: float = 0.000001
const BLOCKS: StringName = CollisionProxy.TAG_BLOCKS
const MAJOR: StringName = CollisionProxy.TAG_MAJOR
const HIT: int = MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
const TALLY_KEYS: PackedStringArray = [
	"hits", "misses", "missed", "false_hits", "wrong_moment", "wrong_report", "diverged",
	"swept_only", "at_start", "lane_changes", "jumps", "slides", "lane_change_hits", "jump_hits",
	"slide_hits", "at_cap", "thin", "fastest", "all_limits", "all_limit_hits", "scheduled",
	"major_hits", "later_tick_hits", "asked",
]

## The counts of the random cases by rate, made once per run (`tally_of`). No test writes them.
static var _tallies: Dictionary[int, Dictionary] = {}


## 10,000 cases take a few seconds per rate.
func get_timeout_msec() -> int:
	return 90000


func test_the_reference_decides_hand_made_cases() -> void:
	# A box of 0.5 m that moves 2 m along the route, and a plate of 1/16 m in its way. All
	# numbers are sums of powers of two, so the moments are exact.
	var from: PackedFloat64Array = [0.0, 0.5, -0.25, 0.25, 0.0, 1.75]
	var to: PackedFloat64Array = [2.0, 2.5, -0.25, 0.25, 0.0, 1.75]
	var plate: PackedFloat64Array = [1.0, 1.0625, -1.0, 1.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, to, plate, plate), 0.25,
			"the front reaches the plate after a quarter of the tick")
	check(not Kit.boxes_overlap(from, plate) and not Kit.boxes_overlap(to, plate),
			"the box overlaps the plate neither before nor after the tick")
	var beside: PackedFloat64Array = [1.0, 1.0625, 0.25, 1.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, to, beside, beside), Kit.NO_ENTRY,
			"a plate whose side only touches the side of the box")
	var above: PackedFloat64Array = [1.0, 1.0625, -1.0, 1.0, 1.75, 3.0]
	check_eq(Kit.reference_entry(from, to, above, above), Kit.NO_ENTRY,
			"a plate whose underside only touches the top of the box")
	var inside: PackedFloat64Array = [0.25, 0.3125, -1.0, 1.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, to, inside, inside), 0.0, "a plate inside the box")
	var ahead: PackedFloat64Array = [2.5, 2.5625, -1.0, 1.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, to, ahead, ahead), Kit.NO_ENTRY,
			"a plate that the front only touches at the end of the tick")
	# The plate comes 2 m towards the box while the box moves 2 m: they close 4 m per tick.
	var oncoming_from: PackedFloat64Array = [3.5, 3.5625, -1.0, 1.0, 0.0, 3.0]
	var oncoming_to: PackedFloat64Array = [1.5, 1.5625, -1.0, 1.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, to, oncoming_from, oncoming_to), 0.75,
			"an oncoming plate, 3 m ahead of the front")
	# The box also moves 1 m to the right. It is beside the plate while it passes it along the
	# route (from 0.25 to 0.53125 of the tick) and in its lateral range only from 0.5 on, where
	# 0.5 lies inside that time: they meet at 0.5.
	var sideways_to: PackedFloat64Array = [2.0, 2.5, 0.75, 1.25, 0.0, 1.75]
	var right: PackedFloat64Array = [1.0, 1.0625, 0.75, 2.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, sideways_to, right, right), 0.5,
			"a box that reaches the lateral range of the plate while it passes it")
	var far_right: PackedFloat64Array = [1.0, 1.0625, 1.0, 2.0, 0.0, 3.0]
	check_eq(Kit.reference_entry(from, sideways_to, far_right, far_right), Kit.NO_ENTRY,
			"a box that reaches the lateral range of the plate after it has passed it")


func test_random_cases_hit_exactly_when_the_paths_intersect_at_60_ticks_per_second() -> void:
	check_random_cases(60)


func test_random_cases_hit_exactly_when_the_paths_intersect_at_120_ticks_per_second() -> void:
	check_random_cases(120)


func test_every_rate_of_the_suites_has_its_random_cases() -> void:
	check_eq(Fixture.RATES, PackedInt32Array([60, 120]), "rates of the two tests above")
	check(CASES >= REQUIRED_CASES, "cases per rate: %d" % CASES)
	for seconds: float in TRAVEL_SECONDS:
		for rate: int in Fixture.RATES:
			var ticks: float = seconds * float(rate)
			check_near(ticks, roundf(ticks), MOMENT_EPSILON,
					"%s s is a whole number of ticks at %d per second" % [seconds, rate])


func test_a_thin_plate_at_the_highest_closing_speed_is_hit_in_the_tick_of_the_formula() -> void:
	# The racer runs at the speed cap, a plate of 0.05 m comes towards it at 30 m/s. With the
	# front of the racer `free` metres from the plate at tick 0 and the two closing
	# c = (cap + 30) * tick length per tick, they meet after free / c ticks: in tick
	# floor(free / c), after the share frac(free / c) of it. The two rates run side by side, each
	# with its own fixture and generator (task 03-traversal-validation: the time of the run).
	var fixtures: Array[Fixture] = []
	var counted: Array[Array] = []
	for rate: int in Fixture.RATES:
		fixtures.append(Fixture.new(rate))
		counted.append([])
	var group: int = WorkerThreadPool.add_group_task(func(index: int) -> void:
			counted[index].append(_formula_counts(fixtures[index])), fixtures.size())
	WorkerThreadPool.wait_for_group_task_completion(group)
	for index: int in fixtures.size():
		var fx: Fixture = fixtures[index]
		var counts: Dictionary = counted[index][0]
		var wrong_tick: int = counts["wrong_tick"]
		var wrong_moment: int = counts["wrong_moment"]
		var more_hits: int = counts["more_hits"]
		var passed_inside_a_tick: int = counts["passed_inside_a_tick"]
		var closing: float = (fx.config.speed_cap_mps + FASTEST) * fx.simulation.tick_seconds()
		var note: String = fx.label()
		check_eq(wrong_tick, 0, "cases without a hit in the tick of the formula, %s" % note)
		check_eq(wrong_moment, 0, "hits at another moment or place than the formula gives, %s"
				% note)
		check_eq(more_hits, 0, "cases in which the plate hits twice, %s" % note)
		# The racer and the plate are 0.65 m long together. Where they close more than that per
		# tick, some plates pass the whole racer inside one tick, and are hit all the same.
		if closing > fx.config.racer_length_m + THINNEST:
			check(passed_inside_a_tick >= FORMULA_CASES / 10,
					"plates that passed the racer inside one tick: %d of %d, %s"
					% [passed_inside_a_tick, FORMULA_CASES, note])
		else:
			check_eq(passed_inside_a_tick, 0,
					"plates that passed the racer inside one tick, %s" % note)


## The `FORMULA_CASES` plates of the rate of `fx`, counted: hits in another tick or none, at
## another moment or place than the formula, second hits, and plates that passed the racer inside
## one tick. Runs on a worker thread: it writes only its fixture and its own generator.
func _formula_counts(fx: Fixture) -> Dictionary:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + 7 * fx.simulation.ticks_per_second
	var cap: float = fx.config.speed_cap_mps
	var racer_step: float = cap * fx.simulation.tick_seconds()
	var closing: float = (cap + FASTEST) * fx.simulation.tick_seconds()
	var half_length: float = 0.5 * fx.config.racer_length_m
	var travel_seconds: float = 2.0
	var counts: Dictionary = {"wrong_tick": 0, "wrong_moment": 0, "more_hits": 0,
			"passed_inside_a_tick": 0}
	for case_index: int in FORMULA_CASES:
		var free: float = 0.0
		var moment: float = 0.0
		while true:
			free = generator.randf_range(1.0, 40.0)
			moment = free / closing
			if absf(moment - roundf(moment)) >= WHOLE_TICK_MARGIN:
				break
		var plate: CollisionProxy = Kit.box(PROXY_ID, [BLOCKS], [half_length + free,
				half_length + free + THINNEST, -1.0, 1.0, 0.0, 3.0])
		plate.schedule = Kit.schedule(0.0, travel_seconds,
				[-FASTEST * travel_seconds, 0.0, 0.0], false)
		fx.place(fx.params.middle_lane(), false)
		fx.hold_speed(cap)
		fx.tick = 0
		fx.set_proxies([plate])
		var hit_tick: int = floori(moment)
		var hits: int = 0
		for tick: int in hit_tick + fx.ticks(WINDOW_SECONDS):
			if (fx.step() & HIT) == 0:
				continue
			hits += 1
			if hits > 1:
				continue
			if fx.report.tick != hit_tick or fx.report.proxy_id != PROXY_ID:
				counts["wrong_tick"] += 1
			if (absf(fx.report.contact_fraction - (moment - float(hit_tick))) > EPSILON
					or absf(fx.report.contact_s - racer_step * moment) > EPSILON):
				counts["wrong_moment"] += 1
		if hits == 0:
			counts["wrong_tick"] += 1
		elif hits > 1:
			counts["more_hits"] += 1
		# After the contact the two close on by the rest of the tick. If that is more than the
		# racer and the plate are long, the plate is behind the racer when the tick ends.
		var rest: float = (float(hit_tick + 1) - moment) * closing
		if rest > fx.config.racer_length_m + THINNEST:
			counts["passed_inside_a_tick"] += 1
	return counts


func check_random_cases(rate: int) -> void:
	var course: Fixture = Fixture.new(rate)
	var tally: Dictionary[String, int] = tally_of(rate)
	_check_tally(course, tally)


## The `CASES` random cases of one rate, counted by `TALLY_KEYS`. Also run by the evidence probe
## development/autonomy/evidence/03-test-time-budget/tunnel_tally_probe.gd, which prints the
## counts: equal counts before and after a change of this loop or of hazard_kit.gd show that the
## change left every case as it was (task 03-test-time-budget). The cases are drawn in their
## order first and then stepped in `PARTS` parts side by side on the worker threads of the
## engine, each part with fixtures of its own; the counts of the parts are added (task
## 03-traversal-validation: the time of the default run; the probe gave the same counts before
## and after, development/autonomy/evidence/03-traversal-validation/COMMANDS.md).
func random_case_tally(rate: int) -> Dictionary[String, int]:
	return random_case_tallies(PackedInt32Array([rate]))[0]


## The counts of `random_case_tally` for each of `rates`: the cases of the rates are drawn side by
## side (each rate has its own generator) and stepped side by side.
func random_case_tallies(rates: PackedInt32Array) -> Array[Dictionary]:
	var drawn: Array[Array] = []
	var draw_fixtures: Array[Fixture] = []
	for rate: int in rates:
		drawn.append([])
		draw_fixtures.append(Fixture.new(rate))
	var draws: int = WorkerThreadPool.add_group_task(func(index: int) -> void:
			drawn[index].append(draw_random_cases(draw_fixtures[index])), rates.size())
	WorkerThreadPool.wait_for_group_task_completion(draws)
	var counted: Array[Array] = []
	var fixtures: Array[Array] = []
	for job: int in rates.size() * PARTS:
		counted.append([])
		var rate: int = rates[job / PARTS]
		fixtures.append([Fixture.new(rate), Fixture.new(rate)])
	var steps: int = WorkerThreadPool.add_group_task(func(job: int) -> void:
			var part: int = job % PARTS
			counted[job].append(_tally_cases(drawn[job / PARTS][0], part * CASES / PARTS,
					(part + 1) * CASES / PARTS, fixtures[job][0], fixtures[job][1])),
			rates.size() * PARTS)
	WorkerThreadPool.wait_for_group_task_completion(steps)
	var tallies: Array[Dictionary] = []
	for index: int in rates.size():
		var tally: Dictionary[String, int] = {}
		for key: String in TALLY_KEYS:
			tally[key] = 0
			for part: int in PARTS:
				tally[key] += int((counted[index * PARTS + part][0] as Dictionary)[key])
		tallies.append(tally)
	return tallies


## The counts of the random cases of `rate`, made for both rates of the suites at the first call
## of the run (`random_case_tallies`): the two tests of the rates read them.
func tally_of(rate: int) -> Dictionary[String, int]:
	if _tallies.is_empty():
		var tallies: Array[Dictionary] = random_case_tallies(Fixture.RATES)
		for index: int in Fixture.RATES.size():
			_tallies[Fixture.RATES[index]] = tallies[index]
	return _tallies[rate]


## The `CASES` random cases of the rate of `course` in their order, each with its start, its first
## tick and its proxy. The start of each case is drawn into the motion of the case before it, as
## the cases have always been drawn, and kept as a copy. Runs on a worker thread: it reads the
## fixture and writes only the cases that it makes.
func draw_random_cases(course: Fixture) -> Array[Dictionary]:
	var rate: int = course.simulation.ticks_per_second
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = SEED + rate
	var window: int = course.ticks(WINDOW_SECONDS)
	var start: MotionState = MotionState.new()
	var cases: Array[Dictionary] = []
	for case_index: int in CASES:
		# One case in ten has the three limits at once for its whole window: the racer at the
		# speed cap, the thinnest proxy, and that proxy at its highest speed against the racer.
		var at_limits: bool = generator.randi_range(0, 9) == 0
		var case: Dictionary = random_start(course, generator, start, at_limits)
		var first_tick: int = generator.randi_range(0, course.ticks(LIMIT_TRAVEL_SECONDS) - window)
		case["proxy"] = random_proxy(course, generator, start, first_tick, case)
		case["first_tick"] = first_tick
		var kept: MotionState = MotionState.new()
		kept.copy_from(start)
		case["start"] = kept
		cases.append(case)
	return cases


## The counts of the cases `from` to `to` (exclusive) of `cases`, stepped with the two fixtures.
## Runs on a worker thread: it reads the cases and writes only its fixtures and its own counts.
func _tally_cases(cases: Array[Dictionary], from: int, to: int, course: Fixture,
		free: Fixture) -> Dictionary[String, int]:
	var window: int = course.ticks(WINDOW_SECONDS)
	var tally: Dictionary[String, int] = {}
	for key: String in TALLY_KEYS:
		tally[key] = 0
	# The values of `Kit.volume` for the racer of this rate, taken once: the volume of a tick is
	# written out below with the same sums (task 03-test-time-budget).
	var half_length: float = 0.5 * free.params.racer_length
	var half_width: float = 0.5 * free.params.racer_width
	var standing_height: float = free.params.body_height(false)
	var low_height: float = free.params.body_height(true)
	for case_index: int in range(from, to):
		var case: Dictionary = cases[case_index]
		var start: MotionState = case["start"]
		var first_tick: int = case["first_tick"]
		var proxy: CollisionProxy = case["proxy"]
		for key: String in ["lane_changes", "jumps", "slides", "at_cap", "thin", "fastest",
				"all_limits", "scheduled"]:
			if case[key]:
				tally[key] += 1
		course.state.copy_from(start)
		free.state.copy_from(start)
		course.multiplier = case["multiplier"]
		free.multiplier = case["multiplier"]
		course.tick = first_tick
		free.tick = first_tick
		course.set_proxies([proxy])
		var low_ticks: int = case["low_ticks"]
		var decided: bool = false
		var proxy_to: PackedFloat64Array = Kit.own_box(proxy, course.simulation, first_tick)
		for index: int in window:
			var tick: int = first_tick + index
			if (course.state.s != free.state.s or course.state.lateral != free.state.lateral
					or course.state.height != free.state.height):
				tally["diverged"] += 1
			# The volume of a tick is low for exactly the ticks that the slide still has.
			var body: float = low_height if index < low_ticks else standing_height
			var s: float = free.state.s
			var lateral: float = free.state.lateral
			var height: float = free.state.height
			var racer_from: PackedFloat64Array = PackedFloat64Array([s - half_length,
					s + half_length, lateral - half_width, lateral + half_width, height,
					height + body])
			free.step()
			s = free.state.s
			lateral = free.state.lateral
			height = free.state.height
			var racer_to: PackedFloat64Array = PackedFloat64Array([s - half_length,
					s + half_length, lateral - half_width, lateral + half_width, height,
					height + body])
			var proxy_from: PackedFloat64Array = proxy_to
			proxy_to = Kit.own_box(proxy, course.simulation, tick + 1)
			# Two boxes that share no place along the route at any moment of the tick cannot
			# meet. The reference is asked about all the others.
			var entry: float = Kit.NO_ENTRY
			if (maxf(racer_from[1], racer_to[1]) > minf(proxy_from[0], proxy_to[0])
					and minf(racer_from[0], racer_to[0]) < maxf(proxy_from[1], proxy_to[1])):
				entry = Kit.reference_entry(racer_from, racer_to, proxy_from, proxy_to)
				tally["asked"] += 1
			var hit: bool = (course.step() & HIT) != 0
			if entry == Kit.NO_ENTRY and not hit:
				continue
			decided = true
			if entry == Kit.NO_ENTRY:
				tally["false_hits"] += 1
			elif not hit:
				tally["missed"] += 1
			else:
				_count_hit(tally, case, index, entry, course, tick,
						Kit.boxes_overlap(racer_from, proxy_from)
						or Kit.boxes_overlap(racer_to, proxy_to))
			break
		if not decided:
			tally["misses"] += 1
			if course.state.to_bytes() != free.state.to_bytes():
				tally["diverged"] += 1
	return tally


func _check_tally(course: Fixture, tally: Dictionary[String, int]) -> void:
	var note: String = "%s: %s" % [course.label(), str(tally)]
	check_eq(tally["missed"], 0, "cases whose paths intersect and that report no hit, %s" % note)
	check_eq(tally["false_hits"], 0, "cases that report a hit without an intersection, %s" % note)
	check_eq(tally["wrong_moment"], 0, "hits at another moment than the reference, %s" % note)
	check_eq(tally["wrong_report"], 0, "hits whose report names another tick or proxy, %s" % note)
	check_eq(tally["diverged"], 0, "cases in which the racer on the course moved otherwise than "
			+ "the free one before a hit, %s" % note)
	check_eq(tally["hits"] + tally["misses"], CASES, "cases that were decided, %s" % note)
	# The cases must have exercised what the suite claims.
	check(tally["hits"] >= CASES / 4, "hits, %s" % note)
	check(tally["misses"] >= CASES / 4, "misses, %s" % note)
	# Where racer and plate close more per tick than both are long, a plate can pass the racer
	# inside one tick. Elsewhere such a hit needs motion on two axes and is rarer.
	var closing: float = (course.config.speed_cap_mps + FASTEST) * course.simulation.tick_seconds()
	var passes: bool = closing > course.config.racer_length_m + THINNEST
	check(tally["swept_only"] >= (100 if passes else 10),
			"hits without an overlap at either end of the tick, %s" % note)
	check(tally["later_tick_hits"] >= CASES / 10, "hits after the first tick, %s" % note)
	check(tally["lane_changes"] >= CASES / 2 and tally["lane_change_hits"] >= CASES / 10,
			"cases and hits with a lane change in progress, %s" % note)
	check(tally["jumps"] >= CASES / 3 and tally["jump_hits"] >= CASES / 10,
			"cases and hits with a jump in progress, %s" % note)
	check(tally["slides"] >= CASES / 6 and tally["slide_hits"] >= CASES / 25,
			"cases and hits with a slide in progress, %s" % note)
	check(tally["at_cap"] >= CASES / 4, "cases at the speed cap, %s" % note)
	check(tally["thin"] >= CASES / 4, "cases with a proxy of %s m, %s" % [THINNEST, note])
	check(tally["fastest"] >= CASES / 5, "cases with a proxy at %s m/s, %s" % [FASTEST, note])
	check(tally["all_limits"] >= CASES / 20 and tally["all_limit_hits"] >= CASES / 50,
			"cases and hits at the three limits at once, %s" % note)
	check(tally["major_hits"] >= CASES / 25, "hits of a major proxy, %s" % note)


## One hit that the reference expected: its report against the reference, and what it shows.
func _count_hit(tally: Dictionary[String, int], case: Dictionary, index: int, entry: float,
		course: Fixture, tick: int, overlaps_at_an_end: bool) -> void:
	tally["hits"] += 1
	if absf(course.report.contact_fraction - entry) > MOMENT_EPSILON:
		tally["wrong_moment"] += 1
	if course.report.tick != tick or course.report.proxy_id != PROXY_ID:
		tally["wrong_report"] += 1
	if not overlaps_at_an_end:
		tally["swept_only"] += 1
	if index == 0 and entry == 0.0:
		tally["at_start"] += 1
	if index > 0:
		tally["later_tick_hits"] += 1
	if case["lane_changes"]:
		tally["lane_change_hits"] += 1
	if case["jumps"]:
		tally["jump_hits"] += 1
	if case["slides"]:
		tally["slide_hits"] += 1
	if case["all_limits"]:
		tally["all_limit_hits"] += 1
	if course.happened(MovementIntegrator.HIT_MAJOR):
		tally["major_hits"] += 1


## Writes a random motion into `start`: a place, a speed of up to the cap, and in most cases a
## lane change, a jump or a slide that is under way. Returns the speed multiplier of the case,
## the number of ticks for which the volume is still low, and what the case contains.
func random_start(fx: Fixture, generator: RandomNumberGenerator, start: MotionState,
		at_limits: bool) -> Dictionary:
	var params: MovementParams = fx.params
	var lane: int = generator.randi_range(0, params.lane_count - 1)
	start.reset_to_lane(lane, params.lane_center(lane))
	start.s = generator.randf_range(0.0, 50.0)
	var case: Dictionary = {"multiplier": 1.0, "low_ticks": 0, "lane_changes": false,
			"jumps": false, "slides": false, "at_cap": false, "all_limits": at_limits,
			"thin": false, "fastest": false, "scheduled": false}
	if at_limits or generator.randi_range(0, 3) == 0:
		start.forward_speed = params.speed_cap
		case["multiplier"] = params.speed_cap / params.base_speed
		case["at_cap"] = true
	else:
		start.forward_speed = generator.randf_range(0.0, params.speed_cap)
		case["multiplier"] = generator.randf_range(0.0, 2.0)
	var motion: int = generator.randi_range(0, 9)
	if motion in [1, 2, 3, 6, 7, 9]:
		_start_lane_change(params, generator, start)
		case["lane_changes"] = true
	if motion in [4, 5, 6, 7]:
		# A sample of the parabola of a jump, and the speed that the racer has there.
		# One jump in four is near its end, so that it lands inside the window.
		var air_ticks: int = params.jump_air_ticks
		var done: int = generator.randi_range(0, air_ticks - 1)
		if generator.randi_range(0, 3) == 0:
			done = air_ticks - generator.randi_range(1, fx.ticks(WINDOW_SECONDS))
		var share: float = float(done) / float(air_ticks)
		start.mode = MotionState.Mode.AIRBORNE
		start.height = 4.0 * fx.config.jump_apex_m * share * (1.0 - share)
		start.vertical_speed = params.jump_speed - float(done) * params.gravity_speed_step
		case["jumps"] = true
	elif motion in [8, 9]:
		start.mode = MotionState.Mode.SLIDING
		start.low_profile = true
		# One slide in two ends inside the window: the volume then stands for the rest of it.
		start.slide_ticks_left = generator.randi_range(1, params.slide_ticks)
		if generator.randi_range(0, 1) == 0:
			start.slide_ticks_left = generator.randi_range(1, fx.ticks(WINDOW_SECONDS))
		case["low_ticks"] = start.slide_ticks_left
		case["slides"] = true
	return case


func _start_lane_change(params: MovementParams, generator: RandomNumberGenerator,
		start: MotionState) -> void:
	var direction: int = 1 if generator.randi_range(0, 1) == 0 else -1
	if not params.is_lane(start.lane_from + direction):
		direction = -direction
	start.lane_to = start.lane_from + direction
	start.lane_change_ticks_done = generator.randi_range(0, params.lane_change_ticks - 1)
	var from: float = params.lane_center(start.lane_from)
	var to: float = params.lane_center(start.lane_to)
	start.lateral = from + (to - from) * (float(start.lane_change_ticks_done)
			/ float(params.lane_change_ticks))
	# In some cases a second shift waits behind the change, on to the next lane or back.
	if generator.randi_range(0, 2) == 0:
		var second: int = 1 if generator.randi_range(0, 1) == 0 else -1
		if params.is_lane(start.lane_to + second):
			start.queued_shift_count = 1
			start.queued_shift_bits = 1 if second > 0 else 0


## A random proxy near the racer: thin or thick, resting or on a schedule of up to 30 m/s. It
## is authored so that it has the drawn place at `first_tick`, the first tick of the case.
func random_proxy(fx: Fixture, generator: RandomNumberGenerator, start: MotionState,
		first_tick: int, case: Dictionary) -> CollisionProxy:
	var at_limits: bool = case["all_limits"]
	var thin: bool = at_limits or generator.randi_range(0, 3) == 0
	var thickness: float = THINNEST if thin else generator.randf_range(THINNEST, 1.5)
	case["thin"] = thin
	var plan: ProxySchedule = null
	var against: float = 0.0
	if at_limits:
		against = FASTEST
		plan = Kit.schedule(0.0, LIMIT_TRAVEL_SECONDS, [-FASTEST * LIMIT_TRAVEL_SECONDS, 0.0, 0.0],
				false)
		case["scheduled"] = true
		case["fastest"] = true
	elif generator.randi_range(0, 3) > 0:
		var fastest: bool = generator.randi_range(0, 3) == 0
		against = FASTEST if fastest else generator.randf_range(0.0, FASTEST)
		var with_the_racer: bool = generator.randi_range(0, 6) == 0
		var travel: float = TRAVEL_SECONDS[generator.randi_range(0, TRAVEL_SECONDS.size() - 1)]
		var along: float = against * travel * (1.0 if with_the_racer else -1.0)
		# Across the route it moves up to two lanes, and no faster than along it.
		var across: float = 0.0
		if generator.randi_range(0, 1) == 0:
			across = generator.randf_range(-1.0, 1.0) * minf(FASTEST * travel, 4.4)
		var upward: float = 0.0
		if generator.randi_range(0, 2) == 0:
			upward = generator.randf_range(-1.5, 1.5)
		if along == 0.0 and across == 0.0 and upward == 0.0:
			along = -1.0
		plan = Kit.schedule(START_SECONDS[generator.randi_range(0, START_SECONDS.size() - 1)],
				travel, [along, across, upward], generator.randi_range(0, 1) == 0)
		case["scheduled"] = true
		case["fastest"] = fastest and not with_the_racer
	# About as far ahead as the two can close in the window, so that many cases meet.
	var reach: float = (start.forward_speed + against) * WINDOW_SECONDS
	var near: float = (start.s + 0.5 * fx.params.racer_length
			+ generator.randf_range(-0.5, 0.3 + 1.2 * reach))
	var bounds: PackedFloat64Array = [near, near + thickness]
	bounds.append_array(_random_lateral_range(fx, generator, start))
	bounds.append_array(_random_height_range(generator))
	var tags: Array[StringName] = [BLOCKS]
	if generator.randi_range(0, 4) == 0:
		tags.append(MAJOR)
	var proxy: CollisionProxy = Kit.box(PROXY_ID, tags, bounds)
	if plan != null:
		# The drawn box is the box of the first tick: the authored one lies where the schedule
		# comes from.
		var share: float = Kit.own_share(plan, fx.simulation, first_tick)
		proxy.s_min -= plan.delta_s * share
		proxy.s_max -= plan.delta_s * share
		proxy.lateral_min -= plan.delta_lateral * share
		proxy.lateral_max -= plan.delta_lateral * share
		proxy.height_min -= plan.delta_height * share
		proxy.height_max -= plan.delta_height * share
		proxy.schedule = plan
	return proxy


## As wide as a lane and in a lane near the racer, a thin plate, or any range near the racer.
func _random_lateral_range(fx: Fixture, generator: RandomNumberGenerator,
		start: MotionState) -> PackedFloat64Array:
	var draw: int = generator.randi_range(0, 9)
	if draw <= 5:
		# The lane that the racer is in or moves to, in most cases, or the one it comes from.
		var lane: int = start.lane_to if draw <= 3 else start.lane_from
		if draw == 5:
			lane = clampi(lane + (1 if generator.randi_range(0, 1) == 0 else -1), 0,
					fx.params.lane_count - 1)
		var center: float = fx.params.lane_center(lane)
		return PackedFloat64Array([center - 1.0, center + 1.0])
	if draw <= 7:
		var side: float = start.lateral + generator.randf_range(-1.5, 1.5)
		return PackedFloat64Array([side, side + THINNEST])
	var left: float = start.lateral + generator.randf_range(-3.0, 2.5)
	return PackedFloat64Array([left, left + generator.randf_range(THINNEST, 3.0)])


## A full blocker, a low barricade, an overhead sign, a thin slab, or any range.
func _random_height_range(generator: RandomNumberGenerator) -> PackedFloat64Array:
	var draw: int = generator.randi_range(0, 9)
	if draw <= 3:
		return PackedFloat64Array([0.0, 3.0])
	if draw <= 5:
		return PackedFloat64Array([0.0, generator.randf_range(0.3, 1.4)])
	if draw <= 7:
		return PackedFloat64Array([generator.randf_range(0.75, 1.75), 3.0])
	var bottom: float = generator.randf_range(0.0, 3.2)
	if draw == 8:
		return PackedFloat64Array([bottom, bottom + THINNEST])
	return PackedFloat64Array([bottom, bottom + generator.randf_range(THINNEST, 2.0)])
