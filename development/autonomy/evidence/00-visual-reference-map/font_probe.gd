extends SceneTree
## 00-visual-reference-map: engine font probe (evidence only, not game code).
##
## Records which font the pinned engine provides when a project ships no font of its own, and whether that font
## has the characters that the approved HUD and menus need. docs/ART_ASSET_PLAN.md section 8 uses the result.
##
## Usage (repository root):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/00-visual-reference-map/font_probe.gd
##       writes font_probe.json next to this script.
##
## Limits: this is the editor binary run headless. It shows what the engine binary carries, not what an exported
## build draws on screen. Nothing is rendered.
##
## Privacy: the script reads no file, records no path outside the repository, no user or machine name, no unique
## id and no environment variable.

const TASK_ID: String = "00-visual-reference-map"
const OUT_PATH: String = "res://development/autonomy/evidence/00-visual-reference-map/font_probe.json"

## Strings taken from the approved pages (HUD, menus, page texts) plus a few accented letters for localisation.
const SAMPLE_TEXTS: Array[String] = [
	"3RD / 4",
	"RACE 3",
	"00:24.317",
	"FLOW ×2",
	"087 KM/H",
	"OVERDRIVE READY",
	"3 · 2 · 1 · GO",
	"4TH PLACE • CHOOSE ONE",
	"45–75 seconds",
	"The runner’s equivalent of drifting.",
	"ÄÖÜäöüßéèêñçåø",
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
	var data: Dictionary = {
		"task": TASK_ID,
		"engine_version": str(Engine.get_version_info().get("string", "")),
		"display_server": DisplayServer.get_name(),
	}
	var fallback: Font = ThemeDB.fallback_font
	data["fallback_font"] = _describe(fallback)
	data["fallback_font_size"] = ThemeDB.fallback_font_size

	var default_theme: Theme = ThemeDB.get_default_theme()
	if default_theme == null:
		data["default_theme"] = {"present": false}
	else:
		data["default_theme"] = {
			"present": true,
			"default_font": _describe(default_theme.default_font),
			"default_font_is_fallback_font": default_theme.default_font == fallback,
			"default_font_size": default_theme.default_font_size,
		}

	var ok: bool = fallback != null
	if fallback != null:
		data["sample_texts"] = _coverage(fallback)
		data["faux_styles"] = _faux_styles(fallback)

	data["ok"] = ok
	var file: FileAccess = FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if file == null:
		printerr("FONT_PROBE_FAILED cannot open %s for writing (error %d)" % [OUT_PATH, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "  ") + "\n")
	file.close()

	print("FONT_PROBE fallback=%s" % JSON.stringify(data.get("fallback_font", {})))
	print("FONT_PROBE default_theme=%s" % JSON.stringify(data.get("default_theme", {})))
	print("FONT_PROBE missing=%s" % JSON.stringify(_missing_summary(data.get("sample_texts", []))))
	print("FONT_PROBE faux_styles=%s" % JSON.stringify(data.get("faux_styles", {})))
	print("%s file=%s" % ["FONT_PROBE_OK" if ok else "FONT_PROBE_FAILED", OUT_PATH])
	return ok


## Name, style and class of a font, or {"present": false} when there is none.
func _describe(font: Font) -> Dictionary:
	if font == null:
		return {"present": false}
	var variations: Dictionary = font.get_supported_variation_list()
	return {
		"present": true,
		"class": font.get_class(),
		"font_name": font.get_font_name(),
		"style_name": font.get_font_style_name(),
		"weight": font.get_font_weight(),
		"stretch": font.get_font_stretch(),
		"style_flags": int(font.get_font_style()),
		"face_count": font.get_face_count(),
		"variation_axis_count": variations.size(),
		"supported_char_count": font.get_supported_chars().length(),
	}


## For each sample text: the characters the font does not have.
func _coverage(font: Font) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for text: String in SAMPLE_TEXTS:
		var missing: Array[String] = []
		for i: int in range(text.length()):
			var code: int = text.unicode_at(i)
			if code == 32:
				continue
			if not font.has_char(code):
				var hex: String = "U+%04X" % code
				if not missing.has(hex):
					missing.append(hex)
		result.append({"text": text, "missing": missing})
	return result


func _missing_summary(samples: Variant) -> Dictionary:
	var texts_with_missing: int = 0
	var codes: Array[String] = []
	if samples is Array:
		var list: Array = samples
		for record: Variant in list:
			if record is Dictionary:
				var entry: Dictionary = record
				var missing: Array = entry.get("missing", [])
				if missing.size() > 0:
					texts_with_missing += 1
				for code: Variant in missing:
					if not codes.has(str(code)):
						codes.append(str(code))
	return {"texts_with_missing_characters": texts_with_missing, "missing_codes": codes}


## Width of one HUD string at 64 px with the plain font, an emboldened variation and a slanted variation.
## It shows only that FontVariation accepts the settings and reports metrics; nothing is drawn.
func _faux_styles(font: Font) -> Dictionary:
	var text: String = "087 KM/H"
	var size: int = 64
	var plain: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size)

	var bold: FontVariation = FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 0.8
	var bold_size: Vector2 = bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size)

	var slanted: FontVariation = FontVariation.new()
	slanted.base_font = font
	slanted.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.2, 1.0), Vector2.ZERO)
	var slanted_size: Vector2 = slanted.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size)

	return {
		"text": text,
		"font_size": size,
		"plain_width": snappedf(plain.x, 0.01),
		"plain_height": snappedf(plain.y, 0.01),
		"embolden_0_8_width": snappedf(bold_size.x, 0.01),
		"slant_0_2_width": snappedf(slanted_size.x, 0.01),
		"embolden_accepted": is_equal_approx(bold.variation_embolden, 0.8),
		"slant_accepted": bold.base_font == font and slanted.variation_transform.y.x < 0.0,
	}
