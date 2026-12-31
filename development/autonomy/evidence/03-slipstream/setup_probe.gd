extends SceneTree
## Evidence probe of task 03-slipstream (not a suite, not part of any test run): what the set-up
## of one race on the greybox course costs, and its parts, as the kits of the tests make it.
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-slipstream/setup_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")

const ROUNDS: int = 200


func _initialize() -> void:
	for slots: PackedInt32Array in [PackedInt32Array([0]), PackedInt32Array([0, 1, 2, 3])]:
		# Warm: the masters of the kit and every script are loaded before the timing.
		var warm: RaceSetup = Kit.make_setup(60, slots)
		Kit.make_race(warm)
		var started: int = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			Kit.make_setup(60, slots)
		var make_setup_usec: int = Time.get_ticks_usec() - started
		var race_setup: RaceSetup = Kit.make_setup(60, slots)
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			Kit.make_race(race_setup)
		var make_race_usec: int = Time.get_ticks_usec() - started
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			race_setup.problems()
		var problems_usec: int = Time.get_ticks_usec() - started
		var course: RaceCourse = race_setup.course
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			course.problems()
		var course_problems_usec: int = Time.get_ticks_usec() - started
		var proxies: Array[CollisionProxy] = course.build_proxies()
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			proxies = course.build_proxies()
		var proxies_usec: int = Time.get_ticks_usec() - started
		var hazards: HazardField = HazardField.new(proxies, race_setup.config)
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			hazards = HazardField.new(proxies, race_setup.config)
			hazards.problems()
		var field_usec: int = Time.get_ticks_usec() - started
		var params: MovementParams = MovementParams.new(race_setup.movement, race_setup.config)
		var flow_config: FlowConfig = FlowConfig.new()
		var economy: FlowEconomy = FlowEconomy.new(flow_config, race_setup.config,
				race_setup.race_id, SkillLog.new(flow_config.skill_log_capacity))
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			SkillActionValidator.new(course.opportunity_set, hazards, params, economy,
					race_setup.config, race_setup.race_id, course.rails, course.rail_transfers,
					course.connectors)
		var validator_usec: int = Time.get_ticks_usec() - started
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		started = Time.get_ticks_usec()
		for round_index: int in ROUNDS:
			Kit.read_state(simulation)
		var read_state_usec: int = Time.get_ticks_usec() - started
		print("SETUP_PROBE racers=%d rounds=%d make_setup_usec=%d make_race_usec=%d "
				% [slots.size(), ROUNDS, make_setup_usec, make_race_usec]
				+ "setup_problems_usec=%d course_problems_usec=%d build_proxies_usec=%d "
				% [problems_usec, course_problems_usec, proxies_usec]
				+ "hazard_field_usec=%d validator_usec=%d read_state_usec=%d proxies=%d"
				% [field_usec, validator_usec, read_state_usec, proxies.size()])
	quit(0)
