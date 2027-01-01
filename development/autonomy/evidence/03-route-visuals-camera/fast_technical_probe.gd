extends SceneTree
## Probe of task 03-route-visuals-camera (evidence only, not a test): can the pilot of task
## 03-route-runs press a technical run of the Phase 03 course at the speed cap of 18 m/s? It records
## one race of the TECHNICAL pilot at 18 m/s (`RouteKit.record_race`, 120 ticks per second), plays
## the recording at 60 ticks per second and prints its line and the problems of the technical rules.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/03-route-visuals-camera/fast_technical_probe.gd

const RouteKit := preload("res://tests/track_generation/route_run_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")


func _initialize() -> void:
	var started: int = Time.get_ticks_usec()
	var race: Dictionary = RouteKit.record_race(PackedInt32Array([RouteKit.SLOT]),
			[Pilot.Kind.TECHNICAL], RouteKit.SPEED_CAP, [[]])
	var recording: RaceInputScript = (race["recordings"] as Array)[0]
	print("FAST_PROBE record_usec=%d presses=%d" % [Time.get_ticks_usec() - started,
			recording.times_seconds.size()])
	for rate: int in [60, 120]:
		started = Time.get_ticks_usec()
		var facts: Dictionary = RouteKit.play(recording, rate)
		print("FAST_PROBE rate=%d play_usec=%d line=%s" % [rate, Time.get_ticks_usec() - started,
				str(RouteKit.line_of(facts))])
		print("FAST_PROBE rate=%d run_problems=%s" % [rate, str(RouteKit.run_problems(facts))])
		print("FAST_PROBE rate=%d technical_problems=%s" % [rate,
				str(RouteKit.technical_problems(facts, "18 m/s"))])
	quit(0)
