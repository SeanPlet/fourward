extends SceneTree
## Evidence probe of task 00-executable-baseline (not game code).
## The "-s" entry script itself refers to the global class by name.
## Run from the repository root:
##   tools/dev/godot --path development/autonomy/evidence/00-executable-baseline/probe_project --headless -s res://entry_uses_class_name.gd


func _initialize() -> void:
	print("ENTRY_CLASS_NAME marker=", ProbeNamedThing.marker())
	quit(0)
