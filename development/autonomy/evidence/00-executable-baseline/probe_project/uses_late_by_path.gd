extends RefCounted
## Uses the late class through its file path instead of its global name (evidence only).
## Loaded at run time by probe_dynamic.gd.

const LateScript := preload("res://late_named_thing.gd")


func marker() -> String:
	var thing: LateScript = LateScript.make()
	return LateScript.marker() + "+" + thing.instance_marker()
