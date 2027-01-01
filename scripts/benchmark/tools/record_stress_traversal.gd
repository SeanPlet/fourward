extends SceneTree
## Writes the traversal course of the stress corridor and records its four scripts (task
## 03-phase03-performance; docs/BENCHMARKING.md section 16.15):
##   tools/dev/godot --headless -s res://scripts/benchmark/tools/record_stress_traversal.gd
## The work is done by the kit res://tests/benchmark/record_stress_traversal.gd, whose head says
## what it builds, records and checks; this entry runs it and exits non-zero when a check fails.
## The kit is loaded when the entry runs, not preloaded, so that compiling this entry (as
## tests/benchmark/test_bench_tools.gd does for every entry of the folder) does not compile
## the kit.

const RECORDER_PATH: String = "res://tests/benchmark/record_stress_traversal.gd"


func _initialize() -> void:
	var recorder: GDScript = load(RECORDER_PATH) as GDScript
	var kit: RefCounted = recorder.new() as RefCounted
	var failed: int = int(kit.call("run"))
	quit(1 if failed > 0 else 0)
