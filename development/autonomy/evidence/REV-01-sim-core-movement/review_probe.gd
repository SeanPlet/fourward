extends SceneTree
## Independent probe of the reviewer (REV-01-sim-core-movement). It steps the integrator of the
## reviewed snapshot at 60 and at 120 ticks per second and prints what it measures against the
## numbers of 01 "Baseline movement", which are written here as literals on purpose: the probe
## does not use the builder's test fixture or its tables. It writes no file.
## Run: tools/dev/godot --headless -s
##   res://development/autonomy/evidence/REV-01-sim-core-movement/review_probe.gd

const SIM_PATH: String = "res://resources/movement/simulation_config.tres"
const MOVE_PATH: String = "res://resources/movement/movement_config.tres"
const EDGE_M: float = 6.0
const LANE_WIDTH_M: float = 2.2
const BASE_MPS: float = 12.0
const CAP_MPS: float = 18.0


class EdgeGround extends GroundProfile:
	var edge_s: float = 0.0

	func has_ground(_route_id: int, s: float, _lateral: float) -> bool:
		return s < edge_s


func _init() -> void:
	for rate: int in [60, 120]:
		_probe(rate)
	print("REVIEW_PROBE_DONE")
	quit(0)


func _start(params: MovementParams, lane: int, moving: bool) -> MotionState:
	var st: MotionState = MotionState.new()
	st.reset_to_lane(lane, params.lane_center(lane))
	if moving:
		st.forward_speed = params.base_speed
	return st


func _step(integ: MovementIntegrator, st: MotionState, tick: int, pressed: int,
		ground: GroundProfile, multiplier: float = 1.0) -> int:
	return integ.step(st, InputFrame.create(tick, pressed, 0), multiplier, ground)


func _probe(rate: int) -> void:
	var sim: SimulationConfig = (load(SIM_PATH) as SimulationConfig).duplicate() as SimulationConfig
	sim.ticks_per_second = rate
	var cfg: MovementConfig = load(MOVE_PATH) as MovementConfig
	var params: MovementParams = MovementParams.new(cfg, sim)
	var integ: MovementIntegrator = MovementIntegrator.new(params)
	var flat: GroundProfile = GroundProfile.new()
	var mid: int = params.middle_lane()
	var lane_ticks: int = sim.seconds_to_ticks(0.16)
	var slide_ticks: int = sim.seconds_to_ticks(0.7)
	var buffer_ticks: int = sim.seconds_to_ticks(0.10)
	var coyote_ticks: int = sim.seconds_to_ticks(0.08)
	var both: int = InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT
	print("--- rate=%d derived: lane=%d slide=%d buffer=%d coyote=%d lanes=%d mid=%d" % [rate,
			lane_ticks, slide_ticks, buffer_ticks, coyote_ticks, params.lane_count, mid])

	# 1. One lane change: ticks, distance, monotonic, no overshoot.
	var st: MotionState = _start(params, mid, true)
	var start_lateral: float = st.lateral
	var previous: float = st.lateral
	var steady: bool = true
	var completed_at: int = -1
	for tick: int in lane_ticks * 3:
		var ev1: int = _step(integ, st, tick, InputFrame.LANE_RIGHT if tick == 0 else 0, flat)
		if st.lateral < previous or st.lateral > start_lateral + LANE_WIDTH_M + 0.000000001:
			steady = false
		previous = st.lateral
		if completed_at < 0 and (ev1 & MovementIntegrator.LANE_CHANGE_COMPLETED) != 0:
			completed_at = tick
	print("lane_change ticks=%d expected=%d moved=%.12f monotonic_no_overshoot=%s" % [
			completed_at + 1, lane_ticks, st.lateral - start_lateral, steady])

	# 2. Three presses in three ticks from lane 0: the second is queued, the third dropped.
	st = _start(params, 0, true)
	var completions: PackedInt32Array = PackedInt32Array()
	for tick: int in lane_ticks * 5:
		var ev2: int = _step(integ, st, tick, InputFrame.LANE_RIGHT if tick < 3 else 0, flat)
		if (ev2 & MovementIntegrator.LANE_CHANGE_COMPLETED) != 0:
			completions.append(tick)
	print("three_presses final_lane=%d completion_ticks=%s expected=[%d, %d] off_centre=%.12f" % [
			st.lane_from, completions, lane_ticks - 1, lane_ticks * 2 - 1,
			st.lateral - params.lane_center(2)])

	# 3. A press outward in the last lane.
	st = _start(params, params.lane_count - 1, true)
	var outer_events: int = 0
	for tick: int in lane_ticks * 2:
		outer_events |= _step(integ, st, tick, InputFrame.LANE_RIGHT if tick == 0 else 0, flat)
	print("outer_lane events=%d lane=%d lateral=%.9f" % [outer_events, st.lane_from, st.lateral])

	# 4. A lane change started in the air.
	st = _start(params, mid, true)
	var air_completed: int = -1
	var mode_then: int = -1
	for tick: int in lane_ticks * 3:
		var pressed4: int = 0
		if tick == 0:
			pressed4 = InputFrame.JUMP
		elif tick == 2:
			pressed4 = InputFrame.LANE_LEFT
		var ev4: int = _step(integ, st, tick, pressed4, flat)
		if air_completed < 0 and (ev4 & MovementIntegrator.LANE_CHANGE_COMPLETED) != 0:
			air_completed = tick
			mode_then = st.mode
	print("airborne_change completed_tick=%d expected=%d mode_then=%d (1 is AIRBORNE) lane=%d" % [
			air_completed, 2 + lane_ticks - 1, mode_then, st.lane_from])

	# 5. Jump: apex and landing tick.
	st = _start(params, mid, true)
	var apex: float = 0.0
	var landed_at: int = -1
	for tick: int in rate * 2:
		var ev5: int = _step(integ, st, tick, InputFrame.JUMP if tick == 0 else 0, flat)
		apex = maxf(apex, st.height)
		if (ev5 & MovementIntegrator.LANDED) != 0:
			landed_at = tick
			break
	print("jump apex=%.12f error_to_1.5=%.12f landing_tick=%d air_seconds=%.6f" % [apex,
			apex - 1.5, landed_at, float(landed_at + 1) / float(rate)])

	# 6. Jump buffer: which presses k ticks before the landing tick jump on the landing tick.
	var buffered: PackedInt32Array = PackedInt32Array()
	for k: int in buffer_ticks + 3:
		st = _start(params, mid, true)
		var ev6: int = 0
		for tick: int in landed_at + 1:
			var pressed6: int = 0
			if tick == 0 or tick == landed_at - k:
				pressed6 = InputFrame.JUMP
			ev6 = _step(integ, st, tick, pressed6, flat)
		var wanted: int = MovementIntegrator.JUMP_STARTED | MovementIntegrator.LANDED
		if (ev6 & wanted) == wanted:
			buffered.append(k)
	print("buffer presses_k_before_landing_that_jump=%s expected 0..%d" % [buffered, buffer_ticks])

	# 7. Coyote time: which presses j ticks after the tick of the edge jump.
	var gap: EdgeGround = EdgeGround.new()
	gap.edge_s = EDGE_M
	st = _start(params, mid, true)
	var left_at: int = -1
	for tick: int in rate * 2:
		if (_step(integ, st, tick, 0, gap) & MovementIntegrator.LEFT_GROUND) != 0:
			left_at = tick
			break
	var coyote: PackedInt32Array = PackedInt32Array()
	for j: int in range(1, coyote_ticks + 4):
		st = _start(params, mid, true)
		var ev7: int = 0
		for tick: int in left_at + j + 1:
			ev7 = _step(integ, st, tick, InputFrame.JUMP if tick == left_at + j else 0, gap)
		if (ev7 & MovementIntegrator.JUMP_STARTED) != 0:
			coyote.append(j)
	print("coyote edge_tick=%d presses_j_after_edge_that_jump=%s expected 1..%d" % [left_at,
			coyote, coyote_ticks])

	# 8. Slide: states in low profile.
	st = _start(params, mid, true)
	var low_states: int = 0
	for tick: int in slide_ticks * 3:
		_step(integ, st, tick, InputFrame.SLIDE if tick == 0 else 0, flat)
		if st.low_profile:
			low_states += 1
	print("slide low_states=%d expected=%d" % [low_states, slide_ticks])

	# 9. Speed from rest.
	st = _start(params, mid, false)
	var last_speed: float = 0.0
	var never_falls: bool = true
	var rises_until_reached: bool = true
	var overshoot: bool = false
	var reached_at: int = -1
	for tick: int in rate * 6:
		_step(integ, st, tick, 0, flat)
		if st.forward_speed > BASE_MPS:
			overshoot = true
		if st.forward_speed < last_speed:
			never_falls = false
		if reached_at < 0 and st.forward_speed <= last_speed:
			rises_until_reached = false
		if reached_at < 0 and st.forward_speed == BASE_MPS:
			reached_at = tick
		last_speed = st.forward_speed
	print("from_rest reached_12_at_tick=%d (%.4f s) strictly_rising_until_then=%s never_falls=%s overshoot=%s" % [
			reached_at, float(reached_at + 1) / float(rate), rises_until_reached, never_falls,
			overshoot])

	# 10. Seeded random multipliers for 60 seconds.
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = 987654321 + rate
	st = _start(params, mid, true)
	var top: float = 0.0
	var multiplier: float = 1.0
	var above_cap: int = 0
	for tick: int in rate * 60:
		if generator.randi_range(0, 9) == 0:
			multiplier = generator.randf_range(-1.0, 50.0)
		_step(integ, st, tick, 0, flat, multiplier)
		top = maxf(top, st.forward_speed)
		if st.forward_speed > CAP_MPS:
			above_cap += 1
	print("random_multipliers highest_speed=%.12f ticks_above_18=%d" % [top, above_cap])

	# 11. Distance in 10 seconds at constant speed: base speed, then the cap.
	st = _start(params, mid, true)
	for tick: int in rate * 10:
		_step(integ, st, tick, 0, flat)
	var capped: MotionState = _start(params, mid, true)
	capped.forward_speed = CAP_MPS
	for tick: int in rate * 10:
		_step(integ, capped, tick, 0, flat, CAP_MPS / BASE_MPS)
	print("distance_10s base=%.12f error=%.12f cap=%.12f error=%.12f" % [st.s, st.s - 120.0,
			capped.s, capped.s - 180.0])

	# 12. Opposite lane presses in one tick.
	st = _start(params, mid, true)
	var both_events: int = 0
	for tick: int in lane_ticks * 2:
		both_events |= _step(integ, st, tick, both if tick == 0 else 0, flat)
	print("opposite_presses events=%d lane=%d (start %d) lateral=%.9f" % [both_events,
			st.lane_from, mid, st.lateral])

	# 13. The same scripted minute twice: equal hashes.
	var first_hash: String = _scripted_minute(integ, params, rate, flat)
	var second_hash: String = _scripted_minute(integ, params, rate, flat)
	print("scripted_minute hash_1=%s hash_2=%s equal=%s" % [first_hash, second_hash,
			first_hash == second_hash])


func _scripted_minute(integ: MovementIntegrator, params: MovementParams, rate: int,
		ground: GroundProfile) -> String:
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = 13579 + rate
	var st: MotionState = _start(params, params.middle_lane(), false)
	var actions: PackedInt64Array = PackedInt64Array([InputFrame.LANE_LEFT, InputFrame.LANE_RIGHT,
			InputFrame.JUMP, InputFrame.SLIDE, InputFrame.JUMP_CONTEXT])
	for tick: int in rate * 60:
		var pressed: int = 0
		if generator.randi_range(0, 11) == 0:
			pressed = actions[generator.randi_range(0, actions.size() - 1)]
		_step(integ, st, tick, pressed, ground, 1.0 + 0.5 * float((tick / rate) % 2))
	return SimHash.to_hex(st.state_hash())
