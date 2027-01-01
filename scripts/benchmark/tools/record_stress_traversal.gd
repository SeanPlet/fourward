extends SceneTree
## Writes the traversal course of the stress corridor and records its four scripts (task
## 03-phase03-performance; docs/BENCHMARKING.md section 16.15):
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/record_stress_traversal.gd
## The work is done by the kit res://tests/benchmark/record_stress_traversal.gd, whose head says
## what it builds, records and checks; this entry runs it and exits non-zero when a check fails.

const Recorder := preload("res://tests/benchmark/record_stress_traversal.gd")


func _initialize() -> void:
	var failed: int = Recorder.new().run()
	quit(1 if failed > 0 else 0)
