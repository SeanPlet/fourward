extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Prints the tally of the random cases
## of tests/movement/test_no_tunnelling.gd for each tick rate (`random_case_tally`), and the time
## each took. Equal tallies before and after a change of the loop or of hazard_kit.gd show that
## every case was decided as before.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_tally_probe.gd

const Suite := preload("res://tests/movement/test_no_tunnelling.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var suite: Suite = Suite.new()
	for rate: int in [60, 120]:
		var started: int = Time.get_ticks_usec()
		var tally: Dictionary[String, int] = suite.random_case_tally(rate)
		print("TUNNEL_TALLY rate=%d msec=%d %s" % [rate, (Time.get_ticks_usec() - started) / 1000,
				str(tally)])
	quit(0)
