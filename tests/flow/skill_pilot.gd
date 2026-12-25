extends RefCounted
## The pilot of the recovery script with skill actions (tests/flow/record_skill_recovery.gd;
## docs/plans/PHASE_02.md section 4.3; docs/FLOW_SYSTEM.md section 17.3). It is a test tool, not an
## AI racer: it drives the recording pilot of tests/race/recording_pilot.gd, which avoids every
## hazard with a safe action outside its perfect window, and takes over for a planned list of
## skill opportunities, which that pilot does not see. For each one it presses the perfect action
## (the slide, or the lane change towards its target lane) in the first tick in which the last safe
## initiation by the formula of tests/flow/perfect_kit.gd lies at most half the perfect window
## ahead, so that the press lies in the middle of the window, at each tick rate. Near a planned
## opportunity, from `NEAR_M` before its approach trigger until the rear of the racer is past its
## clearance boundary, the other pilot presses nothing. Once its racer is past `boost_at_s` with
## enough FLOW, it presses BOOST once. The proxies of `crash_ids` it never sees: the racer runs
## into them. A recorded script holds presses only, so the racer never holds E.

const Pilot := preload("res://tests/race/recording_pilot.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

## From this far before the approach trigger of a planned opportunity the other pilot is quiet.
const NEAR_M: float = 5.0

## Planned actions: `id` (the opportunity), `lane` (where the racer stands), `target` (a dodge:
## the lane it changes into; a slide: its own lane).
var plan: Array[Dictionary] = []
var boost_at_s: float = INF
var boost_flow: int = 40
var crash_ids: PackedInt32Array = PackedInt32Array()

var _pilot: Pilot = null
var _course: RaceCourse = null
var _params: MovementParams = null
var _config: SimulationConfig = null
var _half_window: int = 0
var _next: int = 0
var _pressed: bool = false
var _boosted: bool = false
## Per planned action: the racing tick of its press, -1 until then.
var _press_ticks: PackedInt32Array = PackedInt32Array()


func _init(course: RaceCourse, params: MovementParams, config: SimulationConfig,
		pilot_seed: int) -> void:
	_course = course
	_params = params
	_config = config
	@warning_ignore("integer_division")
	_half_window = config.seconds_to_ticks(PerfectKit.WINDOW_SECONDS) / 2
	_pilot = Pilot.new(course, params, pilot_seed)


## Sets the plan and the proxies that neither pilot sees (the planned ones and `crash_ids`).
func prepare() -> void:
	var ignored: PackedInt32Array = crash_ids.duplicate()
	for action: Dictionary in plan:
		var opportunity: SkillOpportunity = PerfectKit.opportunity_of(_course, int(action["id"]))
		if opportunity != null:
			ignored.append_array(opportunity.proxy_ids)
	_pilot.ignored = ignored
	_press_ticks.resize(plan.size())
	_press_ticks.fill(-1)


## The racing tick of the press of each planned action, -1 for one that was never pressed.
func press_ticks() -> PackedInt32Array:
	return _press_ticks


## The bits that the racer presses in racing tick `racing_tick`, from its state after the tick
## before.
func decide(racing_tick: int, motion: MotionState, flow: FlowComponent) -> int:
	if motion.recovery_ticks_left > 0 or motion.mode == MotionState.Mode.RECOVERING:
		return 0
	var half_length: float = 0.5 * _params.racer_length
	while _next < plan.size():
		var action: Dictionary = plan[_next]
		var opportunity: SkillOpportunity = PerfectKit.opportunity_of(_course, int(action["id"]))
		if opportunity == null or motion.s - half_length >= opportunity.clearance_s:
			_next += 1
			_pressed = false
			continue
		if motion.s < opportunity.approach_s - NEAR_M:
			break
		if _pressed or motion.lane_to != int(action["lane"]):
			return 0
		if motion.is_changing_lane() or motion.mode != MotionState.Mode.GROUNDED:
			return 0
		var proxy: CollisionProxy = PerfectKit.proxy_of(_course, opportunity.proxy_ids[0])
		var last: int = PerfectKit.last_safe(proxy, _params, _config, opportunity.action, motion.s,
				motion.forward_speed * _params.tick_seconds, racing_tick)
		if last < 0 or last > _half_window:
			return 0
		_pressed = true
		_press_ticks[_next] = racing_tick
		return PerfectKit.press_of(opportunity, int(action["lane"]), int(action["target"]))
	if (not _boosted and motion.s >= boost_at_s and flow.meter >= boost_flow
			and motion.mode == MotionState.Mode.GROUNDED):
		_boosted = true
		return InputFrame.BOOST
	return _pilot.decide(motion)
