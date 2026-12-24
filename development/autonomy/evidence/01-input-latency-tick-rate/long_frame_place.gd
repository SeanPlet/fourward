extends SceneTree
## Evidence script of task 01-input-latency-tick-rate (KI-043): where in a latency run its long
## frames lie. The result counts long frames (`frames.frame_times_ms`) but does not place them;
## every sample, however, records the frame and the time at which its press arrived. Between two
## consecutive samples the excess is the time that passed minus the frames that passed times the
## mean frame time of the run. A gap whose excess is above 20 ms holds a long frame (or several
## longer ones); the excess that no gap holds lies before the first or after the last sample. The
## mean frame time of an uncapped run varies with what is drawn, so its gaps are noisier.
## Prints one PLACE line per file and one GAP line per gap above the threshold. Reads only.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-input-latency-tick-rate/long_frame_place.gd

const FOLDER: String = "res://development/autonomy/evidence/01-input-latency-tick-rate/latency/"
const THRESHOLD_USEC: float = 20000.0


func _initialize() -> void:
	var names: PackedStringArray = DirAccess.get_files_at(FOLDER)
	names.sort()
	for file_name: String in names:
		if file_name.ends_with(".json"):
			_place(file_name)
	quit(0)


func _place(file_name: String) -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(FOLDER + file_name)) != OK:
		print("PLACE %s not JSON" % file_name)
		return
	var result: Dictionary = parser.data
	if not result.has("samples"):
		return
	var times: Dictionary = result["frames"]["frame_times_ms"]
	var mean_usec: float = float(times["mean"]) * 1000.0
	var points: Array[Dictionary] = []
	for sample: Dictionary in result["samples"]:
		if int(sample["receive_frame"]) >= 0 and int(sample["receive_usec"]) >= 0:
			points.append(sample)
	points.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["receive_frame"]) < int(b["receive_frame"]))
	var held: float = 0.0
	var gaps: PackedStringArray = PackedStringArray()
	for position: int in range(1, points.size()):
		var a: Dictionary = points[position - 1]
		var b: Dictionary = points[position]
		var frames: int = int(b["receive_frame"]) - int(a["receive_frame"])
		var excess: float = float(int(b["receive_usec"]) - int(a["receive_usec"])) \
				- float(frames) * mean_usec
		held += excess
		if excess > THRESHOLD_USEC:
			gaps.append("  GAP after sample %d (race %d, frame %d) before sample %d (race %d, frame %d):"
					% [int(a["index"]), int(a["race"]), int(a["receive_frame"]), int(b["index"]),
					int(b["race"]), int(b["receive_frame"])]
					+ " frames=%d excess_ms=%s" % [frames, str(snappedf(excess / 1000.0, 0.001))])
	var total_excess: float = float(times["samples"]) * (float(times["mean"]) * 1000.0)
	# The run's whole excess over its mean is zero by construction; what matters is the sum of
	# the frame times above the median, so compare against the median as well.
	var median_usec: float = float(times["median"]) * 1000.0
	var over_median: float = float(times["samples"]) * (mean_usec - median_usec)
	print("PLACE %s frames=%s mean_ms=%s median_ms=%s max_ms=%s over_33=%s first_sample_frame=%s"
			% [file_name, str(times["samples"]), str(times["mean"]), str(times["median"]),
			str(times["max"]), str(times.get("hitches_over_33_ms")),
			str(points[0]["receive_frame"]) if not points.is_empty() else "-"]
			+ " sum_above_median_ms=%s gaps_over_threshold=%d held_by_gaps_ms=%s run_ms=%s"
			% [str(snappedf(over_median / 1000.0, 0.001)), gaps.size(),
			str(snappedf(held / 1000.0, 0.001)), str(snappedf(total_excess / 1000.0, 0.001))])
	for line: String in gaps:
		print(line)
