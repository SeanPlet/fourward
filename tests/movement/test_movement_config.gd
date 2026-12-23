extends "res://tests/harness/suite.gd"
## `MovementConfig` (docs/TECHNICAL_PLAN.md TD-007 and TD-028): a typed Resource whose
## `problems()` says why a set of tunables cannot run a race. The starting values themselves
## are compared with their sources in tests/data/test_movement_defaults.gd.

const Fixture := preload("res://tests/movement/movement_fixture.gd")
const ScriptFields := preload("res://tests/core/script_fields.gd")

## One changed tunable per row, with a value that is outside its range whatever the other
## tunables are, and the tunables that the reported problems name, in the order of the report.
## The other tunables keep their starting values. Every tunable must have a row.
const REJECTED: Array[Dictionary] = [
	{"property": "base_speed_mps", "value": 0.0, "names": ["base_speed_mps"]},
	{"property": "base_speed_mps", "value": -12.0, "names": ["base_speed_mps"]},
	{"property": "speed_cap_mps", "value": 0.0, "names": ["speed_cap_mps"]},
	{"property": "lane_width_m", "value": 0.0, "names": ["lane_width_m", "racer_width_m"]},
	{"property": "lane_width_m", "value": -2.2, "names": ["lane_width_m", "racer_width_m"]},
	{"property": "lane_change_seconds", "value": 0.0, "names": ["lane_change_seconds"]},
	{"property": "lane_change_seconds", "value": -0.16, "names": ["lane_change_seconds"]},
	{"property": "jump_apex_m", "value": 0.0, "names": ["jump_apex_m"]},
	{"property": "slide_seconds", "value": 0.0, "names": ["slide_seconds"]},
	{"property": "jump_buffer_seconds", "value": -0.01, "names": ["jump_buffer_seconds"]},
	{"property": "coyote_seconds", "value": -0.01, "names": ["coyote_seconds"]},
	{"property": "lane_count", "value": 0, "names": ["lane_count"]},
	{"property": "lane_count", "value": -5, "names": ["lane_count"]},
	{"property": "minor_recovery_seconds", "value": 0.0, "names": ["minor_recovery_seconds"]},
	{"property": "major_recovery_seconds", "value": 0.0, "names": ["major_recovery_seconds"]},
	{"property": "fall_recovery_seconds", "value": -1.5, "names": ["fall_recovery_seconds"]},
	{"property": "recovery_protection_seconds", "value": 0.0,
		"names": ["recovery_protection_seconds"]},
	{"property": "max_queued_lane_shifts", "value": -1, "names": ["max_queued_lane_shifts"]},
	{"property": "jump_air_seconds", "value": 0.0, "names": ["jump_air_seconds"]},
	{"property": "acceleration_ease_rate", "value": -0.1, "names": ["acceleration_ease_rate"]},
	{"property": "min_acceleration_mps2", "value": 0.0, "names": ["min_acceleration_mps2"]},
	{"property": "slide_buffer_seconds", "value": -0.01, "names": ["slide_buffer_seconds"]},
	{"property": "racer_width_m", "value": 0.0, "names": ["racer_width_m"]},
	{"property": "racer_length_m", "value": 0.0, "names": ["racer_length_m"]},
	{"property": "standing_height_m", "value": 0.0, "names": ["sliding_height_m"]},
	{"property": "sliding_height_m", "value": 0.0, "names": ["sliding_height_m"]},
	{"property": "minor_hit_speed_factor", "value": -0.1, "names": ["minor_hit_speed_factor"]},
	{"property": "minor_hit_speed_factor", "value": 1.1, "names": ["minor_hit_speed_factor"]},
]


func test_it_is_a_resource_and_the_data_file_holds_one() -> void:
	var config: MovementConfig = MovementConfig.new()
	check(config is Resource, "MovementConfig is a Resource")
	check_eq(config.get_class(), "Resource", "engine class")
	var data: MovementConfig = load(Fixture.MOVEMENT_CONFIG_PATH) as MovementConfig
	if check_not_null(data, "%s is a MovementConfig" % Fixture.MOVEMENT_CONFIG_PATH):
		check_eq(ScriptFields.different_fields(config, data), PackedStringArray(),
				"tunables whose value in the data file is not the script default")


func test_the_starting_values_have_no_problem() -> void:
	check_eq(MovementConfig.new().problems(), PackedStringArray(),
			"problems of the script defaults")
	check_eq(Fixture.load_movement_config().problems(), PackedStringArray(),
			"problems of the data file")


func test_the_table_of_rejected_values_names_every_tunable() -> void:
	var tunables: PackedStringArray = ScriptFields.names_of(MovementConfig.new())
	check(tunables.has("base_speed_mps") and tunables.has("sliding_height_m"),
			"the tunables of the script were read: %d" % tunables.size())
	var with_a_row: Dictionary[String, bool] = {}
	var unknown: PackedStringArray = PackedStringArray()
	for row: Dictionary in REJECTED:
		var property: String = row["property"]
		with_a_row[property] = true
		if not tunables.has(property) and not unknown.has(property):
			unknown.append(property)
	var missing: PackedStringArray = PackedStringArray()
	for tunable: String in tunables:
		if not with_a_row.has(tunable):
			missing.append(tunable)
	check_eq(missing, PackedStringArray(), "tunables without a rejected value")
	check_eq(unknown, PackedStringArray(), "rows that name no tunable")


func test_each_value_outside_its_range_is_reported_by_name() -> void:
	check_rows(REJECTED)


func test_values_that_contradict_each_other_are_reported() -> void:
	# These depend on the other tunables, so each value is built from the starting values.
	var start: MovementConfig = MovementConfig.new()
	var rows: Array[Dictionary] = [
		{"property": "base_speed_mps", "value": start.speed_cap_mps + 0.5,
			"names": ["speed_cap_mps"]},
		{"property": "speed_cap_mps", "value": start.base_speed_mps - 0.1,
			"names": ["speed_cap_mps"]},
		{"property": "lane_width_m", "value": start.racer_width_m - 0.1,
			"names": ["racer_width_m"]},
		{"property": "racer_width_m", "value": start.lane_width_m + 0.1,
			"names": ["racer_width_m"]},
		{"property": "standing_height_m", "value": start.sliding_height_m,
			"names": ["sliding_height_m"]},
		{"property": "sliding_height_m", "value": start.standing_height_m,
			"names": ["sliding_height_m"]},
		{"property": "sliding_height_m", "value": start.standing_height_m + 0.1,
			"names": ["sliding_height_m"]},
		{"property": "max_queued_lane_shifts",
			"value": MovementConfig.QUEUED_LANE_SHIFTS_LIMIT + 1,
			"names": ["max_queued_lane_shifts"]},
	]
	check_rows(rows)


func test_a_value_that_is_not_a_finite_number_is_reported_alone() -> void:
	var start: MovementConfig = MovementConfig.new()
	var numbers: int = 0
	for tunable: String in ScriptFields.names_of(start):
		if typeof(start.get(tunable)) != TYPE_FLOAT:
			continue
		numbers += 1
		for value: float in [NAN, INF, -INF]:
			var config: MovementConfig = MovementConfig.new()
			config.set(tunable, value)
			check_eq(config.problems(),
					PackedStringArray(["%s must be a finite number" % tunable]),
					"problems with %s = %s" % [tunable, value])
	check(numbers >= 2, "tunables with a fraction that were tried: %d" % numbers)
	# Beside such a value no range is checked: every comparison with it would be false.
	var broken: MovementConfig = MovementConfig.new()
	broken.jump_apex_m = NAN
	broken.slide_seconds = INF
	broken.lane_count = 0
	check_eq(named_tunables(broken.problems()),
			PackedStringArray(["jump_apex_m", "slide_seconds"]),
			"two values that are not finite beside a lane count of 0")
	broken.jump_apex_m = start.jump_apex_m
	broken.slide_seconds = start.slide_seconds
	check_eq(named_tunables(broken.problems()), PackedStringArray(["lane_count"]),
			"the lane count, once the two values are finite again")


func test_several_problems_are_reported_together() -> void:
	var config: MovementConfig = MovementConfig.new()
	config.base_speed_mps = -1.0
	config.lane_count = 0
	config.racer_length_m = 0.0
	check_eq(named_tunables(config.problems()),
			PackedStringArray(["base_speed_mps", "lane_count", "racer_length_m"]),
			"three wrong values, in the order of the tunables")


func test_values_on_the_edge_of_their_range_are_accepted_and_run() -> void:
	var config: MovementConfig = Fixture.load_movement_config()
	config.speed_cap_mps = config.base_speed_mps
	config.jump_buffer_seconds = 0.0
	config.coyote_seconds = 0.0
	config.slide_buffer_seconds = 0.0
	config.acceleration_ease_rate = 0.0
	config.lane_count = 1
	config.racer_width_m = config.lane_width_m
	for cap: int in [MovementConfig.QUEUED_LANE_SHIFTS_LIMIT, 0]:
		config.max_queued_lane_shifts = cap
		check_eq(config.problems(), PackedStringArray(),
				"problems of the edge values with a queue cap of %d" % cap)
	# A minor hit may take all of the speed, or none of it.
	for kept: float in [1.0, 0.0]:
		config.minor_hit_speed_factor = kept
		check_eq(config.problems(), PackedStringArray(),
				"problems of the edge values with %s of the speed kept after a minor hit" % kept)
	for rate: int in Fixture.RATES:
		var fx: Fixture = Fixture.new(rate, null, config)
		fx.place(fx.params.middle_lane(), false)
		# With an ease rate of 0 the smallest acceleration alone brings the racer to its speed.
		var count: int = fx.ticks(config.base_speed_mps / config.min_acceleration_mps2) + 1
		var seen: int = 0
		var problems: PackedStringArray = PackedStringArray()
		# A jump after a moment; in each of the other ticks a lane press, left and right in turn.
		var jump_tick: int = fx.moment()
		for index: int in count:
			var pressed: int = InputFrame.LANE_LEFT
			if index == jump_tick:
				pressed = InputFrame.JUMP
			elif index % 2 == 1:
				pressed = InputFrame.LANE_RIGHT
			seen |= fx.step(pressed)
			if fx.state.forward_speed > config.speed_cap_mps:
				problems.append("tick %d is faster than the cap" % index)
			if fx.state.lateral != 0.0:
				problems.append("tick %d leaves the only lane" % index)
			if not is_finite(fx.state.s) or not is_finite(fx.state.height):
				problems.append("tick %d has a position that is not a number" % index)
		check_eq(problems, PackedStringArray(), "ticks with the edge values, %s" % fx.label())
		check_eq(fx.state.forward_speed, config.base_speed_mps,
				"the speed is reached, %s" % fx.label())
		check_eq(seen & MovementIntegrator.LANE_CHANGE_STARTED, 0,
				"lane changes with one lane, %s" % fx.label())
		check(seen & MovementIntegrator.JUMP_STARTED != 0, "the racer jumped, %s" % fx.label())
		check(seen & MovementIntegrator.LANDED != 0, "and landed, %s" % fx.label())


func test_a_changed_copy_leaves_the_data_of_the_files_as_it_is() -> void:
	# The suites change copies of the tunables (another tick rate, another air time). The
	# engine hands out one object per data file, so a change of that object would reach every
	# later suite of the run.
	var movement_data: MovementConfig = load(Fixture.MOVEMENT_CONFIG_PATH) as MovementConfig
	var simulation_data: SimulationConfig = (
			load(Fixture.SIMULATION_CONFIG_PATH) as SimulationConfig)
	var rate_of_the_file: int = simulation_data.ticks_per_second
	var copy: MovementConfig = Fixture.load_movement_config()
	check(copy != movement_data, "load_movement_config gives a copy")
	copy.base_speed_mps *= 2.0
	copy.lane_count += 2
	var fx: Fixture = Fixture.new(rate_of_the_file * 2, null, copy)
	check_eq(fx.simulation.ticks_per_second, rate_of_the_file * 2, "rate of the fixture")
	check(fx.simulation != simulation_data, "the fixture has tick settings of its own")
	check_eq(simulation_data.ticks_per_second, rate_of_the_file, "rate of the data file after")
	check_eq(ScriptFields.different_fields(movement_data, MovementConfig.new()),
			PackedStringArray(), "tunables of the data file that the copy changed")
	var loaded_again: SimulationConfig = (
			load(Fixture.SIMULATION_CONFIG_PATH) as SimulationConfig)
	check_eq(ScriptFields.different_fields(loaded_again, SimulationConfig.new()),
			PackedStringArray(), "tick settings that a later load of the file sees changed")


## Sets the one tunable of each row on fresh starting values and compares the tunables that
## the problems name with the row.
func check_rows(rows: Array[Dictionary]) -> void:
	for row: Dictionary in rows:
		var config: MovementConfig = MovementConfig.new()
		var property: String = row["property"]
		var value: Variant = row["value"]
		var expected: Array = row["names"]
		var note: String = "%s = %s" % [property, value]
		if not check_eq(typeof(value), typeof(config.get(property)),
				"type of the value, %s" % note):
			continue
		config.set(property, value)
		check_eq(named_tunables(config.problems()), PackedStringArray(expected),
				"tunables that the problems name, %s" % note)


## The first word of each problem: the tunable that it names.
func named_tunables(problems: PackedStringArray) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for problem: String in problems:
		names.append(problem.get_slice(" ", 0))
	return names
