extends SceneTree
## Evidence script of task 00-executable-baseline: what the saved captures of the boot scene
## contain. It reads the PNG files from disk and renders nothing, so it runs headless. For each
## file it prints the pixel size, the file size and hash, the colour of the four corners, how many
## pixels are background, light text, grey text and amber text, and the box around everything that
## is not background. It exits with code 1 if a file is missing, has another size than expected,
## or shows no text.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-executable-baseline/capture_check.gd

const FOLDER: String = "res://development/autonomy/evidence/00-executable-baseline/"
const EXPECTED_SIZES: Dictionary[String, Vector2i] = {
	"boot_1080p.png": Vector2i(1920, 1080),
	"boot_720p.png": Vector2i(1280, 720),
}
## Largest difference per channel (0 to 255) at which a pixel still counts as background.
const BACKGROUND_TOLERANCE: int = 2
const BYTES_PER_PIXEL: int = 4


func _initialize() -> void:
	var problems: int = 0
	for file: String in EXPECTED_SIZES:
		problems += _check(FOLDER + file, EXPECTED_SIZES[file])
	print("CAPTURE_CHECK_OK files=%d" % EXPECTED_SIZES.size() if problems == 0
			else "CAPTURE_CHECK_FAILED problems=%d" % problems)
	quit(0 if problems == 0 else 1)


## Prints the facts of one capture. Returns the number of problems found.
func _check(path: String, expected: Vector2i) -> int:
	if not FileAccess.file_exists(path):
		print("CAPTURE file=%s exists=false" % path.get_file())
		return 1
	var image: Image = Image.load_from_file(path)
	if image == null or image.is_empty():
		print("CAPTURE file=%s exists=true loads=false" % path.get_file())
		return 1
	var stored_format: int = image.get_format()
	var size: Vector2i = image.get_size()
	print("CAPTURE file=%s exists=true size=%dx%d expected=%dx%d size_matches=%s stored_format=%d"
			% [path.get_file(), size.x, size.y, expected.x, expected.y, size == expected,
			stored_format])
	print("  FILE bytes=%d sha256=%s"
			% [FileAccess.get_file_as_bytes(path).size(), FileAccess.get_sha256(path)])
	image.convert(Image.FORMAT_RGBA8)
	print("  CORNERS top_left=#%s top_right=#%s bottom_left=#%s bottom_right=#%s" % [
			image.get_pixel(0, 0).to_html(false), image.get_pixel(size.x - 1, 0).to_html(false),
			image.get_pixel(0, size.y - 1).to_html(false),
			image.get_pixel(size.x - 1, size.y - 1).to_html(false)])

	var data: PackedByteArray = image.get_data()
	var background_red: int = data[0]
	var background_green: int = data[1]
	var background_blue: int = data[2]
	var background: int = 0
	var light: int = 0
	var grey: int = 0
	var amber: int = 0
	var other: int = 0
	var box_left: int = size.x
	var box_top: int = size.y
	var box_right: int = -1
	var box_bottom: int = -1
	for y: int in size.y:
		var row_start: int = y * size.x * BYTES_PER_PIXEL
		for x: int in size.x:
			var offset: int = row_start + x * BYTES_PER_PIXEL
			var red: int = data[offset]
			var green: int = data[offset + 1]
			var blue: int = data[offset + 2]
			if (absi(red - background_red) <= BACKGROUND_TOLERANCE
					and absi(green - background_green) <= BACKGROUND_TOLERANCE
					and absi(blue - background_blue) <= BACKGROUND_TOLERANCE):
				background += 1
				continue
			box_left = mini(box_left, x)
			box_top = mini(box_top, y)
			box_right = maxi(box_right, x)
			box_bottom = maxi(box_bottom, y)
			var darkest: int = mini(red, mini(green, blue))
			if red >= 200 and green >= 140 and green <= 220 and blue <= 90:
				amber += 1
			elif darkest >= 180:
				light += 1
			elif darkest >= 120:
				grey += 1
			else:
				other += 1
	var total: int = size.x * size.y
	print("  PIXELS total=%d background=%d (%.2f %%) light_text=%d grey_text=%d amber_text=%d"
			% [total, background, 100.0 * float(background) / float(total), light, grey, amber]
			+ " other_edge_pixels=%d" % other)
	print("  NOT_BACKGROUND_BOX left=%d top=%d right=%d bottom=%d" % [
			box_left, box_top, box_right, box_bottom])
	print("  BOX_CENTRE x=%.1f y=%.1f image_centre x=%.1f y=%.1f" % [
			float(box_left + box_right) / 2.0, float(box_top + box_bottom) / 2.0,
			float(size.x - 1) / 2.0, float(size.y - 1) / 2.0])
	var problems: int = 0
	if size != expected:
		problems += 1
	if light == 0 or amber == 0 or grey == 0:
		problems += 1
	return problems
