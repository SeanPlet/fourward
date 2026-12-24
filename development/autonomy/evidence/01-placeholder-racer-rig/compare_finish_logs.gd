extends SceneTree
## Evidence tool of task 01-placeholder-racer-rig (session 5): a copy of
## development/autonomy/evidence/01-follow-camera/compare_finish_logs.gd in which only the paths
## of RENDERED and EARLIER and this header changed. It reads three files and writes none:
##   RENDERED  the rendered ten-finish log of this task (race screen with the rigged racer);
##   HEADLESS  the headless log of task 01-race-simulation;
##   EARLIER   the rendered log of task 01-follow-camera (race screen with the stand-in box), the
##             log that this task must not have changed.
## Checks per line:
##   1. as text: the rendered line starts with the whole headless line (without its closing
##      brace), so every headless key has the same value text in the same order;
##   2. as values: every key of the headless line is in the rendered line with an equal value;
##   3. against the earlier rendered line: every key of that line has an equal value, except
##      the keys of `RUN_DEPENDENT`, which describe the frames of one run and the node count
##      of the screen (this task added the nodes of the model) and are printed instead;
##   4. what a rendered run adds: viewport, time scale, display, drawn frames, dropped ticks,
##      and the same node count at the start and the end of every race.
## Run: tools/dev/godot --headless -s
##      res://development/autonomy/evidence/01-placeholder-racer-rig/compare_finish_logs.gd
## Exit code 0 only if every line passes the four checks.

const FOLDER: String = "res://development/autonomy/evidence/"
const RENDERED: String = FOLDER + "01-placeholder-racer-rig/rendered_finish_runs.jsonl"
const HEADLESS: String = FOLDER + "01-race-simulation/finish_runs.jsonl"
const EARLIER: String = FOLDER + "01-follow-camera/rendered_finish_runs.jsonl"
const EXPECTED_LINES: int = 10
const EXPECTED_VIEWPORT: String = "1920x1080"
## Keys of a rendered line that belong to one run of the command and not to the race.
const RUN_DEPENDENT: PackedStringArray = [
	"frames", "frames_drawn", "max_ticks_in_frame", "max_ticks_frame_end_tick",
	"wall_seconds", "nodes_at_start", "nodes_at_end",
]


func _initialize() -> void:
	var rendered_text: PackedStringArray = _lines_of(RENDERED)
	var headless_text: PackedStringArray = _lines_of(HEADLESS)
	var earlier_text: PackedStringArray = _lines_of(EARLIER)
	print("COMPARE_LOGS rendered=%s lines=%d" % [RENDERED, rendered_text.size()])
	print("COMPARE_LOGS headless=%s lines=%d" % [HEADLESS, headless_text.size()])
	print("COMPARE_LOGS earlier=%s lines=%d" % [EARLIER, earlier_text.size()])
	var problems: int = 0
	if (rendered_text.size() != EXPECTED_LINES or headless_text.size() != EXPECTED_LINES
			or earlier_text.size() != EXPECTED_LINES):
		problems += 1
		print("COMPARE_PROBLEM each log must hold %d lines" % EXPECTED_LINES)
	var lines: int = mini(rendered_text.size(), mini(headless_text.size(), earlier_text.size()))
	var equal_lines: int = 0
	var nodes: Dictionary[int, bool] = {}
	var earlier_nodes: Dictionary[int, bool] = {}
	var most_ticks: int = 0
	var earlier_most_ticks: int = 0
	for index: int in lines:
		var rendered: Dictionary = _parse(rendered_text[index])
		var headless: Dictionary = _parse(headless_text[index])
		var earlier: Dictionary = _parse(earlier_text[index])
		var unequal: PackedStringArray = _unequal_keys(headless, rendered, PackedStringArray())
		var unequal_earlier: PackedStringArray = _unequal_keys(earlier, rendered, RUN_DEPENDENT)
		var text_equal: bool = rendered_text[index].begins_with(
				headless_text[index].trim_suffix("}") + ",")
		var added: PackedStringArray = _added_problems(rendered, index + 1)
		var line_ok: bool = (text_equal and unequal.is_empty() and unequal_earlier.is_empty()
				and added.is_empty() and not headless.is_empty() and not earlier.is_empty())
		if line_ok:
			equal_lines += 1
		else:
			problems += 1
		nodes[int(rendered.get("nodes_at_start", -1))] = true
		nodes[int(rendered.get("nodes_at_end", -2))] = true
		earlier_nodes[int(earlier.get("nodes_at_start", -1))] = true
		earlier_nodes[int(earlier.get("nodes_at_end", -2))] = true
		most_ticks = maxi(most_ticks, int(rendered.get("max_ticks_in_frame", 0)))
		earlier_most_ticks = maxi(earlier_most_ticks, int(earlier.get("max_ticks_in_frame", 0)))
		print(("COMPARE_LINE %d script=%s headless_keys=%d unequal_keys=%d text_prefix_equal=%s"
				+ " earlier_keys_compared=%d unequal_to_earlier=%d"
				+ " finish_tick=%d finish_fraction=%s final_hash=%s samples_hash=%s clean=%s"
				+ " frames=%d frames_drawn=%d max_ticks_in_frame=%d dropped_ticks=%d nodes=%d/%d"
				+ " earlier_frames=%d earlier_max_ticks_in_frame=%d earlier_nodes=%d/%d"
				+ " added_problems=%d %s") % [
				index + 1, rendered.get("script", "?"), headless.size(), unequal.size(),
				text_equal, _compared_count(earlier), unequal_earlier.size(),
				int(rendered.get("finish_tick", -1)),
				rendered.get("finish_fraction", "?"), rendered.get("final_hash", "?"),
				rendered.get("samples_hash", "?"), rendered.get("clean", "?"),
				int(rendered.get("frames", -1)), int(rendered.get("frames_drawn", -1)),
				int(rendered.get("max_ticks_in_frame", -1)), int(rendered.get("dropped_ticks", -1)),
				int(rendered.get("nodes_at_start", -1)), int(rendered.get("nodes_at_end", -1)),
				int(earlier.get("frames", -1)), int(earlier.get("max_ticks_in_frame", -1)),
				int(earlier.get("nodes_at_start", -1)), int(earlier.get("nodes_at_end", -1)),
				added.size(), "ok" if line_ok else "DIFFERENT"])
		for key: String in unequal:
			print("COMPARE_PROBLEM line %d key %s: rendered %s, headless %s" % [
					index + 1, key, rendered.get(key, "<missing>"), headless[key]])
		for key: String in unequal_earlier:
			print("COMPARE_PROBLEM line %d key %s: rendered %s, earlier rendered %s" % [
					index + 1, key, rendered.get(key, "<missing>"), earlier[key]])
		for problem: String in added:
			print("COMPARE_PROBLEM line %d %s" % [index + 1, problem])
	if nodes.size() != 1:
		problems += 1
		print("COMPARE_PROBLEM the node count differs between races: %s" % str(nodes.keys()))
	print(("COMPARE_RESULT lines=%d equal_lines=%d problems=%d node_counts=%s"
			+ " earlier_node_counts=%s most_ticks_in_one_frame=%d"
			+ " earlier_most_ticks_in_one_frame=%d") % [
			lines, equal_lines, problems, str(nodes.keys()), str(earlier_nodes.keys()),
			most_ticks, earlier_most_ticks])
	quit(0 if problems == 0 else 1)


## The keys of `expected` whose value `actual` does not have, without the keys of `skipped`.
func _unequal_keys(expected: Dictionary, actual: Dictionary,
		skipped: PackedStringArray) -> PackedStringArray:
	var unequal: PackedStringArray = PackedStringArray()
	for key: Variant in expected:
		if skipped.has(str(key)):
			continue
		if not actual.has(key):
			unequal.append(str(key))
			continue
		var wanted: Variant = expected[key]
		var found: Variant = actual[key]
		if typeof(wanted) != typeof(found) or wanted != found:
			unequal.append(str(key))
	return unequal


## How many keys of an earlier rendered line are compared.
func _compared_count(earlier: Dictionary) -> int:
	var count: int = 0
	for key: Variant in earlier:
		if not RUN_DEPENDENT.has(str(key)):
			count += 1
	return count


## What the rendered run adds to a line, checked against what the task asks for.
func _added_problems(rendered: Dictionary, race_number: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if rendered.get("clean") != true or rendered.get("hashes_equal") != true:
		found.append("the race is not clean or its two runs differ")
	if not (rendered.get("problems") is Array) or not (rendered["problems"] as Array).is_empty():
		found.append("problems is not empty")
	if int(rendered.get("race_index", -1)) != race_number:
		found.append("race_index is not %d" % race_number)
	if rendered.get("viewport") != EXPECTED_VIEWPORT:
		found.append("viewport is %s" % rendered.get("viewport"))
	if rendered.get("time_scale") != 1.0:
		found.append("time_scale is %s" % rendered.get("time_scale"))
	if rendered.get("display") == "headless":
		found.append("the run was headless")
	if int(rendered.get("frames_drawn", 0)) <= 0:
		found.append("no frame was drawn")
	if int(rendered.get("frames", 0)) <= 0:
		found.append("no frame count")
	if int(rendered.get("max_ticks_in_frame", 0)) <= 0:
		found.append("no largest number of ticks in one frame")
	if int(rendered.get("dropped_ticks", -1)) != 0:
		found.append("dropped_ticks is %s" % rendered.get("dropped_ticks"))
	if int(rendered.get("engine_errors", -1)) != 0:
		found.append("engine_errors is %s" % rendered.get("engine_errors"))
	if rendered.get("nodes_at_start") != rendered.get("nodes_at_end"):
		found.append("the node count changed during the race")
	return found


func _lines_of(path: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("COMPARE_PROBLEM cannot read %s (%s)" % [
				path, error_string(FileAccess.get_open_error())])
		return result
	while not file.eof_reached():
		var line: String = file.get_line().strip_edges()
		if line != "":
			result.append(line)
	file.close()
	return result


func _parse(line: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(line)
	if parsed is Dictionary:
		return parsed
	return {}
