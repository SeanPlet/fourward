extends SceneTree
## Reviewer probe of REV-03-route-runs (evidence only): the effective forward speed of every racer
## of the four-racer race (inputs from `RouteRaceKit.record`), at 60 and 120 ticks per second: the
## largest forward speed after a tick and the largest way per tick time on one route.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-runs/race_speed_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const RaceKit := preload("res://tests/track_generation/route_race_kit.gd")

const CAP: float = 18.0
const EPS: float = 0.000000001


func _initialize() -> void:
	var course: RaceCourse = Segments.course().course
	var recordings: Array[RaceInputScript] = RaceKit.record()
	var failures: int = 0
	for rate: int in [60, 120]:
		var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([0, 1, 2, 3]), 12.0)
		race_setup.course = course
		race_setup.race_seed = recordings[0].race_seed
		var simulation: RaceSimulation = Kit.make_race(race_setup)
		var players: Array[InputScriptPlayer] = []
		for recording: RaceInputScript in recordings:
			players.append(InputScriptPlayer.new(recording, race_setup.config,
					simulation.get_start_tick()))
		var start: int = simulation.get_start_tick()
		var last: int = start + simulation.get_limit_ticks()
		var inputs: Array[InputFrame] = []
		var before: RaceState = RaceState.new()
		var after: RaceState = RaceState.new()
		simulation.copy_state_to(before)
		var forward: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
		var way: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
		while simulation.get_tick() < last and simulation.get_phase() != RaceState.Phase.ENDED:
			var tick: int = simulation.get_tick()
			for player: InputScriptPlayer in players:
				player.write_frame(tick, inputs)
			simulation.step(inputs)
			simulation.copy_state_to(after)
			if tick >= start:
				for index: int in after.racers.size():
					var from: RacerState = before.racers[index]
					var to: RacerState = after.racers[index]
					if from.finished:
						continue
					forward[index] = maxf(forward[index], to.motion.forward_speed)
					if to.motion.route_id == from.motion.route_id:
						way[index] = maxf(way[index], (to.motion.s - from.motion.s) * float(rate))
			var swap: RaceState = before
			before = after
			after = swap
		for index: int in 4:
			var ok: bool = forward[index] <= CAP and way[index] <= CAP + EPS
			failures += 0 if ok else 1
			print("RACE_SPEED rate=%d slot=%d max_forward=%s max_way=%s ok=%s" % [rate, index,
					forward[index], way[index], ok])
	print("RACE_SPEED_SUMMARY failures=%d" % failures)
	quit(0 if failures == 0 else 1)
