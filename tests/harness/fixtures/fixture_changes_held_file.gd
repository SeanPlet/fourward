extends "res://tests/harness/suite.gd"
## Fixture of tests/harness/test_data_hold.gd, never part of the default run: it changes the tick
## rate of the loaded simulation tunables in place and leaves it so. The test that runs it holds
## the file, sees the run fail, and puts the value back.

const CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"


func test_changes_a_loaded_data_file_in_place() -> void:
	var config: SimulationConfig = load(CONFIG_PATH) as SimulationConfig
	config.ticks_per_second += 1
	check(config.ticks_per_second > 0, "the tick rate was changed")
