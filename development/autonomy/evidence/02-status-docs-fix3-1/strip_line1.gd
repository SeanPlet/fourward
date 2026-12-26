extends SceneTree
## Task 02-status-docs-fix3-1 (REV-02-SD3-1). A citation "`path:1`" in the Source cells of section 11 of the
## consistency check named a file whose value is not on its line 1 (line 1 is a title). This tool rewrites such a
## citation to the whole file "`path`", which is what it meant, and lists every change. It touches only the rows
## between <!-- ROWS-BEGIN --> and <!-- ROWS-END -->, and only the Source cell (the fourth cell), so the hashes
## of the document lines, which are the second cell, stay valid.
## Usage: tools/dev/godot --headless -s res://<this file> -- --check=res://<check> --out=res://<log>

func _init() -> void:
	var args: Dictionary[String, String] = {}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.find("=") > 0:
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var check: String = args.get("check", "")
	var text: String = FileAccess.get_file_as_string(check).replace("\r", "")
	var lines: PackedStringArray = text.split("\n")
	var begin: int = -1
	var end: int = -1
	for i: int in lines.size():
		if lines[i].begins_with("<!-- ROWS-BEGIN"):
			begin = i
		elif lines[i].begins_with("<!-- ROWS-END"):
			end = i
	var re: RegEx = RegEx.create_from_string("`([^` ]+\\.(?:md|json|jsonl|txt|log|tres|gd)):1`")
	var log_lines: PackedStringArray = PackedStringArray()
	var changed: int = 0
	for i: int in range(begin + 1, end):
		var cells: PackedStringArray = lines[i].split(" | ", true, 3)
		if cells.size() < 4:
			continue
		var found: Array[RegExMatch] = re.search_all(cells[3])
		if found.is_empty():
			continue
		for m: RegExMatch in found:
			log_lines.append("line %d %s: %s:1 -> %s" % [i + 1, cells[0].trim_prefix("| "), m.get_string(1), m.get_string(1)])
			changed += 1
		cells[3] = re.sub(cells[3], "`$1`", true)
		lines[i] = " | ".join(cells)
	var f: FileAccess = FileAccess.open(check, FileAccess.WRITE)
	f.store_string("\n".join(lines))
	f.close()
	log_lines.append("STRIP_LINE1 changed=%d" % changed)
	print("STRIP_LINE1 changed=%d" % changed)
	var out: String = args.get("out", "")
	if out != "":
		var g: FileAccess = FileAccess.open(out, FileAccess.WRITE)
		g.store_string("\n".join(log_lines) + "\n")
		g.close()
	quit(0)
