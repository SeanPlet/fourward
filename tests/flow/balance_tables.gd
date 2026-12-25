extends SceneTree
## Writes the tables of docs/BALANCE_NOTES.md from the logs of the comparison tool
## tests/flow/skill_comparison.gd (06 experiments 1 to 3; docs/TESTING_GUIDE.md section 9.9):
##   tools/dev/godot --headless -s res://tests/flow/balance_tables.gd -- --doc=<file> --in=<log>
## (`--in` may be given more than once). Each `--in` is a JSONL log of the tool; its
## configuration lines become one table per experiment, with a sentence on the safe run under its
## title (finish, race time, clean, FLOW at each rate, and whether every configuration has that
## finish), and one row per configuration and tick rate: the verdict, whether the candidate run
## is clean, its finish (tick and fraction) and race time, the improvement over the safe run in
## percent beside the band of 06, the share of racing ticks with a multiplier above 1, the
## longest continuous multiplier interval, the boost share, the FLOW granted and spent, the
## boosts, Overdrives, mini-turbos and cashouts, and the largest effective speed. The tables
## replace what stands between the lines `BEGIN` and `END` of the document; nothing else of it
## changes. The tables are printed too. Exit code 0, or 2 for wrong arguments, a log that cannot
## be read, a line that is not JSON, or a document without both marker lines.

const BEGIN: String = "<!-- BALANCE_TABLES_BEGIN (tests/flow/balance_tables.gd) -->"
const END: String = "<!-- BALANCE_TABLES_END -->"
const RATES: PackedStringArray = ["60", "120"]
const HEADER: String = ("| Configuration | Rate | Met | Clean | Finish | Race s"
		+ " | Improvement % | Band | Multiplier share | Longest multiplier s | Boost share"
		+ " | FLOW granted | FLOW spent | Boosts | Overdrives | Mini-turbos | Cashouts"
		+ " | Max speed m/s |")
const RULE: String = "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"


func _initialize() -> void:
	var doc: String = ""
	var logs: PackedStringArray = PackedStringArray()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--doc="):
			doc = argument.trim_prefix("--doc=")
		elif argument.begins_with("--in="):
			logs.append(argument.trim_prefix("--in="))
		else:
			_fail("unknown argument %s" % argument)
			return
	if doc == "" or logs.is_empty():
		_fail("--doc and at least one --in are required")
		return
	var blocks: PackedStringArray = PackedStringArray()
	for path: String in logs:
		var block: String = table_of(path)
		if block.begins_with("ERROR "):
			_fail(block.trim_prefix("ERROR "))
			return
		blocks.append(block)
	var text: String = FileAccess.get_file_as_string(doc)
	var begin: int = text.find(BEGIN)
	var end: int = text.find(END)
	if begin < 0 or end < begin:
		_fail("%s has no line %s followed by %s" % [doc, BEGIN, END])
		return
	var tables: String = "\n\n".join(blocks)
	var written: String = text.substr(0, begin + BEGIN.length()) + "\n\n" + tables + "\n\n"
	written += text.substr(end)
	var file: FileAccess = FileAccess.open(doc, FileAccess.WRITE)
	if file == null:
		_fail("cannot write %s" % doc)
		return
	file.store_string(written)
	file.close()
	print(tables)
	print("BALANCE_TABLES doc=%s logs=%d" % [doc, logs.size()])
	quit(0)


func _fail(problem: String) -> void:
	print("BALANCE_TABLES_ERROR %s; usage: -- --doc=<file> --in=<log> [--in=<log> ...]"
			% problem)
	quit(2)


## The table of one log, or "ERROR <problem>".
static func table_of(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "ERROR %s does not exist" % path
	var rows: PackedStringArray = PackedStringArray()
	var experiment: int = -1
	var summary: Dictionary = {}
	var safe_runs: Array[Dictionary] = []
	for text: String in FileAccess.get_file_as_string(path).split("\n", false):
		var parsed: Variant = JSON.parse_string(text)
		if typeof(parsed) != TYPE_DICTIONARY:
			return "ERROR a line of %s is not a JSON object" % path
		var line: Dictionary = parsed
		if line.has("summary"):
			summary = line
		if str(line.get("line", "")) != "configuration":
			continue
		experiment = int(line["experiment"])
		safe_runs.append(line["safe"])
		for rate: String in RATES:
			rows.append(row_of(line, rate))
	# JSON gives every number as a float: the counts are written as whole numbers.
	var title: String = "Experiment %d (`%s`): exit code %d, %d of %d configurations met" % [
		experiment, path.get_file(), int(summary.get("exit_code", -1)),
		int(summary.get("passed", -1)), (summary.get("configurations", []) as Array).size()]
	return "**%s.** %s\n\n%s\n%s\n%s" % [title, safe_of(safe_runs), HEADER, RULE,
			"\n".join(rows)]


## The sentence of the safe run of a log: its finish, race time, cleanliness and FLOW at each
## rate, from the first configuration line, and whether every other line has the same finish.
static func safe_of(safe_runs: Array[Dictionary]) -> String:
	if safe_runs.is_empty():
		return "No safe run in the log."
	var parts: PackedStringArray = PackedStringArray()
	var same: bool = true
	for rate: String in RATES:
		var first: Dictionary = safe_runs[0].get(rate, {})
		parts.append("%s ticks/s %d + %.4f (%.3f s, %s, FLOW %d)" % [rate,
				int(first.get("finish_tick", -1)), float(first.get("finish_fraction", 0.0)),
				float(first.get("race_seconds", 0.0)),
				"clean" if bool(first.get("clean", false)) else "**not clean**",
				int(first.get("flow_granted", 0))])
		for other: Dictionary in safe_runs:
			var run: Dictionary = other.get(rate, {})
			same = (same and run.get("finish_tick") == first.get("finish_tick")
					and run.get("finish_fraction") == first.get("finish_fraction"))
	return "Safe run `skill_safe`: %s; %s." % ["; ".join(parts),
			"the same in every configuration" if same
			else "**not the same in every configuration**"]


## One row: the configuration line of the tool at one rate (see the head of the file).
static func row_of(line: Dictionary, rate: String) -> String:
	var verdict: Dictionary = (line["rates"] as Dictionary).get(rate, {})
	var run: Dictionary = (line["skilled"] as Dictionary).get(rate, {})
	var cells: PackedStringArray = [
		"`%s`" % line["configuration"], rate, "yes" if bool(line["met"]) else "**no**",
		"yes" if bool(run.get("clean", false)) else "**no (hits %d)**" % int(run.get("hits", 0)),
		"%d + %.4f" % [int(run.get("finish_tick", -1)), float(run.get("finish_fraction", 0.0))],
		"%.3f" % float(run.get("race_seconds", 0.0)),
		"%.3f" % float(verdict.get("improvement_percent", 0.0)),
		"in" if bool(verdict.get("in_band", false)) else "**outside**",
		"%.3f" % float(run.get("multiplier_share", 0.0)),
		"%.3f" % float(run.get("longest_multiplier_seconds", 0.0)),
		"%.3f" % float(run.get("boost_share", 0.0)),
		str(int(run.get("flow_granted", 0))), str(int(run.get("flow_spent", 0))),
		str(int(run.get("boosts", 0))), str(int(run.get("overdrives", 0))),
		str(int(run.get("mini_turbos", 0))), str(int(run.get("cashouts", 0))),
		"%.3f" % float(run.get("effective_speed_mps", 0.0)),
	]
	return "| %s |" % " | ".join(cells)
