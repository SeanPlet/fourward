extends SceneTree
## Evidence script of task 00-performance-baseline (COMMANDS.md section 14.1 rule 6 and
## section 16). Three captures of the exported build at scenario time 6.0 s, render scale 1.0:
## two with the project setting `rendering/lights_and_shadows/multi_bounce_occlusion/enabled`
## on (as packed) and one with it switched off through `builds/override.cfg`.
## The script counts the pixels that are equal in the two on-captures and, of those, the pixels
## that differ in the off-capture. GPU particles lie somewhere else in every run, so the same
## count with the roles of the captures exchanged is the control. It prints the counts, where
## the pixels lie (cells of 120x120 pixels) and writes one difference picture.
## It reads and writes inside the evidence folder of this task only.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/00-performance-baseline/capture_diff.gd

const CAPTURES: String = "res://development/autonomy/evidence/00-performance-baseline/captures"
const ON_A: String = "exported_setting_on_scale1_warm2.png"
const ON_B: String = "exported_setting_on_scale1_warm3.png"
const OFF: String = "exported_setting_off_scale1_warm3.png"
const PICTURE: String = "difference_setting_off_against_on.png"
const CELL: int = 120
## Lower bounds of the classes of the largest channel difference of a pixel (of 255).
const CLASSES: PackedInt32Array = [1, 2, 4, 8, 16]
## Reading fixed in COMMANDS.md section 16.1 before the first run of this script.
const FACTOR_OVER_CONTROL: int = 2

var _width: int = 0
var _height: int = 0


func _initialize() -> void:
	var on_a: PackedByteArray = _load(ON_A)
	var on_b: PackedByteArray = _load(ON_B)
	var off: PackedByteArray = _load(OFF)
	if on_a.is_empty() or on_b.is_empty() or off.is_empty():
		print("CAPTURE_DIFF_FAILED a capture could not be read or the sizes differ")
		quit(1)
		return
	var pixels: int = _width * _height
	var rule: Dictionary = _compare(on_a, on_b, off, true)
	var control_1: Dictionary = _compare(on_a, off, on_b, false)
	var control_2: Dictionary = _compare(on_b, off, on_a, false)
	print("PAIRWISE pixels=%d differing: on_a/on_b=%d (%.3f %%) on_a/off=%d (%.3f %%) on_b/off=%d (%.3f %%)" % [
			pixels, rule["pair_differing"], 100.0 * rule["pair_differing"] / pixels,
			control_1["pair_differing"], 100.0 * control_1["pair_differing"] / pixels,
			control_2["pair_differing"], 100.0 * control_2["pair_differing"] / pixels])
	print("PAIRWISE largest channel difference of 255: on_a/on_b=%d on_a/off=%d on_b/off=%d" % [
			rule["pair_largest"], control_1["pair_largest"], control_2["pair_largest"]])
	print("RULE6 equal_in_both_on=%d of_those_differing_in_off=%d (%.3f %% of them) largest_channel_difference=%d" % [
			rule["equal"], rule["differing"], 100.0 * rule["differing"] / maxi(1, rule["equal"]),
			rule["largest"]])
	print("RULE6_SIZES %s" % _classes_text(rule["classes"]))
	print("RULE6_DIRECTION off_darker_than_on=%d off_brighter_than_on=%d channel_sums_equal=%d" % [
			rule["darker"], rule["brighter"],
			int(rule["differing"]) - int(rule["darker"]) - int(rule["brighter"])])
	print("CONTROL_1 equal_in_on_a_and_off=%d of_those_differing_in_on_b=%d largest_channel_difference=%d sizes: %s" % [
			control_1["equal"], control_1["differing"], control_1["largest"],
			_classes_text(control_1["classes"])])
	print("CONTROL_2 equal_in_on_b_and_off=%d of_those_differing_in_on_a=%d largest_channel_difference=%d sizes: %s" % [
			control_2["equal"], control_2["differing"], control_2["largest"],
			_classes_text(control_2["classes"])])
	_print_grid("GRID_RULE6", rule["grid"])
	_print_grid("GRID_ON_PAIR", rule["pair_grid"])
	var picture: Image = Image.create_from_data(
			_width, _height, false, Image.FORMAT_RGBA8, rule["picture"])
	var saved: Error = picture.save_png("%s/%s" % [CAPTURES, PICTURE])
	print("PICTURE %s saved=%s" % [PICTURE, "yes" if saved == OK else "no (error %d)" % saved])
	var larger_control: int = maxi(control_1["differing"], control_2["differing"])
	var over: bool = (
			int(rule["differing"]) > 0
			and int(rule["differing"]) > FACTOR_OVER_CONTROL * larger_control)
	print("CAPTURE_DIFF rule6=%d larger_control=%d factor_required=%d count_condition=%s" % [
			rule["differing"], larger_control, FACTOR_OVER_CONTROL,
			"met (the picture decides where the pixels lie)" if over
			else "not met: the diagnostic cannot show that the setting acts on this scene"])
	quit(0 if saved == OK else 1)


## The pixels of one capture as RGBA8 bytes; empty if it cannot be read or its size differs
## from the first capture.
func _load(file: String) -> PackedByteArray:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("%s/%s" % [CAPTURES, file])
	var image: Image = Image.new()
	if bytes.is_empty() or image.load_png_from_buffer(bytes) != OK:
		print("CAPTURE %s unreadable" % file)
		return PackedByteArray()
	image.convert(Image.FORMAT_RGBA8)
	print("CAPTURE %s size=%dx%d file_bytes=%d" % [
			file, image.get_width(), image.get_height(), bytes.size()])
	if _width == 0:
		_width = image.get_width()
		_height = image.get_height()
	if image.get_width() != _width or image.get_height() != _height:
		return PackedByteArray()
	return image.get_data()


## Pixels that are equal in `first` and `second` and, of those, the pixels that differ in
## `third`. A pixel differs when any of its three colour channels differs.
func _compare(
		first: PackedByteArray, second: PackedByteArray, third: PackedByteArray,
		with_picture: bool) -> Dictionary:
	var columns: int = ceili(float(_width) / CELL)
	var rows: int = ceili(float(_height) / CELL)
	var grid: PackedInt32Array = PackedInt32Array()
	grid.resize(columns * rows)
	var pair_grid: PackedInt32Array = PackedInt32Array()
	pair_grid.resize(columns * rows)
	var classes: PackedInt32Array = PackedInt32Array()
	classes.resize(CLASSES.size())
	var picture: PackedByteArray = PackedByteArray()
	if with_picture:
		picture.resize(_width * _height * 4)
	var equal: int = 0
	var differing: int = 0
	var largest: int = 0
	var pair_differing: int = 0
	var pair_largest: int = 0
	## Of the differing pixels: `third` darker or brighter than `first` (sum of the channels).
	var darker: int = 0
	var brighter: int = 0
	for y: int in _height:
		@warning_ignore("integer_division")
		var cell_row: int = (y / CELL) * columns
		for x: int in _width:
			var at: int = (y * _width + x) * 4
			@warning_ignore("integer_division")
			var cell: int = cell_row + x / CELL
			var pair: int = maxi(absi(first[at] - second[at]), maxi(
					absi(first[at + 1] - second[at + 1]), absi(first[at + 2] - second[at + 2])))
			var change: int = 0
			if pair > 0:
				pair_differing += 1
				pair_largest = maxi(pair_largest, pair)
				pair_grid[cell] += 1
			else:
				equal += 1
				change = maxi(absi(first[at] - third[at]), maxi(
						absi(first[at + 1] - third[at + 1]), absi(first[at + 2] - third[at + 2])))
				if change > 0:
					differing += 1
					largest = maxi(largest, change)
					grid[cell] += 1
					classes[_class_of(change)] += 1
					var signed: int = (
							third[at] + third[at + 1] + third[at + 2]
							- first[at] - first[at + 1] - first[at + 2])
					if signed < 0:
						darker += 1
					elif signed > 0:
						brighter += 1
			if with_picture:
				if pair > 0:
					picture[at] = 0
					picture[at + 1] = 70
					picture[at + 2] = 255
				elif change > 0:
					picture[at] = 255
					picture[at + 1] = clampi(change * 16, 0, 255)
					picture[at + 2] = 0
				else:
					@warning_ignore("integer_division")
					var grey: int = (first[at] + first[at + 1] + first[at + 2]) / 12
					picture[at] = grey
					picture[at + 1] = grey
					picture[at + 2] = grey
				picture[at + 3] = 255
	return {
		"equal": equal, "differing": differing, "largest": largest, "classes": classes,
		"grid": grid, "pair_grid": pair_grid, "pair_differing": pair_differing,
		"pair_largest": pair_largest, "picture": picture, "darker": darker,
		"brighter": brighter,
	}


func _class_of(change: int) -> int:
	var index: int = 0
	for i: int in CLASSES.size():
		if change >= CLASSES[i]:
			index = i
	return index


func _classes_text(classes: PackedInt32Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for i: int in CLASSES.size():
		var upper: int = 255 if i == CLASSES.size() - 1 else CLASSES[i + 1] - 1
		var label: String = str(CLASSES[i]) if upper == CLASSES[i] else "%d-%d" % [CLASSES[i], upper]
		parts.append("%s:%d" % [label, classes[i]])
	return " ".join(parts)


## One line per row of cells, top of the picture first; one count per cell, left to right.
func _print_grid(title: String, grid: PackedInt32Array) -> void:
	var columns: int = ceili(float(_width) / CELL)
	var rows: int = ceili(float(_height) / CELL)
	for row: int in rows:
		var cells: PackedStringArray = PackedStringArray()
		for column: int in columns:
			cells.append(str(grid[row * columns + column]))
		print("%s y=%d-%d: %s" % [
				title, row * CELL, mini(_height, (row + 1) * CELL) - 1, " ".join(cells)])
