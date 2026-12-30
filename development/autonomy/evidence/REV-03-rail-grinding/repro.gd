extends SceneTree
## Reviewer reproduction of REV-03-rail-grinding (independent review of task 03-rail-grinding),
## finding `missed-transfer-record-loses-id-at-rail-end`. It is no part of the test suite and
## changes no project file:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-rail-grinding/repro.gd -- --out=<file>
## On the fixture course of tests/race/rail_kit.gd, at 60 and 120 ticks per second and at 12 and
## 18 m/s, a racer on rail A (701, 30 m to 80 m; its transfer 711 leads to the right and its
## window is 50 m to 55.4 m) presses a lane key once, far outside that window, a number of ticks
## of travel before the designated end of the rail. A twin presses nothing.
## The rule (docs/FLOW_SYSTEM.md sections 20.5 and 20.6; `StepReport.transfer_id`; the suite
## tests/race/test_rail_grinding.gd, "a transfer starts only inside its window"): a press towards
## the transfer outside its window writes one record `route_transition` / `outside_window` of
## the transfer 711 and changes no state; a press away from it writes nothing.
## Exit code 0 if every row is as the rule says, 1 otherwise, 2 if the arguments are wrong or a
## race cannot be set up.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const TRANSITION: StringName = &"route_transition"
const OUTSIDE: StringName = &"outside_window"
## Ticks of travel before the designated end of rail A at which the racer presses. With 3.5 and
## 1.5 it is still on the rail after the tick; with 1.0 and 0.5 it reaches the end in the tick.
const TICKS_BEFORE_END: PackedFloat64Array = [3.5, 1.5, 1.0, 0.5]

var _lines: PackedStringArray = PackedStringArray()
var _rows: int = 0
var _not_as_rule: int = 0
var _errors: int = 0


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out"])).is_empty():
		print("REPRO_ERROR usage: -- --out=<file>")
		quit(2)
		return
	_say("# Reviewer reproduction: a missed transfer press in the tick of the rail end")
	_say("")
	_say("Every row is one `RaceSimulation.step` of a racer written on to rail A with"
			+ " `Rails.put_on_rail`.")
	_say("")
	_say("| ticks/s | m/s | key | ticks before the end | s before | s after | mode after |"
			+ " events of the tick | records of the tick | state equal to the twin |"
			+ " as the rule says |")
	_say("|---|---|---|---|---|---|---|---|---|---|---|")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			for ticks_before: float in TICKS_BEFORE_END:
				_press(rate, speed, ticks_before, InputFrame.LANE_RIGHT, "LANE_RIGHT")
			_press(rate, speed, 0.5, InputFrame.LANE_LEFT, "LANE_LEFT")
	_say("")
	var summary: String = "REPRO_SUMMARY rows=%d as_the_rule=%d not_as_the_rule=%d errors=%d" % [
			_rows, _rows - _not_as_rule, _not_as_rule, _errors]
	_say(summary)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("REPRO_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
	if _errors > 0:
		quit(2)
		return
	quit(0 if _not_as_rule == 0 else 1)


func _say(line: String) -> void:
	_lines.append(line)
	print(line)


## One press of a racer on rail A `ticks_before` ticks of travel before the end of the rail.
func _press(rate: int, speed: float, ticks_before: float, bits: int, key: String) -> void:
	var simulation: RaceSimulation = Rails.make_race(rate, speed)
	var twin: RaceSimulation = Rails.make_race(rate, speed)
	if simulation == null or twin == null:
		_errors += 1
		_say("REPRO_ERROR the race cannot be set up, %d ticks/s, %s m/s" % [rate, speed])
		return
	var step_m: float = speed * simulation.get_params().tick_seconds
	var start_s: float = Rails.A_END - ticks_before * step_m
	if (Rails.put_on_rail(simulation, Rails.RAIL_A, start_s, speed) != OK
			or Rails.put_on_rail(twin, Rails.RAIL_A, start_s, speed) != OK):
		_errors += 1
		_say("REPRO_ERROR the racer cannot be written, %d ticks/s, %s m/s" % [rate, speed])
		return
	var known: int = simulation.get_skill_log().size()
	var events: Array[RaceEvent] = Rails.step(simulation, bits)
	Rails.step(twin)
	var after: RacerState = Rails.racer(simulation)
	var log: Array[SkillLogEntry] = simulation.get_skill_log()
	var records: PackedStringArray = PackedStringArray()
	var of_transfer: int = 0
	var others: int = 0
	for index: int in range(known, log.size()):
		var entry: SkillLogEntry = log[index]
		records.append("`%s` / `%s` of %d (key %d, group %d)" % [entry.outcome, entry.reason,
				entry.opportunity_id, entry.key, entry.group_id])
		if (entry.outcome == TRANSITION and entry.reason == OUTSIDE
				and entry.opportunity_id == Rails.TRANSFER):
			of_transfer += 1
		else:
			others += 1
	var wanted: int = 1 if bits == InputFrame.LANE_RIGHT else 0
	var same_state: bool = simulation.snapshot() == twin.snapshot()
	var as_rule: bool = of_transfer == wanted and others == 0 and same_state
	_rows += 1
	if not as_rule:
		_not_as_rule += 1
	var event_texts: PackedStringArray = Rails.event_texts(events)
	_say("| %d | %s | %s | %s | %.6f | %.6f | %s | %s | %s | %s | %s |" % [rate, speed, key,
			ticks_before, start_s, after.motion.s, _mode_name(after.motion.mode),
			"; ".join(event_texts) if not event_texts.is_empty() else "none",
			"; ".join(records) if not records.is_empty() else "none",
			"yes" if same_state else "NO", "yes" if as_rule else "**NO**"])


func _mode_name(mode: int) -> String:
	match mode:
		MotionState.Mode.GROUNDED:
			return "GROUNDED"
		MotionState.Mode.AIRBORNE:
			return "AIRBORNE"
		MotionState.Mode.GRINDING:
			return "GRINDING"
	return "mode %d" % mode
