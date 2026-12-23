extends SceneTree
## Probe of the independent reviewer of task 01-collision-recovery. Evidence only: it is not
## part of the project and no suite reads it. Run from the repository root:
## tools/dev/godot --headless -s
##   res://development/autonomy/evidence/REV-01-collision-recovery/reviewer_probe.gd
##
## (1) The swept collision of `MovementIntegrator.step_on_course` against a third method that
## is neither the slab test of `HazardField` nor the midpoint method of the builder's suite:
## the resting boxes of racer and proxy are tested at 201 evenly spaced moments of every tick.
## (2) The ticks of the three recoveries against numbers that the reviewer derived by hand from
## 01 "Baseline movement" (0.35 s, 1.2 s, 1.5 s, 0.75 s, coyote 0.08 s) for 60 and 120 ticks
## per second.

const RATES: PackedInt32Array = [60, 120]
const CASES: int = 2000
const SAMPLES: int = 200
const WINDOW_SECONDS: float = 0.05
const HIT: int = MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
const HARM: int = HIT | MovementIntegrator.FELL
const OBSTACLES: String = "res://resources/obstacles/"
## Derived by hand: the racer runs 1 s and half a tick to the proxy (tick T = rate); a hit is
## in tick T, a recovery of R ticks ends in tick T + R, the protection of P ticks in tick
## T + R + P. A fall is declared `coyote` ticks after the ground is lost in tick T.
const EXPECTED: Dictionary = {
	60: {
		"minor": {"left": [], "harm": [60], "recovered": [81], "unprotected": [126]},
		"major": {"left": [], "harm": [60], "recovered": [132], "unprotected": [177]},
		"fall": {"left": [60], "harm": [65], "recovered": [155], "unprotected": [200]},
	},
	120: {
		"minor": {"left": [], "harm": [120], "recovered": [162], "unprotected": [252]},
		"major": {"left": [], "harm": [120], "recovered": [264], "unprotected": [354]},
		"fall": {"left": [120], "harm": [130], "recovered": [310], "unprotected": [400]},
	},
}

var _failures: int = 0


func _init() -> void:
	for rate: int in RATES:
		_sweep_probe(rate)
		_recovery_probe(rate)
	print("PROBE_RESULT failures=%d" % _failures)
	quit(1 if _failures > 0 else 0)


func _simulation(rate: int) -> SimulationConfig:
	var simulation: SimulationConfig = (load("res://resources/movement/simulation_config.tres")
			as SimulationConfig).duplicate() as SimulationConfig
	simulation.ticks_per_second = rate
	return simulation


func _config() -> MovementConfig:
	return load("res://resources/movement/movement_config.tres") as MovementConfig


func _expect(condition: bool, text: String) -> void:
	if not condition:
		_failures += 1
		print("PROBE_FAIL %s" % text)


func _sweep_probe(rate: int) -> void:
	var simulation: SimulationConfig = _simulation(rate)
	var config: MovementConfig = _config()
	var params: MovementParams = MovementParams.new(config, simulation)
	var integrator: MovementIntegrator = MovementIntegrator.new(params)
	var ground: GroundProfile = GroundProfile.new()
	var anchors: Array[RecoveryAnchor] = []
	var report: StepReport = StepReport.new()
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = 4242 + rate
	var window: int = roundi(WINDOW_SECONDS * float(rate))
	var hits: int = 0
	var clear: int = 0
	var missed: int = 0
	var false_hits: int = 0
	var grazing: int = 0
	var wrong_moment: int = 0
	var limit_hits: int = 0
	var lane_hits: int = 0
	var jump_hits: int = 0
	var course: MotionState = MotionState.new()
	var free: MotionState = MotionState.new()
	for case_index: int in CASES:
		var lane: int = generator.randi_range(0, params.lane_count - 1)
		free.reset_to_lane(lane, params.lane_center(lane))
		free.s = generator.randf_range(0.0, 50.0)
		# One case in four: speed cap, thinnest proxy and fastest proxy at once.
		var limits: bool = generator.randi_range(0, 3) == 0
		var speed: float = params.speed_cap
		if not limits:
			speed = generator.randf_range(0.0, params.speed_cap)
		free.forward_speed = speed
		var multiplier: float = speed / params.base_speed
		var motion: int = generator.randi_range(0, 3)
		var changing: bool = motion == 1 or motion == 3
		var jumping: bool = motion >= 2
		if changing:
			var direction: int = 1 if generator.randi_range(0, 1) == 0 else -1
			if not params.is_lane(lane + direction):
				direction = -direction
			free.lane_to = lane + direction
			free.lane_change_ticks_done = generator.randi_range(0, params.lane_change_ticks - 1)
			var share: float = (float(free.lane_change_ticks_done)
					/ float(params.lane_change_ticks))
			free.lateral = (params.lane_center(lane)
					+ (params.lane_center(lane + direction) - params.lane_center(lane)) * share)
		if jumping:
			var done: int = generator.randi_range(0, params.jump_air_ticks - 1)
			var air_share: float = float(done) / float(params.jump_air_ticks)
			free.mode = MotionState.Mode.AIRBORNE
			free.height = 4.0 * config.jump_apex_m * air_share * (1.0 - air_share)
			free.vertical_speed = params.jump_speed - float(done) * params.gravity_speed_step
		var thickness: float = 0.05
		if not limits and generator.randi_range(0, 1) == 0:
			thickness = generator.randf_range(0.05, 1.5)
		var against: float = 30.0
		if not limits:
			against = generator.randf_range(0.5, 30.0)
		var per_tick: float = against / float(rate)
		var first_tick: int = generator.randi_range(0, rate - window)
		var reach: float = (speed + against) * WINDOW_SECONDS
		var near: float = (free.s + 0.5 * params.racer_length
				+ generator.randf_range(-0.3, 0.2 + 1.1 * reach))
		var left: float = free.lateral + generator.randf_range(-2.5, 1.5)
		var bottom: float = 0.0
		if generator.randi_range(0, 1) == 0:
			bottom = generator.randf_range(0.0, 2.0)
		var proxy: CollisionProxy = CollisionProxy.new()
		proxy.id = 7
		var tags: Array[StringName] = [CollisionProxy.TAG_BLOCKS]
		proxy.tags = tags
		# The drawn box is the box of the first tick of the case: the schedule starts at tick 0
		# and moves the box `per_tick` towards the racer in every tick of its one second.
		proxy.s_min = near + per_tick * float(first_tick)
		proxy.s_max = proxy.s_min + thickness
		proxy.lateral_min = left
		proxy.lateral_max = left + generator.randf_range(0.05, 2.5)
		proxy.height_min = bottom
		proxy.height_max = bottom + generator.randf_range(0.05, 3.0)
		var plan: ProxySchedule = ProxySchedule.new()
		plan.start_seconds = 0.0
		plan.travel_seconds = 1.0
		plan.delta_s = -against
		plan.returns = false
		proxy.schedule = plan
		var listed: Array[CollisionProxy] = [proxy]
		var field: HazardField = HazardField.new(listed, simulation)
		if case_index == 0:
			_expect(field.problems().is_empty(), "problems of the first field: %s"
					% str(field.problems()))
		course.copy_from(free)
		var decided: bool = false
		for index: int in window:
			var tick: int = first_tick + index
			var from: PackedFloat64Array = [free.s, free.lateral, free.height]
			var input: InputFrame = InputFrame.create(tick, 0, 0)
			integrator.step(free, input, multiplier, ground)
			var to: PackedFloat64Array = [free.s, free.lateral, free.height]
			var face: float = proxy.s_min - per_tick * float(tick)
			var sampled: float = _sampled_entry(from, to, face, per_tick, proxy, params)
			var events: int = integrator.step_on_course(course, input, multiplier, tick, field,
					anchors, report)
			var hit: bool = (events & HIT) != 0
			if sampled < 0.0 and not hit:
				continue
			decided = true
			if not hit:
				missed += 1
			elif sampled < 0.0:
				# A contact shorter than one sample: look just behind the reported moment.
				var behind: float = report.contact_fraction + 0.0000001
				if behind <= 1.0 and _overlap_at(behind, from, to, face, per_tick, proxy, params):
					grazing += 1
				else:
					false_hits += 1
			else:
				hits += 1
				limit_hits += 1 if limits else 0
				lane_hits += 1 if changing else 0
				jump_hits += 1 if jumping else 0
				var late: float = sampled - report.contact_fraction
				if late < -0.000000001 or late > 1.0 / float(SAMPLES) + 0.000000001:
					wrong_moment += 1
			break
		if not decided:
			clear += 1
	print("PROBE sweep rate=%d cases=%d hits=%d clear=%d missed=%d false_hits=%d grazing=%d "
			% [rate, CASES, hits, clear, missed, false_hits, grazing]
			+ "wrong_moment=%d limit_hits=%d lane_hits=%d jump_hits=%d"
			% [wrong_moment, limit_hits, lane_hits, jump_hits])
	_expect(missed == 0, "sweep, rate %d: sampled overlaps without a reported hit: %d"
			% [rate, missed])
	_expect(false_hits == 0, "sweep, rate %d: reported hits without an overlap: %d"
			% [rate, false_hits])
	_expect(wrong_moment == 0, "sweep, rate %d: hits at another moment than sampled: %d"
			% [rate, wrong_moment])
	_expect(hits >= 300 and clear >= 300 and limit_hits >= 50 and lane_hits >= 100
			and jump_hits >= 100, "sweep, rate %d: the cases cover too little" % rate)


## The first of `SAMPLES` + 1 evenly spaced moments of a tick at which the resting boxes
## overlap, or -1.0.
func _sampled_entry(from: PackedFloat64Array, to: PackedFloat64Array, face: float,
		per_tick: float, proxy: CollisionProxy, params: MovementParams) -> float:
	var half_length: float = 0.5 * params.racer_length
	var thickness: float = proxy.s_max - proxy.s_min
	if maxf(from[0], to[0]) + half_length <= face - per_tick:
		return -1.0
	if minf(from[0], to[0]) - half_length >= face + thickness:
		return -1.0
	for sample: int in SAMPLES + 1:
		var moment: float = float(sample) / float(SAMPLES)
		if _overlap_at(moment, from, to, face, per_tick, proxy, params):
			return moment
	return -1.0


## True if the standing racer volume and the box of the proxy overlap at one moment of a tick.
func _overlap_at(moment: float, from: PackedFloat64Array, to: PackedFloat64Array, face: float,
		per_tick: float, proxy: CollisionProxy, params: MovementParams) -> bool:
	var s: float = from[0] + (to[0] - from[0]) * moment
	var lateral: float = from[1] + (to[1] - from[1]) * moment
	var height: float = from[2] + (to[2] - from[2]) * moment
	var near: float = face - per_tick * moment
	var far: float = near + (proxy.s_max - proxy.s_min)
	if s + 0.5 * params.racer_length <= near or s - 0.5 * params.racer_length >= far:
		return false
	if (lateral + 0.5 * params.racer_width <= proxy.lateral_min
			or lateral - 0.5 * params.racer_width >= proxy.lateral_max):
		return false
	return height + params.standing_height > proxy.height_min and height < proxy.height_max


func _recovery_probe(rate: int) -> void:
	var kinds: PackedStringArray = ["minor", "major", "fall"]
	for kind: String in kinds:
		var simulation: SimulationConfig = _simulation(rate)
		var params: MovementParams = MovementParams.new(_config(), simulation)
		var integrator: MovementIntegrator = MovementIntegrator.new(params)
		var report: StepReport = StepReport.new()
		var state: MotionState = MotionState.new()
		var lane: int = params.middle_lane()
		var center: float = params.lane_center(lane)
		state.reset_to_lane(lane, center)
		state.forward_speed = params.base_speed
		var step: float = params.base_speed / float(rate)
		var arrive: float = float(rate) + 0.5
		var anchors: Array[RecoveryAnchor] = []
		var proxy: CollisionProxy = null
		if kind == "fall":
			var gap: CollisionProxy = load(OBSTACLES + "gap.tres") as CollisionProxy
			proxy = gap.placed(9, step * arrive - gap.s_min, center)
			anchors.append(RecoveryAnchor.create(0, proxy.s_min - 12.0, lane))
		elif kind == "minor":
			var low: CollisionProxy = load(OBSTACLES + "low_barricade.tres") as CollisionProxy
			proxy = low.placed(9, 0.5 * params.racer_length + step * arrive - low.s_min, center)
		else:
			var block: CollisionProxy = load(OBSTACLES + "full_blocker.tres") as CollisionProxy
			proxy = block.placed(9, 0.5 * params.racer_length + step * arrive - block.s_min,
					center)
			proxy.tags.append(CollisionProxy.TAG_MAJOR)
		var listed: Array[CollisionProxy] = [proxy]
		var field: HazardField = HazardField.new(listed, simulation)
		var left: Array = []
		var harm: Array = []
		var recovered: Array = []
		var unprotected: Array = []
		var s_after_harm: float = -1.0
		var lane_when_recovered: int = -1
		for tick: int in 11 * rate:
			var events: int = integrator.step_on_course(state, InputFrame.create(tick, 0, 0), 1.0,
					tick, field, anchors, report)
			if (events & MovementIntegrator.LEFT_GROUND) != 0:
				left.append(tick)
			if (events & HARM) != 0:
				harm.append(tick)
				s_after_harm = state.s
			if (events & MovementIntegrator.RECOVERY_ENDED) != 0:
				recovered.append(tick)
				lane_when_recovered = state.lane_from
			if (events & MovementIntegrator.PROTECTION_ENDED) != 0:
				unprotected.append(tick)
		var wanted: Dictionary = EXPECTED[rate][kind]
		var ticks_match: bool = (left == wanted["left"] and harm == wanted["harm"]
				and recovered == wanted["recovered"] and unprotected == wanted["unprotected"])
		print("PROBE recovery rate=%d kind=%s left=%s harm=%s recovered=%s unprotected=%s "
				% [rate, kind, left, harm, recovered, unprotected]
				+ "lane_when_recovered=%d s_after_harm=%s final_s=%s final_speed=%s match=%s"
				% [lane_when_recovered, s_after_harm, state.s, state.forward_speed, ticks_match])
		_expect(ticks_match, "recovery %s, rate %d: ticks differ from %s" % [kind, rate, wanted])
		_expect(state.forward_speed == params.base_speed and not state.is_protected()
				and state.s > proxy.s_max + 50.0,
				"recovery %s, rate %d: the racer did not run on" % [kind, rate])
		if kind == "major":
			_expect(lane_when_recovered == lane - 1,
					"major, rate %d: the racer did not stand up beside the blocker" % rate)
			_expect(absf(s_after_harm + 0.5 * params.racer_length - proxy.s_min) < 0.000001,
					"major, rate %d: the racer does not rest on the face of the blocker" % rate)
		if kind == "fall":
			_expect(s_after_harm == anchors[0].s and s_after_harm <= proxy.s_min,
					"fall, rate %d: the racer is not at the anchor behind the gap" % rate)
