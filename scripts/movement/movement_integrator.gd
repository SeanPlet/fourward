class_name MovementIntegrator
extends RefCounted
## Moves one racer by one tick in track-local coordinates (docs/TECHNICAL_PLAN.md TD-004,
## TD-005): automatic forward motion, lane changes, jump and slide, on one route and without
## hazards. No node, no clock and no random source: equal state, input, multiplier and ground
## give equal results.
##
## One tick: (A) a slide that has made all its ticks ends; (B) presses are latched; (C) the
## actions that the motion state accepts start; (D) the racer moves; (E) landing, loss of
## ground and the end of a lane change are resolved; (F) kept presses age. The table of the
## actions that each state accepts is in docs/ARCHITECTURE.md section 4.

## What happened in a tick. `step` returns a combination of these bits.
const JUMP_STARTED: int = 1 << 0
const LANDED: int = 1 << 1
const LEFT_GROUND: int = 1 << 2
const SLIDE_STARTED: int = 1 << 3
const SLIDE_ENDED: int = 1 << 4
const LANE_CHANGE_STARTED: int = 1 << 5
const LANE_CHANGE_COMPLETED: int = 1 << 6

## A numerical tolerance in metres, not a tunable: a descending racer this close to the surface
## has landed. The samples of a jump carry rounding errors of about 1e-15 m, and without the
## tolerance such an error could move a landing by one tick.
const LANDING_TOLERANCE: float = 0.000000001

var _params: MovementParams = null


func _init(params: MovementParams) -> void:
	_params = params


func get_params() -> MovementParams:
	return _params


## Advances `state` by exactly one tick. `speed_multiplier` is the strongest active speed
## multiplier (01): 1.0 is the base speed; the effective speed never exceeds the speed cap, and
## a multiplier that is negative or not a number counts as zero.
## `LANE_LEFT` together with `LANE_RIGHT` in one tick cancel. `JUMP` and `JUMP_CONTEXT` are one
## jump request. `input.held` is not read by the movement of Phase 01.
func step(state: MotionState, input: InputFrame, speed_multiplier: float,
		ground: GroundProfile) -> int:
	var events: int = 0
	# (A)
	if state.mode == MotionState.Mode.SLIDING and state.slide_ticks_left <= 0:
		events |= _end_slide(state)
	# (B)
	var lane_direction: int = 0
	var left: bool = input.has_pressed(InputFrame.LANE_LEFT)
	var right: bool = input.has_pressed(InputFrame.LANE_RIGHT)
	if left != right:
		lane_direction = 1 if right else -1
	if input.has_pressed(InputFrame.JUMP | InputFrame.JUMP_CONTEXT):
		state.jump_buffer_ticks_left = _params.jump_buffer_ticks + 1
	if input.has_pressed(InputFrame.SLIDE):
		state.slide_buffer_ticks_left = _params.slide_buffer_ticks + 1
	# (C)
	if lane_direction != 0:
		events |= _press_lane(state, lane_direction)
	events |= _try_jump(state)
	events |= _try_slide(state)
	if state.coyote_ticks_left > 0:
		state.coyote_ticks_left -= 1
	# (D)
	_move_forward(state, speed_multiplier)
	events |= _move_lateral(state)
	var was_airborne: bool = state.mode == MotionState.Mode.AIRBORNE
	var previous_height: float = state.height
	if was_airborne:
		state.height += state.vertical_speed * _params.tick_seconds - _params.gravity_height_step
		state.vertical_speed -= _params.gravity_speed_step
	elif state.mode == MotionState.Mode.SLIDING:
		state.slide_ticks_left -= 1
	# (E)
	var on_ground: bool = ground.has_ground(state.route_id, state.s, state.lateral)
	if was_airborne:
		if (on_ground and state.vertical_speed <= 0.0 and previous_height >= 0.0
				and state.height <= LANDING_TOLERANCE):
			state.height = 0.0
			state.vertical_speed = 0.0
			state.mode = MotionState.Mode.GROUNDED
			state.coyote_ticks_left = 0
			events |= LANDED
			# A kept jump press jumps on the landing tick.
			events |= _try_jump(state)
	elif not on_ground:
		events |= _leave_ground(state)
	# (F)
	if state.jump_buffer_ticks_left > 0:
		state.jump_buffer_ticks_left -= 1
	if state.slide_buffer_ticks_left > 0:
		state.slide_buffer_ticks_left -= 1
	return events


## Starts a lane change, or queues one behind the running change. A press that can do neither
## (no such lane, queue at its cap) is dropped.
func _press_lane(state: MotionState, direction: int) -> int:
	if not state.is_changing_lane():
		var target: int = state.lane_from + direction
		if not _params.is_lane(target):
			return 0
		state.lane_to = target
		state.lane_change_ticks_done = 0
		return LANE_CHANGE_STARTED
	if state.queued_shift_count >= _params.max_queued_lane_shifts:
		return 0
	var final_lane: int = state.lane_to + direction
	for index: int in state.queued_shift_count:
		final_lane += 1 if (state.queued_shift_bits & (1 << index)) != 0 else -1
	if not _params.is_lane(final_lane):
		return 0
	if direction > 0:
		state.queued_shift_bits |= 1 << state.queued_shift_count
	state.queued_shift_count += 1
	return 0


## A kept jump press starts a jump from the ground, out of a slide, or within coyote time.
func _try_jump(state: MotionState) -> int:
	if state.jump_buffer_ticks_left <= 0:
		return 0
	if state.mode == MotionState.Mode.AIRBORNE and state.coyote_ticks_left <= 0:
		return 0
	var events: int = JUMP_STARTED
	if state.mode == MotionState.Mode.SLIDING:
		events |= _end_slide(state)
	state.mode = MotionState.Mode.AIRBORNE
	state.vertical_speed = _params.jump_speed
	state.jump_buffer_ticks_left = 0
	state.coyote_ticks_left = 0
	return events


## A kept slide press starts a slide from the ground.
func _try_slide(state: MotionState) -> int:
	if state.slide_buffer_ticks_left <= 0 or state.mode != MotionState.Mode.GROUNDED:
		return 0
	state.mode = MotionState.Mode.SLIDING
	state.low_profile = true
	state.slide_ticks_left = _params.slide_ticks
	state.slide_buffer_ticks_left = 0
	return SLIDE_STARTED


func _end_slide(state: MotionState) -> int:
	state.mode = MotionState.Mode.GROUNDED
	state.low_profile = false
	state.slide_ticks_left = 0
	return SLIDE_ENDED


func _leave_ground(state: MotionState) -> int:
	var events: int = LEFT_GROUND
	if state.mode == MotionState.Mode.SLIDING:
		events |= _end_slide(state)
	state.mode = MotionState.Mode.AIRBORNE
	state.vertical_speed = 0.0
	state.coyote_ticks_left = _params.coyote_ticks
	return events


## Eased approach to the target speed, without overshoot, and a hard cap on the result.
func _move_forward(state: MotionState, speed_multiplier: float) -> void:
	# A multiplier that is negative or not a number counts as zero: the comparison is false for
	# both, so neither can reach the position of the racer.
	var multiplier: float = speed_multiplier if speed_multiplier > 0.0 else 0.0
	var target: float = minf(_params.base_speed * multiplier, _params.speed_cap)
	var old_speed: float = clampf(state.forward_speed, 0.0, _params.speed_cap)
	var gap: float = target - old_speed
	var change: float = maxf(absf(gap) * _params.ease_fraction, _params.min_speed_step)
	var new_speed: float = target
	if gap > 0.0:
		new_speed = minf(old_speed + change, target)
	elif gap < 0.0:
		new_speed = maxf(old_speed - change, target)
	state.forward_speed = new_speed
	state.s += 0.5 * (old_speed + new_speed) * _params.tick_seconds


## One tick of a running lane change. The lateral position is computed from the two lane
## centres and the tick count, never accumulated, so it ends exactly on the target centre.
func _move_lateral(state: MotionState) -> int:
	if not state.is_changing_lane():
		return 0
	state.lane_change_ticks_done += 1
	var target_lateral: float = _params.lane_center(state.lane_to)
	if state.lane_change_ticks_done < _params.lane_change_ticks:
		var start_lateral: float = _params.lane_center(state.lane_from)
		var progress: float = (float(state.lane_change_ticks_done)
				/ float(_params.lane_change_ticks))
		state.lateral = start_lateral + (target_lateral - start_lateral) * progress
		return 0
	state.lateral = target_lateral
	state.lane_from = state.lane_to
	state.lane_change_ticks_done = 0
	var events: int = LANE_CHANGE_COMPLETED
	if state.queued_shift_count > 0:
		var direction: int = 1 if (state.queued_shift_bits & 1) != 0 else -1
		state.queued_shift_bits >>= 1
		state.queued_shift_count -= 1
		state.lane_to = state.lane_from + direction
		events |= LANE_CHANGE_STARTED
	return events
