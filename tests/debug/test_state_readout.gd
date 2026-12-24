extends "res://tests/harness/suite.gd"
## The state read-out of the debug module (task 01-input-latency-tick-rate item 6), loaded by
## the real shell with the debug-build check injected: every duration tunable in seconds and in
## the effective ticks of the active rate, and frame statistics. It writes no simulation state,
## and a shell that is not a debug build loads no module and so no read-out.
##
## Like every script outside scripts/debug this suite names no class of that folder (layer rule
## R9): it reaches the module through the shell and `call`.

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const TUNABLES: PackedStringArray = [
	"lane_change_seconds", "slide_seconds", "jump_buffer_seconds", "slide_buffer_seconds",
	"coyote_seconds", "jump_air_seconds", "minor_recovery_seconds", "major_recovery_seconds",
	"fall_recovery_seconds", "recovery_protection_seconds",
]

var _shells: Array[GameManager] = []


func tear_down() -> void:
	for shell: GameManager in _shells:
		shell.free()
	_shells.clear()


func test_the_readout_shows_each_tunable_in_ticks_of_the_rate_and_writes_no_state() -> void:
	var shell: GameManager = _make_shell(true)
	var tools: Node = shell.get_context().debug_tools
	if not check_not_null(tools, "a debug build loads the module"):
		return
	var readout: Node = tools.call(&"get_state_readout")
	if not check_not_null(readout, "the module has a state read-out"):
		return
	check_eq(readout.get(&"visible"), false, "the read-out starts hidden")
	var screen: RaceScreen = shell.get_race_screen()
	var driver: SimulationDriver = screen.get_driver()
	driver.auto_advance = false
	var config: SimulationConfig = screen.get_simulation_config()
	for index: int in driver.get_simulation().get_start_tick() + config.seconds_to_ticks(0.5):
		driver.advance(config.tick_seconds())
		screen.refresh_view()
	var hash_before: int = driver.get_simulation().state_hash()
	var ticks_before: int = driver.get_tick_count()
	tools.call(&"set_state_readout_visible", true)
	check_eq(tools.call(&"is_state_readout_visible"), true, "shown")
	for index: int in 3:
		readout.call(&"refresh")
	check_eq(driver.get_simulation().state_hash(), hash_before, "the state hash after the read-out")
	check_eq(driver.get_tick_count(), ticks_before, "no tick stepped by the read-out")
	var text: String = readout.call(&"get_text")
	check_contains(text, "tick rate %d per second" % config.ticks_per_second, "rate")
	check_contains(text, "frames", "frame statistics")
	var movement: MovementConfig = shell.get_context().movement_config
	for rate: int in [config.ticks_per_second, 120 if config.ticks_per_second != 120 else 60]:
		var at_rate: SimulationConfig = config.duplicate() as SimulationConfig
		at_rate.ticks_per_second = rate
		var params: MovementParams = (driver.get_simulation().get_params() if rate
				== config.ticks_per_second else MovementParams.new(movement, at_rate))
		var rows: Array = readout.call(&"duration_rows", movement, params)
		check_eq(rows.size(), TUNABLES.size(), "rows at %d ticks per second" % rate)
		for row: Dictionary in rows:
			var seconds: float = movement.get(String(row["name"]))
			check_eq(row["seconds"], seconds, "%s in seconds" % row["name"])
			check_eq(row["ticks"], at_rate.seconds_to_ticks(seconds),
					"%s in ticks at %d per second" % [row["name"], rate])
			if rate == config.ticks_per_second:
				check_contains(text, String(row["name"]), "the text lists %s" % row["name"])
	for name: String in TUNABLES:
		check_contains(text, name, "tunable %s" % name)
	var line: String = readout.call(&"frame_line", PackedInt64Array([8000, 9000, 10000]))
	check_contains(line, "mean 9.00 ms, p99 10.00 ms, max 10.00 ms", "frame statistics")
	var plain: GameManager = _make_shell(false)
	check_null(plain.get_context().debug_tools, "no module, so no read-out, outside a debug build")


func _make_shell(is_debug_build: bool) -> GameManager:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	var shell: GameManager = scene.instantiate() as GameManager
	shell.user_args = UserArgs.new()
	shell.embedded = true
	shell.debug_build_check = func() -> bool: return is_debug_build
	scene_tree().root.add_child(shell)
	_shells.append(shell)
	return shell
