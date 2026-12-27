extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite): the cost of the set-up of a race of
## the race kit, per tick rate, against the cost of one tick of that race.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/setup_cost_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")


func _initialize() -> void:
	for rate: int in Kit.RATES:
		var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
		# Warm: the first set-up loads the data files.
		Kit.make_race(Kit.make_setup(rate, slots))
		var started: int = Time.get_ticks_usec()
		var setups: Array[RaceSetup] = []
		for index: int in 40:
			setups.append(Kit.make_setup(rate, slots))
		var made: int = Time.get_ticks_usec()
		var races: Array[RaceSimulation] = []
		for race_setup: RaceSetup in setups:
			races.append(Kit.make_race(race_setup))
		var set_up: int = Time.get_ticks_usec()
		var no_inputs: Array[InputFrame] = []
		for index: int in 2000:
			races[0].step(no_inputs)
		var stepped: int = Time.get_ticks_usec()
		print("SETUP_COST rate=%d make_setup_usec=%d make_race_usec=%d tick_usec=%d" % [rate,
				(made - started) / 40, (set_up - made) / 40, (stepped - set_up) / 2000])
	quit(0)
