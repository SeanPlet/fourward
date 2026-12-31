extends SceneTree
## Evidence helper (not a test): waits until the JSONL file that a guard-tool run in another process is
## writing holds its summary line, prints that line and exits 0; exits 1 when the time limit passes first.
## It only reads the file, every few seconds, and changes nothing.
## Usage:
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/wait_for_summary.gd -- <file> [<seconds>]

## The key and value that only the summary line of tests/track_generation/traversal_guards.gd holds.
const MARKER: String = "\"summary\":\"traversal_guards\""
const POLL_MSEC: int = 5000
## Under the 600 s limit of one shell call.
const DEFAULT_SECONDS: int = 540


func _init() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.is_empty():
		print("WAIT_FOR_SUMMARY_ERROR usage: -- <file> [<seconds>]")
		quit(2)
		return
	var path: String = arguments[0]
	var seconds: int = DEFAULT_SECONDS
	if arguments.size() > 1 and arguments[1].is_valid_int():
		seconds = arguments[1].to_int()
	var started: int = Time.get_ticks_msec()
	var deadline: int = started + seconds * 1000
	while true:
		var line: String = _summary_line(path)
		if not line.is_empty():
			print("WAIT_FOR_SUMMARY_FOUND waited_msec=%d" % (Time.get_ticks_msec() - started))
			print(line)
			quit(0)
			return
		if Time.get_ticks_msec() >= deadline:
			print("WAIT_FOR_SUMMARY_TIMEOUT seconds=%d file=%s" % [seconds, path])
			quit(1)
			return
		OS.delay_msec(POLL_MSEC)


## The summary line of the file, or "" while the file is missing, unreadable or still without it.
func _summary_line(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	var text: String = file.get_as_text()
	file.close()
	for line: String in text.split("\n", false):
		if line.contains(MARKER):
			return line
	return ""
