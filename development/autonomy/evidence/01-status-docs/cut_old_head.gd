extends SceneTree
## Replaces the head of docs/DEVELOPMENT_STATUS.md (everything before "## Phase 00 task log") by new_head.md and
## appends new_row.md as the last row of the Phase 01 task log. Prints CUT_OLD_HEAD_OK with the line counts.

const STATUS: String = "res://docs/DEVELOPMENT_STATUS.md"
const HEAD: String = "res://development/autonomy/evidence/01-status-docs/new_head.md"
const ROW: String = "res://development/autonomy/evidence/01-status-docs/new_row.md"
const MARKER: String = "## Phase 00 task log"


func _init() -> void:
	var old_text: String = FileAccess.get_file_as_string(STATUS)
	var head: String = FileAccess.get_file_as_string(HEAD)
	var row: String = FileAccess.get_file_as_string(ROW)
	var idx: int = old_text.find(MARKER)
	if idx < 0 or head.is_empty() or row.is_empty():
		print("CUT_OLD_HEAD_FAILED marker=%d head=%d row=%d" % [idx, head.length(), row.length()])
		quit(1)
		return
	if head.contains("PLACEHOLDER") or row.contains("PLACEHOLDER"):
		print("CUT_OLD_HEAD_FAILED a placeholder is still in the input")
		quit(1)
		return
	var tail: String = old_text.substr(idx)
	if not tail.ends_with("\n"):
		tail += "\n"
	var out: String = head.rstrip("\n") + "\n\n" + tail + row.rstrip("\n") + "\n"
	var file: FileAccess = FileAccess.open(STATUS, FileAccess.WRITE)
	if file == null:
		print("CUT_OLD_HEAD_FAILED cannot write")
		quit(1)
		return
	file.store_string(out)
	file.close()
	print("CUT_OLD_HEAD_OK old_lines=%d new_lines=%d" % [old_text.count("\n"), out.count("\n")])
	quit(0)
