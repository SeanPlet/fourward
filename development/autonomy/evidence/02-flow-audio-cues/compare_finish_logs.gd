extends SceneTree
## Evidence tool of task 02-flow-audio-cues: a copy of
## development/autonomy/evidence/02-flow-hud-feedback/compare_finish_logs.gd with the paths of this
## task and the two keys that this task adds. It reads two files of this task's evidence folder and
## writes none:
##   RENDERED  the rendered ten-finish log (race screen with the HUD, the effects, the camera
##             feedback and, since this task, the AudioManager; tools/dev/capture);
##   HEADLESS  the headless log of tests/race/finish_runs.gd, run on the same tree.
## Checks per line:
##   1. as text: the rendered line starts with the whole headless line (without its closing
##      brace), so every headless key has the same value text in the same order;
##   2. as values: every key of the headless line is in the rendered line with an equal value;
##   3. what a rendered run adds: viewport, time scale, display, drawn frames, dropped ticks,
##      engine errors, and the same node count at the start and the end of every race; since
##      this task also a real audio driver (`audio_driver` is not "Dummy") and `audio_cues` 0
##      (the clean scripts earn no FLOW and are hit by nothing).
## Run: tools/dev/godot --headless -s
##      res://development/autonomy/evidence/02-flow-audio-cues/compare_finish_logs.gd
## Exit code 0 only if every line passes the three checks.

const FOLDER: String = "res://development/autonomy/evidence/02-flow-audio-cues/"
const RENDERED: String = FOLDER + "rendered_finish_runs.jsonl"
const HEADLESS: String = FOLDER + "finish_runs.jsonl"
const EXPECTED_LINES: int = 10
const EXPECTED_VIEWPORT: String = "1920x1080"


func _initialize() -> void:
	var rendered_text: PackedStringArray = _lines_of(RENDERED)
	var headless_text: PackedStringArray = _lines_of(HEADLESS)
	print("COMPARE_LOGS rendered=%s lines=%d" % [RENDERED, rendered_text.size()])
	print("COMPARE_LOGS headless=%s lines=%d" % [HEADLESS, headless_text.size()])
	var problems: int = 0
	if rendered_text.size() != EXPECTED_LINES or headless_text.size() != EXPECTED_LINES:
		problems += 1
		print("COMPARE_PROBLEM each log must hold %d lines" % EXPECTED_LINES)
	var lines: int = mini(rendered_text.size(), headless_text.size())
	var equal_lines: int = 0
	var nodes: Dictionary[int, bool] = {}
	var drivers: Dictionary[String, bool] = {}
	var most_ticks: int = 0
	for index: int in lines:
		var rendered: Dictionary = _parse(rendered_text[index])
		var headless: Dictionary = _parse(headless_text[index])
		var unequal: PackedStringArray = _unequal_keys(headless, rendered)
		var text_equal: bool = rendered_text[index].begins_with(
				headless_text[index].trim_suffix("}") + ",")
		var added: PackedStringArray = _added_problems(rendered, index + 1)
		var line_ok: bool = (text_equal and unequal.is_empty() and added.is_empty()
				and not headless.is_empty())
		if line_ok:
			equal_lines += 1
		else:
			problems += 1
		nodes[int(rendered.get("nodes_at_start", -1))] = true
		nodes[int(rendered.get("nodes_at_end", -2))] = true
		drivers[str(rendered.get("audio_driver", "<missing>"))] = true
		most_ticks = maxi(most_ticks, int(rendered.get("max_ticks_in_frame", 0)))
		print(("COMPARE_LINE %d script=%s headless_keys=%d unequal_keys=%d text_prefix_equal=%s"
				+ " finish_tick=%d finish_fraction=%s final_hash=%s samples_hash=%s clean=%s"
				+ " frames=%d frames_drawn=%d max_ticks_in_frame=%d dropped_ticks=%d nodes=%d/%d"
				+ " audio_driver=%s audio_cues=%s added_problems=%d %s") % [
				index + 1, rendered.get("script", "?"), headless.size(), unequal.size(),
				text_equal, int(rendered.get("finish_tick", -1)),
				rendered.get("finish_fraction", "?"), rendered.get("final_hash", "?"),
				rendered.get("samples_hash", "?"), rendered.get("clean", "?"),
				int(rendered.get("frames", -1)), int(rendered.get("frames_drawn", -1)),
				int(rendered.get("max_ticks_in_frame", -1)), int(rendered.get("dropped_ticks", -1)),
				int(rendered.get("nodes_at_start", -1)), int(rendered.get("nodes_at_end", -1)),
				rendered.get("audio_driver", "?"), rendered.get("audio_cues", "?"),
				added.size(), "ok" if line_ok else "DIFFERENT"])
		for key: String in unequal:
			print("COMPARE_PROBLEM line %d key %s: rendered %s, headless %s" % [
					index + 1, key, rendered.get(key, "<missing>"), headless[key]])
		for problem: String in added:
			print("COMPARE_PROBLEM line %d %s" % [index + 1, problem])
	if nodes.size() != 1:
		problems += 1
		print("COMPARE_PROBLEM the node count differs between races: %s" % str(nodes.keys()))
	print("COMPARE_RESULT lines=%d equal_lines=%d problems=%d node_counts=%s"
			% [lines, equal_lines, problems, str(nodes.keys())]
			+ " most_ticks_in_one_frame=%d audio_drivers=%s" % [most_ticks, str(drivers.keys())])
	quit(0 if problems == 0 else 1)


## The keys of `expected` whose value `actual` does not have.
func _unequal_keys(expected: Dictionary, actual: Dictionary) -> PackedStringArray:
	var unequal: PackedStringArray = PackedStringArray()
	for key: Variant in expected:
		if not actual.has(key):
			unequal.append(str(key))
			continue
		var wanted: Variant = expected[key]
		var found: Variant = actual[key]
		if typeof(wanted) != typeof(found) or wanted != found:
			unequal.append(str(key))
	return unequal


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
	var driver: Variant = rendered.get("audio_driver")
	if not (driver is String) or driver == "" or driver == "Dummy":
		found.append("audio_driver is %s, not a real driver" % driver)
	if not rendered.has("audio_cues") or int(rendered["audio_cues"]) != 0:
		found.append("audio_cues is %s, not 0" % rendered.get("audio_cues", "<missing>"))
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
