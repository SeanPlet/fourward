extends Node
## The composition sheet of task 01-stress-corridor (docs/BENCHMARKING.md section 16.8): the
## approved scene `17_live_race.png` beside the capture of every layer of the stress corridor,
## and below them the layers that make the near, the middle and the far scenery, each alone.
## It compares one thing only: whether near, middle and far scenery are separated as in the
## reference. The in-engine panels are PROTOTYPE captures with temporary assets.
##
## Rendered run (the labels are drawn by the engine, docs/VISUAL_REFERENCE_MAP.md section 4.5):
## `tools/dev/capture res://scenes/capture/stress_corridor_sheet.tscn -- --size=1920x1080
## --commit=<text>`; the captures of that size must exist in `--captures` (default: the
## captures folder of the task). Prints one `STRESS_SHEET` line; exit status 0 when saved.

const TASK_ID: String = "01-stress-corridor"
const SUBJECT: String = "stress-corridor"
const EVIDENCE: String = "res://development/autonomy/evidence/01-stress-corridor"
const REFERENCE_FILE: String = "17_live_race.png"
const REFERENCE_PATH: String = ("res://Fourward_Development_Pack_V5_3/references/approved_pitch/"
		+ REFERENCE_FILE)
const REFERENCE_SLUG: String = "17-live-race"
const COMPOSITION_SEED: int = 20261222
const RACE_SEED: int = 20261225
const PANEL_SIZE: Vector2i = Vector2i(960, 540)
const HEADER_PX: int = 70
const LABEL_PX: int = 54
const FOOTER_PX: int = 96
const SETTLE_FRAMES: int = 3
const BACKGROUND_COLOR: Color = Color(0.08, 0.08, 0.1)
const TEXT_COLOR: Color = Color(1.0, 0.86, 0.2)
const PLAIN_TEXT_COLOR: Color = Color(0.95, 0.95, 0.95)
const OUTLINE_COLOR: Color = Color(0.03, 0.03, 0.03)
## The panels, row by row: a capture id and state (or the reference) and what it shows.
const PANELS: Array[Dictionary] = [
	{"id": "reference", "text": "by eye: NEAR track, athletes, barricade, train | MIDDLE"
			+ " bridge with banner, trees, stands, ramp | FAR towers in haze"},
	{"id": "s01", "state": "all-layers", "text": "all layers: NEAR tier A (track, train,"
			+ " racers, fx), MIDDLE tier B, FAR tier C; HUD shell on"},
	{"id": "s03", "state": "layer-track", "text": "NEAR, tier A: layer track alone (surface,"
			+ " lanes, railings, hazards, gantries, token)"},
	{"id": "s04", "state": "layer-facades", "text": "MIDDLE, tier B: layer facades alone"
			+ " (fronts, overhead structures, banners, trees, sidewalks)"},
	{"id": "s05", "state": "layer-crowd", "text": "MIDDLE and FAR: layer crowd alone (tier B"
			+ " stands with figures, tier C crowd cards)"},
	{"id": "s06", "state": "layer-skyline", "text": "FAR, tier C: layer skyline alone (two"
			+ " depth layers of towers in haze, far plane, sky)"},
]

var _exit_code: int = 1


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var options: Dictionary = _options(OS.get_cmdline_user_args())
	var size_text: String = options.get("size", "1920x1080")
	var captures: String = options.get("captures", EVIDENCE.path_join("captures"))
	var out_dir: String = options.get("out-dir", EVIDENCE.path_join("comparisons"))
	var commit: String = options.get("commit", "unknown")
	var out_path: String = out_dir.path_join("cmp_s01_%s_%s.png" % [REFERENCE_SLUG, size_text])
	var problem: String = ""
	var images: Array[Image] = []
	for panel: Dictionary in PANELS:
		var path: String = REFERENCE_PATH if panel["id"] == "reference" else captures.path_join(
				"%s_%s_%s_%s.png" % [panel["id"], SUBJECT, panel["state"], size_text])
		var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
		if image == null or image.is_empty():
			problem = "cannot read %s" % path
			break
		images.append(_fit_panel(image))
	if problem == "":
		var image: Image = await _render(images, size_text, commit)
		problem = _save(image, out_path)
	if problem == "":
		_exit_code = 0
	print("STRESS_SHEET size=%s panels=%d file=%s saved=%s%s" % [size_text, PANELS.size(),
			out_path, "true" if problem == "" else "false",
			"" if problem == "" else " problem=\"%s\"" % problem])
	get_tree().quit(_exit_code)


func _options(args: PackedStringArray) -> Dictionary:
	var options: Dictionary = {}
	for arg: String in args:
		if arg.begins_with("--") and arg.contains("="):
			options[arg.substr(2, arg.find("=") - 2)] = arg.substr(arg.find("=") + 1)
	return options


func _render(images: Array[Image], size_text: String, commit: String) -> Image:
	var rows: int = ceili(float(PANELS.size()) / 2.0)
	var sheet: Vector2i = Vector2i(2 * PANEL_SIZE.x,
			HEADER_PX + rows * (LABEL_PX + PANEL_SIZE.y) + FOOTER_PX)
	var layout: Control = Control.new()
	layout.size = Vector2(sheet)
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND_COLOR
	background.size = Vector2(sheet)
	layout.add_child(background)
	layout.add_child(_text(("COMPOSITION SHEET: the separation of near, middle and far scenery"
			+ " only. Nothing else is compared.\nIn-engine panels: PROTOTYPE, TEMPORARY ASSETS"
			+ " (performance prototype of task %s, placeholder racers, not production art)")
			% TASK_ID, 22, Vector2(12.0, 6.0), TEXT_COLOR))
	for index: int in PANELS.size():
		var panel: Dictionary = PANELS[index]
		@warning_ignore("integer_division")
		var row: int = index / 2
		var at: Vector2 = Vector2(float((index % 2) * PANEL_SIZE.x),
				float(HEADER_PX + row * (LABEL_PX + PANEL_SIZE.y)))
		var title: String = "REFERENCE (concept art, not in-engine): %s" % REFERENCE_FILE
		if panel["id"] != "reference":
			title = "IN-ENGINE: %s %s %s %s seed %d" % [TASK_ID, panel["id"], commit,
					size_text, COMPOSITION_SEED]
		layout.add_child(_text("%s\n%s" % [title, panel["text"]], 17,
				at + Vector2(10.0, 4.0), PLAIN_TEXT_COLOR))
		var picture: TextureRect = TextureRect.new()
		picture.texture = ImageTexture.create_from_image(images[index])
		picture.position = at + Vector2(0.0, float(LABEL_PX))
		picture.size = Vector2(PANEL_SIZE)
		layout.add_child(picture)
	layout.add_child(_text(("Compared: a clear near band (track, hazards, racers), a middle band"
			+ " (facades, trees, banners, overhead structures, stands) and a far band (towers that"
			+ " fade into haze).\nNot compared: art, colours, materials, characters, HUD, framing."
			+ " Captures %s at scenario 6.0 s = tick 360, race seed %d, composition seed %d,"
			+ "\nquality high, Forward+ on D3D12, scaled to 960x540; the reference scaled"
			+ " uniformly to 540 pixels high (centred, a missing column padded).")
			% [size_text, RACE_SEED, COMPOSITION_SEED], 18,
			Vector2(12.0, float(sheet.y - FOOTER_PX) + 6.0), TEXT_COLOR))
	var viewport: SubViewport = SubViewport.new()
	viewport.size = sheet
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(layout)
	for frame: int in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	viewport.queue_free()
	return image


func _text(text: String, font_size: int, at: Vector2, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", OUTLINE_COLOR)
	label.add_theme_constant_override(&"outline_size", 5)
	return label


## An image scaled uniformly to the height of a panel, centred; a missing pixel column is padded
## and an extra one cropped (docs/VISUAL_REFERENCE_MAP.md section 4.5). Never stretched.
func _fit_panel(source: Image) -> Image:
	var scaled: Image = source.duplicate() as Image
	scaled.convert(Image.FORMAT_RGB8)
	var width: int = roundi(float(source.get_width()) * float(PANEL_SIZE.y)
			/ float(source.get_height()))
	scaled.resize(width, PANEL_SIZE.y, Image.INTERPOLATE_LANCZOS)
	var panel: Image = Image.create_empty(PANEL_SIZE.x, PANEL_SIZE.y, false, Image.FORMAT_RGB8)
	panel.fill(Color.BLACK)
	@warning_ignore("integer_division")
	var source_x: int = maxi(0, (width - PANEL_SIZE.x) / 2)
	@warning_ignore("integer_division")
	var target_x: int = maxi(0, (PANEL_SIZE.x - width) / 2)
	panel.blit_rect(scaled, Rect2i(source_x, 0, mini(width, PANEL_SIZE.x), PANEL_SIZE.y),
			Vector2i(target_x, 0))
	return panel


func _save(image: Image, path: String) -> String:
	if image == null or image.is_empty():
		return "the viewport returned no image"
	var folder: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(folder):
		DirAccess.make_dir_recursive_absolute(folder)
	var error: Error = image.save_png(path)
	return "" if error == OK else "cannot write %s (%s)" % [path, error_string(error)]
