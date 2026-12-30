extends "res://tests/harness/suite.gd"
## The data classes of the collision (docs/ARCHITECTURE.md section 4.14; docs/TECHNICAL_PLAN.md
## TD-031): `CollisionProxy` with its tags, `ProxySchedule` as a pure function of the race tick,
## `RecoveryAnchor` and `StepReport`. The shapes of resources/obstacles/ are compared with their
## table in tests/data/test_obstacle_data.gd.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")
const ScriptFields := preload("res://tests/core/script_fields.gd")

const UNIT_BOX: PackedFloat64Array = [0.0, 1.0, -1.0, 1.0, 0.0, 2.0]
## One changed value per row, on a proxy that has no problem, and a text that the one problem
## it then reports contains.
const REJECTED: Array[Dictionary] = [
	{"property": "id", "value": -1, "says": "id must not be negative"},
	{"property": "s_max", "value": 0.0, "says": "s_min must be below s_max"},
	{"property": "s_max", "value": -1.0, "says": "s_min must be below s_max"},
	{"property": "lateral_max", "value": -1.0, "says": "lateral_min must be below lateral_max"},
	{"property": "lateral_min", "value": 4.0, "says": "lateral_min must be below lateral_max"},
	{"property": "height_max", "value": 0.0, "says": "height_min must be below height_max"},
	{"property": "height_min", "value": 2.5, "says": "height_min must be below height_max"},
]


func test_a_proxy_is_a_resource_and_a_new_one_cannot_run() -> void:
	var proxy: CollisionProxy = CollisionProxy.new()
	check(proxy is Resource, "CollisionProxy is a Resource")
	check_eq(proxy.get_class(), "Resource", "engine class")
	check_eq(proxy.kind_tag(), &"", "kind of a proxy without tags")
	check(proxy.problems().size() >= 3, "a new proxy has no ranges and no kind: %s"
			% str(proxy.problems()))
	check_null(proxy.schedule, "schedule of a new proxy")


func test_the_five_tags_of_phase_01_are_known_and_have_pinned_names() -> void:
	# The names stand in data files and in documents: a change of a name breaks both.
	check_eq(CollisionProxy.TAG_BLOCKS, &"blocks", "TAG_BLOCKS")
	check_eq(CollisionProxy.TAG_LOW, &"low", "TAG_LOW")
	check_eq(CollisionProxy.TAG_OVERHEAD, &"overhead", "TAG_OVERHEAD")
	check_eq(CollisionProxy.TAG_GAP, &"gap", "TAG_GAP")
	check_eq(CollisionProxy.TAG_MAJOR, &"major", "TAG_MAJOR")
	check_eq(CollisionProxy.KIND_TAGS.size(), 4, "kind tags")
	check_eq(CollisionProxy.KNOWN_TAGS.size(), 5, "known tags")
	for tag: StringName in CollisionProxy.KIND_TAGS:
		check(CollisionProxy.KNOWN_TAGS.has(tag), "the kind tag %s is a known tag" % tag)
	check(not CollisionProxy.KIND_TAGS.has(CollisionProxy.TAG_MAJOR), "major is not a kind")


func test_each_kind_of_proxy_has_no_problem_and_says_what_it_is() -> void:
	for tag: StringName in CollisionProxy.KIND_TAGS:
		var proxy: CollisionProxy = Kit.box(7, [tag], UNIT_BOX)
		check_eq(proxy.problems(), PackedStringArray(), "problems of a %s proxy" % tag)
		check_eq(proxy.kind_tag(), tag, "kind of a %s proxy" % tag)
		check(proxy.has_tag(tag), "a %s proxy has its tag" % tag)
		check_eq(proxy.is_gap(), tag == CollisionProxy.TAG_GAP, "is_gap of a %s proxy" % tag)
		check(not proxy.is_major(), "a %s proxy without the tag major is minor" % tag)
	for tag: StringName in [CollisionProxy.TAG_BLOCKS, CollisionProxy.TAG_LOW,
			CollisionProxy.TAG_OVERHEAD]:
		var major: CollisionProxy = Kit.box(7, [tag, CollisionProxy.TAG_MAJOR], UNIT_BOX)
		check_eq(major.problems(), PackedStringArray(), "problems of a major %s proxy" % tag)
		check(major.is_major(), "a %s proxy with the tag major is major" % tag)
		check_eq(major.kind_tag(), tag, "kind of a major %s proxy" % tag)
		check(not major.is_gap(), "a major %s proxy is solid" % tag)


func test_each_value_outside_its_range_is_reported() -> void:
	for row: Dictionary in REJECTED:
		var proxy: CollisionProxy = Kit.box(7, [CollisionProxy.TAG_BLOCKS], UNIT_BOX)
		proxy.set(row["property"], row["value"])
		var note: String = "%s = %s" % [row["property"], row["value"]]
		var problems: PackedStringArray = proxy.problems()
		if check_eq(problems.size(), 1, "problems with %s: %s" % [note, str(problems)]):
			check_contains(problems[0], row["says"], "the problem with %s" % note)


func test_a_value_that_is_not_a_finite_number_is_reported_alone() -> void:
	for property: String in ["s_min", "s_max", "lateral_min", "lateral_max", "height_min",
			"height_max"]:
		for value: float in [NAN, INF, -INF]:
			var proxy: CollisionProxy = Kit.box(-3, [], UNIT_BOX)
			proxy.set(property, value)
			check_eq(proxy.problems(),
					PackedStringArray(["%s must be a finite number" % property]),
					"problems with %s = %s, a negative id and no tag" % [property, value])


func test_the_tags_of_a_proxy_are_checked() -> void:
	var blocks: StringName = CollisionProxy.TAG_BLOCKS
	var low: StringName = CollisionProxy.TAG_LOW
	var gap: StringName = CollisionProxy.TAG_GAP
	var major: StringName = CollisionProxy.TAG_MAJOR
	var none: CollisionProxy = Kit.box(1, [], UNIT_BOX)
	check_eq(none.problems(), PackedStringArray([
		"a proxy has exactly one of the tags blocks, low, overhead and gap"]), "no tag")
	var only_major: CollisionProxy = Kit.box(1, [major], UNIT_BOX)
	check_eq(only_major.problems(), PackedStringArray([
		"a proxy has exactly one of the tags blocks, low, overhead and gap"]), "major alone")
	var two_kinds: CollisionProxy = Kit.box(1, [blocks, low], UNIT_BOX)
	check_eq(two_kinds.problems(), PackedStringArray([
		"a proxy has exactly one of the tags blocks, low, overhead and gap"]), "two kinds")
	var unknown: CollisionProxy = Kit.box(1, [blocks, &"rail"], UNIT_BOX)
	check_eq(unknown.problems(), PackedStringArray(["the tag 'rail' is not known"]),
			"a tag of a later phase")
	var twice: CollisionProxy = Kit.box(1, [low, low], UNIT_BOX)
	check_eq(twice.problems(), PackedStringArray(["the tag 'low' stands twice"]),
			"the same tag twice")
	var major_gap: CollisionProxy = Kit.box(1, [gap, major], UNIT_BOX)
	check_eq(major_gap.problems(), PackedStringArray([
		"the tag major belongs to a solid proxy, not to a gap"]), "a major gap")


func test_a_gap_needs_no_height_range() -> void:
	var gap: CollisionProxy = Kit.box(1, [CollisionProxy.TAG_GAP], [0.0, 5.0, -1.1, 1.1, 0.0, 0.0])
	check_eq(gap.problems(), PackedStringArray(), "a gap with an empty height range")
	gap.height_min = 3.0
	check_eq(gap.problems(), PackedStringArray(), "a gap with a reversed height range")
	gap.height_max = NAN
	check_eq(gap.problems(), PackedStringArray(["height_max must be a finite number"]),
			"but its values are numbers")


func test_the_problems_of_a_schedule_are_those_of_its_proxy() -> void:
	var proxy: CollisionProxy = Kit.box(1, [CollisionProxy.TAG_BLOCKS], UNIT_BOX)
	proxy.schedule = Kit.schedule(0.5, 2.0, [-24.0, 0.0, 0.0], true)
	check_eq(proxy.problems(), PackedStringArray(), "a proxy with a schedule that can run")
	proxy.schedule.travel_seconds = 0.0
	check_eq(proxy.problems(), PackedStringArray(["schedule: travel_seconds must be positive"]),
			"a schedule without a travel time")


func test_placed_gives_a_moved_copy_with_another_id() -> void:
	var shape: CollisionProxy = Kit.box(3, [CollisionProxy.TAG_BLOCKS, CollisionProxy.TAG_MAJOR],
			[-0.5, 0.5, -1.0, 1.0, 0.0, 3.0])
	shape.route_id = 2
	shape.schedule = Kit.schedule(0.5, 2.0, [-24.0, 0.0, 0.0], true)
	var before: PackedByteArray = var_to_bytes(_values_of(shape))
	var copy: CollisionProxy = shape.placed(41, 120.0, -2.2)
	check(copy != shape, "placed gives another object")
	check_eq(copy.id, 41, "id of the copy")
	check_eq(copy.route_id, 2, "route of the copy")
	check_eq(copy.s_min, 119.5, "s_min of the copy")
	check_eq(copy.s_max, 120.5, "s_max of the copy")
	check_near(copy.lateral_min, -3.2, 0.000000000001, "lateral_min of the copy")
	check_near(copy.lateral_max, -1.2, 0.000000000001, "lateral_max of the copy")
	check_eq(copy.height_min, 0.0, "height_min of the copy")
	check_eq(copy.height_max, 3.0, "height_max of the copy")
	check_eq(copy.tags, shape.tags, "tags of the copy")
	check(copy.schedule == shape.schedule, "the schedule is shared")
	check_eq(copy.problems(), PackedStringArray(), "problems of the copy")
	check_eq(var_to_bytes(_values_of(shape)), before, "the shape after it was placed")
	copy.tags.append(&"later")
	check_eq(shape.tags.size(), 2, "the tags of the shape after the copy gained one")


func test_a_schedule_is_a_resource_whose_problems_are_reported() -> void:
	var plan: ProxySchedule = ProxySchedule.new()
	check(plan is Resource, "ProxySchedule is a Resource")
	check_eq(plan.problems(), PackedStringArray(["a schedule must move its proxy"]),
			"a new schedule moves nothing")
	plan = Kit.schedule(0.0, 1.0, [0.0, 2.2, 0.0], false)
	check_eq(plan.problems(), PackedStringArray(), "a schedule across the route from tick 0")
	plan.start_seconds = -0.1
	check_eq(plan.problems(), PackedStringArray(["start_seconds must not be negative"]),
			"a start before the race")
	plan.start_seconds = 0.0
	plan.travel_seconds = -1.0
	check_eq(plan.problems(), PackedStringArray(["travel_seconds must be positive"]),
			"a negative travel time")
	for property: String in ["start_seconds", "travel_seconds", "delta_s", "delta_lateral",
			"delta_height"]:
		var broken: ProxySchedule = Kit.schedule(0.0, 0.0, [0.0, 0.0, 0.0], false)
		broken.set(property, NAN)
		check_eq(broken.problems(), PackedStringArray(["%s must be a finite number" % property]),
				"a schedule whose %s is not a number is reported for that alone" % property)


func test_the_times_of_a_schedule_are_converted_for_the_tick_rate() -> void:
	for rate: int in Fixture.RATES:
		var simulation: SimulationConfig = Fixture.load_simulation_config()
		simulation.ticks_per_second = rate
		var note: String = "at %d ticks per second" % rate
		var plan: ProxySchedule = Kit.schedule(0.5, 2.0, [-24.0, 0.0, 0.0], true)
		check_eq(plan.start_tick(simulation), simulation.seconds_to_ticks(0.5),
				"start tick of 0.5 s, %s" % note)
		check_eq(plan.travel_ticks(simulation), simulation.seconds_to_ticks(2.0),
				"travel ticks of 2 s, %s" % note)
		plan.start_seconds = 0.0
		check_eq(plan.start_tick(simulation), 0, "a schedule may start in tick 0, %s" % note)
		plan.travel_seconds = 0.000001
		check_eq(plan.travel_ticks(simulation), 1, "a way takes at least one tick, %s" % note)
		plan.start_seconds = -3.0
		check_eq(plan.start_tick(simulation), 0, "a start before the race is tick 0, %s" % note)


func test_a_one_way_schedule_moves_in_a_straight_line_and_then_stays() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var first: int = fx.ticks(0.5)
		var way: int = fx.ticks(2.0)
		var note: String = fx.label()
		check_eq(ProxySchedule.fraction_at(0, first, way, false), 0.0, "tick 0, %s" % note)
		check_eq(ProxySchedule.fraction_at(first, first, way, false), 0.0,
				"the start tick, %s" % note)
		check_eq(ProxySchedule.fraction_at(first + way, first, way, false), 1.0,
				"the last tick of the way, %s" % note)
		check_eq(ProxySchedule.fraction_at(first + 5 * way, first, way, false), 1.0,
				"long after the way, %s" % note)
		var wrong: int = 0
		for index: int in way + 1:
			var share: float = ProxySchedule.fraction_at(first + index, first, way, false)
			if share != float(index) / float(way):
				wrong += 1
		check_eq(wrong, 0, "ticks of the way whose share is not ticks done by ticks of the way, %s"
				% note)


func test_a_returning_schedule_moves_back_and_forth_without_end() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var first: int = fx.ticks(0.25)
		var way: int = fx.ticks(0.8)
		var note: String = fx.label()
		var wrong: int = 0
		var turns: int = 0
		for lap: int in 6:
			var from: int = first + lap * 2 * way
			for index: int in 2 * way:
				var share: float = ProxySchedule.fraction_at(from + index, first, way, true)
				var expected: float = float(index) / float(way)
				if index > way:
					expected = float(2 * way - index) / float(way)
				if share != expected:
					wrong += 1
				if share == 1.0 or (share == 0.0 and lap > 0):
					turns += 1
		check_eq(wrong, 0, "ticks whose share is not on the triangle, %s" % note)
		# The turning points lie on ticks, so the motion inside every tick is a straight line.
		check_eq(turns, 11, "turning points that fall on a tick in six laps, %s" % note)


func test_a_schedule_is_a_pure_function_of_the_tick() -> void:
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate)
		var first: int = fx.ticks(0.3)
		var way: int = fx.ticks(1.1)
		var generator: RandomNumberGenerator = RandomNumberGenerator.new()
		generator.seed = 20261223 + rate
		var forward: PackedFloat64Array = PackedFloat64Array()
		var total: int = fx.ticks(12.0)
		for tick: int in total:
			forward.append(ProxySchedule.fraction_at(tick, first, way, true))
		var different: int = 0
		var outside: int = 0
		# Asked again in a random order, with other questions in between.
		for index: int in total:
			var tick: int = generator.randi_range(0, total - 1)
			ProxySchedule.fraction_at(generator.randi_range(0, total), first + 1, way + 3, false)
			var share: float = ProxySchedule.fraction_at(tick, first, way, true)
			if share != forward[tick]:
				different += 1
			if share < 0.0 or share > 1.0:
				outside += 1
		check_eq(different, 0, "ticks whose share depends on what was asked before, %s"
				% fx.label())
		check_eq(outside, 0, "shares outside 0 to 1, %s" % fx.label())
		check_eq(ProxySchedule.fraction_at(-5, first, way, true), 0.0,
				"a tick before the race, %s" % fx.label())
		check_eq(ProxySchedule.fraction_at(10, 0, 0, true), 0.0,
				"a schedule without a way moves nothing, %s" % fx.label())


func test_a_recovery_anchor_is_a_resource_with_route_position_and_lane() -> void:
	var anchor: RecoveryAnchor = RecoveryAnchor.create(2, 85.5, 3)
	check(anchor is Resource, "RecoveryAnchor is a Resource")
	check_eq(anchor.route_id, 2, "route")
	check_eq(anchor.s, 85.5, "position along the route")
	check_eq(anchor.lane, 3, "lane")
	check_eq(anchor.problems(5), PackedStringArray(), "problems with five lanes")
	check_eq(anchor.problems(3), PackedStringArray(["lane must be 0 to 2"]),
			"problems with three lanes")
	anchor.lane = -1
	check_eq(anchor.problems(5), PackedStringArray(["lane must be 0 to 4"]), "a negative lane")
	anchor.lane = 0
	anchor.s = INF
	check_eq(anchor.problems(5), PackedStringArray(["s must be a finite number"]),
			"a position that is not a number")
	var plain: RecoveryAnchor = RecoveryAnchor.new()
	check_eq([plain.route_id, plain.s, plain.lane], [0, 0.0, 0], "values of a new anchor")


func test_a_step_report_starts_empty_and_clear_resets_every_field() -> void:
	var empty: StepReport = StepReport.new()
	check_eq(empty.proxy_id, StepReport.NONE, "proxy of a new report")
	check_eq(empty.anchor_index, StepReport.NONE, "anchor of a new report")
	check_eq(empty.connector_index, StepReport.NONE, "connector of a new report")
	check_eq([empty.rail_id, empty.transfer_id, empty.airborne],
			[StepReport.NONE, StepReport.NONE, false], "rail and transfer of a new report")
	check_eq(empty.missed_transfer_id, StepReport.NONE, "missed transfer of a new report")
	check_eq(StepReport.NONE, GrindState.NONE, "and no rail of a grind")
	check_eq(StepReport.NONE, RouteNetwork.NONE, "and no connector of a network")
	check_eq(StepReport.NONE, -1, "NONE")
	check_eq(StepReport.NONE, MotionState.NO_PROXY, "the same value names no proxy in a state")
	check_eq(StepReport.NONE, HazardField.NONE, "and no index of a field")
	var report: StepReport = StepReport.new()
	var changed: Dictionary[String, Variant] = {
		"tick": 311, "events": MovementIntegrator.HIT_MAJOR, "proxy_id": 12,
		"contact_fraction": 0.25, "contact_s": 40.5, "contact_lateral": 2.2,
		"contact_height": 0.75, "anchor_index": 3, "connector_index": 1, "mapped_start_s": -0.25,
		"rail_id": 701, "transfer_id": 711, "missed_transfer_id": 712, "airborne": true,
	}
	check_eq(PackedStringArray(changed.keys()), ScriptFields.names_of(report),
			"the fields of a report, all of them changed by this test")
	for field: String in changed:
		report.set(field, changed[field])
	check_eq(ScriptFields.equal_fields(report, empty), PackedStringArray(),
			"fields that the test left at their first value")
	report.clear()
	check_eq(ScriptFields.different_fields(report, empty), PackedStringArray(),
			"fields that clear() left changed")


## The exported values of a proxy and of its schedule, for a comparison before and after.
func _values_of(proxy: CollisionProxy) -> Array:
	var values: Array = [proxy.id, proxy.route_id, proxy.s_min, proxy.s_max, proxy.lateral_min,
			proxy.lateral_max, proxy.height_min, proxy.height_max, proxy.tags.duplicate()]
	if proxy.schedule != null:
		values.append_array([proxy.schedule.start_seconds, proxy.schedule.travel_seconds,
				proxy.schedule.delta_s, proxy.schedule.delta_lateral,
				proxy.schedule.delta_height, proxy.schedule.returns])
	return values
