extends RefCounted
## Refers to the late global class by its name (evidence only). Loaded at run time by probe_dynamic.gd.


func marker() -> String:
	return ProbeLateThing.marker()
