extends SceneTree
## The headless half of gate criterion G1 (docs/plans/PHASE_01.md section 4.1): the ten clean
## recorded input scripts of the greybox course, one after another in one process, each race
## run twice for the comparison of the state hashes.
##   tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>
##   tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file> --rate=<n>
## Writes one JSON line per race to `<file>` (and prints it), as judged by `CleanFinishChecker`.
## `--out` is required: later tasks run the tool again and keep their own log. The tick rate
## is the one of resources/movement/simulation_config.tres unless `--rate` names another.
## `--speed=<m/s>` runs every script at another base speed than the one it was recorded with:
## the presses then come at the wrong places, which shows the answer of the tool to races that
## are not clean.
##
## Exit code: 0 if all ten races are clean finishes, 1 if one is not, 2 if the arguments are
## wrong or the file cannot be written.
##
## The keys of a line: `script`, `course`, `seed`, `tick_rate`, `base_speed_mps`, `start_tick`
## (the first racing tick; tick 0 is the first tick of the countdown, TD-033), `finish_tick`
## and `finish_fraction` (the tick that crossed the finish gate and the share of it before the
## crossing), `race_seconds` (the time of the `finished` event), `checkpoints`, `hits`, `falls`,
## `recoveries`, `stalled_ticks`, `overlap_ticks`, `engine_errors` (logged by the engine during
## the two runs), `hash_samples` (state hashes taken: after every 60th tick and at the finish),
## `final_hash`, `samples_hash` (one hash over all samples), `hashes_equal` (the second run gave
## the same samples), `problems` (why the race is not clean; empty if it is) and `clean`.

const Kit := preload("res://tests/race/race_kit.gd")
const UserArgsScript := preload("res://scripts/boot/user_args.gd")
const EngineErrorCapture := preload("res://tests/harness/engine_error_capture.gd")

const ARG_OUT: String = "out"
const ARG_RATE: String = "rate"
const ARG_SPEED: String = "speed"
const EXIT_CLEAN: int = 0
const EXIT_NOT_CLEAN: int = 1
const EXIT_USAGE: int = 2


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var rate: int = arguments.get_int(ARG_RATE, Kit.load_simulation().ticks_per_second)
	var speed: float = arguments.get_float(ARG_SPEED, 0.0)
	var out_path: String = arguments.get_text(ARG_OUT)
	var problems: PackedStringArray = arguments.problems()
	for unknown: String in arguments.unknown_names(PackedStringArray([ARG_OUT, ARG_RATE,
			ARG_SPEED])):
		problems.append("unknown argument: --%s" % unknown)
	if out_path == "":
		problems.append("--out=<file> is required")
	if rate < 1:
		problems.append("--rate needs a number above 0")
	if arguments.has(ARG_SPEED) and not (is_finite(speed) and speed > 0.0):
		problems.append("--speed needs a number above 0")
	if not problems.is_empty():
		for problem: String in problems:
			print("FINISH_RUNS_ERROR %s" % problem)
		quit(EXIT_USAGE)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(
			out_path.get_base_dir()))
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("FINISH_RUNS_ERROR cannot write %s" % out_path)
		quit(EXIT_USAGE)
		return
	var capture: EngineErrorCapture = EngineErrorCapture.new()
	OS.add_logger(capture)
	var clean: int = 0
	var seen: Dictionary[String, String] = {}
	for script_name: String in Kit.CLEAN_SCRIPTS:
		var line: Dictionary[String, Variant] = run_script(script_name, rate, speed, capture,
				seen)
		var text: String = JSON.stringify(line, "", false, true)
		file.store_line(text)
		print("FINISH_RUN %s" % text)
		var is_clean: bool = line["clean"]
		clean += 1 if is_clean else 0
	OS.remove_logger(capture)
	file.close()
	var races: int = Kit.CLEAN_SCRIPTS.size()
	print("FINISH_RUNS_SUMMARY races=%d clean=%d not_clean=%d tick_rate=%d out=%s"
			% [races, clean, races - clean, rate, out_path])
	quit(EXIT_CLEAN if clean == races else EXIT_NOT_CLEAN)


## The race of one recorded script, run twice, as one line of the log. `speed` above 0 replaces
## the base speed that the script was recorded with. `seen` holds the hash over the samples of
## every race so far: ten clean finishes are ten different races.
func run_script(script_name: String, rate: int, speed: float, capture: EngineErrorCapture,
		seen: Dictionary[String, String]) -> Dictionary[String, Variant]:
	var recording: RaceInputScript = Kit.load_recording(script_name)
	if recording == null:
		capture.drain_errors()
		return {"script": script_name, "tick_rate": rate, "clean": false,
				"problems": ["the recorded script does not load"]}
	if speed > 0.0:
		# A copy: the data file keeps the speed it was recorded with.
		recording = recording.duplicate() as RaceInputScript
		recording.recorded_speed_mps = speed
	var first: Dictionary[String, Variant] = Kit.play(recording, rate)
	var second: Dictionary[String, Variant] = Kit.play(recording, rate)
	var engine_errors: PackedStringArray = capture.drain_errors()
	var checker: CleanFinishChecker = first["checker"]
	var repeat: CleanFinishChecker = second["checker"]
	var race_setup: RaceSetup = first["setup"]
	var simulation: RaceSimulation = first["simulation"]
	var events: Array[RaceEvent] = first["events"]
	var summary: Dictionary[String, Variant] = checker.summary()
	var problems: PackedStringArray = checker.verdict(repeat, engine_errors.size())
	for problem: String in repeat.problems():
		problems.append("second run: %s" % problem)
	for problem: String in recording.problems():
		problems.append("script: %s" % problem)
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in checker.get_hashes():
		writer.write_s64(sample)
	var samples_hash: String = SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes()))
	if seen.has(samples_hash):
		problems.append("the same race as %s" % seen[samples_hash])
	seen[samples_hash] = script_name
	var race_seconds: float = -1.0
	for event: RaceEvent in Kit.events_of(events, RaceEvents.FINISHED):
		if event.actor_slot == recording.slot:
			race_seconds = event.magnitude
	for error: String in engine_errors:
		print("FINISH_RUNS_ENGINE_ERROR %s: %s" % [script_name, error])
	return {
		"script": script_name,
		"course": String(race_setup.course.course_id),
		"seed": recording.race_seed,
		"tick_rate": rate,
		"base_speed_mps": race_setup.movement.base_speed_mps,
		"start_tick": simulation.get_start_tick(),
		"finish_tick": summary["finish_tick"],
		"finish_fraction": summary["finish_fraction"],
		"race_seconds": race_seconds,
		"checkpoints": summary["checkpoints"],
		"hits": summary["hits"],
		"falls": summary["falls"],
		"recoveries": summary["recoveries"],
		"stalled_ticks": summary["stalled_ticks"],
		"overlap_ticks": summary["overlap_ticks"],
		"engine_errors": engine_errors.size(),
		"hash_samples": summary["hash_samples"],
		"final_hash": summary["final_hash"],
		"samples_hash": samples_hash,
		"hashes_equal": (not checker.get_hashes().is_empty()
				and checker.get_hashes() == repeat.get_hashes()),
		"problems": Array(problems),
		"clean": problems.is_empty(),
	}
