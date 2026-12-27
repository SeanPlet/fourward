extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite): one racer per lane, rate and pilot
## setting runs the greybox course from its start to its finish gate, driven by the written-out
## tests/race/recording_pilot.gd; in every tick the original pilot (original_recording_pilot.gd,
## the code at HEAD) is asked too, with the same state. Prints the ticks, the presses and the
## ticks in which the two answers differ, and the time of each pilot.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/pilot_probe.gd

const Kit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")
const Original := preload(
		"res://development/autonomy/evidence/03-test-time-budget/original_recording_pilot.gd")
const SEED: int = 4242
## dodge, wander, hop, home lane, ignored ids.
const SETTINGS: Array[Array] = [
	[0.0, 0.0, 0.0, -1, []],
	[0.5, 0.3, 0.3, 2, []],
	[0.8, 0.6, 0.2, 0, [12, 142]],
]


func _initialize() -> void:
	var ticks: int = 0
	var presses: int = 0
	var differ: int = 0
	var new_usec: int = 0
	var old_usec: int = 0
	for rate: int in Kit.RATES:
		var course: RaceCourse = Kit.load_course()
		var simulation: SimulationConfig = Kit.load_simulation(rate)
		var params: MovementParams = MovementParams.new(Kit.load_movement(), simulation)
		var integrator: MovementIntegrator = MovementIntegrator.new(params)
		var field: HazardField = HazardField.new(course.build_proxies(), simulation)
		for setting: Array in SETTINGS:
			for lane: int in params.lane_count:
				var pilot: Pilot = Pilot.new(course, params, SEED + lane)
				var original: Original = Original.new(course, params, SEED + lane)
				for each: Variant in [pilot, original]:
					each.dodge_share = setting[0]
					each.wander_share = setting[1]
					each.hop_share = setting[2]
					each.home_lane = setting[3]
					each.ignored = PackedInt32Array(setting[4])
				var state: MotionState = MotionState.new()
				state.reset_to_lane(lane, params.lane_center(lane))
				state.forward_speed = params.base_speed
				var report: StepReport = StepReport.new()
				var tick: int = 0
				while state.s < course.finish_s and tick < 200 * rate:
					var before: int = Time.get_ticks_usec()
					var pressed: int = pilot.decide(state)
					var between: int = Time.get_ticks_usec()
					var asked: int = original.decide(state)
					old_usec += Time.get_ticks_usec() - between
					new_usec += between - before
					differ += 1 if pressed != asked else 0
					presses += 1 if pressed != 0 else 0
					integrator.step_on_course(state, InputFrame.create(tick, pressed, 0), 1.0, tick,
							field, course.anchors, report, null)
					tick += 1
				ticks += tick
	print("PILOT_PROBE ticks=%d presses=%d differing_ticks=%d new_pilot_msec=%d old_pilot_msec=%d"
			% [ticks, presses, differ, new_usec / 1000, old_usec / 1000])
	quit(0 if differ == 0 else 1)
