class_name UiText
extends RefCounted
## Every text of the interface goes through a translation key (docs/TECHNICAL_PLAN.md TD-009
## and TD-040). The English catalogue is handed to the engine's `TranslationServer` at run time,
## once per process, so no setting of project.godot is needed; a later phase that adds locales
## adds catalogues here. `text` and `format` translate through the server, so a translation of
## another locale reaches every screen without a change of code.

const CATALOG_PATHS: PackedStringArray = ["res://resources/ui/ui_text_en.tres"]

static var _registered: Array[Translation] = []


## Hands the catalogues to the translation server unless that was done before.
static func ensure_registered() -> void:
	if not _registered.is_empty():
		for translation: Translation in _registered:
			if not TranslationServer.has_translation(translation):
				TranslationServer.add_translation(translation)
		return
	for path: String in CATALOG_PATHS:
		var catalog: UiTextCatalog = load(path) as UiTextCatalog
		if catalog == null:
			push_error("UiText: %s is not a text catalogue" % path)
			continue
		var translation: Translation = catalog.to_translation()
		TranslationServer.add_translation(translation)
		_registered.append(translation)


## The text of a key in the current locale.
static func text(key: StringName) -> String:
	ensure_registered()
	return String(TranslationServer.translate(key))


## The text of a key with its fields `{name}` filled in from `values`.
static func format(key: StringName, values: Dictionary) -> String:
	return text(key).format(values)
