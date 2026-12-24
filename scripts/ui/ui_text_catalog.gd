class_name UiTextCatalog
extends Resource
## The texts of one locale by translation key (docs/TECHNICAL_PLAN.md TD-009: "Text comes from
## translation keys"). Data: resources/ui/ui_text_<locale>.tres. A text may hold the fields
## `{name}` that `UiText.format` fills in. A key is written in capitals and never renamed once a
## screen uses it.

@export var locale: String = "en"
## `keys[i]` is shown as `texts[i]`.
@export var keys: PackedStringArray = PackedStringArray()
@export var texts: PackedStringArray = PackedStringArray()


## The catalogue as an engine `Translation` of its locale.
func to_translation() -> Translation:
	var translation: Translation = Translation.new()
	translation.locale = locale
	for index: int in mini(keys.size(), texts.size()):
		translation.add_message(StringName(keys[index]), StringName(texts[index]))
	return translation


## Reasons why the catalogue cannot be used. Empty when it can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if keys.size() != texts.size():
		found.append("keys and texts must have the same number of entries")
	for index: int in keys.size():
		var key: String = keys[index]
		if key == "" or key != key.to_upper() or keys.find(key) != index:
			found.append("the key '%s' must be written in capitals and stand once" % key)
	return found
