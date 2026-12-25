extends SceneTree
## The regression anchor of docs/plans/PHASE_02.md section 3 item 4 for the perfect dodge and the
## perfect slide (docs/FLOW_SYSTEM.md section 14.7; TD-048):
##   tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=<file>
## Plays each of the 14 recorded Phase 01 scripts at 60 and at 120 ticks per second twice: on the
## greybox course as it is, with its skill opportunities, and on a copy without them, the rules of
## the race before this task. The scripts press neither E nor Shift, so FLOW never drives their
## movement: the finish tick and the fraction must be the same in both runs. Prints one line per
## script and rate with both finishes and the FLOW that the script earns by chance (meter, combo,
## grants, and the records of the validator by reason), then a summary; `<file>` receives those
## lines and one more per record of the validator.
##
## Exit code: 0 if every script finishes with the same tick and fraction in both runs, 1 if not,
## 2 if the arguments are wrong or the file cannot be written.

const Kit := preload("res://tests/race/race_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const REASONS: Array[StringName] = [
	SkillActionValidator.REASON_GRANTED, SkillActionValidator.REASON_METER_FULL_COMBO_ONLY,
	SkillActionValidator.REASON_OUTSIDE_WINDOW, SkillActionValidator.REASON_HIT,
	SkillActionValidator.REASON_NOT_CLEARED, SkillActionValidator.REASON_DUPLICATE,
]

## The records of the validator in the last race with opportunities: the count per reason, and
## one line per record.
var _counts: Dictionary[StringName, int] = {}
var _details: PackedStringArray = PackedStringArray()
## The FLOW that the validator paid in the last race with opportunities (the meter itself is
## emptied by the finish).
var _granted_flow: int = 0


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out"])).is_empty():
		print("SCRIPT_FLOW_ERROR usage: -- --out=<file>")
		quit(2)
		return
	var names: PackedStringArray = Kit.CLEAN_SCRIPTS.duplicate()
	names.append(Kit.FAST_SCRIPT)
	names.append_array(Kit.RECOVERY_SCRIPTS)
	var lines: PackedStringArray = PackedStringArray()
	var runs: int = 0
	var same: int = 0
	var earned: int = 0
	for rate: int in Kit.RATES:
		for script_name: String in names:
			var recording: RaceInputScript = Kit.load_recording(script_name)
			var with_set: RacerState = _finish(recording, rate, true)
			var without_set: RacerState = _finish(recording, rate, false)
			var equal: bool = (with_set.finish_tick == without_set.finish_tick
					and with_set.finish_fraction == without_set.finish_fraction
					and with_set.finished and without_set.finished)
			runs += 1
			same += 1 if equal else 0
			earned += _granted_flow
			var line: String = ("SCRIPT_FLOW script=%s rate=%d finish_tick=%d finish_fraction=%s "
					+ "without_set_tick=%d without_set_fraction=%s same=%s flow_earned=%d "
					+ "paid_keys=%d attempts=%d") % [script_name, rate, with_set.finish_tick,
					var_to_str(with_set.finish_fraction), without_set.finish_tick,
					var_to_str(without_set.finish_fraction), equal, _granted_flow,
					with_set.flow.ledger_keys.size(), with_set.skills.size()]
			for reason: StringName in REASONS:
				line += " %s=%d" % [reason, _counts[reason] if _counts.has(reason) else 0]
			print(line)
			lines.append(line)
			for detail: String in _details:
				lines.append("SCRIPT_FLOW_RECORD script=%s rate=%d %s"
						% [script_name, rate, detail])
	var summary: String = ("SCRIPT_FLOW_SUMMARY runs=%d same_finish=%d flow_earned_total=%d"
			% [runs, same, earned])
	print(summary)
	lines.append(summary)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("SCRIPT_FLOW_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	quit(0 if same == runs else 1)


## The racer of one race of the script at its end; with `opportunities` false on a course without
## its skill opportunities. Keeps the records of the validator of the race with opportunities.
func _finish(recording: RaceInputScript, rate: int, opportunities: bool) -> RacerState:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	if not opportunities:
		race_setup.course.opportunity_set = null
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var players: Array[InputScriptPlayer] = [
		InputScriptPlayer.new(recording, race_setup.config, simulation.get_start_tick()),
	]
	var checkers: Array[CleanFinishChecker] = []
	Kit.run_race(simulation, players, checkers)
	if opportunities:
		_counts.clear()
		_details = PackedStringArray()
		_granted_flow = 0
		for entry: SkillLogEntry in simulation.get_skill_log():
			if not SkillActionValidator.OUTCOMES.has(entry.outcome):
				continue
			_granted_flow += entry.flow_change
			_counts[entry.reason] = (_counts[entry.reason] if _counts.has(entry.reason) else 0) + 1
			_details.append(("tick=%d opportunity=%d outcome=%s reason=%s start=%d last_safe=%d "
					+ "flow=%d meter=%d combo=%d") % [entry.tick, entry.opportunity_id,
					entry.outcome, entry.reason, entry.start_tick, entry.last_safe_tick,
					entry.flow_change, entry.meter_after, entry.combo_after])
	return Kit.read_state(simulation).racers[0]
