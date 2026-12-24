extends SceneTree
## Evidence script of task 01-input-latency-tick-rate (KI-056): in every latency result of the
## latency folder that records interpolation fractions, the lane changes that do NOT follow the
## rule "drawn one frame after the start frame exactly when the start frame was drawn at
## interpolation fraction exactly 0". It prints one RULE line per file and one ODD line with
## every recorded field per lane sample that breaks the rule. Reads, writes nothing.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/lane_lag_check.gd

const FOLDER: String = "res://development/autonomy/evidence/01-input-latency-tick-rate/latency/"
const FIELDS: PackedStringArray = [
	"index", "action", "race", "lane_before", "receive_frame", "edge_frame", "start_frame",
	"drawn_frame", "next_tick", "edge_tick", "start_tick", "start_fraction", "drawn_fraction",
	"mode_at_edge", "recovery_at_edge", "notes",
]


func _initialize() -> void:
	var names: PackedStringArray = DirAccess.get_files_at(FOLDER)
	names.sort()
	for file_name: String in names:
		if file_name.ends_with(".json"):
			_check(file_name)
	quit(0)


func _check(file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(FOLDER + file_name)) != OK:
		print("RULE %s not JSON" % file_name)
		return
	var result: Dictionary = parser.data
	if not result.has("samples"):
		return
	var lanes: int = 0
	var odd: Array[Dictionary] = []
	for sample: Dictionary in result["samples"]:
		if not String(sample["action"]).begins_with("lane_") or not sample.has("start_fraction"):
			continue
		if int(sample["drawn_frame"]) < 0 or int(sample["start_frame"]) < 0:
			continue
		lanes += 1
		var late: bool = int(sample["drawn_frame"]) > int(sample["start_frame"])
		var at_zero: bool = float(sample["start_fraction"]) == 0.0
		if late != at_zero:
			odd.append(sample)
	if lanes == 0:
		print("RULE %s no fractions recorded" % file_name)
		return
	print("RULE %s lane_samples=%d breaking_the_rule=%d" % [file_name, lanes, odd.size()])
	for sample: Dictionary in odd:
		var parts: PackedStringArray = PackedStringArray()
		for field: String in FIELDS:
			parts.append("%s=%s" % [field, str(sample.get(field, "<not recorded>"))])
		print("  ODD " + " ".join(parts))
