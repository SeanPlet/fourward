extends SceneTree
## Review script of REV-00-renderer-selection (session 2): the time line of the 48 result files.
## It reads the builder's result files with the engine's JSON parser only and writes one report
## into the reviewer's own folder. Purpose: a run that was repeated or discarded inside a block
## would leave a hole of about two run lengths between two kept runs of that block.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-00-renderer-selection/timeline_runs.gd

const EV: String = "res://development/autonomy/evidence/00-renderer-selection"
const OWN: String = "res://development/autonomy/evidence/REV-00-renderer-selection"
## One run occupies 5 s + 20 s after its scene is ready; two run lengths are about 52 s.
const HOLE_S: int = 50

var _report: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var entries: Array[Dictionary] = []
	for folder: String in ["bench", "supplementary", "preflight"]:
		for file: String in DirAccess.get_files_at("%s/%s" % [EV, folder]):
			if not file.ends_with(".json"):
				continue
			var parsed: Variant = JSON.parse_string(
					FileAccess.get_file_as_string("%s/%s/%s" % [EV, folder, file]))
			if not (parsed is Dictionary):
				_say("UNREADABLE %s/%s" % [folder, file])
				continue
			var data: Dictionary = parsed
			var run: Dictionary = data.get("run", {})
			var startup: Dictionary = data.get("startup", {})
			var measured: Dictionary = data.get("measured", {})
			var frame: Dictionary = data.get("frame_time_ms", {})
			entries.append({
				"name": "%s/%s" % [folder, file.trim_suffix(".json")],
				"folder": folder,
				"started": str(run.get("started_utc", "")),
				"unix": Time.get_unix_time_from_datetime_string(str(run.get("started_utc", ""))),
				"ready_ms": float(startup.get("time_to_scene_ready_ms", -1.0)),
				"first_ms": float(startup.get("first_frame_ms", -1.0)),
				"seconds": float(measured.get("seconds", -1.0)),
				"warmup": float(run.get("warmup_seconds", -1.0)),
				"p99": float(frame.get("p99", -1.0)),
				"valid": data.get("valid_render_measurement", false),
			})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["unix"] < b["unix"])
	_say("TIMELINE_FILES total=%d" % entries.size())
	var holes_inside_blocks: int = 0
	var negative_gaps: int = 0
	var bench_seen: int = 0
	for index: int in entries.size():
		var entry: Dictionary = entries[index]
		var distance: int = -1
		var slack: float = 0.0
		var note: String = ""
		if index > 0:
			var previous: Dictionary = entries[index - 1]
			distance = int(entry["unix"]) - int(previous["unix"])
			# Time between the computed end of the previous run and the computed engine start
			# of this one; the start times have a resolution of one second.
			slack = float(distance) - (float(previous["first_ms"]) / 1000.0
					+ float(previous["warmup"]) + float(previous["seconds"])) \
					- float(entry["ready_ms"]) / 1000.0
			if slack < -1.0:
				negative_gaps += 1
				note += " OVERLAP"
			var same_block: bool = str(entry["folder"]) == "bench" \
					and str(previous["folder"]) == "bench" \
					and not str(entry["name"]).ends_with("_cold1")
			if same_block and distance >= HOLE_S:
				holes_inside_blocks += 1
				note += " HOLE_INSIDE_BLOCK"
		if str(entry["folder"]) == "bench":
			bench_seen += 1
		_say("RUN %02d %s started_utc=%s distance_to_previous_s=%d slack_s=%.3f p99_ms=%.3f valid=%s%s" % [
				index + 1, entry["name"], entry["started"], distance, slack, entry["p99"],
				str(entry["valid"]), note])
	_say("TIMELINE_SUMMARY bench_files=%d holes_inside_blocks=%d overlaps_beyond_resolution=%d" % [
			bench_seen, holes_inside_blocks, negative_gaps])
	var out: FileAccess = FileAccess.open(OWN + "/timeline_runs_output.txt", FileAccess.WRITE)
	if out != null:
		out.store_string("\n".join(_report) + "\n")
		out.close()
	quit(0 if holes_inside_blocks == 0 and negative_gaps == 0 else 1)


func _say(text: String) -> void:
	print(text)
	_report.append(text)
