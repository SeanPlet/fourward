extends RefCounted
## Gate criterion G2 of docs/plans/PHASE_02.md section 4.2 (a skilled run beats a safe run) and
## the comparisons of 06 experiments 1 to 3 (docs/BALANCE_NOTES.md; docs/FLOW_SYSTEM.md section
## 18). The pilot tests/flow/skill_run_pilot.gd presses the safe and the skilled run; `record`
## turns one of its races into a recorded script, which tests/flow/record_skill_runs.gd writes
## beside the Phase 01 scripts as `skill_safe` and `skill_skilled`; `play` runs a script at a rate
## under a `CleanFinishChecker` and measures what the comparison reports; `judge` applies plan
## section 4.2 to the runs of both scripts at both rates, each twice. Shared by the recording tool,
## the comparison tool tests/flow/skill_comparison.gd and tests/flow/test_skilled_vs_safe.gd.
## Bound by path: `preload("res://tests/flow/skill_comparison_kit.gd")`.
##
## What `play` measures, besides the checker: the FLOW granted (every `flow_granted` event)
## and spent (the spends of `boost_started` and `overdrive_started`), the boosts, Overdrives,
## cashouts and mini-turbos, the perfect actions by kind, and the speed sources. A source (a
## boost, an Overdrive, a mini-turbo) starts in the FLOW part of a tick before the movement and
## ends after the movement (its expiry, a crash or the finish), so it applies in every tick from
## the tick of its start event to the tick of its end event, both included; a tick with a source
## is a tick whose strongest multiplier lies above 1 (every source of the data multiplies by more
## than 1). The share of such ticks among the racing ticks up to the finish and the longest run of
## them are reported. The effective forward speed is the larger of the forward speed after a tick
## and the way of the tick per tick time. An action start is a lane change whose target changed, a
## slide that began or a jump that left the ground; for each one the last safe initiation of every
## opportunity that it could be matched to (its action, its lane, the racer between the approach
## trigger and the clearance boundary) is computed by the formula of tests/flow/perfect_kit.gd,
## not by the validator, and a start inside the perfect window is listed in `window_starts`.

const Kit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")

const SAFE_SCRIPT: String = "skill_safe"
const SKILLED_SCRIPT: String = "skill_skilled"
const SCRIPTS: PackedStringArray = [SAFE_SCRIPT, SKILLED_SCRIPT]
## The pilot records at this rate; the scripts hold seconds and play at every rate.
const RECORD_RATE: int = 120
## The seed after that of tests/flow/record_skill_recovery.gd (20261215); slot 0 starts in lane 2.
const RACE_SEED: int = 20261216
const SLOT: int = 0
const SPEED: float = 12.0
## 01 "Boost and Overdrive": the effective forward speed never exceeds the cap of 18 m/s.
const SPEED_CAP: float = 18.0
## 06 experiment 1: "try 5–12% time improvement".
const BAND_LOW_PERCENT: float = 5.0
const BAND_HIGH_PERCENT: float = 12.0
const TOLERANCE: float = 0.000000001
const DESCRIPTIONS: Dictionary[String, String] = {
	SAFE_SCRIPT: ("Middle start, no FLOW. Every blocker is left by a lane change, every sign slid"
			+ " under and every barricade or gap jumped before its perfect window; never E, never"
			+ " BOOST, never the lane of the ramp (G2 safe run, tests/flow/skill_run_pilot.gd)."),
	SKILLED_SCRIPT: ("Middle start, no cards. The route of one opportunity per row: perfect"
			+ " slides and dodges in the middle of their windows with E held for a Powerstep on"
			+ " each dodge, the chain 111-123 and its cashout, the marked launch with the trick and"
			+ " the perfect landing, and BOOST whenever it is legal (G2 skilled run,"
			+ " tests/flow/skill_run_pilot.gd)."),
}

const _BOOST_STARTS: Array[StringName] = [RaceEvents.BOOST_STARTED, RaceEvents.OVERDRIVE_STARTED]
const _BOOST_ENDS: Array[StringName] = [RaceEvents.BOOST_ENDED, RaceEvents.OVERDRIVE_ENDED]


## The script that the pilot of `kind` presses in one race at `RECORD_RATE`, with `flow` as the
## tunables of the economy (null: the defaults), `use` and `boost_at` (`Pilot.boost_at_flow`) for
## the skilled pilot. Its presses are stored with their race time in seconds, its holds of E as
## holds (`RaceInputScript`): down from the first tick in which the pilot holds E, up in the first
## tick in which it does not. Returns `recording`, `plan` and `route_ids`.
static func record(kind: Pilot.Kind, flow: FlowConfig = null,
		use: Pilot.PowerstepUse = Pilot.PowerstepUse.CHAIN, script_name: String = "",
		boost_at: int = 0) -> Dictionary:
	var race_setup: RaceSetup = Kit.make_setup(RECORD_RATE, PackedInt32Array([SLOT]), SPEED)
	race_setup.race_seed = RACE_SEED
	race_setup.flow = flow
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var pilot: Pilot = Pilot.new(kind, race_setup.course, simulation.get_params(),
			race_setup.config, flow, use)
	pilot.boost_at_flow = boost_at
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = StringName(script_name)
	recording.description = DESCRIPTIONS.get(script_name, "")
	recording.course_id = race_setup.course.course_id
	recording.slot = SLOT
	recording.race_seed = RACE_SEED
	recording.recorded_speed_mps = SPEED
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = [null]
	simulation.copy_state_to(view)
	var held_before: int = 0
	var seconds: float = 0.0
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		var racer: RacerState = view.racer_of_slot(SLOT)
		var bits: int = 0
		var held: int = 0
		if tick >= view.start_tick and not racer.finished:
			bits = pilot.decide(tick, tick - view.start_tick, racer)
			held = pilot.held_bits()
		seconds = float(tick - view.start_tick) / float(RECORD_RATE)
		var frame_pressed: int = bits
		if held != held_before:
			if held_before != 0:
				recording.hold_until_seconds.append(seconds)
			if held != 0:
				recording.hold_from_seconds.append(seconds)
				recording.hold_bits.append(held)
				frame_pressed |= held
		if bits != 0:
			recording.times_seconds.append(seconds)
			recording.pressed.append(bits)
		inputs[SLOT] = InputFrame.create(tick, frame_pressed, held)
		simulation.step(inputs)
		simulation.copy_state_to(view)
		held_before = held
	if held_before != 0:
		recording.hold_until_seconds.append(seconds + 1.0 / float(RECORD_RATE))
	return {"recording": recording, "plan": pilot.plan(), "route_ids": route_ids(pilot.plan())}


## The ids of the planned steps of a skilled pilot, in their order (a launch by its trick id).
static func route_ids(plan: Array[Dictionary]) -> Array:
	var ids: Array = []
	for step: Dictionary in plan:
		ids.append(int(step["id"]))
	return ids


## The set-up of the race of a script at a rate with `flow` as the economy (null: the defaults).
static func setup_for(recording: RaceInputScript, rate: int, flow: FlowConfig) -> RaceSetup:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	race_setup.flow = flow
	return race_setup


## One race of a script at a rate (see the head of the file). Returns its facts; `line_of` gives
## them as a log line.
static func play(recording: RaceInputScript, rate: int, flow: FlowConfig = null) -> Dictionary:
	var race_setup: RaceSetup = setup_for(recording, rate, flow)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var params: MovementParams = simulation.get_params()
	var config: FlowConfig = simulation.get_flow_config()
	var course: RaceCourse = race_setup.course
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var window: int = race_setup.config.seconds_to_ticks(config.perfect_window_seconds)
	var start_tick: int = simulation.get_start_tick()
	var inputs: Array[InputFrame] = []
	var before: RacerState = RacerState.new()
	var after: RacerState = RacerState.new()
	simulation.copy_racer_to(recording.slot, before)
	var facts: Dictionary = {
		"flow_granted": 0, "flow_spent": 0, "flow_lost": 0, "boosts": 0, "overdrives": 0,
		"cashouts": 0, "mini_turbos": 0, "flow_only_cashouts": 0, "cashout_tiers": [],
		"qualified": 0, "skids": 0, "chain_expired": 0, "landing_penalties": 0, "skill_missed": 0,
		"combo_max": 0, "perfect": {}, "perfect_ids": [], "multiplier_ticks": 0, "boost_ticks": 0,
		"turbo_ticks": 0, "longest_multiplier_ticks": 0, "max_speed_mps": 0.0,
		"max_step_speed_mps": 0.0, "action_starts": 0, "window_starts": [],
	}
	var boost_on: bool = false
	var turbo_on: bool = false
	var run_ticks: int = 0
	# The counters of every tick are kept in locals and go into `facts` after the race.
	var boost_ticks: int = 0
	var turbo_ticks: int = 0
	var multiplier_ticks: int = 0
	var longest: int = 0
	var max_speed: float = 0.0
	var max_step_speed: float = 0.0
	var rate_factor: float = float(params.ticks_per_second)
	var last_tick: int = start_tick + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		simulation.copy_racer_to(recording.slot, after)
		var boost_started: bool = false
		var boost_ended: bool = false
		var turbo_started: bool = false
		var turbo_ended: bool = false
		for event: RaceEvent in events:
			if event.actor_slot != recording.slot:
				continue
			_count(facts, event)
			if _BOOST_STARTS.has(event.type):
				boost_started = true
			elif _BOOST_ENDS.has(event.type):
				boost_ended = true
			elif (event.type == RaceEvents.POWERSTEP_CASHOUT
					and event.context_tags.has(SkillLog.REASON_MINI_TURBO)):
				turbo_started = true
			elif event.type == RaceEvents.MINI_TURBO_ENDED:
				turbo_ended = true
		if tick >= start_tick and not before.finished:
			var boost_tick: bool = boost_on or boost_started
			var turbo_tick: bool = turbo_on or turbo_started
			boost_ticks += 1 if boost_tick else 0
			turbo_ticks += 1 if turbo_tick else 0
			if boost_tick or turbo_tick:
				multiplier_ticks += 1
				run_ticks += 1
				longest = maxi(longest, run_ticks)
			else:
				run_ticks = 0
			var from: MotionState = before.motion
			var to: MotionState = after.motion
			max_speed = maxf(max_speed, to.forward_speed)
			max_step_speed = maxf(max_step_speed, (to.s - from.s) * rate_factor)
			# An action start (see `_note_start`): a lane change, a slide or a jump that began.
			if (to.lane_to != from.lane_to or (to.mode != from.mode
					and (to.mode == MotionState.Mode.SLIDING
					or (to.mode == MotionState.Mode.AIRBORNE
					and from.mode == MotionState.Mode.GROUNDED)))):
				_note_start(facts, course, params, race_setup.config, window, tick - start_tick,
						from, to)
		boost_on = (boost_on or boost_started) and not boost_ended
		turbo_on = (turbo_on or turbo_started) and not turbo_ended
		var swap: RacerState = before
		before = after
		after = swap
	facts["boost_ticks"] = boost_ticks
	facts["turbo_ticks"] = turbo_ticks
	facts["multiplier_ticks"] = multiplier_ticks
	facts["longest_multiplier_ticks"] = longest
	facts["max_speed_mps"] = max_speed
	facts["max_step_speed_mps"] = max_step_speed
	var summary: Dictionary = checker.summary()
	var finish_tick: int = int(summary["finish_tick"])
	var fraction: float = float(summary["finish_fraction"])
	var racing: int = finish_tick - start_tick + 1 if checker.has_finished() else 0
	var hashes: PackedInt64Array = checker.get_hashes()
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in hashes:
		writer.write_s64(sample)
	facts.merge({
		"script": String(recording.script_id), "rate": rate, "checker": checker,
		"summary": summary, "problems": checker.problems(), "start_tick": start_tick,
		"finish_tick": finish_tick, "finish_fraction": fraction,
		"finish_value": float(finish_tick) + fraction,
		"race_seconds": (float(finish_tick - start_tick) + fraction) / float(rate),
		"racing_ticks": racing, "hashes": hashes,
		"hash_digest": SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes())),
		"final_hash": summary["final_hash"], "hash_samples": hashes.size(),
		"hits": summary["hits"], "falls": summary["falls"],
		"meter_end": Kit.read_state(simulation).racer_of_slot(recording.slot).flow.meter,
		"multiplier_share": (float(facts["multiplier_ticks"]) / float(racing) if racing > 0
				else 0.0),
		"boost_share": float(facts["boost_ticks"]) / float(racing) if racing > 0 else 0.0,
		"longest_multiplier_seconds": float(facts["longest_multiplier_ticks"]) / float(rate),
		"effective_speed_mps": maxf(float(facts["max_speed_mps"]),
				float(facts["max_step_speed_mps"])),
		"skill_log_dropped": simulation.get_skill_log_dropped(),
		"pressed_bits": _pressed_bits(recording), "holds": recording.hold_count(),
	})
	return facts


## Counts one FLOW event of the racer into the facts.
static func _count(facts: Dictionary, event: RaceEvent) -> void:
	var amount: int = roundi(event.magnitude)
	match event.type:
		RaceEvents.FLOW_GRANTED:
			facts["flow_granted"] = int(facts["flow_granted"]) + amount
		RaceEvents.FLOW_LOST:
			facts["flow_lost"] = int(facts["flow_lost"]) + amount
		RaceEvents.BOOST_STARTED:
			facts["boosts"] = int(facts["boosts"]) + 1
			facts["flow_spent"] = int(facts["flow_spent"]) + amount
		RaceEvents.OVERDRIVE_STARTED:
			facts["overdrives"] = int(facts["overdrives"]) + 1
			facts["flow_spent"] = int(facts["flow_spent"]) + amount
		RaceEvents.POWERSTEP_CASHOUT:
			facts["cashouts"] = int(facts["cashouts"]) + 1
			(facts["cashout_tiers"] as Array).append(amount)
			if event.context_tags.has(SkillLog.REASON_MINI_TURBO):
				facts["mini_turbos"] = int(facts["mini_turbos"]) + 1
			else:
				facts["flow_only_cashouts"] = int(facts["flow_only_cashouts"]) + 1
		RaceEvents.POWERSTEP_QUALIFIED:
			facts["qualified"] = int(facts["qualified"]) + 1
		RaceEvents.SKID_STARTED:
			facts["skids"] = int(facts["skids"]) + 1
		RaceEvents.CHAIN_EXPIRED:
			facts["chain_expired"] = int(facts["chain_expired"]) + 1
		RaceEvents.LANDING_PENALTY:
			facts["landing_penalties"] = int(facts["landing_penalties"]) + 1
		RaceEvents.SKILL_MISSED:
			facts["skill_missed"] = int(facts["skill_missed"]) + 1
		RaceEvents.COMBO_CHANGED:
			facts["combo_max"] = maxi(int(facts["combo_max"]), amount)
		RaceEvents.PERFECT_ACTION:
			var kind: String = ""
			if not event.context_tags.is_empty():
				kind = String(event.context_tags[0])
			var perfect: Dictionary = facts["perfect"]
			perfect[kind] = int(perfect.get(kind, 0)) + 1
			(facts["perfect_ids"] as Array).append(amount)


## An action start of the tick from `from` to `to` (the motion before and after it), and, for each
## opportunity that it could be matched to, its last safe initiation by the formula; a start
## inside the perfect window is listed (see the head of the file).
static func _note_start(facts: Dictionary, course: RaceCourse, params: MovementParams,
		config: SimulationConfig, window: int, racing_tick: int, from: MotionState,
		to: MotionState) -> void:
	var action: int = -1
	if to.lane_to != from.lane_to:
		action = SkillOpportunity.Action.DODGE
	elif to.mode == MotionState.Mode.SLIDING and from.mode != MotionState.Mode.SLIDING:
		action = SkillOpportunity.Action.SLIDE
	elif to.mode == MotionState.Mode.AIRBORNE and from.mode == MotionState.Mode.GROUNDED:
		facts["action_starts"] = int(facts["action_starts"]) + 1
		return
	if action < 0:
		return
	facts["action_starts"] = int(facts["action_starts"]) + 1
	if course.opportunity_set == null:
		return
	var front: float = from.s + 0.5 * params.racer_length
	var rear: float = from.s - 0.5 * params.racer_length
	var step: float = to.forward_speed * params.tick_seconds
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		if int(opportunity.action) != action:
			continue
		if front < opportunity.approach_s or rear >= opportunity.clearance_s:
			continue
		var lane_matches: bool = false
		if action == SkillOpportunity.Action.DODGE:
			lane_matches = (opportunity.lanes.has(from.lane_to)
					and opportunity.target_lanes.has(to.lane_to))
		else:
			lane_matches = (opportunity.lanes.has(from.lane_from)
					or opportunity.lanes.has(to.lane_to))
		if not lane_matches:
			continue
		var proxy: CollisionProxy = PerfectKit.proxy_of(course, opportunity.proxy_ids[0])
		var last: int = PerfectKit.last_safe(proxy, params, config, opportunity.action, from.s,
				step, racing_tick)
		if last >= 0 and last < window:
			(facts["window_starts"] as Array).append({
				"racing_tick": racing_tick, "action": action, "lane": from.lane_to,
				"target": to.lane_to, "opportunity": opportunity.id, "last": last,
			})


## Every bit that a script presses or holds.
static func _pressed_bits(recording: RaceInputScript) -> int:
	var bits: int = 0
	for value: int in recording.pressed:
		bits |= value
	for value: int in recording.hold_bits:
		bits |= value
	return bits


## The facts of a race for a log line, without the checker and the hashes as numbers.
static func line_of(facts: Dictionary) -> Dictionary:
	var line: Dictionary = {}
	for key: String in facts:
		if key in ["checker", "summary", "hashes"]:
			continue
		line[key] = facts[key]
	var hex: PackedStringArray = PackedStringArray()
	for sample: int in facts["hashes"]:
		hex.append(SimHash.to_hex(sample))
	line["clean"] = (facts["problems"] as PackedStringArray).is_empty()
	line["hash_list"] = hex
	return line


## Plan section 4.2 on the runs of the two scripts (`safe_runs` and `skilled_runs`: per rate of
## `Kit.RATES` the facts of the first and of the second run): at each rate the skilled finish (tick
## plus fraction) strictly below the safe one, no effective forward speed above `SPEED_CAP`, every
## run clean by `CleanFinishChecker` and the second run of each script with the hashes of the first.
## Returns `pass`, `problems`, and per rate the finishes, the race times and the improvement in
## percent with its place against the band of 06.
static func judge(safe_runs: Dictionary, skilled_runs: Dictionary) -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var rates: Dictionary = {}
	for rate: int in Kit.RATES:
		var safe: Array = safe_runs.get(rate, [])
		var skilled: Array = skilled_runs.get(rate, [])
		if safe.size() != 2 or skilled.size() != 2:
			problems.append("%d ticks per second: two runs of each script are needed" % rate)
			continue
		for runs: Array in [safe, skilled]:
			var first: Dictionary = runs[0]
			var second: Dictionary = runs[1]
			var name: String = str(first["script"])
			for run: Dictionary in runs:
				var run_problems: PackedStringArray = run["problems"]
				if not run_problems.is_empty():
					problems.append("%s at %d: not clean: %s" % [name, rate, run_problems])
				if float(run["effective_speed_mps"]) > SPEED_CAP + TOLERANCE:
					problems.append("%s at %d: effective speed %s m/s" % [name, rate,
							run["effective_speed_mps"]])
			var hashes: PackedInt64Array = first["hashes"]
			if hashes.size() < 2 or hashes != (second["hashes"] as PackedInt64Array):
				problems.append("%s at %d: the repeat does not give the same hashes" % [name, rate])
		var safe_value: float = safe[0]["finish_value"]
		var skilled_value: float = skilled[0]["finish_value"]
		if not (skilled_value < safe_value):
			problems.append("%d ticks per second: the skilled finish %s is not below the safe one"
					% [rate, skilled_value] + " %s" % safe_value)
		var safe_seconds: float = safe[0]["race_seconds"]
		var skilled_seconds: float = skilled[0]["race_seconds"]
		var improvement: float = (safe_seconds - skilled_seconds) / safe_seconds * 100.0
		rates[str(rate)] = {
			"safe_finish_tick": safe[0]["finish_tick"],
			"safe_finish_fraction": safe[0]["finish_fraction"],
			"skilled_finish_tick": skilled[0]["finish_tick"],
			"skilled_finish_fraction": skilled[0]["finish_fraction"],
			"safe_seconds": safe_seconds, "skilled_seconds": skilled_seconds,
			"saved_seconds": safe_seconds - skilled_seconds,
			"improvement_percent": improvement,
			"band": [BAND_LOW_PERCENT, BAND_HIGH_PERCENT],
			"in_band": improvement >= BAND_LOW_PERCENT and improvement <= BAND_HIGH_PERCENT,
		}
	return {"pass": problems.is_empty(), "problems": problems, "rates": rates}
