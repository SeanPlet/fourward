extends SceneTree
## Evidence tool of task 01-playable-race-loop (docs/TECHNICAL_PLAN.md TD-035).
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-playable-race-loop/insert_input_map.gd
## Inserts the lines of `input_section.txt` (written by `make_input_map.gd` with the engine's
## serialiser) into `project.godot`, as a new section directly before the line
## `[input_devices]`, followed by one empty line. No existing line is changed: the tool only
## adds lines, keeps the line ending of the file, and refuses a file that already has the
## section.

const FOLDER: String = "res://development/autonomy/evidence/01-playable-race-loop/"
const SECTION_FILE: String = FOLDER + "input_section.txt"
const PROJECT_FILE: String = "res://project.godot"
const BEFORE_LINE: String = "[input_devices]"


func _initialize() -> void:
	var text: String = FileAccess.get_file_as_string(PROJECT_FILE)
	var ending: String = "\r\n" if text.contains("\r\n") else "\n"
	var lines: PackedStringArray = text.split(ending)
	var added: PackedStringArray = FileAccess.get_file_as_string(SECTION_FILE).split("\n")
	while added.size() > 0 and added[added.size() - 1].strip_edges() == "":
		added.remove_at(added.size() - 1)
	var at: int = lines.find(BEFORE_LINE)
	if lines.has("[input]") or at < 0 or added.size() < 3 or added[0] != "[input]":
		print("INSERT_REFUSED has_input=%s before_line_at=%d added_lines=%d"
				% [lines.has("[input]"), at, added.size()])
		quit(1)
		return
	var result: PackedStringArray = lines.slice(0, at)
	for line: String in added:
		result.append(line.trim_suffix("\r"))
	result.append("")
	result.append_array(lines.slice(at))
	var file: FileAccess = FileAccess.open(PROJECT_FILE, FileAccess.WRITE)
	file.store_string(ending.join(result))
	file.close()
	print("INSERT_OK line_ending=%s lines_before=%d lines_added=%d lines_after=%d"
			% ["CRLF" if ending == "\r\n" else "LF", lines.size(), added.size() + 1,
			result.size()])
	quit(0)
