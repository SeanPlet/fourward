extends SceneTree
## 00-visual-reference-map: reference probe (evidence only, not game code).
##
## Measures facts about the approved reference images that cannot be read reliably by eye:
##   - the native pixel size and aspect ratio of each of the 24 reference PNGs;
##   - whether the scene images 14 to 17 are pixel copies of regions of sheet 13;
##   - coarse dominant colours of each image (a measured palette);
##   - flat-colour samples of the pitch page design, compared with the palette suggested in 08 section 3;
##   - the name of the engine's built-in fallback font (context for the font plan).
##
## Usage (repository root):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/reference_probe.gd
##       writes reference_probe.json next to this script. A repeated run writes the same file.
##
## Privacy: the script reads only files inside the repository (res://). It records no path outside the
## repository, no user or machine name, no unique id and no environment variable. It writes no image.

const TASK_ID: String = "00-visual-reference-map"
const REF_DIR: String = "res://Fourward_Development_Pack_V5_3/references"
const OUT_PATH: String = "res://development/autonomy/evidence/00-visual-reference-map/reference_probe.json"
const SHEET_FILE: String = "approved_pitch/13_streetwear_game_flow.png"

## Sampling grid for the dominant-colour measurement.
const GRID_W: int = 96
const GRID_H: int = 54
## Rows of the sample grid in each of the three horizontal bands (GRID_H divided by three).
const BAND_ROWS: int = 18
const TOP_COLOURS: int = 6
## Offsets searched around the expected position of a crop inside the sheet.
const SEARCH_RADIUS: int = 6
const SPARSE_GRID: int = 20

const PNG_FILES: Array[String] = [
	"approved_pitch/page-01.png",
	"approved_pitch/page-02.png",
	"approved_pitch/page-03.png",
	"approved_pitch/page-04.png",
	"approved_pitch/page-05.png",
	"approved_pitch/page-06.png",
	"approved_pitch/page-07.png",
	"approved_pitch/page-08.png",
	"approved_pitch/page-09.png",
	"approved_pitch/page-10.png",
	"approved_pitch/page-11.png",
	"approved_pitch/page-12.png",
	"approved_pitch/13_streetwear_game_flow.png",
	"approved_pitch/14_paddock.png",
	"approved_pitch/15_athlete_selection.png",
	"approved_pitch/16_start_grid.png",
	"approved_pitch/17_live_race.png",
	"01_player_perspective.png",
	"02_approved_visual_style_legacy.png",
	"03_daylight_railway.png",
	"04_neon_environment_legacy.png",
	"05_athlete_style_comparison.png",
	"06_athlete_style_comparison_alt.png",
	"07_athlete_style_comparison_alt.png",
]

## Scene image and the quadrant of sheet 13 it is expected to come from (0 = left or top, 1 = right or bottom).
const CROPS: Array[Dictionary] = [
	{"file": "approved_pitch/14_paddock.png", "qx": 0, "qy": 0},
	{"file": "approved_pitch/15_athlete_selection.png", "qx": 1, "qy": 0},
	{"file": "approved_pitch/16_start_grid.png", "qx": 0, "qy": 1},
	{"file": "approved_pitch/17_live_race.png", "qx": 1, "qy": 1},
]

## Palette suggested in 08_APPROVED_ART_AND_UI.md section 3.
const SPEC_PALETTE: Array[Dictionary] = [
	{"name": "dark ink", "hex": "#111423"},
	{"name": "panel", "hex": "#1D2336"},
	{"name": "white", "hex": "#F5F7FF"},
	{"name": "secondary", "hex": "#B6C0D2"},
	{"name": "pink selection", "hex": "#F43B85"},
	{"name": "cyan", "hex": "#38BDF8"},
	{"name": "purple", "hex": "#A855F7"},
	{"name": "yellow", "hex": "#FACC15"},
	{"name": "red", "hex": "#EF4444"},
]

## Sample points as fractions of the image width and height; "r" is the half size of the sampled block
## (r = 1 samples 3x3 pixels, r = 2 samples 5x5 pixels). Positions were chosen by eye on flat areas.
const SAMPLES: Array[Dictionary] = [
	{"file": "approved_pitch/page-01.png", "label": "top accent line", "x": 0.5, "y": 0.0037, "r": 1},
	{"file": "approved_pitch/page-01.png", "label": "bottom band background", "x": 0.5, "y": 0.9768, "r": 2},
	{"file": "approved_pitch/page-01.png", "label": "underline rule below the wordmark", "x": 0.206, "y": 0.9341, "r": 1},
	{"file": "approved_pitch/page-01.png", "label": "accent dash 1 (red)", "x": 0.818, "y": 0.9194, "r": 1},
	{"file": "approved_pitch/page-01.png", "label": "accent dash 2 (purple)", "x": 0.8585, "y": 0.9194, "r": 1},
	{"file": "approved_pitch/page-01.png", "label": "accent dash 3 (yellow)", "x": 0.8997, "y": 0.9194, "r": 1},
	{"file": "approved_pitch/page-01.png", "label": "accent dash 4 (cyan)", "x": 0.9402, "y": 0.9194, "r": 1},
	{"file": "approved_pitch/page-02.png", "label": "page background", "x": 0.0206, "y": 0.488, "r": 2},
	{"file": "approved_pitch/page-02.png", "label": "top accent line", "x": 0.5, "y": 0.0037, "r": 1},
	{"file": "approved_pitch/page-02.png", "label": "FLOW panel body", "x": 0.8929, "y": 0.3968, "r": 2},
	{"file": "approved_pitch/page-02.png", "label": "FLOW panel accent bar (red)", "x": 0.658, "y": 0.3236, "r": 1},
	{"file": "approved_pitch/page-02.png", "label": "BUILD panel accent bar (purple)", "x": 0.658, "y": 0.5324, "r": 1},
	{"file": "approved_pitch/page-02.png", "label": "ROUTE panel accent bar (cyan)", "x": 0.658, "y": 0.7399, "r": 1},
	{"file": "approved_pitch/page-06.png", "label": "control key chip", "x": 0.7624, "y": 0.486, "r": 2},
	{"file": "approved_pitch/page-09.png", "label": "draft panel background", "x": 0.5, "y": 0.7473, "r": 2},
	{"file": "approved_pitch/page-09.png", "label": "card body", "x": 0.1566, "y": 0.6471, "r": 2},
	{"file": "approved_pitch/page-09.png", "label": "SELECT button of a COMMON card (cyan)", "x": 0.0824, "y": 0.6935, "r": 2},
	{"file": "approved_pitch/page-09.png", "label": "SELECT button of an EPIC card (purple)", "x": 0.5323, "y": 0.6935, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "standings row panel", "x": 0.4121, "y": 0.3199, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "BLAZE score segment (red)", "x": 0.1683, "y": 0.2564, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "VEX score segment (purple)", "x": 0.1683, "y": 0.3907, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "BOLT score segment (yellow)", "x": 0.1683, "y": 0.5263, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "ECHO score segment (cyan)", "x": 0.1683, "y": 0.6618, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "unlit score segment", "x": 0.5151, "y": 0.6618, "r": 2},
	{"file": "approved_pitch/page-10.png", "label": "THE COMEBACK panel body", "x": 0.8929, "y": 0.7204, "r": 2},
	{"file": "approved_pitch/14_paddock.png", "label": "PLAY bar (painted, not flat)", "x": 0.2093, "y": 0.3787, "r": 2},
	{"file": "approved_pitch/17_live_race.png", "label": "highlighted ECHO leaderboard row (painted, not flat)", "x": 0.1555, "y": 0.2489, "r": 2},
]

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var ok: bool = _run()
	quit(0 if ok else 1)
	return true


func _run() -> bool:
	var images: Dictionary = {}
	var png_records: Array[Dictionary] = []
	var loaded_count: int = 0
	for rel: String in PNG_FILES:
		var record: Dictionary = _probe_png(rel, images)
		png_records.append(record)
		if bool(record.get("loaded", false)):
			loaded_count += 1

	var crop_records: Array[Dictionary] = []
	var identical_count: int = 0
	for crop: Dictionary in CROPS:
		var crop_file: String = str(crop["file"])
		var crop_record: Dictionary = {"file": crop_file, "sheet": SHEET_FILE}
		if images.has(crop_file) and images.has(SHEET_FILE):
			var crop_image: Image = images[crop_file]
			var sheet_image: Image = images[SHEET_FILE]
			crop_record.merge(_check_crop(crop_image, sheet_image, int(crop["qx"]), int(crop["qy"])))
			if bool(crop_record.get("identical", false)):
				identical_count += 1
		else:
			crop_record["error"] = "image not loaded"
		crop_records.append(crop_record)

	var sample_records: Array[Dictionary] = []
	for sample: Dictionary in SAMPLES:
		sample_records.append(_sample(sample, images))

	var data: Dictionary = {
		"task": TASK_ID,
		"engine_version": str(Engine.get_version_info().get("string", "")),
		"method": {
			"sizes": "width and height are read from the IHDR chunk of each file and checked against the decoded image",
			"dominant_colours": "%d x %d sample grid; colours quantised to 8 levels per channel; the %d most frequent bins with the mean colour of their samples" % [GRID_W, GRID_H, TOP_COLOURS],
			"band_mean_hex": "mean colour of the top, middle and bottom third of the same sample grid",
			"crops": "search of +/- %d pixels around the expected quadrant origin; the best offset is compared byte by byte in RGB8" % SEARCH_RADIUS,
			"samples": "mean, minimum and maximum of a (2r+1) x (2r+1) pixel block; flat means minimum equals maximum",
		},
		"png_count_expected": PNG_FILES.size(),
		"png_count_loaded": loaded_count,
		"pngs": png_records,
		"crops_of_sheet_13": crop_records,
		"spec_palette_08_section_3": SPEC_PALETTE,
		"samples": sample_records,
		"engine_fallback_font": _fallback_font(),
	}
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		printerr("REFERENCE_PROBE_FAILED cannot open %s for writing (error %d)" % [OUT_PATH, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "  ") + "\n")
	file.close()

	# Compact summary on the console; the JSON file holds the full record.
	for record: Dictionary in png_records:
		var tops: Array[String] = []
		var dominant: Array = record.get("dominant_colours", [])
		for entry: Dictionary in dominant:
			tops.append("%s:%s" % [str(entry["hex"]), str(entry["share_percent"])])
		print("PNG %s %sx%s aspect=%s bands=%s top=%s" % [str(record["file"]), str(record.get("width", "?")),
				str(record.get("height", "?")), str(record.get("aspect_ratio", "?")),
				",".join(PackedStringArray(record.get("band_mean_hex", []))), ",".join(PackedStringArray(tops))])
	for record: Dictionary in crop_records:
		print("CROP %s origin=%s identical=%s differing_percent=%s max_delta=%s mean_delta=%s" % [str(record["file"]),
				str(record.get("best_origin_in_sheet", "?")), str(record.get("identical", "?")),
				str(record.get("differing_percent", "?")), str(record.get("max_channel_delta", "?")),
				str(record.get("mean_channel_delta", "?"))])
	for record: Dictionary in sample_records:
		var nearest: Dictionary = record.get("nearest_spec_colour", {})
		print("SAMPLE %s | %s | mean=%s flat=%s nearest=%s %s delta=%s" % [str(record["file"]), str(record["label"]),
				str(record.get("mean_hex", "?")), str(record.get("flat", "?")), str(nearest.get("name", "?")),
				str(nearest.get("hex", "?")), str(nearest.get("max_channel_delta", "?"))])
	print("FONT %s" % JSON.stringify(data["engine_fallback_font"]))

	var ok: bool = loaded_count == PNG_FILES.size()
	print("%s file=%s pngs_loaded=%d/%d crops_identical=%d/%d samples=%d"
			% ["REFERENCE_PROBE_OK" if ok else "REFERENCE_PROBE_FAILED", OUT_PATH, loaded_count, PNG_FILES.size(),
			identical_count, CROPS.size(), sample_records.size()])
	return ok


func _probe_png(rel: String, images: Dictionary) -> Dictionary:
	var record: Dictionary = {"file": rel, "loaded": false}
	var file: FileAccess = FileAccess.open(REF_DIR + "/" + rel, FileAccess.READ)
	if file == null:
		record["error"] = "open failed (error %d)" % FileAccess.get_open_error()
		return record
	var length: int = file.get_length()
	var bytes: PackedByteArray = file.get_buffer(length)
	file.close()
	record["bytes"] = length
	if bytes.size() < 26 or bytes[0] != 0x89 or bytes[1] != 0x50 or bytes[2] != 0x4E or bytes[3] != 0x47:
		record["error"] = "no PNG signature"
		return record
	var width: int = _be32(bytes, 16)
	var height: int = _be32(bytes, 20)
	record["width"] = width
	record["height"] = height
	record["bit_depth"] = bytes[24]
	record["colour_type"] = bytes[25]
	if height > 0:
		var aspect: float = float(width) / float(height)
		record["aspect_ratio"] = snappedf(aspect, 0.0001)
		record["aspect_minus_16_9"] = snappedf(aspect - 16.0 / 9.0, 0.0001)
	var image: Image = Image.new()
	var err: Error = image.load_png_from_buffer(bytes)
	if err != OK:
		record["error"] = "decode failed (error %d)" % err
		return record
	image.convert(Image.FORMAT_RGB8)
	record["decoded_matches_ihdr"] = image.get_width() == width and image.get_height() == height
	record["dominant_colours"] = _dominant(image)
	record["band_mean_hex"] = _bands(image)
	record["loaded"] = true
	images[rel] = image
	return record


func _be32(bytes: PackedByteArray, offset: int) -> int:
	return (bytes[offset] << 24) | (bytes[offset + 1] << 16) | (bytes[offset + 2] << 8) | bytes[offset + 3]


func _hex(r: int, g: int, b: int) -> String:
	return "#%02X%02X%02X" % [clampi(r, 0, 255), clampi(g, 0, 255), clampi(b, 0, 255)]


func _mean(total: int, count: int) -> int:
	if count <= 0:
		return 0
	return int(roundf(float(total) / float(count)))


func _grid_x(gx: int, width: int) -> int:
	return mini(width - 1, int((float(gx) + 0.5) * float(width) / float(GRID_W)))


func _grid_y(gy: int, height: int) -> int:
	return mini(height - 1, int((float(gy) + 0.5) * float(height) / float(GRID_H)))


func _dominant(image: Image) -> Array[Dictionary]:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var counts: PackedInt32Array = PackedInt32Array()
	var sum_r: PackedInt32Array = PackedInt32Array()
	var sum_g: PackedInt32Array = PackedInt32Array()
	var sum_b: PackedInt32Array = PackedInt32Array()
	counts.resize(512)
	sum_r.resize(512)
	sum_g.resize(512)
	sum_b.resize(512)
	counts.fill(0)
	sum_r.fill(0)
	sum_g.fill(0)
	sum_b.fill(0)
	var total: int = 0
	for gy: int in range(GRID_H):
		var py: int = _grid_y(gy, height)
		for gx: int in range(GRID_W):
			var colour: Color = image.get_pixel(_grid_x(gx, width), py)
			var bin: int = ((colour.r8 >> 5) << 6) | ((colour.g8 >> 5) << 3) | (colour.b8 >> 5)
			counts[bin] += 1
			sum_r[bin] += colour.r8
			sum_g[bin] += colour.g8
			sum_b[bin] += colour.b8
			total += 1
	var order: Array[int] = []
	for bin: int in range(512):
		if counts[bin] > 0:
			order.append(bin)
	order.sort_custom(func(a: int, b: int) -> bool:
		return counts[a] > counts[b] or (counts[a] == counts[b] and a < b))
	var result: Array[Dictionary] = []
	for i: int in range(mini(TOP_COLOURS, order.size())):
		var bin: int = order[i]
		var count: int = counts[bin]
		result.append({
			"hex": _hex(_mean(sum_r[bin], count), _mean(sum_g[bin], count), _mean(sum_b[bin], count)),
			"share_percent": snappedf(100.0 * float(count) / float(total), 0.1),
		})
	return result


func _bands(image: Image) -> Array[String]:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var result: Array[String] = []
	for band: int in range(3):
		var r: int = 0
		var g: int = 0
		var b: int = 0
		var count: int = 0
		for gy: int in range(band * BAND_ROWS, (band + 1) * BAND_ROWS):
			var py: int = _grid_y(gy, height)
			for gx: int in range(GRID_W):
				var colour: Color = image.get_pixel(_grid_x(gx, width), py)
				r += colour.r8
				g += colour.g8
				b += colour.b8
				count += 1
		result.append(_hex(_mean(r, count), _mean(g, count), _mean(b, count)))
	return result


func _sparse_difference(crop: Image, sheet: Image, ox: int, oy: int) -> int:
	var width: int = crop.get_width()
	var height: int = crop.get_height()
	var total: int = 0
	for sy: int in range(SPARSE_GRID):
		var y: int = mini(height - 1, int((float(sy) + 0.5) * float(height) / float(SPARSE_GRID)))
		for sx: int in range(SPARSE_GRID):
			var x: int = mini(width - 1, int((float(sx) + 0.5) * float(width) / float(SPARSE_GRID)))
			var a: Color = crop.get_pixel(x, y)
			var b: Color = sheet.get_pixel(ox + x, oy + y)
			total += absi(a.r8 - b.r8) + absi(a.g8 - b.g8) + absi(a.b8 - b.b8)
	return total


func _check_crop(crop: Image, sheet: Image, qx: int, qy: int) -> Dictionary:
	var wc: int = crop.get_width()
	var hc: int = crop.get_height()
	var ws: int = sheet.get_width()
	var hs: int = sheet.get_height()
	var result: Dictionary = {"crop_size": [wc, hc], "sheet_size": [ws, hs]}
	if wc > ws or hc > hs:
		result["error"] = "crop larger than sheet"
		return result
	var ox0: int = 0 if qx == 0 else ws - wc
	var oy0: int = 0 if qy == 0 else hs - hc
	var best_score: int = -1
	var best_x: int = ox0
	var best_y: int = oy0
	for oy: int in range(maxi(0, oy0 - SEARCH_RADIUS), mini(hs - hc, oy0 + SEARCH_RADIUS) + 1):
		for ox: int in range(maxi(0, ox0 - SEARCH_RADIUS), mini(ws - wc, ox0 + SEARCH_RADIUS) + 1):
			var score: int = _sparse_difference(crop, sheet, ox, oy)
			if best_score < 0 or score < best_score:
				best_score = score
				best_x = ox
				best_y = oy
	result["expected_origin_in_sheet"] = [ox0, oy0]
	result["best_origin_in_sheet"] = [best_x, best_y]
	var region: Image = sheet.get_region(Rect2i(best_x, best_y, wc, hc))
	var a: PackedByteArray = crop.get_data()
	var b: PackedByteArray = region.get_data()
	var identical: bool = a == b
	result["identical"] = identical
	var differing: int = 0
	var max_delta: int = 0
	var sum_delta: int = 0
	var pixels: int = wc * hc
	if not identical:
		var limit: int = mini(a.size(), b.size())
		var i: int = 0
		while i + 2 < limit:
			var d0: int = absi(a[i] - b[i])
			var d1: int = absi(a[i + 1] - b[i + 1])
			var d2: int = absi(a[i + 2] - b[i + 2])
			var d: int = maxi(d0, maxi(d1, d2))
			if d > 0:
				differing += 1
			if d > max_delta:
				max_delta = d
			sum_delta += d0 + d1 + d2
			i += 3
	result["differing_pixels"] = differing
	result["differing_percent"] = snappedf(100.0 * float(differing) / float(maxi(1, pixels)), 0.01)
	result["max_channel_delta"] = max_delta
	result["mean_channel_delta"] = snappedf(float(sum_delta) / float(maxi(1, pixels * 3)), 0.001)
	return result


func _sample(sample: Dictionary, images: Dictionary) -> Dictionary:
	var rel: String = str(sample["file"])
	var record: Dictionary = {"file": rel, "label": str(sample["label"]), "x": float(sample["x"]), "y": float(sample["y"])}
	if not images.has(rel):
		record["error"] = "image not loaded"
		return record
	var image: Image = images[rel]
	var width: int = image.get_width()
	var height: int = image.get_height()
	var radius: int = int(sample["r"])
	var cx: int = clampi(int(float(sample["x"]) * float(width)), radius, width - 1 - radius)
	var cy: int = clampi(int(float(sample["y"]) * float(height)), radius, height - 1 - radius)
	var lo: Array[int] = [255, 255, 255]
	var hi: Array[int] = [0, 0, 0]
	var total: Array[int] = [0, 0, 0]
	var count: int = 0
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			var colour: Color = image.get_pixel(cx + dx, cy + dy)
			var channels: Array[int] = [colour.r8, colour.g8, colour.b8]
			for c: int in range(3):
				lo[c] = mini(lo[c], channels[c])
				hi[c] = maxi(hi[c], channels[c])
				total[c] += channels[c]
			count += 1
	var mean: Array[int] = [_mean(total[0], count), _mean(total[1], count), _mean(total[2], count)]
	record["pixel"] = [cx, cy]
	record["block"] = 2 * radius + 1
	record["mean_hex"] = _hex(mean[0], mean[1], mean[2])
	record["min_hex"] = _hex(lo[0], lo[1], lo[2])
	record["max_hex"] = _hex(hi[0], hi[1], hi[2])
	record["flat"] = lo[0] == hi[0] and lo[1] == hi[1] and lo[2] == hi[2]
	var nearest_name: String = ""
	var nearest_hex: String = ""
	var nearest_delta: int = 256
	for entry: Dictionary in SPEC_PALETTE:
		var spec: Color = Color.html(str(entry["hex"]))
		var delta: int = maxi(absi(spec.r8 - mean[0]), maxi(absi(spec.g8 - mean[1]), absi(spec.b8 - mean[2])))
		if delta < nearest_delta:
			nearest_delta = delta
			nearest_name = str(entry["name"])
			nearest_hex = str(entry["hex"])
	record["nearest_spec_colour"] = {"name": nearest_name, "hex": nearest_hex, "max_channel_delta": nearest_delta}
	return record


func _fallback_font() -> Dictionary:
	var font: Font = ThemeDB.fallback_font
	var info: Dictionary = {"available": font != null}
	if font != null:
		info["class"] = font.get_class()
		info["font_name"] = font.get_font_name()
		info["font_style_name"] = font.get_font_style_name()
	return info
