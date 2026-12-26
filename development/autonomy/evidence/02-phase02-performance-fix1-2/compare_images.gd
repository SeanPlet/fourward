extends SceneTree
## Compares the captures of capture_effects.gd before and after the change of repair
## 02-phase02-performance-fix1-2 (not a test): for each frame, the pixels whose colour differs, the
## largest difference of one channel (0 to 255) and the pixels that differ by more than 2 levels.
## Writes `diff_<frame>.png` (white where a pixel differs) into `<EV>/captures_diff/`.
## Run: tools/dev/godot --headless -s res://development/autonomy/evidence/02-phase02-performance-fix1-2/compare_images.gd
##      [-- --before=before --after=after]
## Prints `IMAGE_DIFF` lines and `IMAGE_DIFF_DONE`; exits 1 when a file is missing.

const EV: String = "res://development/autonomy/evidence/02-phase02-performance-fix1-2"
const FRAMES: PackedInt32Array = [400, 1250, 2350, 3290]


func _initialize() -> void:
	var before: String = "before"
	var after: String = "after"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--before="):
			before = argument.trim_prefix("--before=")
		elif argument.begins_with("--after="):
			after = argument.trim_prefix("--after=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(EV + "/captures_diff"))
	var missing: int = 0
	for frame: int in FRAMES:
		var first: Image = Image.load_from_file("%s/captures_%s/frame_%d.png" % [EV, before, frame])
		var second: Image = Image.load_from_file("%s/captures_%s/frame_%d.png" % [EV, after, frame])
		if first == null or second == null or first.get_size() != second.get_size():
			print("IMAGE_DIFF frame=%d missing_or_other_size" % frame)
			missing += 1
			continue
		var size: Vector2i = first.get_size()
		var marks: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
		var differing: int = 0
		var beyond_two: int = 0
		var largest: int = 0
		for y: int in size.y:
			for x: int in size.x:
				var a: Color = first.get_pixel(x, y)
				var b: Color = second.get_pixel(x, y)
				var delta: int = maxi(maxi(absi(a.r8 - b.r8), absi(a.g8 - b.g8)), absi(a.b8 - b.b8))
				if delta > 0:
					differing += 1
					marks.set_pixel(x, y, Color.WHITE)
					largest = maxi(largest, delta)
					if delta > 2:
						beyond_two += 1
		marks.save_png("%s/captures_diff/diff_%d.png" % [EV, frame])
		print("IMAGE_DIFF frame=%d size=%dx%d pixels=%d differing=%d beyond_2_levels=%d max_level=%d"
				% [frame, size.x, size.y, size.x * size.y, differing, beyond_two, largest])
	print("IMAGE_DIFF_DONE before=%s after=%s frames=%d missing=%d" % [before, after, FRAMES.size(),
			missing])
	quit(1 if missing > 0 else 0)
