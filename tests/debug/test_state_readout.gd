extends "res://tests/harness/suite.gd"
## The state read-out of the debug module (task 01-input-latency-tick-rate item 6), loaded by
## the real shell with the debug-build check injected: every duration tunable in seconds and in
## the effective ticks of the active rate, and frame statistics. It writes no simulation state,
## and a shell that is not a debug build loads no module and so no read-out. The same shells check
## the skill read-out of task 02-flow-hud-feedback (`_check_skill_readout`) with its grind and
## draft lines of task 03-traversal-feedback (`_check_traversal_lines`).
##
## Like every script outside scripts/debug this suite names no class of that folder (layer rule
## R9): it reaches the module through the shell and `call`.

const FlowKit := preload("res://tests/flow/flow_kit.gd")

const SHELL_SCENE_PATH: String = "res://scenes/app/game_manager.tscn"
const SKILLED_SCRIPT_PATH: String = "res://resources/maps/greybox_scripts/skill_skilled.tres"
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
	_check_skill_readout(shell)
	var plain: GameManager = _make_shell(false)
	check_null(plain.get_context().debug_tools,
			"no module, so no state read-out and no skill read-out, outside a debug build")


## The skill read-out of task 02-flow-hud-feedback (01 "Developer HUD"), on the shell of the debug
## build: the race of the skilled recorded script up to its first grant, then the same grant
## once more through the test entry point, which the race refuses as a duplicate. The read-out
## lists the records of the skill log with outcome, reason and approach timing, the attempts of
## the racer, its chain charge and its speed sources, and writes no state.
func _check_skill_readout(shell: GameManager) -> void:
	var tools: Node = shell.get_context().debug_tools
	var skills: Node = tools.call(&"get_skill_readout")
	if not check_not_null(skills, "the module has a skill read-out"):
		return
	check_eq(skills.get(&"visible"), false, "the skill read-out starts hidden")
	var screen: RaceScreen = shell.get_race_screen()
	var recording: RaceInputScript = load(SKILLED_SCRIPT_PATH) as RaceInputScript
	if not check_eq(screen.start_race(ScriptedRaceRuns.setup_for(recording, shell.get_context()),
			recording), OK, "the race of the skilled script starts"):
		return
	var driver: SimulationDriver = screen.get_driver()
	var config: SimulationConfig = screen.get_simulation_config()
	var simulation: RaceSimulation = driver.get_simulation()
	var limit: int = simulation.get_start_tick() + config.seconds_to_ticks(30.0)
	while FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED).is_empty() and limit > 0:
		limit -= driver.advance(config.tick_seconds())
	var granted: Array[SkillLogEntry] = FlowKit.records(simulation, SkillLog.OUTCOME_GRANTED)
	if not check(not granted.is_empty(), "the skilled script earns a grant"):
		return
	var first: SkillLogEntry = granted[0]
	simulation.submit_skill_event(screen.get_racer_slot(), SkillEvent.skill(first.key,
			first.group_id, RewardGroup.Kind.HAZARD, first.base_flow))
	driver.advance(config.tick_seconds())
	screen.refresh_view()
	var refused: Array[SkillLogEntry] = FlowKit.records(simulation, SkillLog.OUTCOME_REFUSED,
			SkillLog.REASON_DUPLICATE)
	check_eq(refused.size(), 1, "the grant of the same action again is refused")
	var hash_before: int = simulation.state_hash()
	var ticks_before: int = driver.get_tick_count()
	tools.call(&"set_skill_readout_visible", true)
	check_eq(tools.call(&"is_skill_readout_visible"), true, "the skill read-out is shown")
	for index: int in 3:
		skills.call(&"refresh")
	check_eq(simulation.state_hash(), hash_before, "the state hash after the skill read-out")
	check_eq(driver.get_tick_count(), ticks_before, "no tick stepped by the skill read-out")
	var text: String = skills.call(&"get_text")
	var tick_seconds: float = config.tick_seconds()
	var racer: RacerState = driver.get_current_state().racer_of_slot(screen.get_racer_slot())
	for wanted: String in ["SKILL READ-OUT", "approach timing", "speed sources:",
			"chain: charge %d" % racer.flow.powerstep.charge, "FLOW %d / " % racer.flow.meter]:
		check_contains(text, wanted, "the skill read-out shows %s" % wanted)
	var listed: PackedStringArray = skills.call(&"log_lines", simulation.get_skill_log(),
			screen.get_racer_slot(), tick_seconds, 10)
	check_contains(listed[0], "refused duplicate", "the newest record is the refusal")
	for entry_line: String in listed:
		check_contains(text, entry_line, "the text lists the record")
	var last: SkillLogEntry = granted[granted.size() - 1]
	var grant_line: String = skills.call(&"record_line", last, tick_seconds)
	check_contains(grant_line, "opportunity %d: granted %s" % [last.opportunity_id, last.reason],
			"a grant with its opportunity")
	if first.start_tick >= 0:
		check_contains(skills.call(&"record_line", first, tick_seconds), "approach %d ticks"
				% absi(first.last_safe_tick - first.start_tick), "the approach timing of a grant")
	if check(racer.skills.size() > 0, "the racer has skill attempts"):
		var newest: int = racer.skills.size() - 1
		check_contains(text, "opportunity %d: started tick %d" % [racer.skills.opportunity_ids[
				newest], racer.skills.start_ticks[newest]], "the newest attempt and its timing")
	# The speed sources of a running boost and of a mini-turbo, from the rules of the race.
	var boosted: FlowComponent = FlowComponent.new()
	boosted.boost.kind = BoostState.Kind.BOOST
	boosted.boost.ticks_left = 30
	boosted.powerstep.turbo_tier = 1
	boosted.powerstep.turbo_ticks_left = 12
	var economy: FlowEconomy = FlowEconomy.new(FlowKit.config(), config, 1)
	var sources: String = skills.call(&"source_line", boosted, economy)
	check_contains(sources, "BOOST (30 ticks), mini-turbo tier 1 (12 ticks)", "both sources")
	check_contains(sources, "movement takes x%.3f" % economy.speed_multiplier(boosted),
			"the multiplier that the movement takes")
	_check_traversal_lines(skills, text, racer, config)


## The grind and the draft of the racer in the skill read-out (task 03-traversal-feedback): the
## lines of the race state in the text, and the lines of a racer on a rail, in a transfer, with an
## undecided exit, and of a draft before its delay, accruing, at the cap of its encounter and
## outside the range. The numbers of 01 "Slipstream / overtaking" are written out: 0.5 s of delay,
## 12 FLOW per encounter, 2 s of renewal.
func _check_traversal_lines(skills: Node, text: String, racer: RacerState,
		config: SimulationConfig) -> void:
	check_contains(text, skills.call(&"grind_line", racer.motion, racer.grind),
			"the text shows the grind of the racer")
	check_contains(text, skills.call(&"draft_line", racer.draft, FlowKit.config(), config),
			"the text shows the draft of the racer")
	check_contains(text, "grind: %s, off the rails" % MotionState.Mode.keys()[racer.motion.mode],
			"a racer off the rails")
	var motion: MotionState = MotionState.new()
	motion.mode = MotionState.Mode.GRINDING
	var grind: GrindState = GrindState.new()
	grind.rail_id = 3
	grind.entry_tick = 1200
	grind.transfer_id = 9
	grind.jump_tick = 1190
	check_contains(skills.call(&"grind_line", motion, grind),
			"grind: GRINDING, on rail 3 since tick 1200, transfer 9; exit undecided none, route"
			+ " transition none, last take-off tick 1190", "a racer in a rail transfer")
	motion.mode = MotionState.Mode.AIRBORNE
	grind.clear()
	grind.exit_rail_id = 4
	grind.exit_kind = GrindState.EXIT_HOP
	grind.transition_id = 11
	check_contains(skills.call(&"grind_line", motion, grind),
			"grind: AIRBORNE, off the rails; exit undecided rail 4 by a hop, route transition 11",
			"a racer in the air after a hop, over a route transition")
	var delay: int = config.seconds_to_ticks(0.5)
	var renewal: int = config.seconds_to_ticks(2.0)
	var draft: DraftState = DraftState.new()
	draft.verdict = DraftState.Verdict.IN_RANGE
	draft.draft_ticks = delay - 1
	check_contains(skills.call(&"draft_line", draft, FlowKit.config(), config),
			"draft: IN_RANGE, %d ticks in range (earns from %d), accruing no, next point 0 / %d"
			% [delay - 1, delay, config.ticks_per_second], "a draft before its delay")
	draft.draft_ticks = delay + 7
	draft.accrual = 21
	draft.encounter_flow = 4
	draft.points_total = 6
	check_contains(skills.call(&"draft_line", draft, FlowKit.config(), config),
			"%d ticks in range (earns from %d), accruing yes, next point 21 / %d; encounter 4 / 12"
			% [delay + 7, delay, config.ticks_per_second] + " FLOW, 0 ticks outside (closes at"
			+ " %d), 6 points this race" % renewal, "a draft that accrues")
	draft.encounter_flow = 12
	draft.accrual = 0
	check_contains(skills.call(&"draft_line", draft, FlowKit.config(), config),
			"accruing no, next point 0 / %d; encounter 12 / 12 FLOW" % config.ticks_per_second,
			"a draft at the cap of its encounter")
	draft.verdict = DraftState.Verdict.NONE
	draft.draft_ticks = 0
	draft.outside_ticks = 30
	check_contains(skills.call(&"draft_line", draft, FlowKit.config(), config),
			"draft: NONE, 0 ticks in range (earns from %d), accruing no" % delay,
			"a racer outside the range")
	check_contains(skills.call(&"draft_line", draft, FlowKit.config(), config),
			"30 ticks outside (closes at %d)" % renewal, "the ticks outside the range")


func _make_shell(is_debug_build: bool) -> GameManager:
	var scene: PackedScene = load(SHELL_SCENE_PATH) as PackedScene
	var shell: GameManager = scene.instantiate() as GameManager
	shell.user_args = UserArgs.new()
	shell.embedded = true
	shell.debug_build_check = func() -> bool: return is_debug_build
	scene_tree().root.add_child(shell)
	_shells.append(shell)
	return shell
