extends "res://tests/harness/suite.gd"
## The theme skeleton of task 01-hud-shell (resources/ui/fourward_theme.tres with
## scripts/ui/ui_theme.gd; docs/TECHNICAL_PLAN.md TD-009 and TD-040): the nine colours of the
## starting palette of 08 section 3 by name, the type scale, the slanted panels, the 32 px
## margin and the 8/16/24 rhythm; the text catalogue and its route through the translation
## server; and that no HUD script or scene holds a colour of its own.

## 08 section 3: "dark ink #111423, panel #1D2336, white #F5F7FF, secondary #B6C0D2, pink
## selection #F43B85, cyan #38BDF8, purple #A855F7, yellow #FACC15, red #EF4444".
const PALETTE_08: Dictionary[StringName, String] = {
	&"ink": "111423", &"panel": "1D2336", &"white": "F5F7FF", &"secondary": "B6C0D2",
	&"pink": "F43B85", &"cyan": "38BDF8", &"purple": "A855F7", &"yellow": "FACC15",
	&"red": "EF4444",
}
## 08 section 3: "Proposed 32px minimum desktop screen margin at 1080p, 8/16/24 spacing rhythm".
const MEASURES_08: Dictionary[StringName, int] = {
	&"margin": 32, &"space_s": 8, &"space_m": 16, &"space_l": 24,
}
const DISPLAY_TYPES: Array[StringName] = [
	&"HudCountdown", &"HudDisplayXL", &"HudDisplayL", &"HudDisplayM", &"HudDisplayS",
	&"HudRankOrdinal", &"HudRowName", &"HudRowNameLocal", &"HudFlowReady", &"HudFlowGold",
	&"HudCallout", &"HudCalloutValue", &"HudMarker",
]
const PLAIN_TYPES: Array[StringName] = [&"HudPlainM", &"HudPlainS"]
const PANEL_STYLES: Array[StringName] = [
	&"plate", &"rank_plate", &"row", &"local_row", &"flow", &"speed", &"end", &"flow_gold",
	&"callout",
]
## The HUD files of tasks 02-flow-hud-feedback and 03-traversal-feedback that the colour scan
## must reach.
const FLOW_HUD_FILES: PackedStringArray = [
	"res://scripts/ui/flow_view_model.gd", "res://scripts/ui/hud_flow_panel.gd",
	"res://scripts/ui/hud_callout_model.gd", "res://scripts/ui/hud_callout_row.gd",
	"res://scripts/ui/hud_callout_stack.gd", "res://scripts/ui/hud_boost_overlay.gd",
	"res://scripts/ui/hud_offscreen_marker.gd", "res://scripts/ui/hud_offscreen_markers.gd",
	"res://scripts/ui/hud_draft_indicator.gd",
]
## The folders of the HUD whose scripts and scenes may hold no colour: the colours are in the
## theme (resources/ui), the athlete colours in the roster data (resources/ui).
const HUD_FOLDERS: PackedStringArray = ["res://scripts/ui", "res://scenes/ui"]
## A colour written in code or in a scene: a constructor, a named colour, a conversion from a
## text or a number, or a hexadecimal colour text.
const COLOR_PATTERNS: PackedStringArray = [
	"Color\\s*\\(", "Color8\\s*\\(", "Color\\.[A-Z][A-Z_]+", "Color\\.(html|hex|hex64|from_)",
	"\"#?[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?\"",
]
## The styles whose height the theme fixes, with the measure of that height: there the slant
## stays inside the rect. Taller panels are checked in their layout (tests/ui/test_race_hud.gd).
const STYLE_HEIGHTS: Dictionary[StringName, StringName] = {
	&"plate": &"pill_height", &"rank_plate": &"rank_plate_height", &"row": &"row_height",
	&"local_row": &"row_height",
}
const CATALOG_PATH: String = "res://resources/ui/ui_text_en.tres"


func test_the_theme_holds_the_palette_of_08_by_name_and_the_measures_at_1080p() -> void:
	var theme: Theme = load(UiTheme.THEME_PATH) as Theme
	if not check_not_null(theme, "%s loads as a Theme" % UiTheme.THEME_PATH):
		return
	check(theme == UiTheme.get_theme(), "UiTheme hands out the same theme")
	check_eq(UiTheme.PALETTE_NAMES.size(), PALETTE_08.size(), "colour names of UiTheme")
	for colour_name: StringName in PALETTE_08:
		check(UiTheme.PALETTE_NAMES.has(colour_name), "UiTheme names %s" % colour_name)
		if not check(theme.has_color(colour_name, UiTheme.PALETTE), "the theme holds %s"
				% colour_name):
			continue
		check_eq(theme.get_color(colour_name, UiTheme.PALETTE).to_html(false).to_upper(),
				PALETTE_08[colour_name], "value of %s" % colour_name)
		check_eq(UiTheme.color(colour_name), theme.get_color(colour_name, UiTheme.PALETTE),
				"UiTheme.color(%s)" % colour_name)
	check_eq(theme.get_color_list(UiTheme.PALETTE).size(), PALETTE_08.size(),
			"colours of the palette type")
	for measure: StringName in MEASURES_08:
		check_eq(UiTheme.measure(measure), MEASURES_08[measure], "measure %s" % measure)
	var rank_share: float = float(UiTheme.measure(&"rank_panel_width")) / 1920.0
	check(rank_share >= 0.15 and rank_share <= 0.20, "the rank panel takes %.4f of 1920"
			% rank_share)


func test_the_type_scale_has_a_bold_italic_display_style_and_a_plain_style() -> void:
	var display: FontVariation = UiTheme.font(&"display") as FontVariation
	var plain: Font = UiTheme.font(&"plain")
	if not check(display != null and plain != null, "the theme holds the fonts display and plain"):
		return
	check(display.variation_embolden > 0.0, "display is bold: %s" % display.variation_embolden)
	check(display.variation_transform.x.y > 0.0, "display is slanted (italic): %s"
			% display.variation_transform)
	# No licensed font yet (KI-008): both styles stand on the engine's built-in font.
	check_null(display.base_font, "display has no font file of its own")
	for font: Font in [display, plain]:
		check(font.get_string_size("3RD / 4", HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x > 40.0,
				"the font draws text through the engine font")
	var sizes: Array[int] = []
	for type: StringName in DISPLAY_TYPES + PLAIN_TYPES:
		check(UiTheme.TYPE_SCALE.has(type), "%s is in the type scale" % type)
		check_eq(UiTheme.get_theme().get_type_variation_base(type), &"Label", "base of %s" % type)
		var wanted: Font = display if DISPLAY_TYPES.has(type) else plain
		check(UiTheme.type_font(type) == wanted, "font of %s" % type)
		sizes.append(UiTheme.font_size(type))
	check_eq(UiTheme.TYPE_SCALE.size(), DISPLAY_TYPES.size() + PLAIN_TYPES.size(), "types")
	check(UiTheme.font_size(&"HudCountdown") > UiTheme.font_size(&"HudDisplayXL")
			and UiTheme.font_size(&"HudDisplayXL") > UiTheme.font_size(&"HudDisplayL")
			and UiTheme.font_size(&"HudDisplayL") > UiTheme.font_size(&"HudDisplayM")
			and UiTheme.font_size(&"HudDisplayM") > UiTheme.font_size(&"HudDisplayS")
			and UiTheme.font_size(&"HudDisplayS") > UiTheme.font_size(&"HudPlainM")
			and UiTheme.font_size(&"HudPlainM") > UiTheme.font_size(&"HudPlainS"),
			"the scale steps down: %s" % str(sizes))
	check(UiTheme.font_size(&"HudPlainS") >= 18, "the smallest type is 18 px or more at 1080p")


func test_the_panels_are_slanted_dark_plates_with_thin_accents() -> void:
	var ink: Color = UiTheme.color(&"ink")
	var panel: Color = UiTheme.color(&"panel")
	for style_name: StringName in PANEL_STYLES:
		var box: StyleBoxFlat = UiTheme.style(style_name) as StyleBoxFlat
		if not check_not_null(box, "style %s is a StyleBoxFlat" % style_name):
			continue
		check(box.skew.x > 0.0, "%s is slanted: %s" % [style_name, box.skew])
		var fill: Color = Color(box.bg_color, 1.0)
		check(fill.is_equal_approx(ink) or fill.is_equal_approx(panel),
				"%s is filled with ink or panel: %s" % [style_name, box.bg_color.to_html()])
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			check(box.get_border_width(side) <= 6, "%s has thin accents" % style_name)
		# The slant stays inside the rect of the panel: the expand margins pull it in.
		if STYLE_HEIGHTS.has(style_name):
			var height: float = float(UiTheme.measure(STYLE_HEIGHTS[style_name]))
			check(UiTheme.overhang(box, height) <= 1.0, "%s reaches %.1f px beyond its %.0f px"
					% [style_name, UiTheme.overhang(box, height), height])
	for variation: StringName in [UiTheme.PANEL, UiTheme.PANEL_RANK_PLATE, UiTheme.PANEL_FLOW,
			UiTheme.PANEL_SPEED, UiTheme.PANEL_END, UiTheme.PANEL_CALLOUT]:
		check_eq(UiTheme.get_theme().get_type_variation_base(variation), &"PanelContainer",
				"base of %s" % variation)


func test_the_texts_come_from_the_catalogue_through_the_translation_server() -> void:
	var catalog: UiTextCatalog = load(CATALOG_PATH) as UiTextCatalog
	if not check_not_null(catalog, "%s is a text catalogue" % CATALOG_PATH):
		return
	check_eq(catalog.problems(), PackedStringArray(), "problems of the catalogue")
	check_eq(catalog.locale, "en", "locale")
	for index: int in catalog.texts.size():
		check(not catalog.texts[index].to_upper().contains("LAP"), "%s holds no LAP: %s"
				% [catalog.keys[index], catalog.texts[index]])
	UiText.ensure_registered()
	UiText.ensure_registered()
	check_eq(UiText.text(&"HUD_ORDINAL_3"), "3RD", "text of HUD_ORDINAL_3")
	check_eq(UiText.format(&"HUD_RACE", {"index": 3}), "RACE 3", "format of HUD_RACE")
	check_eq(TranslationServer.translate(&"HUD_KMH"), &"KM/H", "the server translates HUD_KMH")
	var broken: UiTextCatalog = UiTextCatalog.new()
	broken.keys = PackedStringArray(["HUD_A", "hud_b", "HUD_A"])
	broken.texts = PackedStringArray(["a", "b"])
	check_eq(broken.problems().size(), 3, "problems of a broken catalogue: %s" % broken.problems())


func test_no_hud_script_or_scene_holds_a_colour_literal() -> void:
	var expressions: Array[RegEx] = []
	for pattern: String in COLOR_PATTERNS:
		expressions.append(RegEx.create_from_string(pattern))
	var scanned: PackedStringArray = PackedStringArray()
	var findings: PackedStringArray = PackedStringArray()
	for folder: String in HUD_FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			if not (file.ends_with(".gd") or file.ends_with(".tscn")):
				continue
			var path: String = folder.path_join(file)
			scanned.append(path)
			var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
			for number: int in lines.size():
				for expression: RegEx in expressions:
					if expression.search(lines[number]) != null:
						findings.append("%s:%d %s" % [path, number + 1,
								lines[number].strip_edges()])
	check(scanned.has("res://scripts/ui/race_hud.gd") and scanned.has(
			"res://scenes/ui/race_hud.tscn") and scanned.size() >= 15,
			"HUD files scanned: %d" % scanned.size())
	for path: String in FLOW_HUD_FILES:
		check(scanned.has(path), "the scan reaches %s" % path)
	check_eq(findings, PackedStringArray(), "colour literals in HUD scripts and scenes")
	# The scan finds what it looks for.
	for sample: String in ["var c: Color = Color(1, 0, 0)", "x = Color.RED", "Color.html(\"x\")",
			"c = \"#F43B85\"", "Color8(1, 2, 3)"]:
		var found: bool = false
		for expression: RegEx in expressions:
			found = found or expression.search(sample) != null
		check(found, "the scan finds: %s" % sample)
