class_name BenchArgs
extends RefCounted
## The user arguments of the benchmark scene, checked and typed (docs/BENCHMARKING.md section 2).
## The names are fixed by docs/plans/PHASE_00.md section 7.4; later tasks rely on them.
## Built on the shared parser `UserArgs` (docs/TECHNICAL_PLAN.md TD-014 item 3).

const LAYERS: PackedStringArray = [
	"track", "facades", "crowd", "skyline", "train", "racers", "fx",
]
const QUALITIES: PackedStringArray = ["high", "medium", "low"]
const RUN_KINDS: PackedStringArray = ["cold", "warm"]
## Label of a run that was started without `--run-kind`. It is never aggregated as a warm run.
const RUN_KIND_UNSPECIFIED: String = "unspecified"
const DEFAULT_PRESET: String = "representative"
const DEFAULT_QUALITY: String = "high"
const DEFAULT_SEED: int = 20261222
const DEFAULT_WARMUP_SECONDS: float = 5.0
const DEFAULT_DURATION_SECONDS: float = 20.0
const MAX_DENSITY: float = 64.0
## `Viewport.scaling_3d_scale` is clamped by the engine to this range.
const MIN_RENDER_SCALE: float = 0.25
const MAX_RENDER_SCALE: float = 2.0
const MAX_SECONDS: float = 3600.0
const MAX_NAME_LENGTH: int = 64
const KNOWN: PackedStringArray = [
	"preset", "layers", "density", "quality", "render-scale", "seed", "warmup", "duration",
	"run-kind", "label", "out", "capture", "raw-samples",
]
## Switches added by task 01-stress-corridor, outside the fixed interface of `KNOWN`: they apply
## to the stress corridor only (docs/BENCHMARKING.md section 16.3).
## `flow-fx` and `audio` were added by task 02-phase02-performance (section 16.13); without them the
## preset decides (`BenchPreset.flow_effects`, `BenchPreset.audio_cues`).
const SWITCH_NAMES: PackedStringArray = ["simulation", "hud", "flow-fx", "audio"]
const SWITCH_VALUES: PackedStringArray = ["on", "off"]
## A diagnostic added by task 02-phase02-performance-fix1-2 (KI-071; docs/BENCHMARKING.md section
## 16.14), outside `KNOWN` and the switches: `--phase02-off=<csv>` names parts of Phase 02 that the
## stress corridor does not draw while everything else runs as without it (the effects of a hidden
## part are still simulated and handed over; `camera_feedback`: the camera follows without the
## boost field of view and the shake). Without it nothing changes.
const PHASE02_OFF: String = "phase02-off"
const PHASE02_PARTS: PackedStringArray = [
	"sparks", "pips", "trail", "accent", "flow_panel", "callouts", "boost_overlay", "markers",
	"camera_feedback",
]
## Two more diagnostics of the same task (section 16.14), outside `KNOWN` and the switches.
## `--part-costs` (no value): the stress corridor times the parts of each measured frame on the
## main thread and records them (`part_costs`). `--phase02-toggle=<csv>` names drawn parts of Phase
## 02 that are hidden in every second block of `BenchStressActors.TOGGLE_BLOCK_FRAMES` measured
## frames, so that one run holds both states (their render times are compared from
## `--raw-samples`). A part cannot be named by both `--phase02-off` and `--phase02-toggle`.
const PART_COSTS: String = "part-costs"
const PHASE02_TOGGLE: String = "phase02-toggle"
const PHASE02_TOGGLE_PARTS: PackedStringArray = [
	"sparks", "pips", "trail", "accent", "flow_panel", "callouts", "boost_overlay", "markers",
]
const PRESET_CHARACTERS: String = "abcdefghijklmnopqrstuvwxyz0123456789_"
const LABEL_CHARACTERS: String = (
		"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-")
const RES_PREFIX: String = "res://"
const USER_PREFIX: String = "user://"
## What a result stores instead of the folder of a path that is not inside `res://`.
const OUTSIDE_RES: String = "<outside-res>"

var preset: String = DEFAULT_PRESET
## The enabled layers, always in the order of `LAYERS`.
var layers: PackedStringArray = LAYERS.duplicate()
var density: float = 1.0
var quality: String = DEFAULT_QUALITY
var render_scale: float = 1.0
var composition_seed: int = DEFAULT_SEED
var warmup_seconds: float = DEFAULT_WARMUP_SECONDS
var duration_seconds: float = DEFAULT_DURATION_SECONDS
var run_kind: String = RUN_KIND_UNSPECIFIED
var label: String = ""
var out_path: String = ""
var capture_path: String = ""
var raw_samples: bool = false
## `--simulation=off` and `--hud=off` switch the race and the HUD of the stress corridor off.
var simulation_on: bool = true
var hud_on: bool = true
## True if `--simulation` or `--hud` was given; a greybox preset refuses both.
var switches_given: bool = false
## `--flow-fx=on|off` and `--audio=on|off` (task 02-phase02-performance): whether each was given,
## and its value; a switch that was not given leaves the choice to the preset.
var flow_fx_given: bool = false
var flow_fx_on: bool = false
var audio_given: bool = false
var audio_on: bool = false
## `--phase02-off=<csv>` (task 02-phase02-performance-fix1-2): whether it was given, and its parts
## in the order of `PHASE02_PARTS`.
var phase02_off_given: bool = false
var phase02_off: PackedStringArray = PackedStringArray()
## `--part-costs` and `--phase02-toggle=<csv>` (the same task): the toggled parts in the order of
## `PHASE02_TOGGLE_PARTS`.
var part_costs: bool = false
var phase02_toggle_given: bool = false
var phase02_toggle: PackedStringArray = PackedStringArray()
## Everything that is wrong with the arguments. A run starts only if this is empty.
var problems: PackedStringArray = PackedStringArray()
## The arguments as a result file stores them: a path outside `res://` keeps its file name only.
var recorded: PackedStringArray = PackedStringArray()


func _init(user_args: UserArgs) -> void:
	for unknown: String in user_args.unknown_names(KNOWN + SWITCH_NAMES
			+ PackedStringArray([PHASE02_OFF, PART_COSTS, PHASE02_TOGGLE])):
		problems.append("unknown argument: --%s" % unknown)
	for stray: String in user_args.positional():
		problems.append("unexpected argument: %s" % stray)
	_read_preset(user_args)
	_read_layers(user_args)
	density = _read_number(user_args, "density", density, 0.0, MAX_DENSITY)
	render_scale = _read_number(
			user_args, "render-scale", render_scale, MIN_RENDER_SCALE, MAX_RENDER_SCALE)
	warmup_seconds = _read_number(user_args, "warmup", warmup_seconds, 0.0, MAX_SECONDS)
	duration_seconds = _read_number(user_args, "duration", duration_seconds, 0.0, MAX_SECONDS)
	if user_args.has("duration") and duration_seconds <= 0.0:
		problems.append("--duration needs a number above 0")
	composition_seed = user_args.get_int("seed", DEFAULT_SEED)
	quality = _read_choice(user_args, "quality", quality, QUALITIES)
	run_kind = _read_choice(user_args, "run-kind", run_kind, RUN_KINDS)
	if user_args.has("label"):
		label = user_args.get_text("label")
		if not is_name(label, LABEL_CHARACTERS):
			problems.append("--label needs 1 to %d characters of [A-Za-z0-9._-], got \"%s\""
					% [MAX_NAME_LENGTH, label])
	out_path = _read_path(user_args, "out", ".json")
	capture_path = _read_path(user_args, "capture", ".png")
	if user_args.has("raw-samples"):
		raw_samples = true
		if user_args.get_text("raw-samples") != "":
			problems.append("--raw-samples takes no value")
	simulation_on = _read_choice(user_args, "simulation", "on", SWITCH_VALUES) == "on"
	hud_on = _read_choice(user_args, "hud", "on", SWITCH_VALUES) == "on"
	flow_fx_given = user_args.has("flow-fx")
	flow_fx_on = _read_choice(user_args, "flow-fx", "off", SWITCH_VALUES) == "on"
	audio_given = user_args.has("audio")
	audio_on = _read_choice(user_args, "audio", "off", SWITCH_VALUES) == "on"
	for switch_name: String in SWITCH_NAMES:
		if user_args.has(switch_name):
			switches_given = true
	_read_phase02_off(user_args)
	_read_part_diagnostics(user_args)
	# Last: the typed readers above add their problems to the parser.
	for problem: String in user_args.problems():
		if not problems.has(problem):
			problems.append(problem)
	recorded = _recorded_arguments(user_args)


func is_valid() -> bool:
	return problems.is_empty()


func has_layer(layer: String) -> bool:
	return layers.has(layer)


## The FLOW effects of the run: `--flow-fx` if it was given, else the choice of the preset.
func flow_fx_for(preset_choice: bool) -> bool:
	return flow_fx_on if flow_fx_given else preset_choice


## The feedback cues of the run: `--audio` if it was given, else the choice of the preset.
func audio_for(preset_choice: bool) -> bool:
	return audio_on if audio_given else preset_choice


## True for a text of 1 to 64 characters that are all in `allowed`.
static func is_name(text: String, allowed: String) -> bool:
	if text.is_empty() or text.length() > MAX_NAME_LENGTH:
		return false
	for character: String in text:
		if not allowed.contains(character):
			return false
	return true


## True for a path that `--out` or `--capture` accepts: it ends with `extension`, has a file
## name and never climbs with `..`. `res://`, `user://`, relative and absolute paths pass.
static func is_output_path(path: String, extension: String) -> bool:
	var file_name: String = path.replace("\\", "/").get_file()
	if not file_name.ends_with(extension) or file_name.length() <= extension.length():
		return false
	return not path.contains("..")


## The path as a result may store it: unchanged inside `res://`, else the file name only.
static func recorded_path(path: String) -> String:
	if path.begins_with(RES_PREFIX):
		return path
	return "%s/%s" % [OUTSIDE_RES, path.replace("\\", "/").get_file()]


func _read_preset(user_args: UserArgs) -> void:
	if not user_args.has("preset"):
		return
	preset = user_args.get_text("preset")
	if not is_name(preset, PRESET_CHARACTERS):
		problems.append("--preset needs a name of [a-z0-9_], got \"%s\"" % preset)
	elif not ResourceLoader.exists(BenchPreset.path_of(preset)):
		problems.append("unknown preset \"%s\": %s does not exist"
				% [preset, BenchPreset.path_of(preset)])


func _read_layers(user_args: UserArgs) -> void:
	if not user_args.has("layers"):
		return
	var requested: PackedStringArray = user_args.get_text("layers").split(",")
	for layer: String in requested:
		if not LAYERS.has(layer):
			problems.append("--layers: unknown layer \"%s\" (known: %s)"
					% [layer, ",".join(LAYERS)])
		elif requested.count(layer) > 1 and not problems.has("--layers: %s twice" % layer):
			problems.append("--layers: %s twice" % layer)
	layers = PackedStringArray()
	for layer: String in LAYERS:
		if requested.has(layer):
			layers.append(layer)


func _read_phase02_off(user_args: UserArgs) -> void:
	if not user_args.has(PHASE02_OFF):
		return
	phase02_off_given = true
	var requested: PackedStringArray = user_args.get_text(PHASE02_OFF).split(",")
	for part: String in requested:
		if not PHASE02_PARTS.has(part):
			problems.append("--%s: unknown part \"%s\" (known: %s)"
					% [PHASE02_OFF, part, ",".join(PHASE02_PARTS)])
		elif requested.count(part) > 1 and not problems.has("--%s: %s twice" % [PHASE02_OFF, part]):
			problems.append("--%s: %s twice" % [PHASE02_OFF, part])
	for part: String in PHASE02_PARTS:
		if requested.has(part):
			phase02_off.append(part)


## `--part-costs` takes no value; `--phase02-toggle` is checked as `--phase02-off` is, and a part
## may not be both hidden and toggled.
func _read_part_diagnostics(user_args: UserArgs) -> void:
	if user_args.has(PART_COSTS):
		part_costs = true
		if user_args.get_text(PART_COSTS) != "":
			problems.append("--%s takes no value" % PART_COSTS)
	if not user_args.has(PHASE02_TOGGLE):
		return
	phase02_toggle_given = true
	var requested: PackedStringArray = user_args.get_text(PHASE02_TOGGLE).split(",")
	for part: String in requested:
		if not PHASE02_TOGGLE_PARTS.has(part):
			problems.append("--%s: unknown part \"%s\" (known: %s)"
					% [PHASE02_TOGGLE, part, ",".join(PHASE02_TOGGLE_PARTS)])
		elif requested.count(part) > 1 and not problems.has(
				"--%s: %s twice" % [PHASE02_TOGGLE, part]):
			problems.append("--%s: %s twice" % [PHASE02_TOGGLE, part])
		elif phase02_off.has(part):
			problems.append("--%s: %s is hidden by --%s" % [PHASE02_TOGGLE, part, PHASE02_OFF])
		elif ((part == "trail" and phase02_off.has("accent"))
				or (part == "accent" and phase02_off.has("trail"))):
			# Task 03-phase03-performance: the layout MERGED draws both with one node, "Streaks".
			problems.append("--%s: %s shares its node with a part hidden by --%s"
					% [PHASE02_TOGGLE, part, PHASE02_OFF])
	for part: String in PHASE02_TOGGLE_PARTS:
		if requested.has(part):
			phase02_toggle.append(part)


func _read_number(
		user_args: UserArgs, option: String, fallback: float, lowest: float, highest: float
) -> float:
	if not user_args.has(option):
		return fallback
	var value: float = user_args.get_float(option, fallback)
	if not is_finite(value) or value < lowest or value > highest:
		problems.append("--%s needs a number from %s to %s, got \"%s\""
				% [option, lowest, highest, user_args.get_text(option)])
		return fallback
	return value


func _read_choice(
		user_args: UserArgs, option: String, fallback: String, choices: PackedStringArray
) -> String:
	if not user_args.has(option):
		return fallback
	var value: String = user_args.get_text(option)
	if not choices.has(value):
		problems.append("--%s needs one of %s, got \"%s\"" % [option, "|".join(choices), value])
		return fallback
	return value


func _read_path(user_args: UserArgs, option: String, extension: String) -> String:
	if not user_args.has(option):
		return ""
	var path: String = user_args.get_text(option)
	if not is_output_path(path, extension):
		problems.append("--%s needs a path that ends with %s and has no \"..\", got \"%s\""
				% [option, extension, recorded_path(path)])
		return ""
	return path


func _recorded_arguments(user_args: UserArgs) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for option: String in user_args.names():
		var value: String = user_args.get_text(option)
		if option == "out" or option == "capture":
			value = recorded_path(value)
		result.append("--%s" % option if value == "" else "--%s=%s" % [option, value])
	return result
