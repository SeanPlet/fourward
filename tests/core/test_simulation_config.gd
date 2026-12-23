extends "res://tests/harness/suite.gd"
## `SimulationConfig` (docs/TECHNICAL_PLAN.md TD-002): the conversion of seconds to whole ticks
## and the validation. The default values are compared with their sources in
## tests/data/test_simulation_defaults.gd.

## TD-002 item 5: "nearest tick, at least one"; 0.16 s is 9.6 ticks at 60 and "becomes 10",
## 0.08 s is 4.8 and "becomes 5"; "at 120 they are 19.2 and 9.6". The other starting values of
## 01 "Baseline movement" are whole numbers of ticks at both rates.
const CONVERSIONS: Array[Dictionary] = [
	{"seconds": 0.16, "at_60": 10, "at_120": 19},
	{"seconds": 0.08, "at_60": 5, "at_120": 10},
	{"seconds": 0.10, "at_60": 6, "at_120": 12},
	{"seconds": 0.7, "at_60": 42, "at_120": 84},
	{"seconds": 0.35, "at_60": 21, "at_120": 42},
	{"seconds": 1.2, "at_60": 72, "at_120": 144},
	{"seconds": 1.5, "at_60": 90, "at_120": 180},
	{"seconds": 0.75, "at_60": 45, "at_120": 90},
	{"seconds": 60.0, "at_60": 3600, "at_120": 7200},
]


func test_seconds_become_the_nearest_whole_tick() -> void:
	var at_60: SimulationConfig = config_at(60)
	var at_120: SimulationConfig = config_at(120)
	for row: Dictionary in CONVERSIONS:
		var seconds: float = row["seconds"]
		check_eq(at_60.seconds_to_ticks(seconds), row["at_60"], "%s s at 60" % seconds)
		check_eq(at_120.seconds_to_ticks(seconds), row["at_120"], "%s s at 120" % seconds)


func test_the_nearest_tick_is_taken_on_both_sides_of_a_half() -> void:
	for rate: int in [30, 60, 120, 144]:
		var config: SimulationConfig = config_at(rate)
		for whole: int in [1, 2, 9, 57]:
			check_eq(config.seconds_to_ticks((float(whole) + 0.4) / float(rate)), whole,
					"%d.4 ticks at %d" % [whole, rate])
			check_eq(config.seconds_to_ticks((float(whole) + 0.6) / float(rate)), whole + 1,
					"%d.6 ticks at %d" % [whole, rate])


func test_a_duration_is_at_least_one_tick() -> void:
	var config: SimulationConfig = config_at(60)
	check_eq(config.seconds_to_ticks(0.0), 1, "0 s")
	check_eq(config.seconds_to_ticks(0.001), 1, "0.001 s")
	check_eq(config.seconds_to_ticks(0.4 / 60.0), 1, "0.4 ticks")
	check_eq(config.seconds_to_ticks(-1.0), 1, "a negative duration")


func test_tick_seconds_and_ticks_to_seconds() -> void:
	for rate: int in [60, 120]:
		var config: SimulationConfig = config_at(rate)
		check_eq(config.tick_seconds(), 1.0 / float(rate), "length of one tick at %d" % rate)
		check_eq(config.ticks_to_seconds(0), 0.0, "0 ticks at %d" % rate)
		check_eq(config.ticks_to_seconds(rate), 1.0, "one second of ticks at %d" % rate)
		check_eq(config.ticks_to_seconds(rate * 10), 10.0, "ten seconds of ticks at %d" % rate)
		for row: Dictionary in CONVERSIONS:
			var seconds: float = row["seconds"]
			var back: float = config.ticks_to_seconds(config.seconds_to_ticks(seconds))
			check_near(back, seconds, 0.5 * config.tick_seconds() + 0.000000001,
					"%s s to ticks and back at %d" % [seconds, rate])


func test_the_defaults_have_no_problem() -> void:
	check_eq(SimulationConfig.new().problems().size(), 0, "problems of the default values")
	check_eq(config_at(120).problems().size(), 0, "problems at 120 ticks per second")


func test_values_that_cannot_run_a_simulation_are_reported() -> void:
	var config: SimulationConfig = SimulationConfig.new()
	config.ticks_per_second = 0
	check_eq(config.problems().size(), 1, "problems with a rate of 0")
	check_contains(config.problems()[0], "ticks_per_second", "the problem names the value")
	config.ticks_per_second = 60
	config.max_ticks_per_frame = 0
	check_eq(config.problems().size(), 1, "problems with no tick per frame")
	check_contains(config.problems()[0], "max_ticks_per_frame", "the problem names the value")
	config.max_ticks_per_frame = 4
	config.max_replay_ticks = -1
	check_eq(config.problems().size(), 1, "problems with a negative replay window")
	check_contains(config.problems()[0], "max_replay_ticks", "the problem names the value")
	config.ticks_per_second = -60
	config.max_ticks_per_frame = -4
	check_eq(config.problems().size(), 3, "problems with three wrong values")


func test_it_is_a_resource_without_a_node() -> void:
	var config: SimulationConfig = SimulationConfig.new()
	check(config is Resource, "SimulationConfig is a Resource")
	check_eq(config.get_class(), "Resource", "engine class")


func config_at(ticks_per_second: int) -> SimulationConfig:
	var config: SimulationConfig = SimulationConfig.new()
	config.ticks_per_second = ticks_per_second
	return config
