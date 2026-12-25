extends SceneTree
## Reviewer probe (REV-02-powerstep-chain), read-only use of the project code:
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-powerstep-chain/probe_release_timing.gd
## On the fixture course of tests/flow/perfect_kit.gd (full blocker 12), at 12 m/s and both rates,
## a lane change started one tick before the perfect window (inside the 0.4 s challenge window):
##  A. E held through the clearance (reference: qualifies, chain 1).
##  B. E held only in the tick of the lane change press (a tap), up afterwards.
##  C. E held through the completed lane change, released before the clearance tick.
##  D. E released exactly in the tick in which the transition qualifies.
## For each case prints the Powerstep and cashout records, the chain and whether E is held when the
## transition qualifies, then presses and releases E once more and prints what that cashes out.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const PowerstepKit := preload("res://tests/flow/powerstep_kit.gd")


func _initialize() -> void:
	var course: RaceCourse = PerfectKit.fixture_course()
	for rate: int in [60, 120]:
		var challenge: int = Kit.load_simulation(rate).seconds_to_ticks(0.4)
		var approach: Dictionary = PerfectKit.approach(course, rate, 12.0, PerfectKit.BLOCKER, 0,
				challenge)
		var simulation: RaceSimulation = approach["simulation"]
		var last: int = approach["last"]
		var window: int = approach["window"]
		var press: int = approach["press"]
		var lane_change: int = simulation.get_params().lane_change_ticks
		var offset: int = last - window
		var count: int = int(approach["clearance"]) + 4
		# A: reference, and the offset of the qualification tick.
		var qualified_offset: int = _case(simulation, approach, "A_held_through", rate, offset,
				press, count, count)
		# B: a tap of E in the press tick only.
		_case(simulation, approach, "B_tap_at_start", rate, offset, press, count, offset + 1)
		# C: released after the lane change completed, before the clearance.
		_case(simulation, approach, "C_released_before_clearance", rate, offset, press, count,
				offset + lane_change + 2)
		# D: released in the tick of the qualification.
		if qualified_offset >= 0:
			_case(simulation, approach, "D_released_in_qualifying_tick", rate, offset, press, count,
					qualified_offset)
	quit(0)


## Plays one case from the placed race; E is held in the offsets before `held_until`. Returns the
## offset (from the placed tick) of the `powerstep_qualified` event, or -1.
func _case(simulation: RaceSimulation, approach: Dictionary, name: String, rate: int,
		offset: int, press: int, count: int, held_until: int) -> int:
	simulation.restore(approach["placed"])
	var origin: int = simulation.get_tick()
	var events: Array[RaceEvent] = PowerstepKit.play(simulation, count, {offset: press},
			held_until)
	var qualified_offset: int = -1
	var held_at_qualify: String = "n/a"
	for event: RaceEvent in events:
		if event.type == RaceEvents.POWERSTEP_QUALIFIED:
			qualified_offset = event.tick - origin
			held_at_qualify = str(qualified_offset < held_until)
	var records: PackedStringArray = PowerstepKit.reasons(
			PowerstepKit.powerstep_records(simulation))
	var cashouts: PackedStringArray = PowerstepKit.reasons(
			FlowKit.records(simulation, SkillLog.OUTCOME_CASHOUT))
	var powerstep: PowerstepState = PowerstepKit.powerstep(simulation)
	var meter: int = FlowKit.racer(simulation).flow.meter
	print(("PROBE rate=%d case=%s press_offset=%d held_until=%d qualified_offset=%d "
			+ "e_held_when_qualified=%s powerstep_records=%s cashout_records=%s chain=%d charge=%d "
			+ "modifier_held=%s meter=%d") % [rate, name, offset, held_until, qualified_offset,
			held_at_qualify, records, cashouts, powerstep.chain_count, powerstep.charge,
			powerstep.modifier_held, meter])
	# One more press and release of E: one tick down, then up.
	var after: Array[RaceEvent] = PowerstepKit.play(simulation, 2, {}, 1)
	var cashed: Array[RaceEvent] = Kit.events_of(after, RaceEvents.POWERSTEP_CASHOUT)
	var tier: int = int(cashed[0].magnitude) if cashed.size() == 1 else 0
	print("PROBE_AFTER rate=%d case=%s second_tap_cashouts=%d tier=%d turbo_tier=%d" % [rate, name,
			cashed.size(), tier, PowerstepKit.powerstep(simulation).turbo_tier])
	return qualified_offset
