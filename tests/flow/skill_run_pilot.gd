extends RefCounted
## The pilots of the safe run and of the skilled run of gate criterion G2 (docs/plans/PHASE_02.md
## section 4.2; docs/FLOW_SYSTEM.md section 18; docs/BALANCE_NOTES.md). A test tool, not an AI
## racer: it reads the course data, the skill opportunities, the tunables and the state of its own
## racer, and places every press by one of the rules below. It draws no random number and
## searches nothing at random; the route of the skilled run is the one optimum of a dynamic
## programme over the rows of the course. tests/flow/record_skill_runs.gd records its presses as
## the scripts `skill_safe` and `skill_skilled`; tests/flow/skill_comparison_kit.gd records it
## again with the tunables of an experiment.
##
## SAFE (`Kind.SAFE`). Home lane 2, the start lane of slot 0. For the first proxy ahead in its lane:
## a full blocker or the scheduled blocker (over its whole reach) is left by a lane change when
## the front of the racer is `DODGE_LEAD_SECONDS` from its reach (its last safe initiation then
## lies about 0.57 s ahead, beyond the 0.20 s perfect window and the 0.40 s challenge window); an
## overhead sign is slid under `SLIDE_LEAD_SECONDS` before its centre (the last safe initiation
## about 0.36 s ahead, outside the window); a low barricade or a gap is jumped `JUMP_LEAD_SECONDS`
## before its centre. The lane change goes into the nearest lane that is free for `ENTER_SECONDS`
## with every lane on the way free for `CROSS_SECONDS` (of two, the one towards the home lane; from
## the home lane the lower one). On a free stretch it changes back towards the home lane. It never
## enters the lane of the marked ramp from `RAMP_KEEP_OUT_M` before the ramp to the end of the
## landing surface, never holds E and never presses BOOST.
##
## SKILLED (`Kind.SKILLED`). The route takes one skill opportunity in each row of the course that
## has one, and the marked launch, with the fewest lane changes (`route`). Per tick, in this order:
## in the air after the take-off of the launch it presses JUMP_CONTEXT in the middle of the trick
## window and in the middle of the landing window; it presses the action of the next planned
## opportunity (the slide, or the lane change into its target lane) in the first tick in which
## the last safe initiation by the formula of tests/flow/perfect_kit.gd lies at most half the
## perfect window ahead, so that the press lies in the middle of the window at both tick rates;
## a planned slide in the lane that a planned dodge of this tick changes into is pressed with it
## inside its window; a slide whose last safe initiation would come before the press of that
## dodge, while the lane change would still meet its sign or pass it by less than `margin` ticks
## (`_slide_needed`), is pressed early, in the lane of the dodge, in the tick in which E goes down
## for the dodge (`_early_slide`: it matches no opportunity there, so no tick rate pays it), and as
## a fallback late, with the dodge;
## E is held for every planned dodge from `margin` ticks before its press until `margin` ticks
## after its transition qualified (through a planned next dodge whose clearance lies within the
## chain gap, a chain); between planned actions it changes one lane at a time towards the lane of
## the next one once that lane is free up to its hazard (no lane change while E is held, except
## inside a chain); a proxy in its lane that the route does not take is answered as by the safe
## pilot; BOOST is pressed `margin` ticks after it became legal (FLOW at the boost threshold, no
## boost, no cooldown, no recovery, no running mini-turbo), so a full meter gives an Overdrive.
## `margin` is `MARGIN_SECONDS` in ticks: a time that the tick of another rate moves by at most
## half a tick still falls on the same side of each boundary.
##
## SAFE WITH E (`Kind.SAFE_E`, 06 experiment 2 alone; never a script of the folder): the safe
## pilot, which also holds E from the tick of each lane change that it presses until `margin`
## ticks after the racer is in a lane again, and weaves on clear track: in the home lane, with the
## home lane and a lane next to it free for `WEAVE_FREE_SECONDS` and no weave in the last
## `WEAVE_GAP_SECONDS`, it changes into that lane (the lower one first) with E held, and the rule
## of the home lane takes it back. Its dodges start before the challenge window and its weaves
## pass no hazard, so no transition qualifies, and each release finds an empty chain.

const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const LaunchKit := preload("res://tests/flow/launch_kit.gd")

## Appended to, never renumbered.
enum Kind { SAFE, SKILLED, SAFE_E }
## What the skilled pilot does with E (06 experiment 2): E on every planned dodge with the chain,
## E on every planned dodge and a release after each, never E, or E on every planned dodge
## released only after its chain has expired (no cashout; lane changes with E held are allowed
## then). `CHAIN_THROUGH` (task 02-phase02-performance-fix1-1, the stress corridor only; never a G2
## run): as `CHAIN`, but a dodge chains into the next planned DODGE within the chain gap, and E stays
## down through the planned slides and the lane changes between them (`inside`). Appended to, never
## renumbered.
enum PowerstepUse { CHAIN, SINGLE, OFF, HOLD, CHAIN_THROUGH }

enum Step { SLIDE, DODGE, LAUNCH }

const HOME_LANE: int = 2
const DODGE_LEAD_SECONDS: float = 0.67
const SLIDE_LEAD_SECONDS: float = 0.40
const JUMP_LEAD_SECONDS: float = 0.30
const ENTER_SECONDS: float = 0.9
const CROSS_SECONDS: float = 0.45
const BEHIND_M: float = 1.0
const MIN_SPEED_MPS: float = 1.0
const MARGIN_SECONDS: float = 0.05
## The safe racer keeps out of the lane of the ramp from this far before the ramp.
const RAMP_KEEP_OUT_M: float = 12.0
## The route: metres of way that one lane change between two planned rows needs, and the
## metres before the reach of a planned hazard by which the racer must be in its lane.
const ROUTE_LANE_CHANGE_M: float = 3.0
const ROUTE_ARRIVE_M: float = 2.0
## The route: the cost of a row that it does not take (more than any number of lane changes).
const SKIP_COST: int = 1000
## A dodge chains into the next planned dodge if their clearances lie at most the chain gap at
## the base speed apart, less this margin.
const CHAIN_MARGIN_M: float = 1.0
## The weave of `Kind.SAFE_E`: the race time for which both lanes must be free ahead, and the
## race time after a weave before the next one.
const WEAVE_FREE_SECONDS: float = 1.2
const WEAVE_GAP_SECONDS: float = 1.0

var kind: Kind = Kind.SAFE
var powerstep_use: PowerstepUse = PowerstepUse.CHAIN
## The skilled pilot presses BOOST once the meter holds this much FLOW; 0 or less means the boost
## threshold of the tunables (a normal boost at 40), the Overdrive threshold saves for Overdrive
## (06 experiment 3).
var boost_at_flow: int = 0
## The FLOW at which each spend is pressed, in their order, the last one for every later spend (as
## `boost_at_flow`: 0 or less is the boost threshold); empty: `boost_at_flow` for all (task
## 02-phase02-performance-fix1-1: an Overdrive first, then boosts).
var boost_plan: PackedInt32Array = PackedInt32Array()
## The lane in which the route starts and to which the safe rules return: `HOME_LANE` unless
## `_init` is given another (task 02-phase02-performance: the racers of the stress corridor start
## in lanes 2, 0, 3 and 1; tests/benchmark/record_stress_flow_scripts.gd). The G2 runs keep 2.
var home_lane: int = HOME_LANE

var _course: RaceCourse = null
var _params: MovementParams = null
var _config: SimulationConfig = null
var _flow: FlowConfig = null
var _half_window: int = 0
var _margin: int = 1
## Per proxy: `id`, `lane`, `kind`, `start`, `end`, `center` and `proxy`, by reach start.
var _hazards: Array[Dictionary] = []
var _answered: Dictionary[int, bool] = {}
var _plan: Array[Dictionary] = []
var _step: int = 0
var _held: int = 0
var _release_tick: int = -1
var _last_chain: int = 0
var _legal_since: int = -1
var _trick_tick: int = -1
var _landing_tick: int = -1
var _launch_seen: bool = false
var _ramp_lane: int = -1
var _ramp_from: float = INF
var _ramp_to: float = -INF
var _weave_after: int = -1
var _spends: int = 0


func _init(pilot_kind: Kind, course: RaceCourse, params: MovementParams,
		simulation: SimulationConfig, flow: FlowConfig,
		use: PowerstepUse = PowerstepUse.CHAIN, home: int = HOME_LANE) -> void:
	kind = pilot_kind
	powerstep_use = use
	home_lane = home
	_course = course
	_params = params
	_config = simulation
	_flow = flow if flow != null else FlowConfig.new()
	@warning_ignore("integer_division")
	_half_window = simulation.seconds_to_ticks(_flow.perfect_window_seconds) / 2
	_margin = simulation.seconds_to_ticks(MARGIN_SECONDS)
	for proxy: CollisionProxy in course.build_proxies():
		_hazards.append({
			"id": proxy.id, "lane": params.nearest_lane(0.5 * (proxy.lateral_min
					+ proxy.lateral_max)), "kind": proxy.kind_tag(),
			"start": RaceCourse.reach_start(proxy), "end": RaceCourse.reach_end(proxy),
			"center": 0.5 * (proxy.s_min + proxy.s_max), "proxy": proxy,
		})
	_hazards.sort_custom(func(first: Dictionary, second: Dictionary) -> bool:
		if first["start"] != second["start"]:
			return float(first["start"]) < float(second["start"])
		return int(first["id"]) < int(second["id"]))
	if course.opportunity_set != null and not course.opportunity_set.launches.is_empty():
		var launch: LaunchOpportunity = course.opportunity_set.launches[0]
		_ramp_lane = launch.ramp.lanes[0]
		_ramp_from = launch.ramp.start_s - RAMP_KEEP_OUT_M
		_ramp_to = launch.landing_end_s
	if kind == Kind.SKILLED:
		_plan = route()


## The planned steps of the skilled run, in their order: `type` (`Step`), `id` (the opportunity,
## or the trick id of the launch), `lane` (where the action starts), `target` (where it ends),
## `reach` (the reach start of its first proxy, or the ramp start), `clearance`, `e` (E is held
## for it) and `chain` (E stays down into the next step).
func plan() -> Array[Dictionary]:
	return _plan


## The bits that the pilot holds down in the tick of its last `decide` (E or nothing).
func held_bits() -> int:
	return _held


## The route of the skilled run (see the head of the file): the rows of the course that hold
## opportunities, and the launch, ordered by their first approach trigger; for each row every
## option (a slide in its lane; a dodge from its lane into each target lane next to it; the
## launch in the lane of its ramp). The programme keeps, for each lane in which a row can be left,
## the cheapest way there: a row not taken costs `SKIP_COST`, a lane change one, and a row whose
## lane changes do not fit into the way since the last planned clearance cannot be taken that way.
## Ties keep the way found first: through the lower lane, then the lower opportunity id.
func route() -> Array[Dictionary]:
	var stages: Array[Array] = _stages()
	var lanes: int = _params.lane_count
	var costs: PackedInt32Array = PackedInt32Array()
	costs.resize(lanes)
	costs.fill(SKIP_COST * 100000)
	costs[home_lane] = 0
	var paths: Array[Array] = []
	var clears: PackedFloat64Array = PackedFloat64Array()
	for lane: int in lanes:
		paths.append([])
		clears.append(0.0)
	for stage: Array in stages:
		var next_costs: PackedInt32Array = costs.duplicate()
		var next_paths: Array[Array] = []
		var next_clears: PackedFloat64Array = clears.duplicate()
		for lane: int in lanes:
			next_paths.append(paths[lane])
			next_costs[lane] = costs[lane] + SKIP_COST
		for before: int in lanes:
			for option: Dictionary in stage:
				var changes: int = absi(int(option["lane"]) - before)
				var room: float = float(option["reach"]) - ROUTE_ARRIVE_M - clears[before]
				if changes > 0 and float(changes) * ROUTE_LANE_CHANGE_M > room:
					continue
				var cost: int = costs[before] + changes
				var exit: int = option["target"]
				if cost < next_costs[exit]:
					next_costs[exit] = cost
					var path: Array = paths[before].duplicate()
					path.append(option)
					next_paths[exit] = path
					next_clears[exit] = maxf(clears[before], float(option["clearance"]) + 0.5)
		costs = next_costs
		paths = next_paths
		clears = next_clears
	var best: int = 0
	for lane: int in lanes:
		if costs[lane] < costs[best]:
			best = lane
	var steps: Array[Dictionary] = []
	for option: Dictionary in paths[best]:
		steps.append(option.duplicate())
	for index: int in steps.size():
		var step: Dictionary = steps[index]
		var dodge: bool = int(step["type"]) == Step.DODGE
		step["e"] = dodge and powerstep_use != PowerstepUse.OFF
		var chained: bool = false
		if dodge and powerstep_use == PowerstepUse.CHAIN and index + 1 < steps.size():
			var after: Dictionary = steps[index + 1]
			chained = (int(after["type"]) == Step.DODGE and float(after["clearance"])
					- float(step["clearance"]) <= _flow.powerstep_chain_gap_seconds
					* _params.base_speed - CHAIN_MARGIN_M)
		elif dodge and powerstep_use == PowerstepUse.CHAIN_THROUGH:
			var next: int = _next_dodge(steps, index)
			if next > index and (float(steps[next]["clearance"]) - float(step["clearance"])
					<= _flow.powerstep_chain_gap_seconds * _params.base_speed - CHAIN_MARGIN_M):
				chained = true
				for between: int in range(index + 1, next):
					steps[between]["inside"] = true
		step["chain"] = chained
	return steps


## The index of the next planned dodge after `index`, or -1 (none, or a launch comes first).
static func _next_dodge(steps: Array[Dictionary], index: int) -> int:
	for later: int in range(index + 1, steps.size()):
		var type: int = steps[later]["type"]
		if type == Step.DODGE:
			return later
		if type == Step.LAUNCH:
			return -1
	return -1


## The options of the route by row: the opportunities of one row of the course (the row of their
## first proxy), and the launch; ordered by the first approach trigger of the row.
func _stages() -> Array[Array]:
	var by_row: Dictionary[float, Array] = {}
	var first: Dictionary[float, float] = {}
	if _course.opportunity_set == null:
		return []
	for opportunity: SkillOpportunity in _course.opportunity_set.opportunities:
		var proxy: CollisionProxy = PerfectKit.proxy_of(_course, opportunity.proxy_ids[0])
		var row: float = 0.5 * (proxy.s_min + proxy.s_max)
		if not by_row.has(row):
			by_row[row] = []
			first[row] = INF
		first[row] = minf(first[row], opportunity.approach_s)
		for lane: int in opportunity.lanes:
			var targets: Array[int] = [lane]
			if opportunity.action == SkillOpportunity.Action.DODGE:
				targets = []
				for target: int in opportunity.target_lanes:
					if absi(target - lane) == 1:
						targets.append(target)
			for target: int in targets:
				by_row[row].append({
					"type": Step.SLIDE if opportunity.action == SkillOpportunity.Action.SLIDE
							else Step.DODGE,
					"id": opportunity.id, "lane": lane, "target": target,
					"reach": RaceCourse.reach_start(proxy), "clearance": opportunity.clearance_s,
					"opportunity": opportunity, "proxy": proxy,
				})
	for launch: LaunchOpportunity in _course.opportunity_set.launches:
		var key: float = launch.ramp.start_s
		by_row[key] = [{
			"type": Step.LAUNCH, "id": launch.ramp.id, "lane": launch.ramp.lanes[0],
			"target": launch.ramp.lanes[0], "reach": launch.ramp.start_s,
			"clearance": launch.landing_end_s, "launch": launch,
		}]
		first[key] = launch.ramp.start_s - ROUTE_ARRIVE_M
	var rows: Array = by_row.keys()
	rows.sort_custom(func(a: float, b: float) -> bool:
		return first[a] < first[b] if first[a] != first[b] else a < b)
	var stages: Array[Array] = []
	for row: float in rows:
		var options: Array = by_row[row]
		options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["id"]) != int(b["id"]):
				return int(a["id"]) < int(b["id"])
			return int(a["target"]) < int(b["target"]))
		stages.append(options)
	return stages


## The bits that the racer presses in race tick `race_tick` (racing tick `racing_tick`), from its
## state after the tick before. `held_bits` then gives what it holds down in that tick.
func decide(race_tick: int, racing_tick: int, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	if motion.recovery_ticks_left > 0 or motion.mode == MotionState.Mode.RECOVERING:
		return 0
	if kind == Kind.SAFE:
		return _decide_safe(race_tick, motion)
	if kind == Kind.SAFE_E:
		var bits: int = _decide_safe(race_tick, motion)
		_hold_for_lane_changes(race_tick, motion, bits)
		return bits
	return _decide_skilled(race_tick, racing_tick, racer)


func _decide_safe(race_tick: int, motion: MotionState) -> int:
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	var answer: int = _answer_ahead(motion, speed, PackedInt32Array(), true)
	if answer != 0 or motion.is_changing_lane() or motion.mode != MotionState.Mode.GROUNDED:
		return answer
	var lane: int = motion.lane_to
	if lane != home_lane:
		var toward: int = lane + (1 if home_lane > lane else -1)
		if _is_free(toward, motion.s, motion.s + speed * ENTER_SECONDS, true):
			return _lane_bits(lane, toward)
	elif kind == Kind.SAFE_E:
		return _weave(race_tick, motion, speed)
	return 0


## The weave of `Kind.SAFE_E` on clear track (see the head of the file).
func _weave(race_tick: int, motion: MotionState, speed: float) -> int:
	if race_tick < _weave_after:
		return 0
	var until: float = motion.s + speed * WEAVE_FREE_SECONDS
	if not _is_free(home_lane, motion.s, until, true):
		return 0
	for side: int in [-1, 1]:
		if _is_free(home_lane + side, motion.s, until, true):
			_weave_after = race_tick + _config.seconds_to_ticks(WEAVE_FREE_SECONDS
					+ WEAVE_GAP_SECONDS)
			return _lane_bits(home_lane, home_lane + side)
	return 0


## E of `Kind.SAFE_E`: down from the tick of each pressed lane change, up `margin` ticks after the
## racer is in a lane again, unless another lane change is pressed before.
func _hold_for_lane_changes(race_tick: int, motion: MotionState, bits: int) -> void:
	if (bits & (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT)) != 0:
		_held = InputFrame.POWERSTEP
		_release_tick = -1
		return
	if _held == 0 or motion.is_changing_lane():
		return
	if _release_tick < 0:
		_release_tick = race_tick + _margin
	elif race_tick >= _release_tick:
		_held = 0
		_release_tick = -1


func _decide_skilled(race_tick: int, racing_tick: int, racer: RacerState) -> int:
	var motion: MotionState = racer.motion
	var flow: FlowComponent = racer.flow
	var speed: float = maxf(motion.forward_speed, MIN_SPEED_MPS)
	_track_e(race_tick, flow)
	var bits: int = _launch_presses(race_tick, racer)
	var rear: float = motion.s - 0.5 * _params.racer_length
	while _step < _plan.size() and _is_done(_plan[_step], racer, rear):
		var done: Dictionary = _plan[_step]
		if (powerstep_use != PowerstepUse.HOLD and bool(done["e"]) and _held != 0
				and _release_tick < 0 and not bool(done["chain"])):
			_release_tick = race_tick + _margin
		_step += 1
	var lane_after: int = motion.lane_to
	bits |= _early_slide(racing_tick, motion)
	var planned: PackedInt32Array = PackedInt32Array()
	for index: int in range(_step, mini(_step + 2, _plan.size())):
		var step: Dictionary = _plan[index]
		if int(step["type"]) != Step.LAUNCH:
			planned.append_array((step["opportunity"] as SkillOpportunity).proxy_ids)
		bits |= _planned_press(step, index == _step, racing_tick, motion, lane_after)
		if (bits & (InputFrame.LANE_LEFT | InputFrame.LANE_RIGHT)) != 0:
			lane_after = int(step["target"])
	if bits == 0 and not racer.launch.is_open():
		bits = _transit(motion, speed)
	if bits == 0 and not racer.launch.is_open():
		bits = _answer_ahead(motion, speed, planned, false)
	bits |= _boost(race_tick, motion, flow)
	return bits


## E: down from `margin` ticks before the press of a planned dodge (`_planned_press`), up again
## `margin` ticks after the tick in which its transition qualified, unless it chains; with
## `PowerstepUse.HOLD` up again `margin` ticks after its chain has expired.
func _track_e(race_tick: int, flow: FlowComponent) -> void:
	var chain: int = flow.powerstep.chain_count
	if powerstep_use == PowerstepUse.HOLD:
		if chain == 0 and _last_chain > 0 and _held != 0 and _release_tick < 0:
			_release_tick = race_tick + _margin
	elif chain > _last_chain and _held != 0 and _release_tick < 0:
		var step: Dictionary = _plan[_step] if _step < _plan.size() else {}
		var chained: bool = ((not step.is_empty() and bool(step.get("chain", false))
				and int(step["type"]) == Step.DODGE) or bool(step.get("inside", false)))
		# The step that qualified may already be behind: the chain flag of the dodge that E is
		# held for decides, which is the current step until its clearance.
		if not chained:
			_release_tick = race_tick + _margin
	_last_chain = chain
	if _release_tick >= 0 and race_tick >= _release_tick:
		_held = 0
		_release_tick = -1


## The press of one planned step, if its moment has come. `current` is false for the step after
## the current one: only a slide in the lane that this tick's dodge changes into is pressed early.
func _planned_press(step: Dictionary, current: bool, racing_tick: int, motion: MotionState,
		lane_after: int) -> int:
	if bool(step.get("pressed", false)):
		return 0
	var type: int = step["type"]
	if type == Step.LAUNCH:
		return 0
	var opportunity: SkillOpportunity = step["opportunity"]
	var proxy: CollisionProxy = step["proxy"]
	var tick_step: float = motion.forward_speed * _params.tick_seconds
	if type == Step.SLIDE:
		if lane_after != int(step["lane"]) or motion.mode != MotionState.Mode.GROUNDED:
			return 0
		var last_slide: int = PerfectKit.last_safe(proxy, _params, _config, opportunity.action,
				motion.s, tick_step, racing_tick)
		# A late slide: the dodge of this tick changes into the lane of the sign after the last
		# safe initiation of the slide, and the racer would still meet the sign (`_slide_needed`).
		# The slide is pressed with it all the same (outside its window): it makes the racer low
		# in this tick, before it moves into the lane.
		var late: bool = (last_slide < 0 and lane_after != motion.lane_to
				and _slide_needed(proxy, motion.lane_to, motion.s, tick_step, 0))
		if not late and (last_slide < 0 or last_slide > _half_window):
			return 0
		step["pressed"] = true
		return InputFrame.SLIDE
	if not current or motion.lane_to != int(step["lane"]) or motion.is_changing_lane():
		return 0
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		return 0
	var last: int = PerfectKit.last_safe(proxy, _params, _config, opportunity.action, motion.s,
			tick_step, racing_tick)
	if last < 0:
		return 0
	if bool(step["e"]) and last <= _half_window + _margin:
		_held = InputFrame.POWERSTEP
		if powerstep_use == PowerstepUse.HOLD:
			_release_tick = -1
	if last > _half_window:
		return 0
	step["pressed"] = true
	return PerfectKit.press_of(opportunity, int(step["lane"]), int(step["target"]))


## The early slide (see the head of the file): the current step is a dodge that is not pressed
## yet, the next one a slide in its target lane. In a tick in which the dodge is due within
## `margin` ticks (its last safe initiation lies at most half the window plus `margin` ahead, so E
## goes down for it now; it is pressed `last - half window` ticks later), if the last safe
## initiation of the slide comes before that press and the racer would still meet the sign
## (`_slide_needed`), the slide is pressed now in the lane of the dodge: it matches no
## opportunity there at any rate (no perfect slide), and the racer is low before it moves under
## the sign.
func _early_slide(racing_tick: int, motion: MotionState) -> int:
	if (_step + 1 >= _plan.size() or motion.mode != MotionState.Mode.GROUNDED
			or motion.is_changing_lane()):
		return 0
	var dodge: Dictionary = _plan[_step]
	var slide: Dictionary = _plan[_step + 1]
	if (int(dodge["type"]) != Step.DODGE or int(slide["type"]) != Step.SLIDE
			or bool(dodge.get("pressed", false)) or bool(slide.get("pressed", false))
			or int(slide["lane"]) != int(dodge["target"])
			or motion.lane_to != int(dodge["lane"])):
		return 0
	var sign: CollisionProxy = slide["proxy"]
	var tick_step: float = motion.forward_speed * _params.tick_seconds
	var last: int = PerfectKit.last_safe(dodge["proxy"], _params, _config,
			(dodge["opportunity"] as SkillOpportunity).action, motion.s, tick_step, racing_tick)
	if last <= _half_window or last > _half_window + _margin:
		return 0
	var delay: int = last - _half_window
	var last_slide: int = PerfectKit.last_safe(sign, _params, _config,
			(slide["opportunity"] as SkillOpportunity).action, motion.s, tick_step, racing_tick)
	if last_slide >= delay or not _slide_needed(sign, motion.lane_to, motion.s, tick_step, delay):
		return 0
	slide["pressed"] = true
	return InputFrame.SLIDE


## True if a racer that is not low, runs `step` metres per tick from `s` (the start of this tick)
## and starts a lane change from `from_lane` into the lane of the sign `delay` ticks later would
## meet the sign, or would pass it by less than `margin` ticks: its volume enters the lateral reach
## of the sign (the lane change moves one lane width in `lane_change_ticks` at a steady rate)
## before, or less than `margin` ticks after, its rear has passed the reach of the sign. A
## sign that does not move.
func _slide_needed(sign: CollisionProxy, from_lane: int, s: float, step: float,
		delay: int) -> bool:
	if step <= 0.0:
		return true
	var centre: float = 0.5 * (sign.lateral_min + sign.lateral_max)
	var gap: float = (absf(_params.lane_center(from_lane) - centre)
			- 0.5 * (sign.lateral_max - sign.lateral_min) - 0.5 * _params.racer_width)
	var lateral_ticks: float = (maxf(gap, 0.0) / _params.lane_width
			* float(_params.lane_change_ticks))
	var rear_clear_ticks: float = ((RaceCourse.reach_end(sign) + 0.5 * _params.racer_length - s)
			/ step - float(delay))
	return lateral_ticks < rear_clear_ticks + float(_margin)


## A planned step is done once the rear of the racer is past its clearance and its lane change
## has completed; the launch once the racer is down again beyond the ramp.
func _is_done(step: Dictionary, racer: RacerState, rear: float) -> bool:
	var motion: MotionState = racer.motion
	if int(step["type"]) == Step.LAUNCH:
		return (_launch_seen and not racer.launch.is_open()
				and motion.mode != MotionState.Mode.AIRBORNE) or rear >= float(step["clearance"])
	return rear >= float(step["clearance"]) and not motion.is_changing_lane()


## JUMP_CONTEXT in the middle of the trick window and of the landing window of an open launch
## (01 "Perfect actions"; the windows by the formulas of tests/flow/launch_kit.gd).
func _launch_presses(race_tick: int, racer: RacerState) -> int:
	var launch: LaunchState = racer.launch
	if not launch.is_open():
		return 0
	if not _launch_seen:
		_launch_seen = true
		var opportunity: LaunchOpportunity = _course.opportunity_set.launches[0]
		var take_off: int = launch.take_off_tick
		var offset: int = _config.seconds_to_ticks(opportunity.trick_offset_seconds)
		var trick: int = _config.seconds_to_ticks(_flow.trick_window_seconds)
		var landing: int = _config.seconds_to_ticks(_flow.landing_window_seconds)
		@warning_ignore("integer_division")
		var trick_middle: int = trick / 2
		@warning_ignore("integer_division")
		var landing_middle: int = landing / 2
		var contact: int = LaunchKit.contact_tick(_params, take_off, racer.motion.height,
				racer.motion.vertical_speed)
		_trick_tick = take_off + offset + trick_middle
		_landing_tick = contact - landing_middle
	if race_tick == _trick_tick or race_tick == _landing_tick:
		return InputFrame.JUMP_CONTEXT
	return 0


## One lane change towards the lane of the current step, once the lane is free up to its hazard
## (a lane on the way: for `CROSS_SECONDS`). None while E is held, except inside a chain.
func _transit(motion: MotionState, speed: float) -> int:
	if _step >= _plan.size() or motion.is_changing_lane():
		return 0
	if motion.mode != MotionState.Mode.GROUNDED and motion.mode != MotionState.Mode.SLIDING:
		return 0
	var step: Dictionary = _plan[_step]
	var lane: int = motion.lane_to
	var target: int = step["lane"]
	if lane == target or bool(step.get("pressed", false)):
		return 0
	if _held != 0 and powerstep_use != PowerstepUse.HOLD:
		var previous: Dictionary = _plan[_step - 1] if _step > 0 else {}
		if previous.is_empty() or not (bool(previous.get("chain", false))
				or bool(previous.get("inside", false))):
			return 0
	var toward: int = lane + (1 if target > lane else -1)
	var own: PackedInt32Array = PackedInt32Array()
	if int(step["type"]) != Step.LAUNCH:
		own = (step["opportunity"] as SkillOpportunity).proxy_ids
	if not _is_free(target, motion.s, float(step["reach"]), false, own):
		return 0
	for between: int in range(toward, target, 1 if target > lane else -1):
		if not _is_free(between, motion.s, motion.s + speed * CROSS_SECONDS, false):
			return 0
	return _lane_bits(lane, toward)


## BOOST `margin` ticks after it became legal (see the head of the file), at `boost_at_flow`.
func _boost(race_tick: int, motion: MotionState, flow: FlowComponent) -> int:
	var wanted: int = boost_at_flow
	if not boost_plan.is_empty():
		wanted = boost_plan[mini(_spends, boost_plan.size() - 1)]
	var at: int = wanted if wanted > 0 else _flow.boost_threshold_flow
	var legal: bool = (flow.meter >= maxi(at, _flow.boost_threshold_flow)
			and flow.boost.kind == BoostState.Kind.NONE and flow.boost.cooldown_ticks_left == 0
			and motion.recovery_ticks_left == 0 and flow.powerstep.turbo_tier == 0)
	if not legal:
		_legal_since = -1
		return 0
	if _legal_since < 0:
		_legal_since = race_tick
	if race_tick < _legal_since + _margin:
		return 0
	_legal_since = -1
	_spends += 1
	return InputFrame.BOOST


## The safe answer to the first proxy ahead in the lane of the racer that is not in `skip` and
## has not been answered (see the head of the file).
func _answer_ahead(motion: MotionState, speed: float, skip: PackedInt32Array,
		safe: bool) -> int:
	var lane: int = motion.lane_to
	var front: float = motion.s + 0.5 * _params.racer_length
	var rear: float = motion.s - 0.5 * _params.racer_length
	for hazard: Dictionary in _hazards:
		var id: int = hazard["id"]
		if (int(hazard["lane"]) != lane or float(hazard["end"]) <= rear or skip.has(id)
				or _answered.has(id)):
			continue
		var kind_tag: StringName = hazard["kind"]
		if kind_tag == CollisionProxy.TAG_BLOCKS:
			if float(hazard["start"]) - front > speed * DODGE_LEAD_SECONDS:
				return 0
			if motion.is_changing_lane():
				return 0
			var target: int = _nearest_free_lane(lane, motion.s, speed, safe)
			return _lane_bits(lane, target) if target >= 0 else 0
		var lead: float = SLIDE_LEAD_SECONDS
		if kind_tag != CollisionProxy.TAG_OVERHEAD:
			lead = JUMP_LEAD_SECONDS
		if float(hazard["center"]) - motion.s > speed * lead:
			return 0
		if motion.mode != MotionState.Mode.GROUNDED:
			return 0
		_answered[id] = true
		return InputFrame.SLIDE if kind_tag == CollisionProxy.TAG_OVERHEAD else InputFrame.JUMP
	return 0


## True if `lane` exists and no proxy outside `skip` stands in it from `BEHIND_M` behind `s` to
## `until_s`; for the safe racer the lane of the ramp is closed near the launch.
func _is_free(lane: int, s: float, until_s: float, safe: bool,
		skip: PackedInt32Array = PackedInt32Array()) -> bool:
	if not _params.is_lane(lane):
		return false
	if safe and lane == _ramp_lane and s - BEHIND_M < _ramp_to and until_s > _ramp_from:
		return false
	for hazard: Dictionary in _hazards:
		if (int(hazard["lane"]) == lane and not skip.has(int(hazard["id"]))
				and float(hazard["end"]) > s - BEHIND_M and float(hazard["start"]) < until_s):
			return false
	return true


## The nearest lane that is free for `ENTER_SECONDS`, every lane on the way free for
## `CROSS_SECONDS`; of two at one distance the one towards the home lane, from the home lane the
## lower one. -1 if there is none.
func _nearest_free_lane(lane: int, s: float, speed: float, safe: bool) -> int:
	var first_side: int = -1
	if lane < home_lane:
		first_side = 1
	for distance: int in range(1, _params.lane_count):
		for side: int in [first_side, -first_side]:
			var candidate: int = lane + side * distance
			if not _is_free(candidate, s, s + speed * ENTER_SECONDS, safe):
				continue
			var crossable: bool = true
			for between: int in range(1, distance):
				crossable = crossable and _is_free(lane + side * between, s,
						s + speed * CROSS_SECONDS, safe)
			if crossable:
				return candidate
	return -1


func _lane_bits(from: int, to: int) -> int:
	return InputFrame.LANE_RIGHT if to > from else InputFrame.LANE_LEFT
