extends SceneTree
## Evidence tool of task 02-test-time-budget (not a suite). Runs the race of four of
## `test_four_racers_whose_bodies_overlap_each_run_as_they_do_alone` (tests/race/
## test_race_simulation.gd) for 9 s of race time, the old `SHARED_SECONDS`, at both rates and
## prints every tick with a hit or a fall (racing time, slots, proxy), the events of every
## other type, and where slot 0 stands after each whole second. It shows which part of the
## 9 s holds what the test checks, so that a shorter run can be shown to check the same.
## Started with
##     tools/dev/godot --headless -s res://development/autonomy/evidence/02-test-time-budget/shared_seconds_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")
const OLD_SHARED_SECONDS: float = 9.0


func _initialize() -> void:
	for rate: int in Kit.RATES:
		_probe(rate)
	quit(0)


func _probe(rate: int) -> void:
	var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
	var race_setup: RaceSetup = Kit.make_setup(rate, slots)
	var joint: RaceSimulation = Kit.make_race(race_setup)
	var start_tick: int = joint.get_start_tick()
	var racing_ticks: int = race_setup.config.seconds_to_ticks(OLD_SHARED_SECONDS)
	print("PROBE rate=%d start_tick=%d racing_ticks=%d first_row_s=%s second_row_s=%s" % [rate,
			start_tick, racing_ticks, race_setup.course.row_s[0], race_setup.course.row_s[1]])
	var all_same_from: int = -1
	for index: int in start_tick + racing_ticks:
		var tick: int = joint.get_tick()
		var inputs: Array[InputFrame] = []
		for slot: int in slots:
			inputs.append(InputFrame.create(tick, _gathering_press(slot, tick - start_tick)))
		var events: Array[RaceEvent] = joint.step(inputs)
		var state: RaceState = Kit.read_state(joint)
		var same: bool = true
		for racer: RacerState in state.racers:
			same = same and racer.motion.s == state.racers[0].motion.s \
					and racer.motion.lateral == state.racers[0].motion.lateral
		if same and all_same_from < 0 and tick >= start_tick:
			all_same_from = tick
		for event: RaceEvent in events:
			if event.type == RaceEvents.RACE_STARTED:
				continue
			print("PROBE_EVENT rate=%d tick=%d race_seconds=%.3f type=%s slot=%d magnitude=%s s=%.3f"
					% [rate, tick, float(tick - start_tick) / float(rate), event.type,
					event.actor_slot, event.magnitude, state.racers[0].motion.s])
		var racing: int = tick + 1 - start_tick
		if racing > 0 and racing % rate == 0:
			var racer: RacerState = state.racers[0]
			print("PROBE_AT rate=%d race_seconds=%d s=%.3f speed=%.3f recovery=%d protected=%s"
					% [rate, racing / rate, racer.motion.s, racer.motion.forward_speed,
					int(racer.motion.recovery), racer.motion.is_protected()])
	print("PROBE_SAME rate=%d all_four_in_one_place_from_tick=%d (%.3f s after the start)"
			% [rate, all_same_from, float(all_same_from - start_tick) / float(rate)])


## The presses of the test (`gathering_press` of test_race_simulation.gd).
func _gathering_press(slot: int, racing_tick: int) -> int:
	if racing_tick == 0:
		match slot:
			1, 3:
				return InputFrame.LANE_RIGHT
			2:
				return InputFrame.LANE_LEFT
	if racing_tick == 1 and slot == 3:
		return InputFrame.LANE_RIGHT
	return 0
