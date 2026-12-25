extends RefCounted
## Helpers of the FLOW suites (tests/flow; docs/FLOW_SYSTEM.md). Grants are fed directly: the
## economy alone (`economy`), or a race through its test entry point
## `RaceSimulation.submit_skill_event` on a course without hazards (`open_race`).
## Bound by path: `preload("res://tests/flow/flow_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")

const RATES: PackedInt32Array = [60, 120]
const CONFIG_PATH: String = "res://resources/flow/flow_config.tres"
## The action code of the grants of these suites (no source exists yet).
const ACTION: int = 1
## The combo multiplier of 0 to 14 prior qualifying events (01 "FLOW economy"): written out, not
## computed, so that a wrong tier table cannot agree with itself.
const TIERS: PackedInt32Array = [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5]


## A copy of the FLOW tunables of the data file (made from the copy that `Kit.master_of` keeps).
static func config() -> FlowConfig:
	return (Kit.master_of(CONFIG_PATH) as FlowConfig).duplicate() as FlowConfig


static func economy(rate: int, flow_config: FlowConfig = null) -> FlowEconomy:
	return FlowEconomy.new(flow_config if flow_config != null else config(),
			Kit.load_simulation(rate), Kit.RACE_ID)


## The key of the reward of an opportunity of a racer of the race of the kit.
static func key(slot: int, opportunity: int, action: int = ACTION) -> int:
	return SkillActionId.create(Kit.RACE_ID, slot, opportunity, action).key()


## A skill grant of a hazard group; the group is the opportunity unless one is given.
static func hazard(slot: int, opportunity: int, base: int, group: int = -1) -> SkillEvent:
	return SkillEvent.skill(key(slot, opportunity), opportunity if group < 0 else group,
			RewardGroup.Kind.HAZARD, base)


static func launch(slot: int, opportunity: int, base: int, group: int) -> SkillEvent:
	return SkillEvent.skill(key(slot, opportunity), group, RewardGroup.Kind.LAUNCH, base)


static func passive(slot: int, opportunity: int, base: int) -> SkillEvent:
	return SkillEvent.passive(key(slot, opportunity), base)


## A race of the slots on a course without hazards, 600 m unless `finish_s` is given, with
## checkpoints at a third and two thirds of it, through its countdown and its first racing tick
## (the one that publishes `race_started`), so that a step publishes FLOW events alone.
static func open_race(rate: int, slots: PackedInt32Array, flow_config: FlowConfig = null,
		scales: PackedFloat64Array = PackedFloat64Array(),
		finish_s: float = 600.0) -> RaceSimulation:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots)
	race_setup.course = Kit.load_open_course(PackedFloat64Array([finish_s / 3.0,
			finish_s * 2.0 / 3.0]), finish_s)
	race_setup.flow = flow_config
	race_setup.speed_scales = scales
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	Kit.skip_countdown(simulation)
	Kit.step_idle(simulation, 1)
	return simulation


## One tick in which the racer of `slot` presses `pressed`. Returns the events of the tick.
static func step_pressed(simulation: RaceSimulation, slot: int, pressed: int) -> Array[RaceEvent]:
	var inputs: Array[InputFrame] = []
	inputs.resize(slot + 1)
	inputs[slot] = InputFrame.create(simulation.get_tick(), pressed)
	return simulation.step(inputs)


## A copy of the racer at `index`.
static func racer(simulation: RaceSimulation, index: int = 0) -> RacerState:
	return Kit.read_state(simulation).racers[index]


## Puts FLOW and a combo with a long grace into the racer at `index`, through a restore.
static func set_flow(simulation: RaceSimulation, index: int, meter: int, combo: int,
		grace_ticks: int = 100000) -> Error:
	var state: RaceState = Kit.read_state(simulation)
	var flow: FlowComponent = state.racers[index].flow
	flow.meter = meter
	flow.combo_count = combo
	flow.grace_ticks_left = grace_ticks if combo > 0 else 0
	return Kit.write_state(simulation, state)


## The records of the skill log of a race with the outcome and, if given, the reason.
static func records(simulation: RaceSimulation, outcome: StringName,
		reason: StringName = &"") -> Array[SkillLogEntry]:
	var found: Array[SkillLogEntry] = []
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.outcome == outcome and (reason == &"" or entry.reason == reason):
			found.append(entry)
	return found


## The types of events, in order.
static func types(events: Array[RaceEvent]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for event: RaceEvent in events:
		found.append(String(event.type))
	return found
