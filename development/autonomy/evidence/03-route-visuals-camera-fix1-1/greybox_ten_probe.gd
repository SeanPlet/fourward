extends SceneTree
## Task 03-route-visuals-camera-fix1-1, session 3 (COMMANDS.md row 38). Waits, sleeping (no CPU taken from the
## rendered run beside it), until the ten rendered greybox runs are in the file, then compares each with the
## finish tick 3794 and the final hash pinned at 60 ticks/s in tests/race/test_recorded_scripts.gd (lines 56
## to 60), and with clean = true and dropped_ticks = 0. Exit 0 only if all ten hold.
## tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/greybox_ten_probe.gd

const PATH: String = (
		"res://development/autonomy/evidence/03-route-visuals-camera-fix1-1/rendered_greybox_runs_10.jsonl")
const PINS: Dictionary = {
	"clean_01": "685b725b88fe0df4", "clean_02": "227648e83b2501a1",
	"clean_03": "5b161d21d5c9a284", "clean_04": "102edbdc317e58aa",
	"clean_05": "46a9259ef3be7632", "clean_06": "22256d5bf93a9877",
	"clean_07": "4830efe1d86adde8", "clean_08": "6f7daae7d591afbd",
	"clean_09": "70f92251777209ce", "clean_10": "46d201c3802864bb",
}
const FINISH_TICK: int = 3794
const WAIT_MSEC: int = 540000
const STEP_MSEC: int = 5000


func _initialize() -> void:
	var waited: int = 0
	var lines: PackedStringArray = _lines()
	while lines.size() < PINS.size() and waited < WAIT_MSEC:
		OS.delay_msec(STEP_MSEC)
		waited += STEP_MSEC
		lines = _lines()
	var held: int = 0
	for line: String in lines:
		var run: Dictionary = JSON.parse_string(line)
		var name: String = str(run.get("script", ""))
		var ok: bool = (int(run.get("finish_tick", -1)) == FINISH_TICK
				and bool(run.get("clean", false)) and int(run.get("dropped_ticks", -1)) == 0
				and str(run.get("final_hash", "")) == str(PINS.get(name, "")))
		held += 1 if ok else 0
		print("GREYBOX_TEN %s finish=%d hash=%s pin=%s clean=%s dropped=%d %s" % [name,
				int(run.get("finish_tick", -1)), str(run.get("final_hash", "")),
				str(PINS.get(name, "?")), str(run.get("clean", false)),
				int(run.get("dropped_ticks", -1)), "holds" if ok else "DIFFERS"])
	print("GREYBOX_TEN_SUMMARY runs=%d holds=%d of=%d waited_msec=%d" % [lines.size(), held,
			PINS.size(), waited])
	quit(0 if held == PINS.size() else 1)


func _lines() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not FileAccess.file_exists(PATH):
		return found
	for line: String in FileAccess.get_file_as_string(PATH).split("\n", false):
		if line.strip_edges().begins_with("{"):
			found.append(line.strip_edges())
	return found
