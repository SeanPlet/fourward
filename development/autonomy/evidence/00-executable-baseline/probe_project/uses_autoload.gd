extends RefCounted
## Refers to the autoload by its name (evidence only). Loaded at run time by probe_dynamic.gd.


func marker() -> String:
	return ProbeAutoload.marker
