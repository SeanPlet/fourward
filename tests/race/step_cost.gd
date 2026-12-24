extends SceneTree
## Headless cost of the race simulation (docs/TECHNICAL_PLAN.md TD-004 item 6 and TD-034):
##   tools/dev/godot --headless -s res://tests/race/step_cost.gd
##   tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<file> --runs=<n>
## Microseconds per `RaceSimulation.step` for one and for four racers at each tick rate of the
## suites, and the cost of a `restore` with a replay of `SimulationConfig.max_replay_ticks`
## ticks. With `--out` the printed lines are also written to that file.
##
## The numbers are HEADLESS EDITOR-BINARY NUMBERS, NOT FRAME TIMES: the editor binary runs the
## scripts without the optimisations of an export, nothing is drawn, and no frame is made.
## They say how much of a tick the simulation alone needs in this build; the frame budget of
## an exported build is measured in Phase 05 and later (docs/PERFORMANCE_BUDGETS.md).
##
## The tool also prints how a race of four without any input ends on the greybox course: the
## evidence for what docs/TECHNICAL_PLAN.md TD-033 says about the hard limit.

const Kit := preload("res://tests/race/race_kit.gd")
const UserArgsScript := preload("res://scripts/boot/user_args.gd")

const ARG_OUT: String = "out"
const ARG_RUNS: String = "runs"
const DEFAULT_RUNS: int = 5
const LABEL: String = "headless editor-binary numbers, not frame times"
## The recorded scripts that drive the racers of the slots 0 to 3.
const FOUR_SCRIPTS: PackedStringArray = ["clean_01", "clean_05", "clean_07", "clean_09"]
const ALL_SLOTS: PackedInt32Array = [0, 1, 2, 3]
## Snapshots for the replay are taken over this much of the race, this many of them.
const SAMPLED_SECONDS: float = 55.0
const REPLAY_SAMPLES: int = 200
const MICROSECONDS_PER_SECOND: float = 1000000.0

var _lines: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var runs: int = arguments.get_int(ARG_RUNS, DEFAULT_RUNS)
	var problems: PackedStringArray = arguments.problems()
	for unknown: String in arguments.unknown_names(PackedStringArray([ARG_OUT, ARG_RUNS])):
		problems.append("unknown argument: --%s" % unknown)
	if runs < 1:
		problems.append("--runs needs a number above 0")
	if not problems.is_empty():
		for problem: String in problems:
			print("STEP_COST_ERROR %s" % problem)
		quit(2)
		return
	var version: Dictionary = Engine.get_version_info()
	emit("STEP_COST_LABEL %s (Godot %s, --headless, debug build %s, runs per workload %d)"
			% [LABEL, version.get("string", "?"), OS.is_debug_build(), runs])
	var wrong: int = 0
	for rate: int in Kit.RATES:
		measure_steps(rate, "solo_scripted", PackedInt32Array([0]),
				PackedStringArray([FOUR_SCRIPTS[0]]), runs)
		measure_steps(rate, "four_scripted", ALL_SLOTS, FOUR_SCRIPTS, runs)
		measure_steps(rate, "four_no_input", ALL_SLOTS, PackedStringArray(), runs)
	for rate: int in Kit.RATES:
		wrong += measure_replay(rate, PackedInt32Array([0]), PackedStringArray([FOUR_SCRIPTS[0]]))
		wrong += measure_replay(rate, ALL_SLOTS, FOUR_SCRIPTS)
	for rate: int in Kit.RATES:
		report_race_without_input(rate)
	emit("STEP_COST_SUMMARY wrong_replays=%d label=\"%s\"" % [wrong, LABEL])
	var out_path: String = arguments.get_text(ARG_OUT)
	if out_path != "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(
				out_path.get_base_dir()))
		var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if file == null:
			print("STEP_COST_ERROR cannot write %s" % out_path)
			quit(2)
			return
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	quit(1 if wrong > 0 else 0)


func emit(line: String) -> void:
	print(line)
	_lines.append(line)


## The inputs of every racing tick of a race up to its hard limit: entry i is the list that
## `RaceSimulation.step` takes for the tick `start_tick + i`. Built before anything is timed.
func build_frames(race_setup: RaceSetup, script_names: PackedStringArray, start_tick: int,
		limit: int) -> Array[Array]:
	var players: Array[InputScriptPlayer] = []
	for script_name: String in script_names:
		players.append(InputScriptPlayer.new(Kit.load_recording(script_name), race_setup.config,
				start_tick))
	var frames: Array[Array] = []
	var no_inputs: Array[InputFrame] = []
	for index: int in limit:
		if players.is_empty():
			frames.append(no_inputs)
			continue
		var inputs: Array[InputFrame] = []
		for player: InputScriptPlayer in players:
			player.write_frame(start_tick + index, inputs)
		frames.append(inputs)
	return frames


## Times the racing ticks of `runs` races of one workload, from the first racing tick to the
## end of the race, and prints the microseconds per step.
func measure_steps(rate: int, workload: String, slots: PackedInt32Array,
		script_names: PackedStringArray, runs: int) -> void:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots)
	var probe: RaceSimulation = Kit.make_race(race_setup)
	var frames: Array[Array] = build_frames(race_setup, script_names, probe.get_start_tick(),
			probe.get_limit_ticks())
	var per_step: PackedFloat64Array = PackedFloat64Array()
	var steps: int = 0
	for run: int in runs:
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		Kit.skip_countdown(simulation)
		steps = 0
		var ended: bool = false
		var began: int = Time.get_ticks_usec()
		while steps < frames.size() and not ended:
			var events: Array[RaceEvent] = simulation.step(frames[steps])
			steps += 1
			if not events.is_empty() and events[events.size() - 1].type == RaceEvents.RACE_ENDED:
				ended = true
		var usec: int = Time.get_ticks_usec() - began
		per_step.append(float(usec) / float(maxi(1, steps)))
	per_step.sort()
	emit(("STEP_COST workload=%s racers=%d rate=%d steps_per_run=%d runs=%d "
			+ "usec_per_step_median=%.2f min=%.2f max=%.2f tick_interval_usec=%.0f")
			% [workload, slots.size(), rate, steps, runs, per_step[per_step.size() >> 1],
			per_step[0], per_step[per_step.size() - 1], MICROSECONDS_PER_SECOND / float(rate)])


## Times `restore` followed by a replay of `max_replay_ticks` ticks from snapshots that are
## spread over a scripted race, and checks that each replay ends in the state of the first
## run. Returns the number of replays that do not.
func measure_replay(rate: int, slots: PackedInt32Array, script_names: PackedStringArray) -> int:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots)
	var first: RaceSimulation = Kit.make_race(race_setup)
	var start_tick: int = first.get_start_tick()
	var frames: Array[Array] = build_frames(race_setup, script_names, start_tick,
			first.get_limit_ticks())
	var replay_ticks: int = race_setup.config.max_replay_ticks
	var span: int = race_setup.config.seconds_to_ticks(SAMPLED_SECONDS)
	var interval: int = maxi(1, floori(float(span) / float(REPLAY_SAMPLES)))
	# The race once: a snapshot at every sample tick, and the hash `replay_ticks` ticks later.
	Kit.skip_countdown(first)
	var snapshots: Array[PackedByteArray] = []
	var sample_steps: PackedInt32Array = PackedInt32Array()
	var hashes_after: PackedInt64Array = PackedInt64Array()
	var due: Dictionary[int, int] = {}
	for index: int in span + replay_ticks + 1:
		if due.has(index):
			hashes_after[due[index]] = first.state_hash()
		if index < span and index % interval == 0:
			due[index + replay_ticks] = snapshots.size()
			snapshots.append(first.snapshot())
			sample_steps.append(index)
			hashes_after.append(0)
		first.step(frames[index])
	var replayer: RaceSimulation = Kit.make_race(race_setup)
	var restore_usec: PackedInt64Array = PackedInt64Array()
	var total_usec: PackedInt64Array = PackedInt64Array()
	var wrong: int = 0
	for sample: int in snapshots.size():
		var from: int = sample_steps[sample]
		var began: int = Time.get_ticks_usec()
		var result: Error = replayer.restore(snapshots[sample])
		var restored: int = Time.get_ticks_usec()
		for offset: int in replay_ticks:
			replayer.step(frames[from + offset])
		var done: int = Time.get_ticks_usec()
		restore_usec.append(restored - began)
		total_usec.append(done - began)
		if result != OK or replayer.state_hash() != hashes_after[sample]:
			wrong += 1
	# What a snapshot and a state hash cost on their own.
	var snapshot_usec: PackedInt64Array = PackedInt64Array()
	var hash_usec: PackedInt64Array = PackedInt64Array()
	for sample: int in snapshots.size():
		var began: int = Time.get_ticks_usec()
		replayer.snapshot()
		var taken: int = Time.get_ticks_usec()
		replayer.state_hash()
		snapshot_usec.append(taken - began)
		hash_usec.append(Time.get_ticks_usec() - taken)
	restore_usec.sort()
	total_usec.sort()
	snapshot_usec.sort()
	hash_usec.sort()
	emit(("REPLAY_COST racers=%d rate=%d replay_ticks=%d samples=%d snapshot_bytes=%d "
			+ "restore_usec_median=%d p95=%d max=%d "
			+ "restore_and_replay_usec_median=%d p95=%d max=%d "
			+ "snapshot_usec_median=%d state_hash_usec_median=%d wrong_replays=%d")
			% [slots.size(), rate, replay_ticks, snapshots.size(), snapshots[0].size(),
			at_share(restore_usec, 0.5), at_share(restore_usec, 0.95),
			at_share(restore_usec, 1.0), at_share(total_usec, 0.5),
			at_share(total_usec, 0.95), at_share(total_usec, 1.0),
			at_share(snapshot_usec, 0.5), at_share(hash_usec, 0.5), wrong])
	return wrong


## The value at a share of a sorted list: 0.5 is the median, 1.0 the largest.
func at_share(sorted_values: PackedInt64Array, share: float) -> int:
	if sorted_values.is_empty():
		return 0
	var index: int = ceili(share * float(sorted_values.size())) - 1
	return sorted_values[clampi(index, 0, sorted_values.size() - 1)]


## One race of four racers on the greybox course without any input, and how it ended.
func report_race_without_input(rate: int) -> void:
	var race_setup: RaceSetup = Kit.make_setup(rate, ALL_SLOTS)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var no_players: Array[InputScriptPlayer] = []
	var no_checkers: Array[CleanFinishChecker] = []
	var events: Array[RaceEvent] = Kit.run_race(simulation, no_players, no_checkers)
	var state: RaceState = Kit.read_state(simulation)
	var ended: RaceEvent = events[events.size() - 1]
	var line: String = ("NO_INPUT_RACE rate=%d limit_ticks=%d end_tick=%d racing_seconds=%.3f "
			+ "end=%s ranking=%s") % [rate, simulation.get_limit_ticks(), ended.tick,
			race_setup.config.ticks_to_seconds(ended.tick + 1 - state.start_tick),
			ended.context_tags, state.ranking]
	for racer: RacerState in state.racers:
		var hits: int = 0
		var falls: int = 0
		for event: RaceEvent in events:
			if event.actor_slot == racer.slot:
				hits += 1 if event.type == RaceEvents.HIT else 0
				falls += 1 if event.type == RaceEvents.FELL else 0
		line += (" | slot=%d finished=%s finish_tick=%d did_not_finish=%s s=%.2f hits=%d "
				+ "falls=%d") % [racer.slot, racer.finished, racer.finish_tick,
				racer.did_not_finish, racer.motion.s, hits, falls]
	emit(line)
