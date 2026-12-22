extends SceneTree
## Evidence probe of task 00-executable-baseline (not game code).
## The "-s" entry script itself refers to the autoload by name.
## Run from the repository root:
##   tools/dev/godot --path development/autonomy/evidence/00-executable-baseline/probe_project --headless -s res://entry_uses_autoload.gd


func _initialize() -> void:
	print("ENTRY_AUTOLOAD marker=", ProbeAutoload.marker)
	quit(0)
