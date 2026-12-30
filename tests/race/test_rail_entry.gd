extends "res://tests/harness/suite.gd"
## Rail entry through the race on the fixture course of tests/race/rail_kit.gd (task
## 03-rail-grinding; docs/TECHNICAL_PLAN.md TD-058; 01 "Rail grinding and parkour": "Snap only
## inside valid entry tolerance and with suitable velocity"), at 60 and 120 ticks per second and at
## 12 and 18 m/s. tests/movement/test_rail_field.gd holds the entry rule at its exact boundary
## values; here a racer is written before the entry volume and stepped.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")


func get_timeout_msec() -> int:
	return 20000


func test_the_fixture_course_has_no_problem_at_either_rate_and_speed() -> void:
	check_eq(Rails.build().problems(), PackedStringArray(), "the course of the fixture")
	check_eq(Rails.build(true, 10.0).problems(), PackedStringArray(),
			"with the blocker behind rail A and a rail cap of 10 m/s")
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var race_setup: RaceSetup = Rails.make_setup(rate, speed, Rails.build())
			check_eq(race_setup.problems(), PackedStringArray(),
					"the set-up at %d ticks/s and %s m/s" % [rate, speed])


func test_a_racer_on_the_ground_snaps_on_to_the_surface_rail_in_its_entry_volume() -> void:
	for rate: int in Kit.RATES:
		for speed: float in Rails.SPEEDS:
			var note: String = "%d ticks/s, %s m/s" % [rate, speed]
			var simulation: RaceSimulation = Rails.make_race(rate, speed)
			if not check_not_null(simulation, "the race is set up, %s" % note):
				continue
			var step: float = speed * simulation.get_params().tick_seconds
			var bound: float = Rails.C_ENTRY - Rails.S_TOLERANCE
			# Two ticks end before the volume, the third half a step inside it.
			check_eq(Rails.put_on_ground(simulation, bound - 2.5 * step, Rails.C_LANE, speed), OK,
					"the racer is written, %s" % note)
			for tick: int in 2:
				var before: Array[RaceEvent] = Rails.step(simulation)
				check(Kit.events_of(before, RaceEvents.GRIND_STARTED).is_empty(),
						"no snap before the volume, tick %d, %s" % [tick, note])
				check_eq(Rails.racer(simulation).grind.rail_id, Rails.NONE,
						"on no rail, tick %d, %s" % [tick, note])
			var tick_of_snap: int = simulation.get_tick()
			var events: Array[RaceEvent] = Rails.step(simulation)
			check_eq(Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_C,
					GrindJudge.TAG_ROUTE).size(), 1, "grind_started with the tag route, %s" % note)
			var racer: RacerState = Rails.racer(simulation)
			check_eq(racer.motion.mode, MotionState.Mode.GRINDING, "it grinds, %s" % note)
			check_eq(racer.grind.rail_id, Rails.RAIL_C, "on rail C, %s" % note)
			check_eq(racer.grind.entry_tick, tick_of_snap, "since this tick, %s" % note)
			check_near(racer.motion.s, bound + 0.5 * step, Rails.EPSILON,
					"half a step inside the volume, %s" % note)
			check_eq(racer.motion.height, 0.0, "on the surface, %s" % note)
