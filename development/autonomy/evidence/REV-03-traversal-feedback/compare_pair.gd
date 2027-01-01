extends SceneTree
## Reviewer tool (REV-03-traversal-feedback session 3; not a test): compares two pictures pixel by
## pixel with the arithmetic of `03-traversal-feedback/compare_dirs.gd`: the pixels whose colour
## differs, the largest difference of one channel (0 to 255), the pixels that differ by more than 2
## levels and the box that holds every differing pixel. Writes `--diff` (white where a pixel
## differs).
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-traversal-feedback/compare_pair.gd
##      -- --before=<res:// png> --after=<res:// png> --diff=<res:// png>
## Prints one `IMAGE_DIFF` line; exits 1 when a file is missing or the sizes differ.


func _initialize() -> void:
	var before: String = ""
	var after: String = ""
	var diff_path: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--before="):
			before = argument.trim_prefix("--before=")
		elif argument.begins_with("--after="):
			after = argument.trim_prefix("--after=")
		elif argument.begins_with("--diff="):
			diff_path = argument.trim_prefix("--diff=")
	if before.is_empty() or after.is_empty() or diff_path.is_empty():
		print("IMAGE_DIFF missing_arguments")
		quit(1)
		return
	var first: Image = Image.load_from_file(before)
	var second: Image = Image.load_from_file(after)
	if first == null or second == null or first.get_size() != second.get_size():
		print("IMAGE_DIFF missing_or_other_size before=%s after=%s" % [before, after])
		quit(1)
		return
	var size: Vector2i = first.get_size()
	var marks: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	var differing: int = 0
	var beyond_two: int = 0
	var largest: int = 0
	var low: Vector2i = size
	var high: Vector2i = Vector2i(-1, -1)
	for y: int in size.y:
		for x: int in size.x:
			var a: Color = first.get_pixel(x, y)
			var b: Color = second.get_pixel(x, y)
			var delta: int = maxi(maxi(absi(a.r8 - b.r8), absi(a.g8 - b.g8)), absi(a.b8 - b.b8))
			if delta > 0:
				differing += 1
				marks.set_pixel(x, y, Color.WHITE)
				largest = maxi(largest, delta)
				low = Vector2i(mini(low.x, x), mini(low.y, y))
				high = Vector2i(maxi(high.x, x), maxi(high.y, y))
				if delta > 2:
					beyond_two += 1
	marks.save_png(diff_path)
	var box: String = "none" if differing == 0 else "%d,%d-%d,%d" % [low.x, low.y, high.x, high.y]
	print(("IMAGE_DIFF size=%dx%d pixels=%d differing=%d beyond_2_levels=%d max_level=%d box=%s"
			+ " before=%s after=%s") % [size.x, size.y, size.x * size.y, differing, beyond_two,
			largest, box, before, after])
	quit(0)
