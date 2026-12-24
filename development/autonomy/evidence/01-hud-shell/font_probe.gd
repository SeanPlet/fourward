extends SceneTree
## 01-hud-shell: which font the HUD theme draws with (evidence only, not game code).
##
## The display and plain fonts of resources/ui/fourward_theme.tres are FontVariations without a
## font file of their own (no base font). This prints the family and style that each of them
## resolves to, beside the engine's fallback font, for docs/ASSET_LICENSES.md (rule 6: engine
## fonts that the game relies on get a row).
##
## Usage (repository root):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/01-hud-shell/font_probe.gd
##
## Limits: the editor binary, headless; nothing is drawn. Reads no file outside the project.

const THEME_PATH: String = "res://resources/ui/fourward_theme.tres"
const FONT_TYPE: StringName = &"FourwardFonts"

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	quit(0 if _run() else 1)
	return true


func _run() -> bool:
	var theme: Theme = load(THEME_PATH) as Theme
	if theme == null:
		print("HUD_FONT_PROBE_FAILED the theme did not load: %s" % THEME_PATH)
		return false
	var fallback: Font = ThemeDB.fallback_font
	print("FALLBACK_FONT %s" % _describe(fallback))
	var names: PackedStringArray = theme.get_font_list(FONT_TYPE)
	var same: bool = names.size() > 0 and fallback != null
	for font_name: String in names:
		var font: Font = theme.get_font(StringName(font_name), FONT_TYPE)
		var variation: FontVariation = font as FontVariation
		var base: String = "none"
		if variation != null and variation.base_font != null:
			base = variation.base_font.resource_path
		print("HUD_FONT name=%s base_font=%s %s" % [font_name, base, _describe(font)])
		same = same and font != null and font.get_font_name() == fallback.get_font_name() \
				and font.get_font_style_name() == fallback.get_font_style_name()
	print("HUD_FONT_PROBE_%s fonts=%d resolve_to_fallback=%s" % ["OK" if same else "FAILED",
			names.size(), same])
	return same


func _describe(font: Font) -> String:
	if font == null:
		return "present=false"
	return "class=%s family=\"%s\" style=\"%s\" weight=%d" % [font.get_class(),
			font.get_font_name(), font.get_font_style_name(), font.get_font_weight()]
