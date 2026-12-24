class_name LatencyArgs
extends RefCounted
## The user arguments of the latency instrument (scenes/benchmark/latency_probe.tscn;
## docs/BENCHMARKING.md section 15; docs/plans/PHASE_01.md section 4.2), checked and typed.
## Built on the shared parser `UserArgs`. A refused argument ends the run before anything is
## built, so a typing error cannot start a run with other conditions than the intended ones.
##
##   --tick-rate=<n>        ticks per second of this run, 1 to 480; default: the data file. The
##                          data file itself is never changed: the run uses a copy
##   --fps-cap=<n>          `Engine.max_fps`, 0 (uncapped) to 1000; default 120
##   --injections=<n>       seeded presses, 1 to 5000; default 300. A condition needs at least
##                          `CONDITION_MINIMUM` of them (plan section 4.2)
##   --seed=<int>           seed of the delays and of the order of the actions
##   --inject=<thread|main> where the presses are injected from; default thread
##   --warmup=<seconds>     race time after GO before the first press, 0 to 60; default 2
##   --max-seconds=<s>      the run fails if it is not done by then, 10 to 3600; default 900
##   --label=<text>         1 to 64 characters of [A-Za-z0-9._-]
##   --out=<path>.json      the result file; missing folders are created
##   --mode=<latency|cost>  latency (default): the injected presses. cost: no press; every
##                          rendered frame times one step of a separate race of four racers
##                          and a restore with a replay of `max_replay_ticks` ticks
##   --cost-frames=<n>      frames that the cost mode times, 60 to 100000; default 1200

const KNOWN: PackedStringArray = [
	"tick-rate", "fps-cap", "injections", "seed", "inject", "warmup", "max-seconds", "label",
	"out", "mode", "cost-frames",
]
const INJECT_THREAD: String = "thread"
const INJECT_MAIN: String = "main"
const INJECT_MODES: PackedStringArray = [INJECT_THREAD, INJECT_MAIN]
const MODE_LATENCY: String = "latency"
const MODE_COST: String = "cost"
const MODES: PackedStringArray = [MODE_LATENCY, MODE_COST]
const DEFAULT_COST_FRAMES: int = 1200
const MIN_COST_FRAMES: int = 60
const MAX_COST_FRAMES: int = 100000
## Tick rate 0 means: the rate of the data file.
const TICK_RATE_FROM_DATA: int = 0
const MIN_TICK_RATE: int = 1
const MAX_TICK_RATE: int = 480
const DEFAULT_FPS_CAP: int = 120
const MAX_FPS_CAP: int = 1000
const DEFAULT_INJECTIONS: int = 300
const MAX_INJECTIONS: int = 5000
## The smallest number of presses that a condition of plan section 4.2 may have.
const CONDITION_MINIMUM: int = 300
const DEFAULT_SEED: int = 20261224
const DEFAULT_WARMUP_SECONDS: float = 2.0
const MAX_WARMUP_SECONDS: float = 60.0
const DEFAULT_MAX_SECONDS: float = 900.0
const MIN_MAX_SECONDS: float = 10.0
const MAX_MAX_SECONDS: float = 3600.0

var tick_rate: int = TICK_RATE_FROM_DATA
var fps_cap: int = DEFAULT_FPS_CAP
var injections: int = DEFAULT_INJECTIONS
var seed_value: int = DEFAULT_SEED
var inject_mode: String = INJECT_THREAD
var warmup_seconds: float = DEFAULT_WARMUP_SECONDS
var max_seconds: float = DEFAULT_MAX_SECONDS
var label: String = ""
var out_path: String = ""
var mode: String = MODE_LATENCY
var cost_frames: int = DEFAULT_COST_FRAMES
## Everything that is wrong with the arguments. A run starts only if this is empty.
var problems: PackedStringArray = PackedStringArray()
## The arguments as a result stores them: a path outside `res://` keeps its file name only.
var recorded: PackedStringArray = PackedStringArray()


func _init(user_args: UserArgs) -> void:
	for unknown: String in user_args.unknown_names(KNOWN):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	tick_rate = _read_int(user_args, "tick-rate", tick_rate, MIN_TICK_RATE, MAX_TICK_RATE)
	fps_cap = _read_int(user_args, "fps-cap", fps_cap, 0, MAX_FPS_CAP)
	injections = _read_int(user_args, "injections", injections, 1, MAX_INJECTIONS)
	seed_value = user_args.get_int("seed", DEFAULT_SEED)
	warmup_seconds = _read_float(user_args, "warmup", warmup_seconds, 0.0, MAX_WARMUP_SECONDS)
	max_seconds = _read_float(user_args, "max-seconds", max_seconds, MIN_MAX_SECONDS,
			MAX_MAX_SECONDS)
	cost_frames = _read_int(user_args, "cost-frames", cost_frames, MIN_COST_FRAMES,
			MAX_COST_FRAMES)
	if user_args.has("mode"):
		var chosen: String = user_args.get_text("mode")
		if not MODES.has(chosen):
			problems.append("--mode needs one of %s, got \"%s\"" % ["|".join(MODES), chosen])
		else:
			mode = chosen
	if user_args.has("inject"):
		var chosen_inject: String = user_args.get_text("inject")
		if not INJECT_MODES.has(chosen_inject):
			problems.append("--inject needs one of %s, got \"%s\"" % ["|".join(INJECT_MODES),
					chosen_inject])
		else:
			inject_mode = chosen_inject
	if user_args.has("label"):
		label = user_args.get_text("label")
		if not BenchArgs.is_name(label, BenchArgs.LABEL_CHARACTERS):
			problems.append("--label needs 1 to %d characters of [A-Za-z0-9._-], got \"%s\""
					% [BenchArgs.MAX_NAME_LENGTH, label])
	if user_args.has("out"):
		var path: String = user_args.get_text("out")
		if not BenchArgs.is_output_path(path, ".json"):
			problems.append("--out needs a path that ends with .json and has no \"..\", got \"%s\""
					% BenchArgs.recorded_path(path))
		else:
			out_path = path
	# Last: the typed readers above add their problems to the parser.
	for problem: String in user_args.problems():
		if not problems.has(problem):
			problems.append(problem)
	for option: String in user_args.names():
		var value: String = user_args.get_text(option)
		if option == "out":
			value = BenchArgs.recorded_path(value)
		recorded.append("--%s" % option if value == "" else "--%s=%s" % [option, value])


func is_valid() -> bool:
	return problems.is_empty()


## The tick rate of the run: the argument, or the rate of the data when none was given.
func effective_tick_rate(data_rate: int) -> int:
	return data_rate if tick_rate == TICK_RATE_FROM_DATA else tick_rate


## The frame interval that a cap allows, in microseconds; 0 for an uncapped run.
func cap_interval_usec() -> int:
	return 0 if fps_cap <= 0 else roundi(1000000.0 / float(fps_cap))


func _read_int(user_args: UserArgs, option: String, fallback: int, lowest: int,
		highest: int) -> int:
	if not user_args.has(option):
		return fallback
	var text: String = user_args.get_text(option)
	if not text.is_valid_int():
		user_args.get_int(option, fallback)
		return fallback
	var value: int = text.to_int()
	if value < lowest or value > highest:
		problems.append("--%s needs a whole number from %d to %d, got %d"
				% [option, lowest, highest, value])
		return fallback
	return value


func _read_float(user_args: UserArgs, option: String, fallback: float, lowest: float,
		highest: float) -> float:
	if not user_args.has(option):
		return fallback
	var value: float = user_args.get_float(option, fallback)
	if not is_finite(value) or value < lowest or value > highest:
		problems.append("--%s needs a number from %s to %s, got \"%s\"" % [option,
				BenchResult.number_text(lowest), BenchResult.number_text(highest),
				user_args.get_text(option)])
		return fallback
	return value
