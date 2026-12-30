extends RefCounted
## Helpers of the slipstream suites (tests/flow/test_slipstream_*.gd; docs/FLOW_SYSTEM.md section
## 21; docs/TECHNICAL_PLAN.md TD-059; guards D1 to D6 of docs/plans/PHASE_03.md section 4.4):
## races of rivals on the open course of tests/flow/flow_kit.gd, racers placed through a restore,
## and the draft events of one racer over a run of ticks.
## Bound by path: `preload("res://tests/flow/draft_kit.gd")`.
##
## The numbers below are those of 01 "Slipstream / overtaking", written out: a test never asks
## `FlowConfig` or `SlipstreamJudge` what it should expect.

const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const RATES: PackedInt32Array = [60, 120]
## The base speed of the tunables, in metres per second.
const SPEED: float = 12.0
const MIN_GAP: float = 2.0
const MAX_GAP: float = 8.0
const LATERAL: float = 0.8
## The most FLOW of one continuous encounter.
const CAP: int = 12
## Per tick rate: the ticks of the 0.5 s before a draft earns, of one point at 3 FLOW per second,
## and of the 2 s outside the range that close an encounter.
const DELAY: Dictionary[int, int] = {60: 30, 120: 60}
const POINT: Dictionary[int, int] = {60: 20, 120: 40}
const RENEWAL: Dictionary[int, int] = {60: 120, 120: 240}
## 2^-30 m, about a nanometre: the distance of the far side of each bound in the race tests.
const EPSILON: float = 1.0 / 1073741824.0
## Where the racer behind starts. Between 256 m and 512 m every position is a multiple of
## 2^-44 m, so two racers that run at one speed keep a gap of 2 m, of 8 m or of one of them and
## `EPSILON` to the bit for 20 s: the race tests stand on the bounds themselves.
const BEHIND_S: float = 260.0
const COURSE_M: float = 6000.0
const PAIR: PackedInt32Array = [0, 1]


## A race of the slots on the open course, 6000 m long, after its first racing tick.
static func race(rate: int, slots: PackedInt32Array, flow_config: FlowConfig = null,
		scales: PackedFloat64Array = PackedFloat64Array()) -> RaceSimulation:
	return FlowKit.open_race(rate, slots, flow_config, scales, COURSE_M)


## Puts the racer at `index` of a state on the ground of route 0 at `s` metres, `lateral` metres
## from the centreline (the centre of lane 2 of the five), at `speed`. No lane change runs, so
## the movement keeps the lateral.
static func put(state: RaceState, index: int, s: float, lateral: float = 0.0,
		speed: float = SPEED) -> void:
	var motion: MotionState = state.racers[index].motion
	motion.reset_to_lane(2, lateral)
	motion.s = s
	motion.forward_speed = speed


## A race of the slots 0 and 1 in which the racer of slot 0 runs `gap` metres behind the racer
## of slot 1, which runs `lateral` metres beside its line. Null if the state is refused.
static func pair(rate: int, gap: float, lateral: float = 0.0,
		flow_config: FlowConfig = null) -> RaceSimulation:
	var simulation: RaceSimulation = race(rate, PAIR, flow_config)
	var state: RaceState = Kit.read_state(simulation)
	put(state, 0, BEHIND_S)
	put(state, 1, BEHIND_S + gap, lateral)
	return simulation if Kit.write_state(simulation, state) == OK else null


## Steps a race `ticks` ticks without an input, numbered from `first`. Returns what the racer of
## `slot` got: `points`, the number of the tick of every draft point (a `flow_granted` with the
## tag `draft`); `paid`, the FLOW that those points paid; `marks`, one text per `draft_started`
## and `draft_ended`: the number of the tick, the type, its tag and its magnitude.
static func run(simulation: RaceSimulation, slot: int, ticks: int,
		first: int = 1) -> Dictionary[String, Variant]:
	var points: PackedInt32Array = PackedInt32Array()
	var marks: PackedStringArray = PackedStringArray()
	var paid: int = 0
	var no_inputs: Array[InputFrame] = []
	for number: int in range(first, first + ticks):
		for event: RaceEvent in simulation.step(no_inputs):
			if event.actor_slot != slot:
				continue
			if event.type == RaceEvents.FLOW_GRANTED:
				if event.context_tags.has(SlipstreamJudge.TAG_DRAFT):
					points.append(number)
					paid += int(event.magnitude)
			elif event.type == RaceEvents.DRAFT_STARTED or event.type == RaceEvents.DRAFT_ENDED:
				marks.append("%d %s %s %d" % [number, event.type, event.context_tags[0],
						int(event.magnitude)])
	return {"points": points, "paid": paid, "marks": marks}


## The numbers of the draft ticks in which the first `count` points of a draft arrive at a rate:
## one every `POINT` ticks after the `DELAY`.
static func point_ticks(rate: int, count: int) -> PackedInt32Array:
	var ticks: PackedInt32Array = PackedInt32Array()
	for index: int in range(1, count + 1):
		ticks.append(DELAY[rate] + POINT[rate] * index)
	return ticks


## The records of the skill log of a race for one slot, each as `outcome/reason`, in order.
static func records(simulation: RaceSimulation, slot: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.slot == slot:
			found.append("%s/%s" % [entry.outcome, entry.reason])
	return found


## A motion on the ground of a route for the questions that a test asks the judge directly.
static func motion_at(s: float, lateral: float = 0.0, height: float = 0.0,
		route: int = 0) -> MotionState:
	var motion: MotionState = MotionState.new()
	motion.reset_to_lane(2, lateral)
	motion.route_id = route
	motion.s = s
	motion.height = height
	return motion


## A judge of a course with the given proxies at a rate, outside every race.
static func judge(rate: int, proxies: Array[CollisionProxy] = []) -> SlipstreamJudge:
	var simulation: SimulationConfig = Kit.load_simulation(rate)
	return SlipstreamJudge.new(FlowKit.economy(rate), simulation, Kit.RACE_ID, proxies,
			HazardField.new(proxies, simulation))
