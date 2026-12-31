class_name TraversalProbe
extends RefCounted
## The movement of one racer on a course as `RaceSimulation.step` moves a racer that uses baseline
## movement only (docs/plans/PHASE_03.md section 4.3; task 03-traversal-validation): the real
## `MovementIntegrator` with the hazards, the route network, the rails and the ramps of the marked
## launches of the course, a `GrindState` on a course with a rail or a technical connector (the race
## keeps one there, `GrindJudge.is_active`), and the one effect of the FLOW layer on such a racer:
## the landing penalty of a marked launch (`LaunchJudge`). A baseline racer never makes the
## landing press (JUMP_CONTEXT), so a racer that lands from a launch on its eligible landing
## surface keeps `FlowConfig.landing_penalty_speed_factor` of its forward speed. Without E no boost
## runs: the speed multiplier is 1. Layer S: no node, no clock, no file.

const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
## No launch is open.
const NO_LAUNCH: int = -1


## One racer of a probe: its motion, its grind, the launch whose landing is open (an index of
## `launches`, or `NO_LAUNCH`) and the race tick of its next step.
class Racer extends RefCounted:
	var motion: MotionState = MotionState.new()
	var grind: GrindState = GrindState.new()
	var launch: int = -1
	var tick: int = 0

	func copy_from(other: Racer) -> void:
		motion.copy_from(other.motion)
		grind.copy_from(other.grind)
		launch = other.launch
		tick = other.tick

	func duplicate_racer() -> Racer:
		var copy: Racer = Racer.new()
		copy.copy_from(self)
		return copy


var params: MovementParams = null
var proxies: Array[CollisionProxy] = []
var hazards: HazardField = null
var integrator: MovementIntegrator = null
## The ramps of the launches for the movement; null without a launch, as in the race.
var ground: GroundProfile = null
## True on a course with a rail or a technical connector: the movement gets the grind of the racer.
var grinds: bool = false
var launches: Array[LaunchOpportunity] = []
var penalty_factor: float = 1.0
## The integrator steps made so far.
var steps: int = 0
var report: StepReport = StepReport.new()
var _course: RaceCourse = null
var _input: InputFrame = InputFrame.new()
var _no_anchors: Array[RecoveryAnchor] = []


## A probe of `course` (a course without problems) with the tunables of the race; `flow` null is
## the default FLOW tunables.
func _init(course: RaceCourse, movement: MovementConfig, simulation: SimulationConfig,
		flow: FlowConfig = null) -> void:
	_course = course
	params = MovementParams.new(movement, simulation)
	proxies = course.build_proxies()
	hazards = HazardField.new(proxies, simulation)
	var graph: RouteGraph = RouteGraph.new(course) if not course.routes.is_empty() else null
	integrator = MovementIntegrator.new(params, graph.build_network() if graph != null else null,
			course.build_rail_field())
	var ramps: Array[LaunchRamp] = []
	if course.opportunity_set != null:
		for launch: LaunchOpportunity in course.opportunity_set.launches:
			if launch != null and launch.ramp != null:
				launches.append(launch)
				ramps.append(launch.ramp)
	if not ramps.is_empty():
		ground = GroundProfile.new()
		ground.set_ramps(ramps)
	grinds = not course.rails.is_empty()
	for connector: RouteConnector in course.connectors:
		grinds = grinds or (connector != null and connector.technical)
	penalty_factor = (flow if flow != null else FlowConfig.new()).landing_penalty_speed_factor


func get_course() -> RaceCourse:
	return _course


## The distance that a racer covers in one tick at the base speed.
func travel() -> float:
	return params.base_speed * params.tick_seconds


## A racer on the ground in the centre of `lane` of `route` at `s`, moving at `speed`.
func free_racer(route: int, lane: int, s: float, speed: float) -> Racer:
	var racer: Racer = Racer.new()
	racer.motion.reset_to_lane(lane, _course.lane_center_on(route, lane))
	racer.motion.route_id = route
	racer.motion.s = s
	racer.motion.forward_speed = speed
	return racer


## A racer on the rail at `index` of the rail field of the movement at `s`, as a snap leaves it:
## on the rail line at its height, at the base speed (at most the speed cap of the rail), entered
## in the tick before its next one.
func rail_racer(index: int, s: float) -> Racer:
	var rails: RailField = integrator.get_rails()
	var racer: Racer = free_racer(rails.route_at(index), rails.lane_at(index), s,
			minf(params.base_speed, rails.speed_cap_at(index)))
	racer.motion.lateral = rails.lateral_at(index)
	racer.motion.mode = MotionState.Mode.GRINDING
	racer.motion.height = rails.height_at(index, s)
	racer.grind.rail_id = rails.id_at(index)
	racer.grind.entry_tick = 0
	racer.tick = 1
	return racer


## One tick of `racer` with the pressed bits `bits`, as the race steps it. Returns the events of
## the movement.
func step(racer: Racer, bits: int) -> int:
	_input.tick = racer.tick
	_input.pressed = bits
	var motion: MotionState = racer.motion
	var s0: float = motion.s
	var lateral0: float = motion.lateral
	var events: int = integrator.step_on_course(motion, _input, 1.0, racer.tick, hazards,
			_no_anchors, report, ground, racer.grind if grinds else null)
	steps += 1
	racer.tick += 1
	if launches.is_empty():
		return events
	if (events & MovementIntegrator.ROUTE_CHANGED) != 0:
		s0 = report.mapped_start_s
		lateral0 += integrator.get_network().lateral_shift_at(report.connector_index)
	_judge_launch(racer, events, s0, lateral0)
	return events


## The part of `LaunchJudge.after_launch` that moves a baseline racer: an open launch closes on a
## hit or a fall; a landing on the eligible surface without the landing press keeps the penalty
## factor of the speed (a landing on a rail does not); a take-off from a ramp opens its launch.
func _judge_launch(racer: Racer, events: int, s0: float, lateral0: float) -> void:
	var harmed: bool = (events & HARM) != 0
	var motion: MotionState = racer.motion
	if racer.launch != NO_LAUNCH:
		if harmed:
			racer.launch = NO_LAUNCH
		elif (events & (MovementIntegrator.LANDED | MovementIntegrator.GRIND_STARTED)) != 0:
			if ((events & MovementIntegrator.GRIND_STARTED) == 0
					and launches[racer.launch].lands_on(motion.route_id, motion.s,
					params.nearest_lane(motion.lateral))):
				motion.forward_speed *= penalty_factor
			racer.launch = NO_LAUNCH
	if (events & MovementIntegrator.LAUNCHED) != 0 and not harmed and ground != null:
		var ramp: LaunchRamp = ground.ramp_under(motion.route_id, s0,
				params.nearest_lane(lateral0))
		racer.launch = NO_LAUNCH
		for index: int in launches.size():
			if launches[index].ramp == ramp:
				racer.launch = index


## True if the body of the racer overlaps a solid proxy, or the racer stands on the ground over a
## gap: what a protection lets a racer pass without a hit or a fall.
func overlaps(racer: Racer) -> bool:
	var motion: MotionState = racer.motion
	if hazards.overlap_at(motion.route_id, racer.tick, motion.s, motion.lateral, motion.height,
			0.5 * params.racer_length, 0.5 * params.racer_width,
			params.body_height(motion.low_profile)) != HazardField.NONE:
		return true
	return (motion.mode == MotionState.Mode.GROUNDED and hazards.gap_at(motion.route_id,
			racer.tick, motion.s, motion.lateral, HazardField.NONE) != HazardField.NONE)


## The lane press of this tick that moves the racer towards `target`, as early as the queue cap
## allows: none once the running change and the one that waits end there.
func lane_bits(motion: MotionState, target: int) -> int:
	var final_lane: int = motion.lane_to
	for index: int in motion.queued_shift_count:
		final_lane += 1 if (motion.queued_shift_bits & (1 << index)) != 0 else -1
	if final_lane == target:
		return 0
	if motion.is_changing_lane() and motion.queued_shift_count >= params.max_queued_lane_shifts:
		return 0
	return InputFrame.LANE_RIGHT if target > final_lane else InputFrame.LANE_LEFT


## True if the racer is free: on the ground in the centre of a lane, at the base speed, without a
## lane change, a queued shift, a kept press, a slide, a rail, an open launch, a recovery or a
## protection. A free racer in a lane stands for every other free racer in that lane.
func is_settled(racer: Racer) -> bool:
	var motion: MotionState = racer.motion
	return (motion.mode == MotionState.Mode.GROUNDED and not motion.is_changing_lane()
			and motion.queued_shift_count == 0 and motion.jump_buffer_ticks_left <= 0
			and motion.slide_buffer_ticks_left <= 0 and motion.coyote_ticks_left <= 0
			and motion.recovery_ticks_left <= 0 and motion.protection_ticks_left <= 0
			and motion.height == 0.0 and motion.forward_speed == params.base_speed
			and not racer.grind.is_grinding() and racer.launch == NO_LAUNCH)
