extends SceneTree
## Evidence script of task 00-status-docs: removes the superseded head of
## docs/DEVELOPMENT_STATUS.md, that is the text from the marker line BEGIN_MARK up to (not
## including) the heading "## Phase 00 task log". Both marks must occur exactly once and in this
## order; otherwise nothing is written. The text before the marker and the task log after it are
## kept byte for byte. It reads and writes that one file, which is in the write scope of the task.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-status-docs/cut_old_head.gd

const TARGET: String = "res://docs/DEVELOPMENT_STATUS.md"
const BEGIN_MARK: String = "<!-- OLD-HEAD-BEGIN -->\n"
const END_MARK: String = "\n## Phase 00 task log\n"


func _init() -> void:
	var text: String = FileAccess.get_file_as_string(TARGET)
	var begin: int = text.find(BEGIN_MARK)
	var end: int = text.find(END_MARK)
	var unique: bool = begin == text.rfind(BEGIN_MARK) and end == text.rfind(END_MARK)
	if text.is_empty() or begin < 0 or end <= begin or not unique or text.contains("\r"):
		print("CUT_OLD_HEAD_REFUSED length=%d begin=%d end=%d unique=%s" % [
			text.length(), begin, end, unique])
		quit(1)
		return
	var kept: String = text.substr(0, begin) + text.substr(end + 1)
	var file: FileAccess = FileAccess.open(TARGET, FileAccess.WRITE)
	if file == null:
		print("CUT_OLD_HEAD_REFUSED cannot open the file for writing, error=%d" % [
			FileAccess.get_open_error()])
		quit(1)
		return
	file.store_string(kept)
	file.close()
	print("CUT_OLD_HEAD_OK characters_before=%d removed=%d after=%d" % [
		text.length(), text.length() - kept.length(), kept.length()])
	quit(0)
