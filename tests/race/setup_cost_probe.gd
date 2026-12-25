extends SceneTree
## Probe of the set-up cost of the race suites (task 02-skill-gate-suites): the time of the parts
## of a race set-up on the greybox course through tests/race/race_kit.gd, of each loader of the
## kit, and of the loaders while the probe holds the three data files
## (`tools/dev/godot --headless -s res://tests/race/setup_cost_probe.gd`; headless editor-binary
## numbers in microseconds, printed as `SETUP_COST`, `PART`, `PART_HELD` and `HELD` lines).

const Kit := preload("res://tests/race/race_kit.gd")

const COUNT: int = 20


func _init() -> void:
	for rate: int in [60, 120]:
		var started: int = Time.get_ticks_usec()
		var setups: Array[RaceSetup] = []
		for index: int in COUNT:
			setups.append(Kit.make_setup(rate, PackedInt32Array([0])))
		var made: int = Time.get_ticks_usec()
		for race_setup: RaceSetup in setups:
			race_setup.problems()
		var checked: int = Time.get_ticks_usec()
		for race_setup: RaceSetup in setups:
			HazardField.new(race_setup.course.build_proxies(), race_setup.config)
		var fields: int = Time.get_ticks_usec()
		for race_setup: RaceSetup in setups:
			Kit.make_race(race_setup)
		var races: int = Time.get_ticks_usec()
		print("SETUP_COST rate=%d make_setup=%d problems=%d hazard_field=%d make_race=%d usec_each"
				% [rate, (made - started) / COUNT, (checked - made) / COUNT,
				(fields - checked) / COUNT, (races - fields) / COUNT])
	var parts: Dictionary[String, Callable] = {
		"load_course": func() -> void: Kit.load_course(),
		"load_movement": func() -> void: Kit.load_movement(),
		"load_simulation": func() -> void: Kit.load_simulation(60),
	}
	for name: String in parts:
		var started: int = Time.get_ticks_usec()
		for index: int in COUNT:
			parts[name].call()
		print("PART %s usec_each=%d" % [name, (Time.get_ticks_usec() - started) / COUNT])
	var held: Array[Resource] = [load(Kit.COURSE_PATH), load(Kit.MOVEMENT_CONFIG_PATH),
			load(Kit.SIMULATION_CONFIG_PATH)]
	for name: String in parts:
		var started: int = Time.get_ticks_usec()
		for index: int in COUNT:
			parts[name].call()
		print("PART_HELD %s usec_each=%d held=%d" % [name, (Time.get_ticks_usec() - started)
				/ COUNT, held.size()])
	var started_setup: int = Time.get_ticks_usec()
	for index: int in COUNT:
		Kit.make_race(Kit.make_setup(60, PackedInt32Array([0])))
	print("HELD make_setup_and_race usec_each=%d" % ((Time.get_ticks_usec() - started_setup)
			/ COUNT))
	quit(0)
