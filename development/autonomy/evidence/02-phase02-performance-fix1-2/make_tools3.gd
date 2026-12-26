extends SceneTree
## Evidence tool of task 02-phase02-performance-fix1-2 (R22 items 3 to 5 with R21 item 8): writes the
## tools of the third repair campaign into this folder from those of the second repair campaign
## (`../02-phase02-performance-fix1-1/`: check_runs.gd, compose_docs.gd, compare_batch.gd) with the
## edits of `tools3_edits.txt` of this folder. Each `@@@ REPLACE <n>` must find its text exactly n
## times and each `@@@ RANGE` its first and its last line once each (the last after the first), or no
## file is written. The sources are read with LF line ends. It prints one line per edit and per file,
## reads files of this repository only and writes nothing but the three scripts.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/make_tools3.gd

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const EVF1: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-1"
const EDITS: String = EV + "/tools3_edits.txt"


func _initialize() -> void:
	var jobs: Array[Dictionary] = _parse(FileAccess.get_file_as_string(EDITS))
	var outputs: Dictionary = {}
	var failed: int = 0
	for job: Dictionary in jobs:
		var file: String = job["file"]
		var source: String = FileAccess.get_file_as_string(EVF1.path_join(file)).replace("\r\n", "\n")
		if source.is_empty():
			print("TOOLS3_FAILED file=%s reason=\"no source\"" % file)
			failed += 1
			continue
		var number: int = 0
		for edit: Dictionary in job["edits"]:
			number += 1
			var outcome: Dictionary = _apply(source, edit)
			print("TOOLS3_EDIT file=%s n=%d kind=%s found=%d expected=%d ok=%s" % [file, number,
					edit["kind"], outcome["found"], edit["count"], str(outcome["ok"])])
			if not outcome["ok"]:
				failed += 1
				continue
			source = outcome["text"]
		outputs[file] = source
	var written: int = 0
	if failed == 0:
		for file: String in outputs:
			var text: String = outputs[file]
			var out: FileAccess = FileAccess.open(EV.path_join(file), FileAccess.WRITE)
			out.store_string(text)
			out.close()
			var back: String = FileAccess.get_file_as_string(EV.path_join(file))
			written += 1
			print("TOOLS3_WRITTEN file=%s source_sha256=%s lines=%d sha256=%s readback_equal=%s" % [file,
					FileAccess.get_sha256(EVF1.path_join(file)).left(16), text.count("\n"),
					text.sha256_text().left(16), str(back == text)])
	print("TOOLS3 files=%d failed_edits=%d written=%d" % [jobs.size(), failed, written])
	quit(0 if failed == 0 else 1)


static func _parse(text: String) -> Array[Dictionary]:
	var jobs: Array[Dictionary] = []
	var mode: String = ""
	var edit: Dictionary = {}
	var old: PackedStringArray = PackedStringArray()
	var replacement: PackedStringArray = PackedStringArray()
	for line: String in text.replace("\r\n", "\n").split("\n"):
		if line.begins_with("@@@ FILE "):
			jobs.append({"file": line.substr(9).strip_edges(), "edits": []})
		elif line.begins_with("@@@ REPLACE ") or line == "@@@ RANGE":
			var is_range: bool = line == "@@@ RANGE"
			edit = {"kind": "range" if is_range else "replace",
					"count": 1 if is_range else line.substr(12).to_int()}
			old = PackedStringArray()
			replacement = PackedStringArray()
			mode = "old"
		elif line == "@@@ WITH":
			mode = "new"
		elif line == "@@@ END":
			edit["old"] = old
			edit["new"] = "\n".join(replacement)
			(jobs[jobs.size() - 1]["edits"] as Array).append(edit)
			mode = ""
		elif mode == "old":
			old.append(line)
		elif mode == "new":
			replacement.append(line)
	return jobs


static func _apply(text: String, edit: Dictionary) -> Dictionary:
	var old: PackedStringArray = edit["old"]
	if str(edit["kind"]) == "replace":
		var target: String = "\n".join(old)
		var found: int = text.count(target) if not target.is_empty() else 0
		if found != int(edit["count"]):
			return {"ok": false, "found": found}
		return {"ok": true, "found": found, "text": text.replace(target, str(edit["new"]))}
	if old.size() != 2:
		return {"ok": false, "found": -1}
	var found_first: int = text.count(old[0])
	var found_last: int = text.count(old[1])
	var first: int = text.find(old[0])
	var last: int = text.find(old[1], maxi(first, 0))
	if found_first != 1 or found_last != 1 or first < 0 or last < first:
		return {"ok": false, "found": mini(found_first, found_last)}
	return {"ok": true, "found": 1,
			"text": text.substr(0, first) + str(edit["new"]) + text.substr(last + old[1].length())}
