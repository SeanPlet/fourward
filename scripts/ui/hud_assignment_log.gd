class_name HudAssignmentLog
extends RefCounted
## Counts every assignment of a shown text or value of the HUD by key (09: the HUD is updated
## "on relevant events, not by recreating nodes every frame"). The components assign through
## it, so a test can see on which frames anything was assigned.

var _counts: Dictionary[StringName, int] = {}


## Assigns a text to a label and counts it.
func set_text(label: Label, key: StringName, text: String) -> void:
	label.text = text
	count(key)


## Counts an assignment that is not a text (a position, a value of a graphic, a visibility).
func count(key: StringName) -> void:
	_counts[key] = _counts.get(key, 0) + 1


func get_count(key: StringName) -> int:
	return _counts.get(key, 0)


## Every key with its count, as a copy.
func get_counts() -> Dictionary[StringName, int]:
	return _counts.duplicate()
