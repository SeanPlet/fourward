class_name MovementIntegrator
extends RefCounted
## Moves one racer by one tick in track-local coordinates (docs/TECHNICAL_PLAN.md TD-004,
## TD-005, TD-031): automatic forward motion, lane changes, jump and slide, and on a course the
## swept collision against its proxies with the three recoveries. No node, no clock, no physics
## engine and no random source: equal state, input, multiplier, tick and proxies give equal
## results. A step reads the state of one racer only, so racers never block each other.
##
## One tick: (A) a slide that has made all its ticks ends; (B) presses are latched; (C) the
## actions that the motion state accepts start; (D) the racer moves, and on a course its
## volume is swept against the solid proxies; (E) landing, loss of ground, the end of a lane
## change and a fall are resolved; (F) kept presses age, and a recovery or the protection
## after it runs down. The table of the actions that each state accepts and the rules of hits
## and recoveries are in docs/ARCHITECTURE.md sections 4.12 and 4.14.
##
## Marked launches (TD-050, section 4.25): a racer on the ground stands on the surface of a ramp
## of its `GroundProfile` while it is on one, and takes off when it runs over the lip; leaving a
## ramp sideways it leaves the ground, as at a drop. A racer in the air lands on a ramp it comes
## down on. Where a route has no ramp the movement is that of Phase 01, to the bit.
##
## Routes (TD-057, section 4.26): with a `RouteNetwork` every lane rule uses the lanes of the route
## that the racer is on, so a lane change stops at the edges of its route, and a racer that crosses
## the point of a connector in its lane after the move of (D), that started the tick on or above
## the surface and is not waiting in a recovery, goes on along the target route in the same tick:
## its position along the route is re-based, its lateral position and lanes move by the shift of
## the lane map (it keeps its place in the world), queued lane shifts that would leave the new
## route are dropped, and at a drop its height is re-based by the drop height and it is in the
## air. The route change comes before the landing of (E): a racer whose jump comes down in that
## tick lands on the new route, or flies on above the route below a drop. A racer that is below
## the surface, falling where it lost the ground, takes no connector. Beyond the end of a branch
## there is no ground. Without a network, or on a course of one route, the movement is the one
## before, to the bit.
##
## Rails (TD-058, section 4.27): with a `RailField` and the `GrindState` of the racer, a racer on
## the ground or in the air that is inside the entry volume of a rail of its route after the move
## of (D), not rising and fast enough (`RailField.entry`), snaps on to that rail: its mode is
## `GRINDING` and the state names the rail. On a rail it moves forward at most at the cap of the
## rail, on the line and at the height of the rail, and (E) is not asked: the rail carries it over
## a gap. No jump and no slide starts there. A `JUMP_CONTEXT` press is the grind hop: the racer
## leaves the rail upwards with the speed of a jump. A lane press starts a transfer to the
## neighbouring rail if the racer is inside the window of a marked transfer in that direction, and
## does nothing otherwise; the transfer is the lane change of the movement, at the end of which
## the racer is on the other rail. At the designated end the racer leaves the rail: on to the
## ground if the rail ends on the surface, else into the air as at a drop. A hit knocks it off
## before the stumble or the crash. Without rails the movement is the one before, to the bit.

## What happened in a tick. A step returns a combination of these bits.
const JUMP_STARTED: int = 1 << 0
const LANDED: int = 1 << 1
const LEFT_GROUND: int = 1 << 2
const SLIDE_STARTED: int = 1 << 3
const SLIDE_ENDED: int = 1 << 4
const LANE_CHANGE_STARTED: int = 1 << 5
const LANE_CHANGE_COMPLETED: int = 1 << 6
## The racer volume met a solid proxy: a minor hit (stumble) or a major one (crash).
const HIT_MINOR: int = 1 << 7
const HIT_MAJOR: int = 1 << 8
## The racer fell where the course has no ground, and was placed at a recovery anchor.
const FELL: int = 1 << 9
## The recovery ran out in this tick; the protection after it starts.
const RECOVERY_ENDED: int = 1 << 10
## The protection ended in this tick: the racer overlaps no proxy.
const PROTECTION_ENDED: int = 1 << 11
## The racer ran over the lip of a ramp on the ground and took off in this tick (TD-050).
const LAUNCHED: int = 1 << 12
## The racer crossed a connector and is on another route (TD-057).
const ROUTE_CHANGED: int = 1 << 13
## Rails (TD-058). The racer snapped on to a rail.
const GRIND_STARTED: int = 1 << 14
## It left its rail at the designated end.
const GRIND_ENDED: int = 1 << 15
## It left its rail by a grind hop.
const GRIND_HOPPED: int = 1 << 16
## A lane press inside the window of a marked transfer started the move to the neighbouring rail.
const TRANSFER_STARTED: int = 1 << 17
## The lane change of a transfer completed: the racer is on the neighbouring rail.
const GRIND_TRANSFERRED: int = 1 << 18
## The hit of this tick knocked the racer off its rail (with `HIT_MINOR` or `HIT_MAJOR`).
const GRIND_LOST: int = 1 << 19
## A lane press towards a transfer of the rail came outside its window, and did nothing.
const TRANSFER_MISSED: int = 1 << 20

## A numerical tolerance in metres, not a tunable: a descending racer this close to the surface
## has landed. The samples of a jump carry rounding errors of about 1e-15 m, and without the
## tolerance such an error could move a landing by one tick.
const LANDING_TOLERANCE: float = 0.000000001
## A numerical tolerance in metres, not a tunable: for the safe placement after a crash, a
## proxy that is nearer than this to the racer volume along the route touches it. A racer that
## crashed head-on rests with its front on the face of the proxy, give or take a rounding
## error of about 1e-15 m, and that error must not decide whether the lane counts as free.
const PLACEMENT_TOLERANCE: float = 0.000000001

var _params: MovementParams = null
var _no_anchors: Array[RecoveryAnchor] = []
## The routes and connectors of the course, or null: one route with the lanes of the tunables.
var _network: RouteNetwork = null
## The lanes of the route of the racer that is being stepped: set at the start of a tick and at a
## route change, read by every lane rule.
var _lanes: int = 0
## The rails of the course, or null: a course without a rail.
var _rails: RailField = null


func _init(params: MovementParams, network: RouteNetwork = null,
		rails: RailField = null) -> void:
	_params = params
	_network = network
	_rails = rails
	_lanes = params.lane_count


func get_params() -> MovementParams:
	return _params


func get_network() -> RouteNetwork:
	return _network


func get_rails() -> RailField:
	return _rails


## Advances `state` by exactly one tick of free movement: no proxies, and a racer that runs
## off the ground of `ground` falls without end. `speed_multiplier` is the strongest active
## speed multiplier (01): 1.0 is the base speed; the effective speed never exceeds the speed
## cap, and a multiplier that is negative or not a number counts as zero.
## `LANE_LEFT` together with `LANE_RIGHT` in one tick cancel. `JUMP` and `JUMP_CONTEXT` are one
## jump request (the race takes a `JUMP_CONTEXT` press of a launch out of the input before the
## movement, docs/ARCHITECTURE.md section 4.10). `input.held` is not read by the movement. The
## ramps of `ground` are followed (`GroundProfile.set_ramps`).
func step(state: MotionState, input: InputFrame, speed_multiplier: float,
		ground: GroundProfile) -> int:
	return _advance(state, input, speed_multiplier, ground, 0, null, _no_anchors, null, ground,
			null)


## Advances `state` by exactly one tick on a course: the movement of `step`, with the racer
## volume swept against the proxies of `hazards` over the whole movement of tick `tick`. The
## course has ground everywhere except inside its gap proxies. A hit starts a minor or a major
## recovery; a racer that falls is placed at the last anchor of `anchors` that does not lie
## ahead of the place where it lost the ground. `report`, if given, is cleared and then filled
## with the proxy, the contact and the anchor of this tick. `ground`, if given, holds the ramps
## of the marked launches of the course; its `has_ground` is not asked. `grind`, if given, is the
## grind of this racer: with it and the rails of the integrator the racer snaps on to rails and
## rides them (TD-058); without it no rail exists for the racer.
func step_on_course(state: MotionState, input: InputFrame, speed_multiplier: float, tick: int,
		hazards: HazardField, anchors: Array[RecoveryAnchor], report: StepReport,
		ground: GroundProfile = null, grind: GrindState = null) -> int:
	if report != null:
		report.clear()
		report.tick = tick
	var events: int = _advance(state, input, speed_multiplier, null, tick, hazards, anchors,
			report, ground, grind)
	if report != null:
		report.events = events
	return events


## One tick. `ground` is null on a course and `hazards` is null in free movement; `surface`
## holds the ramps, or is null. This runs for every racer in every tick: the checks of the
## common tick are written out rather than called.
func _advance(state: MotionState, input: InputFrame, speed_multiplier: float,
		ground: GroundProfile, tick: int, hazards: HazardField,
		anchors: Array[RecoveryAnchor], report: StepReport, surface: GroundProfile,
		grind: GrindState) -> int:
	var events: int = 0
	if _network != null:
		var route_lanes: int = _network.lane_count(state.route_id)
		_lanes = route_lanes if route_lanes > 0 else _params.lane_count
	# The rail that the racer rides (TD-058), an index of `_rails`.
	var rail: int = RailField.NONE
	if state.mode == MotionState.Mode.GRINDING:
		if grind != null and _rails != null:
			rail = _rails.index_of(grind.rail_id)
		if rail == RailField.NONE:
			# No rail carries it, a state that no step makes: it falls.
			state.mode = MotionState.Mode.AIRBORNE
			state.vertical_speed = 0.0
	# (A)
	if state.mode == MotionState.Mode.SLIDING and state.slide_ticks_left <= 0:
		events |= _end_slide(state)
	# (B)
	var pressed: int = input.pressed
	var lane_direction: int = 0
	var left: bool = (pressed & InputFrame.LANE_LEFT) != 0
	var right: bool = (pressed & InputFrame.LANE_RIGHT) != 0
	if left != right:
		lane_direction = 1 if right else -1
	if (pressed & (InputFrame.JUMP | InputFrame.JUMP_CONTEXT)) != 0:
		state.jump_buffer_ticks_left = _params.jump_buffer_ticks + 1
	if (pressed & InputFrame.SLIDE) != 0:
		state.slide_buffer_ticks_left = _params.slide_buffer_ticks + 1
	# (C) No action starts in a recovery: a lane press is dropped, the other two are kept. On a
	# rail JUMP_CONTEXT is the grind hop, after which the racer is in the air; a lane press acts
	# only at a marked transfer, and no jump and no slide starts.
	if state.recovery_ticks_left <= 0:
		if rail != RailField.NONE and (pressed & InputFrame.JUMP_CONTEXT) != 0:
			events |= _hop(state, grind, report)
			rail = RailField.NONE
		if rail != RailField.NONE:
			if lane_direction != 0:
				events |= _press_transfer(state, grind, rail, lane_direction, report)
		else:
			if lane_direction != 0:
				events |= _press_lane(state, lane_direction)
			if state.jump_buffer_ticks_left > 0:
				events |= _try_jump(state)
			if state.slide_buffer_ticks_left > 0:
				events |= _try_slide(state)
	if state.coyote_ticks_left > 0:
		state.coyote_ticks_left -= 1
	# (D) The volume of this tick is fixed here: low for exactly the ticks of a slide.
	var start_s: float = state.s
	var start_lateral: float = state.lateral
	var start_height: float = state.height
	var low_volume: bool = state.low_profile
	var lane_before: int = state.lane_from
	var was_changing: bool = state.lane_to != lane_before
	var was_airborne: bool = state.mode == MotionState.Mode.AIRBORNE
	# True in a tick that the racer rides a rail: (E) is not asked in it.
	var grinding: bool = rail != RailField.NONE
	var lateral_events: int = 0
	if state.mode != MotionState.Mode.RECOVERING:
		if grinding:
			_move_forward(state, speed_multiplier,
					minf(_params.speed_cap, _rails.speed_cap_at(rail)))
		else:
			_move_forward(state, speed_multiplier, _params.speed_cap)
		if was_changing:
			lateral_events = _move_lateral(state)
		if was_airborne:
			state.height += (state.vertical_speed * _params.tick_seconds
					- _params.gravity_height_step)
			state.vertical_speed -= _params.gravity_speed_step
		elif grinding:
			state.height = _rail_height(state, grind, rail)
		else:
			if state.mode == MotionState.Mode.SLIDING:
				state.slide_ticks_left -= 1
			if (surface != null and state.s >= surface.ramps_from_s
					and start_s < surface.ramps_to_s):
				events |= _follow_ramp(state, surface, start_s, start_lateral, start_height)
	# A hit or a fall of this tick: its recovery starts to run down in the next tick.
	var recovery_started: bool = false
	if (hazards != null and state.recovery_ticks_left <= 0
			and state.protection_ticks_left <= 0):
		var half_length: float = 0.5 * _params.racer_length
		var half_width: float = 0.5 * _params.racer_width
		var body_height: float = (_params.sliding_height if low_volume
				else _params.standing_height)
		var hit: int = hazards.first_solid_hit(state.route_id, tick, start_s, start_lateral,
				start_height, state.s, state.lateral, state.height, half_length, half_width,
				body_height, state.spent_proxy_id)
		if hit != HazardField.NONE:
			var entry: float = hazards.sweep_entry(hit, tick, start_s, start_lateral,
					start_height, state.s, state.lateral, state.height, half_length, half_width,
					body_height)
			var contact_s: float = start_s + (state.s - start_s) * entry
			var contact_lateral: float = start_lateral + (state.lateral - start_lateral) * entry
			if report != null:
				report.proxy_id = hazards.id_at(hit)
				report.contact_fraction = entry
				report.contact_s = contact_s
				report.contact_lateral = contact_lateral
				report.contact_height = start_height + (state.height - start_height) * entry
			if grinding:
				# The hit knocks the racer off its rail before the stumble or the crash.
				events |= _lose_rail(state, grind, report)
			if hazards.is_major(hit):
				# The lane change of this tick was cut short: it neither completes nor goes on.
				lateral_events = 0
				events |= _crash(state, contact_s, contact_lateral)
			else:
				lateral_events = _stumble(state, hazards, hit, tick, lane_before, was_changing,
						lateral_events)
				events |= HIT_MINOR
			state.spent_proxy_id = hazards.id_at(hit)
			recovery_started = true
	events |= lateral_events
	if grinding and not recovery_started:
		events = _ride(state, grind, rail, events, report)
	# A route change after the move; the sweep of this tick ran on the route it started on (the
	# checks of a course keep proxies, ramps and gates away from the ends of a connector). A
	# racer that started the tick below the surface is falling where it lost the ground and takes
	# no connector: the test of the height is the one of a landing in (E), so a racer whose jump
	# comes down in this tick takes the connector and lands beyond it.
	if _network != null and state.mode != MotionState.Mode.RECOVERING:
		var connector: int = _network.crossed(state.route_id, start_s, state.s, state.lane_to)
		if connector != RouteNetwork.NONE and start_height >= 0.0:
			start_s = (_network.to_s_at(connector)
					+ (start_s - _network.from_s_at(connector)))
			events |= _take_connector(state, connector)
			if report != null:
				report.connector_index = connector
				report.mapped_start_s = start_s
	# The snap on to a rail (TD-058), after the move and a route change and before (E): a racer
	# on the ground or in the air that neither rode a rail in this tick nor was hit in it, and
	# that crossed no connector (the checks of a course keep rails away from connector ends).
	var snapped: bool = false
	if grind != null:
		if report != null:
			report.airborne = was_airborne
		if (_rails != null and not grinding and not recovery_started
				and state.recovery_ticks_left <= 0 and (events & ROUTE_CHANGED) == 0
				and (state.mode == MotionState.Mode.GROUNDED
				or state.mode == MotionState.Mode.AIRBORNE)):
			var entered: int = _rails.entry(state.route_id, state.s, state.lateral,
					state.lane_to, start_height, state.height, state.vertical_speed,
					state.forward_speed)
			if entered != RailField.NONE:
				events |= _snap(state, grind, entered, report)
				snapped = true
	# (E)
	if state.mode != MotionState.Mode.RECOVERING and not grinding and not snapped:
		var gap: int = HazardField.NONE
		var on_ground: bool = true
		if ground != null:
			on_ground = ground.has_ground(state.route_id, state.s, state.lateral)
		if _network != null and state.s > _network.end_s(state.route_id):
			on_ground = false
		if (hazards != null and on_ground and state.recovery_ticks_left <= 0
				and state.protection_ticks_left <= 0):
			# The racer has moved: the gaps are where they are at the end of this tick.
			gap = hazards.gap_at(state.route_id, tick + 1, state.s, state.lateral,
					state.spent_proxy_id)
			on_ground = gap == HazardField.NONE
		if was_airborne:
			# The surface that the racer comes down on: a ramp, or the route surface.
			var floor_height: float = 0.0
			if (surface != null and state.s >= surface.ramps_from_s
					and state.s < surface.ramps_to_s):
				var ramp: LaunchRamp = surface.ramp_under(state.route_id, state.s,
						_nearest_lane(state.lateral))
				if ramp != null:
					floor_height = ramp.surface_height(state.s)
			if (state.vertical_speed <= 0.0 and start_height >= 0.0
					and state.height <= floor_height + LANDING_TOLERANCE):
				if on_ground:
					state.height = floor_height
					state.vertical_speed = 0.0
					state.mode = MotionState.Mode.GROUNDED
					state.coyote_ticks_left = 0
					events |= LANDED
					# A kept jump press jumps on the landing tick.
					if state.recovery_ticks_left <= 0:
						events |= _try_jump(state)
				else:
					# It comes down where there is no ground, and goes on falling.
					_note_ground_lost(state, hazards, gap, tick, start_s)
		elif not on_ground:
			events |= _leave_ground(state)
			_note_ground_lost(state, hazards, gap, tick, start_s)
		# A racer that has come down to the surface where there is no ground, or is below it,
		# and can no longer jump has fallen. The tolerance is the one of a landing: the last
		# sample of a jump may lie a rounding error above the surface, and the fall must not
		# wait a tick for that. Free movement has no anchors: there it falls without end.
		if (hazards != null and not recovery_started
				and state.mode == MotionState.Mode.AIRBORNE
				and state.height <= LANDING_TOLERANCE
				and state.vertical_speed <= 0.0 and state.coyote_ticks_left <= 0):
			events |= _fall(state, anchors, report)
			recovery_started = true
	# (F)
	if state.jump_buffer_ticks_left > 0:
		state.jump_buffer_ticks_left -= 1
	if state.slide_buffer_ticks_left > 0:
		state.slide_buffer_ticks_left -= 1
	if recovery_started:
		return events
	if state.recovery_ticks_left > 0:
		state.recovery_ticks_left -= 1
		if state.recovery_ticks_left == 0:
			events |= _end_recovery(state, hazards, tick)
			if report != null:
				report.proxy_id = state.spent_proxy_id
	elif state.protection_ticks_left > 1:
		state.protection_ticks_left -= 1
	elif state.protection_ticks_left == 1 and not _overlaps_a_proxy(state, hazards, tick):
		# The protection lasts on while the racer overlaps a proxy ("until safe", 01).
		state.protection_ticks_left = 0
		events |= PROTECTION_ENDED
		if report != null:
			report.proxy_id = state.spent_proxy_id
	return events


## Starts a lane change, or queues one behind the running change. A press that can do neither
## (no such lane on the route, queue at its cap) is dropped.
func _press_lane(state: MotionState, direction: int) -> int:
	if not state.is_changing_lane():
		var target: int = state.lane_from + direction
		if not _is_lane(target):
			return 0
		state.lane_to = target
		state.lane_change_ticks_done = 0
		return LANE_CHANGE_STARTED
	if state.queued_shift_count >= _params.max_queued_lane_shifts:
		return 0
	var final_lane: int = state.lane_to + direction
	for index: int in state.queued_shift_count:
		final_lane += 1 if (state.queued_shift_bits & (1 << index)) != 0 else -1
	if not _is_lane(final_lane):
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


## A racer on the ground that has moved inside the span of the ramps (TD-050). A racer that stood
## on a ramp at the start of the tick and is past its lip, still in one of its lanes, takes off.
## A racer on a ramp now stands on its surface. A racer above the route surface that is on no ramp
## any more (it left one sideways, or over its lip into another lane) leaves the ground as at a
## drop: no launch.
func _follow_ramp(state: MotionState, surface: GroundProfile, start_s: float,
		start_lateral: float, start_height: float) -> int:
	var lane: int = _nearest_lane(state.lateral)
	var from: LaunchRamp = surface.ramp_under(state.route_id, start_s,
			_nearest_lane(start_lateral))
	if from != null and state.s >= from.lip_s and from.lanes.has(lane):
		return _launch(state, from, start_s)
	var under: LaunchRamp = surface.ramp_under(state.route_id, state.s, lane)
	if under != null:
		state.height = under.surface_height(state.s)
		return 0
	if start_height > 0.0:
		return _leave_ground(state)
	return 0


## The take-off at the lip of `ramp` inside this tick. The part of the tick after the racer
## passed the lip, at its steady speed through the tick, is flown with the launch speed under
## gravity, so the samples of a launch lie on one parabola from the moment of the lip at every
## tick rate.
func _launch(state: MotionState, ramp: LaunchRamp, start_s: float) -> int:
	var events: int = LAUNCHED
	if state.mode == MotionState.Mode.SLIDING:
		events |= _end_slide(state)
	var after: float = _params.tick_seconds * (state.s - ramp.lip_s) / (state.s - start_s)
	state.mode = MotionState.Mode.AIRBORNE
	state.height = (ramp.lip_height_m + ramp.launch_speed_mps * after
			- 0.5 * _params.gravity * after * after)
	state.vertical_speed = ramp.launch_speed_mps - _params.gravity * after
	state.coyote_ticks_left = 0
	return events


## Eased approach to the target speed, without overshoot, and a hard cap on the result:
## `speed_cap` is the speed cap of the tunables, or on a rail the lower of it and the cap of the
## rail.
func _move_forward(state: MotionState, speed_multiplier: float, speed_cap: float) -> void:
	# A multiplier that is negative or not a number counts as zero: the comparison is false for
	# both, so neither can reach the position of the racer.
	var multiplier: float = speed_multiplier if speed_multiplier > 0.0 else 0.0
	var target: float = minf(_params.base_speed * multiplier, speed_cap)
	var old_speed: float = clampf(state.forward_speed, 0.0, speed_cap)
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
	var target_lateral: float = _lane_center(state.lane_to)
	if state.lane_change_ticks_done < _params.lane_change_ticks:
		var start_lateral: float = _lane_center(state.lane_from)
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


## Remembers where the racer lost the ground: the gap proxy, if one took the ground away, and
## the position along the route that a recovery anchor must not lie ahead of. That is the
## position of the racer before the move of this tick, or the near edge of the gap if the
## racer is already past it.
func _note_ground_lost(state: MotionState, hazards: HazardField, gap: int, tick: int,
		start_s: float) -> void:
	state.ground_lost_proxy_id = MotionState.NO_PROXY
	state.ground_lost_s = start_s
	if hazards != null and gap != HazardField.NONE:
		state.ground_lost_proxy_id = hazards.id_at(gap)
		state.ground_lost_s = minf(start_s, hazards.bound_at(gap, HazardField.S_MIN, tick + 1))


## A minor hit: a stumble. The racer keeps its place and its motion, loses speed, and its kept
## presses and queued lane shifts are dropped. A lane change that leads into the proxy turns
## back. Returns the events of the lateral move of this tick, as they stand after that.
func _stumble(state: MotionState, hazards: HazardField, hit: int, tick: int, lane_before: int,
		was_changing: bool, lateral_events: int) -> int:
	state.forward_speed *= _params.minor_hit_speed_factor
	state.jump_buffer_ticks_left = 0
	state.slide_buffer_ticks_left = 0
	state.coyote_ticks_left = 0
	state.queued_shift_count = 0
	state.queued_shift_bits = 0
	state.recovery = MotionState.Recovery.MINOR
	state.recovery_ticks_left = _params.minor_recovery_ticks
	state.protection_ticks_left = 0
	if not was_changing:
		return lateral_events
	var completed: bool = (lateral_events & LANE_CHANGE_COMPLETED) != 0
	var target: int = state.lane_from if completed else state.lane_to
	var proxy_left: float = hazards.bound_at(hit, HazardField.LATERAL_MIN, tick + 1)
	var proxy_right: float = hazards.bound_at(hit, HazardField.LATERAL_MAX, tick + 1)
	# The change turns back if the proxy stands in the lane it leads to and not in the lane
	# it came from. Otherwise it goes on: the racer passes the proxy in its stumble. A change
	# that a connector took on to a route without the lane that it came from goes on (TD-057).
	var turns_back: bool = (_is_lane(lane_before)
			and _lane_meets(target, proxy_left, proxy_right)
			and not _lane_meets(lane_before, proxy_left, proxy_right))
	var events: int = lateral_events
	if completed:
		# The change ended in this tick. A queued change that started with that is dropped.
		events &= ~LANE_CHANGE_STARTED
		state.lane_to = state.lane_from
		state.lane_change_ticks_done = 0
		if turns_back:
			state.lane_to = lane_before
			events |= LANE_CHANGE_STARTED
	elif turns_back:
		# The same place on the way back: the ticks that are done become the ticks to go.
		state.lane_from = target
		state.lane_to = lane_before
		state.lane_change_ticks_done = (_params.lane_change_ticks
				- state.lane_change_ticks_done)
	return events


## True if a racer in the centre of `lane` overlaps the lateral range.
func _lane_meets(lane: int, range_left: float, range_right: float) -> bool:
	var center: float = _lane_center(lane)
	var half_width: float = 0.5 * _params.racer_width
	return center + half_width > range_left and center - half_width < range_right


## A major hit: a crash. The racer stops on the ground at the place of the contact and waits
## there, in the lane nearest to it; every motion and every kept press ends.
func _crash(state: MotionState, contact_s: float, contact_lateral: float) -> int:
	var events: int = HIT_MAJOR
	if state.mode == MotionState.Mode.SLIDING:
		events |= _end_slide(state)
	var lane: int = _nearest_lane(contact_lateral)
	_stop_at(state, contact_s, contact_lateral, lane)
	state.recovery = MotionState.Recovery.MAJOR
	state.recovery_ticks_left = _params.major_recovery_ticks
	return events


## A fall: the racer is placed at rest at the anchor with the greatest position along the
## route among those of its route that do not lie ahead of the place where it lost the ground
## (the first of the list if several share that position), and waits there. Without such an
## anchor it is placed at that place itself, in the lane it was moving to.
func _fall(state: MotionState, anchors: Array[RecoveryAnchor], report: StepReport) -> int:
	var chosen: int = StepReport.NONE
	var place_s: float = state.ground_lost_s
	var lane: int = state.lane_to
	for index: int in anchors.size():
		var anchor: RecoveryAnchor = anchors[index]
		if (anchor == null or anchor.route_id != state.route_id
				or anchor.s > state.ground_lost_s):
			continue
		if chosen == StepReport.NONE or anchor.s > place_s:
			chosen = index
			place_s = anchor.s
			lane = clampi(anchor.lane, 0, _lanes - 1)
	_stop_at(state, place_s, _lane_center(lane), lane)
	state.recovery = MotionState.Recovery.FALL
	state.recovery_ticks_left = _params.fall_recovery_ticks
	state.spent_proxy_id = state.ground_lost_proxy_id
	if report != null:
		report.proxy_id = state.ground_lost_proxy_id
		report.anchor_index = chosen
	return FELL


## Puts the racer at rest on the ground, without a lane change, a slide or a kept press, in
## the mode in which it waits for the end of a recovery.
func _stop_at(state: MotionState, s: float, lateral: float, lane: int) -> void:
	state.s = s
	state.lateral = lateral
	state.height = 0.0
	state.forward_speed = 0.0
	state.vertical_speed = 0.0
	state.mode = MotionState.Mode.RECOVERING
	state.low_profile = false
	state.lane_from = lane
	state.lane_to = lane
	state.lane_change_ticks_done = 0
	state.queued_shift_count = 0
	state.queued_shift_bits = 0
	state.jump_buffer_ticks_left = 0
	state.slide_buffer_ticks_left = 0
	state.coyote_ticks_left = 0
	state.slide_ticks_left = 0
	state.protection_ticks_left = 0


## The end of a recovery: a racer that waited stands up, after a crash in a lane that is free
## (safe placement), and the protection starts.
func _end_recovery(state: MotionState, hazards: HazardField, tick: int) -> int:
	if state.recovery == MotionState.Recovery.MAJOR:
		var lane: int = _free_lane(state, hazards, tick)
		state.lane_from = lane
		state.lane_to = lane
		state.lateral = _lane_center(lane)
	if state.mode == MotionState.Mode.RECOVERING:
		state.mode = MotionState.Mode.GROUNDED
	state.recovery = MotionState.Recovery.NONE
	state.protection_ticks_left = _params.protection_ticks
	return RECOVERY_ENDED


## Safe placement after a crash: the lane nearest to the racer's own in whose centre a standing
## racer neither overlaps a proxy at the end of this tick nor touches one along the route. Of
## two lanes at the same distance, the one on the side of the centre of its own lane on which
## the racer lies comes first, and the left one if it lies in that centre: a racer that
## crashed in a lane change lies between two lanes, and the same crash to the left and to the
## right ends alike. So a racer that crashed head-on into a proxy that still stands there
## stands up beside it and not in front of it, and one that crashed into a proxy beside it
## stands up on its own side of that proxy if the lane there is free. If no lane is free the
## racer keeps its own, and the protection lasts until it is clear.
func _free_lane(state: MotionState, hazards: HazardField, tick: int) -> int:
	var own: int = state.lane_to
	if hazards == null:
		return own
	var half_length: float = 0.5 * _params.racer_length + PLACEMENT_TOLERANCE
	var half_width: float = 0.5 * _params.racer_width
	# The racer has not moved since the crash: it lies at the lateral place of the contact.
	var near_side: int = 1 if state.lateral > _lane_center(own) else -1
	for distance: int in _lanes:
		for side: int in [near_side, -near_side]:
			var lane: int = own + side * distance
			if not _is_lane(lane) or (distance == 0 and side != near_side):
				continue
			if hazards.overlap_at(state.route_id, tick + 1, state.s, _lane_center(lane),
					0.0, half_length, half_width, _params.standing_height) == HazardField.NONE:
				return lane
	return own


## Moves the racer across connector `index` of the network (TD-057): on to its target route, at
## the same distance beyond the joining point as it went beyond the point of the connector, with
## its lateral position and its lanes shifted by the lane map, so that it keeps its place in the
## world. A queued lane shift that would leave the target route is dropped with every one after
## it. At a drop the height is re-based by the drop height and a racer on the ground leaves it.
func _take_connector(state: MotionState, index: int) -> int:
	var events: int = ROUTE_CHANGED
	state.route_id = _network.to_route_at(index)
	state.s = _network.to_s_at(index) + (state.s - _network.from_s_at(index))
	state.lateral += _network.lateral_shift_at(index)
	var offset: int = _network.lane_offset_at(index)
	state.lane_from += offset
	state.lane_to += offset
	var route_lanes: int = _network.lane_count(state.route_id)
	_lanes = route_lanes if route_lanes > 0 else _params.lane_count
	var lane: int = state.lane_to
	for shift: int in state.queued_shift_count:
		lane += 1 if (state.queued_shift_bits & (1 << shift)) != 0 else -1
		if not _is_lane(lane):
			state.queued_shift_count = shift
			state.queued_shift_bits &= (1 << shift) - 1
			break
	if _network.kind_at(index) == RouteConnector.Kind.DROP:
		state.height += _network.drop_height_at(index)
		if state.mode != MotionState.Mode.AIRBORNE:
			events |= _leave_ground(state)
	return events


## The snap on to the rail at `rail` (TD-058): the racer is on the line and at the height of the
## rail, in its lane, without a lane change, a queued shift or a kept press, at most at the speed
## cap of the rail.
func _snap(state: MotionState, grind: GrindState, rail: int, report: StepReport) -> int:
	var lane: int = _rails.lane_at(rail)
	state.mode = MotionState.Mode.GRINDING
	state.height = _rails.height_at(rail, state.s)
	state.vertical_speed = 0.0
	state.lateral = _rails.lateral_at(rail)
	state.lane_from = lane
	state.lane_to = lane
	state.lane_change_ticks_done = 0
	state.queued_shift_count = 0
	state.queued_shift_bits = 0
	state.jump_buffer_ticks_left = 0
	state.slide_buffer_ticks_left = 0
	state.coyote_ticks_left = 0
	state.forward_speed = minf(state.forward_speed,
			minf(_params.speed_cap, _rails.speed_cap_at(rail)))
	grind.rail_id = _rails.id_at(rail)
	grind.transfer_id = GrindState.NONE
	if report != null:
		report.rail_id = grind.rail_id
	return GRIND_STARTED


## The grind hop: the racer leaves its rail upwards with the speed of a jump, from the height of
## the rail. The press is used: it buffers no jump. A running transfer goes on as a lane change
## in the air.
func _hop(state: MotionState, grind: GrindState, report: StepReport) -> int:
	_release_rail(grind, report)
	state.mode = MotionState.Mode.AIRBORNE
	state.vertical_speed = _params.jump_speed
	state.jump_buffer_ticks_left = 0
	state.coyote_ticks_left = 0
	return GRIND_HOPPED


## A hit on a rail: the racer is knocked off and is in the air where it was, before the stumble or
## the crash of the hit.
func _lose_rail(state: MotionState, grind: GrindState, report: StepReport) -> int:
	_release_rail(grind, report)
	state.mode = MotionState.Mode.AIRBORNE
	state.vertical_speed = 0.0
	state.coyote_ticks_left = 0
	return GRIND_LOST


## The racer is on no rail any more; the report names the rail and the transfer that it left.
func _release_rail(grind: GrindState, report: StepReport) -> void:
	if report != null:
		report.rail_id = grind.rail_id
		report.transfer_id = grind.transfer_id
	grind.rail_id = GrindState.NONE
	grind.transfer_id = GrindState.NONE


## A lane press of a racer on the rail at `rail`: inside the window of a marked transfer in that
## direction it starts the lane change to the neighbouring rail. Every other lane press on a rail
## is dropped (none is queued); one towards a transfer of the rail outside its window is reported
## in `StepReport.missed_transfer_id`, which nothing else writes: the racer may leave the rail
## later in this tick, and `_release_rail` then sets `StepReport.transfer_id`.
func _press_transfer(state: MotionState, grind: GrindState, rail: int, direction: int,
		report: StepReport) -> int:
	if grind.transfer_id != GrindState.NONE:
		return 0
	var transfer: int = _rails.transfer(rail, state.s, direction)
	if transfer == RailField.NONE:
		var missed: int = _rails.missed_transfer(rail, direction)
		if missed == RailField.NONE:
			return 0
		if report != null:
			report.transfer_id = _rails.transfer_id_at(missed)  # MUTATION
		return TRANSFER_MISSED
	state.lane_to = _rails.lane_at(_rails.transfer_target_at(transfer))
	state.lane_change_ticks_done = 0
	grind.transfer_id = _rails.transfer_id_at(transfer)
	if report != null:
		report.transfer_id = grind.transfer_id
	return TRANSFER_STARTED


## The height of a racer on the rail at `rail` where it is now: the height of the rail, and in a
## transfer the height between the two rails by the progress of its lane change.
func _rail_height(state: MotionState, grind: GrindState, rail: int) -> float:
	var height: float = _rails.height_at(rail, state.s)
	if grind.transfer_id == GrindState.NONE:
		return height
	var transfer: int = _rails.transfer_index_of(grind.transfer_id)
	if transfer == RailField.NONE:
		return height
	var target: float = _rails.height_at(_rails.transfer_target_at(transfer), state.s)
	if not state.is_changing_lane():
		return target
	var progress: float = (float(state.lane_change_ticks_done)
			/ float(_params.lane_change_ticks))
	return height + (target - height) * progress


## A racer on the rail at `rail` after its move, in a tick without a hit. A transfer whose lane
## change completed puts it on the neighbouring rail: that is reported as `GRIND_TRANSFERRED`, not
## as a completed lane change. Otherwise a racer at or beyond the designated end of its rail
## leaves it: on to the ground where the rail ends on the route surface, else into the air with
## the coyote time of an edge. Returns `events` with the events of that.
func _ride(state: MotionState, grind: GrindState, rail: int, events: int,
		report: StepReport) -> int:
	if grind.transfer_id != GrindState.NONE:
		if state.is_changing_lane():
			return events
		var transfer: int = _rails.transfer_index_of(grind.transfer_id)
		if report != null:
			report.rail_id = grind.rail_id
			report.transfer_id = grind.transfer_id
		grind.transfer_id = GrindState.NONE
		if transfer == RailField.NONE:
			return events
		grind.rail_id = _rails.id_at(_rails.transfer_target_at(transfer))
		return (events & ~LANE_CHANGE_COMPLETED) | GRIND_TRANSFERRED
	if state.s < _rails.end_s_at(rail):
		return events
	_release_rail(grind, report)
	if state.height <= LANDING_TOLERANCE:
		state.height = 0.0
		state.mode = MotionState.Mode.GROUNDED
	else:
		state.mode = MotionState.Mode.AIRBORNE
		state.vertical_speed = 0.0
		state.coyote_ticks_left = _params.coyote_ticks
	return events | GRIND_ENDED


## The lane rules of `MovementParams` for the lanes of the route of the racer (`_lanes`), with
## the same arithmetic: on a route with the lanes of the tunables they give the same values.
func _is_lane(lane: int) -> bool:
	return lane >= 0 and lane < _lanes


func _lane_center(lane: int) -> float:
	return (float(lane) - 0.5 * float(_lanes - 1)) * _params.lane_width


func _nearest_lane(lateral: float) -> int:
	var lane: int = roundi(lateral / _params.lane_width + 0.5 * float(_lanes - 1))
	return clampi(lane, 0, _lanes - 1)


## True if the racer, where it is at the end of tick `tick`, overlaps a proxy.
func _overlaps_a_proxy(state: MotionState, hazards: HazardField, tick: int) -> bool:
	if hazards == null:
		return false
	return hazards.overlap_at(state.route_id, tick + 1, state.s, state.lateral, state.height,
			0.5 * _params.racer_length, 0.5 * _params.racer_width,
			_params.body_height(state.low_profile)) != HazardField.NONE
