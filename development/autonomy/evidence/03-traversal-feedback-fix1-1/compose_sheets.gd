extends SceneTree
## The six comparison sheets of task 03-traversal-feedback, recomposed after the rail-transfer
## captures were retaken by task 03-traversal-feedback-fix1-1 (ISSUE-1 of REV-03-traversal-feedback;
## evidence fixture, not a test). A copy of
## `development/autonomy/evidence/03-traversal-feedback/compose_sheets.gd` (same layout, panels,
## crops, references and known differences), changed only where the retake changes what a panel
## shows: the text of the `rail_transfer` shot (GRIND +10 FLOW and RAIL TRANSFER +20 FLOW, no longer
## RAIL TRANSFER over GRIND +30 FLOW), the note of the retake in the title and on its panels. It
## reads the captures of `03-traversal-feedback/captures/` and writes the same six files of
## `03-traversal-feedback/comparisons/`. For each size, the traversal captures beside pitch page 7
## (RAIL GRIND panel) and beside `17_live_race.png`, each at its own aspect ratio, scaled uniformly
## and never stretched, every panel 960 pixels wide (docs/VISUAL_REFERENCE_MAP.md 4.5). Each panel
## is labelled by this tooling (REFERENCE ... / IN-ENGINE ...). Rendered run needed (labels are text).
## Run: tools/dev/capture res://development/autonomy/evidence/03-traversal-feedback-fix1-1/compose_sheets.gd
##      --resolution 1920x1080
## Prints one `SHEET_SAVED` line per sheet and `SHEETS_DONE`.

## The folder of the captures and the sheets of task 03-traversal-feedback.
const EV: String = "res://development/autonomy/evidence/03-traversal-feedback"
const PITCH: String = "res://Fourward_Development_Pack_V5_3/references/approved_pitch/"
const TECHNICAL_PATH: String = "res://resources/maps/phase03_scripts/route_technical.tres"
const TASK_ID: String = "03-traversal-feedback"
const RETAKE_TASK_ID: String = "03-traversal-feedback-fix1-1"
## HEAD when the captures were taken; the files that draw them were changed and not committed.
const COMMIT: String = "6eeceea+uncommitted"
const SIZES: PackedStringArray = ["1920x1080", "1280x720", "2560x1080"]
const PANEL_W: int = 960
const HEADER_PX: int = 80
const LABEL_PX: int = 58
const LABEL_FONT: int = 17
const FOOTER_TOP_PX: int = 10
const FOOTER_LINE_PX: int = 27
const SETTLE_FRAMES: int = 6
const BACKGROUND_COLOR: Color = Color(0.08, 0.08, 0.1)
const TITLE_COLOR: Color = Color(1.0, 0.86, 0.2)
const TEXT_COLOR: Color = Color(0.95, 0.95, 0.95)
const OUTLINE_COLOR: Color = Color(0.05, 0.05, 0.05)
const RAIL_GRIND_CARD: Rect2i = Rect2i(604, 322, 548, 154)
const HUD_CORNER_X_END: float = 0.54
const HUD_CORNER_Y: Vector2 = Vector2(0.675, 0.985)
const CROP_ROW_PX: int = 274

## What each capture shows: the `TRAVERSAL_SHOT` lines of `capture_traversal.gd` and, for
## `rail_transfer`, of `capture_rail_transfer.gd` (the same at the three sizes).
const SHOT_TEXT: Dictionary[String, String] = {
	"grind": "route_technical tick 1430: GRINDING on rail 4801 (route 1), lean -8.6 deg,"
			+ " grind sparks and boost streaks",
	"grind_callout": "route_technical tick 1633: GRIND +10 FLOW, 6 ticks after its grant",
	"rail_transfer": "route_technical tick 1922: GRIND +10 FLOW, RAIL TRANSFER +20 FLOW, rail 5802"
			+ " (retake)",
	"route_transition": "route_technical tick 1137: ROUTE TRANSITION +40 FLOW, now on route 1",
	"draft": "draft pair tick 120: local racer 5 m behind VEX (not drawn), DRAFT plate, FLOW 4",
}
## The shots retaken by task 03-traversal-feedback-fix1-1.
const RETAKEN: PackedStringArray = ["rail_transfer"]
const SHEETS: Array[Dictionary] = [
	{
		"slug": "page-07",
		"file": "page-07.png",
		"title": "beside pitch page 7, RAIL GRIND panel",
		"part": "whole page 1200x675; compared: the RAIL GRIND panel and the FLOW panel",
		"shots": ["grind", "grind_callout", "rail_transfer"],
		"crop": true,
		"differences": [
			"Compared: the RAIL GRIND card (right card of the second row, about x 604 to 1151, y 322"
					+ " to 475 of the page) and the FLOW panel (about x 40 to 1160, y 500 to 604).",
			"Athlete: the placeholder racer (Phase 01 rig) stands in for the purple style-C athlete;"
					+ " action poses are Phase 07. The rail lean (at most 16 deg) rolls the model with"
					+ " the existing clips, no new animation asset.",
			"Rail and sparks: a white greybox rail, not the glowing orange rail of the art (rail art and"
					+ " light: Phase 08); temporary small pink star sparks, at most 16 (4 with reduced"
					+ " effects); final grind effects: Phase 09.",
			"Skill names: page headings in the art; in-engine HUD callouts in the reserved region above"
					+ " the FLOW panel, each with its own mark and label, outside the centre corridor.",
			"Final HUD art: Phase 09; the display font stands in for the licensed font (KI-008)."
					+ " Callout marks: GRIND and RAIL TRANSFER purple as the RAIL GRIND heading.",
			"City, neon and sky of the art: Phase 08 (greybox here).",
		],
	},
	{
		"slug": "17-live-race",
		"file": "17_live_race.png",
		"title": "beside 17_live_race.png",
		"part": "the whole picture, 835x470 (within one pixel of 16:9)",
		"shots": ["route_transition", "rail_transfer", "draft"],
		"crop": false,
		"differences": [
			"Rivals are not drawn in the world yet (Phase 07 athletes): in the draft shot the rival VEX,"
					+ " 5 m ahead in the same lane, shows only in the standings. Portraits: Phase 07.",
			"Additions to the HUD of the art (01, 08): the callout region above the FLOW panel and the"
					+ " small DRAFT plate beside it, both at the bottom left outside the centre corridor.",
			"Real state instead of example values (VISUAL_REFERENCE_MAP 5): RACE n, not LAP 1/3; real"
					+ " time and km/h; the bar at the top right is the real mapped route progress"
					+ " (08 section 5), the branch-aware graphic is Phase 09.",
			"Scenery, crowd, trains, banners, light and the warm purple-grey asphalt of Metro Madness:"
					+ " Phase 08 (greybox here). Display font: KI-008.",
		],
	},
]

var _seeds: Dictionary[String, int] = {}
var _pending: Array[Dictionary] = []
var _frames: int = 0
var _saved: int = 0
var _failed: int = 0
## Each label with the right edge of the panel or sheet it must stay inside (a check of this
## fixture: the builder's first run had labels running past the right edge).
var _fits: Array[Array] = []


func _initialize() -> void:
	var recording: RaceInputScript = load(TECHNICAL_PATH) as RaceInputScript
	var technical_seed: int = recording.race_seed if recording != null else -1
	for shot: String in SHOT_TEXT:
		_seeds[shot] = RaceScreen.LOCAL_RACE_SEED if shot == "draft" else technical_seed
	for size: String in SIZES:
		for sheet: Dictionary in SHEETS:
			var built: Dictionary = _build(sheet, size)
			if built.is_empty():
				_failed += 1
			else:
				_pending.append(built)


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < SETTLE_FRAMES:
		return false
	var overflows: int = 0
	for fit: Array in _fits:
		var label: Label = fit[0]
		var width: float = label.get_minimum_size().x
		if label.position.x + width > float(fit[1]):
			overflows += 1
			print("SHEET_TEXT_OVERFLOW x=%.0f width=%.1f right=%d text=%s" % [label.position.x,
					width, fit[1], label.text.get_slice("\n", 0)])
	print("SHEET_TEXT_CHECKED labels=%d overflows=%d" % [_fits.size(), overflows])
	for built: Dictionary in _pending:
		var viewport: SubViewport = built["viewport"]
		var image: Image = viewport.get_texture().get_image()
		var path: String = built["path"]
		var error: Error = image.save_png(path)
		if error == OK:
			_saved += 1
		else:
			_failed += 1
		print("SHEET_SAVED file=%s size=%dx%d error=%d" % [path, image.get_width(),
				image.get_height(), error])
	print("SHEETS_DONE saved=%d failed=%d" % [_saved, _failed])
	return true


## Builds the layout of one sheet in a viewport of its own. Empty if a picture is missing.
func _build(sheet: Dictionary, size: String) -> Dictionary:
	var reference: Image = _load(PITCH + str(sheet["file"]))
	if reference == null:
		print("SHEET_MISSING reference=%s" % sheet["file"])
		return {}
	var shots: PackedStringArray = PackedStringArray(sheet["shots"])
	var pictures: Array[Image] = []
	for shot: String in shots:
		var picture: Image = _load("%s/captures/traversal_%s/%s.png" % [EV, size, shot])
		if picture == null:
			print("SHEET_MISSING shot=%s size=%s" % [shot, size])
			return {}
		pictures.append(picture)
	var shot_h: int = _fitted_height(pictures[0])
	var reference_h: int = _fitted_height(reference)
	var row1_h: int = maxi(reference_h, shot_h)
	var crop: bool = sheet["crop"]
	var differences: PackedStringArray = PackedStringArray(sheet["differences"])
	if size == "2560x1080":
		differences.append("2560x1080 is the ultrawide layout check (VISUAL_REFERENCE_MAP 4.1): no"
				+ " ultrawide reference exists; the reference stays 16:9 and the capture 21:9.")
	var footer_h: int = FOOTER_TOP_PX + (differences.size() + 1) * FOOTER_LINE_PX
	var height: int = (HEADER_PX + 2 * LABEL_PX + row1_h + shot_h
			+ (LABEL_PX + CROP_ROW_PX if crop else 0) + footer_h)
	var layout: Control = Control.new()
	layout.size = Vector2(2 * PANEL_W, height)
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND_COLOR
	background.size = layout.size
	layout.add_child(background)
	layout.add_child(_text(("TRAVERSAL FEEDBACK COMPARISON (task %s) %s | captures at %s;"
			+ " rail_transfer retaken by %s\nPROTOTYPE: temporary greybox and placeholder racer,"
			+ " valid for mechanics gates only (13 section 3). Every panel scaled uniformly, never"
			+ " stretched.") % [TASK_ID, sheet["title"], size, RETAKE_TASK_ID], 21,
			Vector2(12.0, 6.0), TITLE_COLOR))
	# Row 1: the reference and the first capture.
	var y: int = HEADER_PX
	layout.add_child(_text("REFERENCE (concept art, not in-engine): %s\n%s" % [sheet["file"],
			sheet["part"]], LABEL_FONT, Vector2(10.0, y + 2.0), TEXT_COLOR))
	layout.add_child(_text(_engine_label(shots[0], size), LABEL_FONT, Vector2(PANEL_W + 10.0,
			y + 2.0), TEXT_COLOR))
	y += LABEL_PX
	layout.add_child(_picture(_fit(reference), Vector2(0.0, y)))
	layout.add_child(_picture(_fit(pictures[0]), Vector2(PANEL_W, y)))
	y += row1_h
	# Row 2: the other two captures.
	for index: int in [1, 2]:
		var x: float = float(PANEL_W * (index - 1))
		layout.add_child(_text(_engine_label(shots[index], size), LABEL_FONT, Vector2(x + 10.0,
				y + 2.0), TEXT_COLOR))
		layout.add_child(_picture(_fit(pictures[index]), Vector2(x, y + LABEL_PX)))
	y += LABEL_PX + shot_h
	if crop:
		y = _add_crop_row(layout, reference, pictures[2], size, y)
	var lines: PackedStringArray = ["Known differences, each with the phase that owns it:"]
	for difference: String in differences:
		lines.append("- " + difference)
	layout.add_child(_text("\n".join(lines), 17, Vector2(12.0, y + FOOTER_TOP_PX), TEXT_COLOR))
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(2 * PANEL_W, height)
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(layout)
	var path: String = "%s/comparisons/cmp_traversal_%s_%s.png" % [EV, sheet["slug"], size]
	return {"viewport": viewport, "path": path}


## Row 3 of the page-7 sheet: the RAIL GRIND card enlarged to the panel width, beside the
## bottom-left corner of the rail-transfer capture (callouts and FLOW panel) at the same height.
func _add_crop_row(layout: Control, reference: Image, transfer: Image, size: String,
		y: int) -> int:
	var card: Image = reference.get_region(RAIL_GRIND_CARD)
	var card_scale: float = float(PANEL_W) / float(card.get_width())
	var card_h: int = mini(CROP_ROW_PX, roundi(card.get_height() * card_scale))
	card.resize(PANEL_W, card_h, Image.INTERPOLATE_LANCZOS)
	var h: float = float(transfer.get_height())
	var corner_rect: Rect2i = Rect2i(0, roundi(h * HUD_CORNER_Y.x), roundi(h * HUD_CORNER_X_END),
			roundi(h * (HUD_CORNER_Y.y - HUD_CORNER_Y.x)))
	var corner: Image = transfer.get_region(corner_rect)
	var corner_w: int = roundi(corner.get_width() * float(CROP_ROW_PX) / corner.get_height())
	corner.resize(corner_w, CROP_ROW_PX, Image.INTERPOLATE_LANCZOS)
	layout.add_child(_text(("REFERENCE (concept art, not in-engine): page-07.png, the RAIL GRIND"
			+ " card\nx %d to %d, y %d to %d of the page, enlarged x%.2f") % [RAIL_GRIND_CARD.position.x,
			RAIL_GRIND_CARD.end.x - 1, RAIL_GRIND_CARD.position.y, RAIL_GRIND_CARD.end.y - 1,
			card_scale], LABEL_FONT, Vector2(10.0, y + 2.0), TEXT_COLOR))
	layout.add_child(_text(("IN-ENGINE: %s traversal-rail_transfer %s %s\nbottom-left corner, x 0"
			+ " to %d, y %d to %d: callouts and FLOW panel, x%.2f (retake)") % [TASK_ID, COMMIT,
			size, corner_rect.end.x - 1, corner_rect.position.y, corner_rect.end.y - 1,
			float(CROP_ROW_PX) / float(corner_rect.size.y)], LABEL_FONT, Vector2(PANEL_W + 10.0,
			y + 2.0), TEXT_COLOR))
	layout.add_child(_picture(card, Vector2(0.0, y + LABEL_PX)))
	layout.add_child(_picture(corner, Vector2(PANEL_W, y + LABEL_PX)))
	return y + LABEL_PX + CROP_ROW_PX


func _engine_label(shot: String, size: String) -> String:
	return "IN-ENGINE: %s traversal-%s %s %s seed %d\n%s" % [TASK_ID, shot, COMMIT, size,
			_seeds.get(shot, -1), SHOT_TEXT.get(shot, "")]


## The height of a picture scaled uniformly to the panel width.
func _fitted_height(image: Image) -> int:
	return roundi(float(image.get_height()) * float(PANEL_W) / float(image.get_width()))


func _fit(image: Image) -> Image:
	var scaled: Image = image.duplicate() as Image
	scaled.convert(Image.FORMAT_RGB8)
	scaled.resize(PANEL_W, _fitted_height(image), Image.INTERPOLATE_LANCZOS)
	return scaled


func _load(path: String) -> Image:
	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	if image == null or image.is_empty():
		return null
	image.convert(Image.FORMAT_RGB8)
	return image


func _picture(image: Image, at: Vector2) -> TextureRect:
	var picture: TextureRect = TextureRect.new()
	picture.texture = ImageTexture.create_from_image(image)
	picture.position = at
	picture.size = Vector2(image.get_size())
	return picture


## A label; it must end before the right edge of its panel (a panel label left of `PANEL_W`) or of
## the sheet (the title, the footer and the labels of the right panels).
func _text(text: String, font_size: int, at: Vector2, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override(&"outline_size", 5)
	var sheet_wide: bool = is_equal_approx(at.x, 12.0)
	_fits.append([label, 2 * PANEL_W if sheet_wide or at.x >= float(PANEL_W) else PANEL_W])
	return label
