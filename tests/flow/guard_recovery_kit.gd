extends RefCounted
## G3 of docs/plans/PHASE_02.md section 4.3 (collision recovery with FLOW; docs/FLOW_SYSTEM.md
## section 17.3) on the recovery scripts of the greybox course: the three scripts of Phase 01 and
## the recovery script with skill actions, `recovery_skill`, recorded beside them by
## tests/flow/record_skill_recovery.gd. `play_script` plays one at a rate under a
## `CleanFinishChecker` and keeps what the definition judges: the finish, the checkpoints in order,
## each hit or fall with its proxy, the racer before and after it (FLOW, combo, boost, place,
## checkpoints), the recoveries, the longest way of one tick and the FLOW events of the race.
## `script_problems` applies the definition: a validated finish after one harm by the proxy of the
## script, its recovery ending once, no fall that puts the racer ahead or beyond the gate of its
## stage, no checkpoint skipped; for `recovery_skill` also every planned perfect action paid once,
## one boost, and the crash in a tick in which FLOW, a combo and the boost were active, which
## resets the combo, halves the meter once with the rounding of TD-046 and ends the boost, with no
## second deduction at the respawn. Shared by tests/flow/test_recovery_with_flow.gd, the guard tool
## tests/flow/skill_guards.gd and the recording tool. Bound by path:
## `preload("res://tests/flow/guard_recovery_kit.gd")`.

const Kit := preload("res://tests/race/race_kit.gd")

const SKILL_SCRIPT: String = Kit.SKILL_RECOVERY_SCRIPT
## The three recovery scripts of Phase 01 and the recovery script with skill actions.
const SCRIPTS: PackedStringArray = [
	"recovery_minor", "recovery_major", "recovery_fall", SKILL_SCRIPT,
]
## What each script runs into: the type of its harm event and the proxy.
const HARM_OF: Dictionary[String, Array] = {
	"recovery_minor": [RaceEvents.HIT, 12], "recovery_major": [RaceEvents.HIT, 202],
	"recovery_fall": [RaceEvents.FELL, 142], SKILL_SCRIPT: [RaceEvents.FELL, 142],
}
## The plan of the skill script on the greybox course (slot 0, start in lane 2): perfect slide
## 42 in lane 2, perfect dodge 82 into lane 3, perfect slide 103 in lane 3, perfect dodge 123 back
## into lane 2; BOOST once past `SKILL_BOOST_AT_S`; then it runs into the gap 142 with FLOW, a combo
## and the boost active, falls, respawns at the anchor of 290 m and slides perfectly under 172.
## Every other hazard the recording pilot avoids outside its perfect window.
const SKILL_PLAN: Array[Dictionary] = [
	{"id": 42, "lane": 2, "target": 2}, {"id": 82, "lane": 2, "target": 3},
	{"id": 103, "lane": 3, "target": 3}, {"id": 123, "lane": 3, "target": 2},
	{"id": 172, "lane": 2, "target": 2},
]
const SKILL_BOOST_AT_S: float = 283.0
const SKILL_CRASH_IDS: PackedInt32Array = [142]
## The FLOW events that the facts count.
const COUNTED: Array[StringName] = [
	RaceEvents.FLOW_GRANTED, RaceEvents.FLOW_LOST, RaceEvents.BOOST_STARTED,
	RaceEvents.BOOST_ENDED, RaceEvents.OVERDRIVE_STARTED, RaceEvents.PERFECT_ACTION,
	RaceEvents.RECOVERED, RaceEvents.CHECKPOINT_PASSED,
]
const TOLERANCE: float = 0.000000001


## One race of a recorded script at a rate. Returns its facts: `checker` (the
## `CleanFinishChecker`), `summary`, `hashes`, `harms` (per hit or fall: type, proxy, tick, tags
## and the racer before and after it), `counts` (events by type), `perfect_ids` (the opportunity
## of every `perfect_action` event, in order), `flow_granted`, `largest_step`, `step_limit` (the
## longest way of a tick at the speed cap), `misplaced` (falls that put the racer ahead or beyond
## the gate of its stage) and `meter_end`.
static func play_script(recording: RaceInputScript, rate: int) -> Dictionary:
	var race_setup: RaceSetup = Kit.setup_for(recording, rate)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var course: RaceCourse = race_setup.course
	var params: MovementParams = simulation.get_params()
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var before: RacerState = RacerState.new()
	var racer: RacerState = RacerState.new()
	simulation.copy_racer_to(recording.slot, racer)
	var harms: Array[Dictionary] = []
	var counts: Dictionary = {}
	var perfect_ids: Array = []
	var flow_granted: int = 0
	## The meter by the events alone: grants in, spends of a boost and losses out
	## (docs/FLOW_SYSTEM.md section 9: every change of the meter publishes one).
	var tracked: int = 0
	var largest_step: float = 0.0
	var misplaced: int = 0
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		var swap: RacerState = before
		before = racer
		racer = swap
		simulation.copy_racer_to(recording.slot, racer)
		largest_step = maxf(largest_step, racer.motion.s - before.motion.s)
		for event: RaceEvent in events:
			if COUNTED.has(event.type):
				counts[String(event.type)] = int(counts.get(String(event.type), 0)) + 1
			match event.type:
				RaceEvents.FLOW_GRANTED:
					flow_granted += roundi(event.magnitude)
					tracked += roundi(event.magnitude)
				RaceEvents.BOOST_STARTED, RaceEvents.OVERDRIVE_STARTED, RaceEvents.FLOW_LOST:
					tracked -= roundi(event.magnitude)
				RaceEvents.PERFECT_ACTION:
					perfect_ids.append(roundi(event.magnitude))
			if event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				var harm: Dictionary = _harm_facts(simulation, recording.slot, event, events,
						before, racer, course)
				harm["meter_tracked_before"] = tracked
				harms.append(harm)
				if event.type == RaceEvents.FELL and (racer.motion.s >= before.motion.s
						or racer.motion.s > course.gate_s(racer.stage_index)):
					misplaced += 1
	return {
		"checker": checker, "summary": checker.summary(), "hashes": checker.get_hashes(),
		"harms": harms, "counts": counts, "perfect_ids": perfect_ids,
		"flow_granted": flow_granted, "largest_step": largest_step,
		"step_limit": params.speed_cap * params.tick_seconds + TOLERANCE,
		"misplaced": misplaced, "meter_end": Kit.read_state(simulation).racers[0].flow.meter,
		"meter_tracked_end": tracked, "checkpoints_end": racer.checkpoints_passed,
		"checkpoint_count": course.checkpoints.size(),
	}


## A harm and the racer around it: its place and progress in the tick before and after it (the
## copies of `copy_racer_to` hold the motion and the progress alone), the FLOW of the racer after
## the tick, and what the crash rules took in it, read from the events of that tick (the one
## `flow_lost`, the `combo_changed` and the end of a boost or an Overdrive, each tagged with the
## kind of the crash) and from its one `crash` record of the skill log.
static func _harm_facts(simulation: RaceSimulation, slot: int, event: RaceEvent,
		events: Array[RaceEvent], before: RacerState, after: RacerState,
		course: RaceCourse) -> Dictionary:
	var tags: PackedStringArray = PackedStringArray()
	for tag: StringName in event.context_tags:
		tags.append(String(tag))
	var types: PackedStringArray = PackedStringArray()
	var lost: int = 0
	var combo_reset: bool = false
	var boost_ended: bool = false
	for other: RaceEvent in events:
		if other.actor_slot != slot:
			continue
		types.append(String(other.type))
		match other.type:
			RaceEvents.FLOW_LOST:
				lost += roundi(other.magnitude)
			RaceEvents.COMBO_CHANGED:
				combo_reset = combo_reset or roundi(other.magnitude) == 0
			RaceEvents.BOOST_ENDED, RaceEvents.OVERDRIVE_ENDED:
				boost_ended = true
	var crash_records: PackedStringArray = PackedStringArray()
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.tick == event.tick and entry.outcome == SkillLog.OUTCOME_CRASH:
			crash_records.append("%s/%d" % [entry.reason, entry.flow_change])
	var flow: FlowComponent = Kit.read_state(simulation).racers[0].flow
	return {
		"type": String(event.type), "proxy": roundi(event.magnitude), "tick": event.tick,
		"tags": tags, "types": types, "crash_records": crash_records,
		"meter_before": flow.meter + lost, "meter_after": flow.meter, "flow_lost": lost,
		"combo_reset": combo_reset, "combo_after": flow.combo_count,
		"boost_ended": boost_ended, "boost_after": int(flow.boost.kind),
		"chain_after": flow.powerstep.chain_count, "charge_after": flow.powerstep.charge,
		"s_before": before.motion.s, "s_after": after.motion.s,
		"checkpoints_before": before.checkpoints_passed,
		"checkpoints_after": after.checkpoints_passed,
		"gate_after": course.gate_s(after.stage_index),
	}


## The problems of one race of a recovery script against the definition of plan section 4.3, empty
## if it reached a validated finish (see the head of the file).
static func script_problems(script_name: String, facts: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var checker: CleanFinishChecker = facts["checker"]
	var summary: Dictionary = facts["summary"]
	if not checker.has_finished():
		problems.append("no finish")
	if (int(summary["checkpoints"]) != int(facts["checkpoint_count"])
			or not bool(summary["checkpoints_in_order"])
			or int(facts["checkpoints_end"]) != int(facts["checkpoint_count"])):
		problems.append("checkpoints %d of %d, in order %s" % [summary["checkpoints"],
				facts["checkpoint_count"], summary["checkpoints_in_order"]])
	var expected: Array = HARM_OF.get(script_name, [&"", -1])
	var harms: Array = facts["harms"]
	if (harms.size() != 1 or harms[0]["type"] != String(expected[0])
			or harms[0]["proxy"] != expected[1]):
		problems.append("harms %s, expected one %s by %d" % [harms, expected[0], expected[1]])
	var by_proxy: Dictionary[int, int] = {int(expected[1]): 1}
	if checker.get_hits_by_proxy() != by_proxy:
		problems.append("hits by proxy %s" % checker.get_hits_by_proxy())
	var counts: Dictionary = facts["counts"]
	if int(summary["recoveries"]) != 1 or int(counts.get(String(RaceEvents.RECOVERED), 0)) != 1:
		problems.append("recoveries %d, recovered %d" % [summary["recoveries"],
				counts.get(String(RaceEvents.RECOVERED), 0)])
	if int(summary["misplaced_recoveries"]) != 0 or int(facts["misplaced"]) != 0:
		problems.append("misplaced recoveries %d, falls ahead %d" % [
				summary["misplaced_recoveries"], facts["misplaced"]])
	if float(facts["largest_step"]) > float(facts["step_limit"]):
		problems.append("a tick of %s m" % facts["largest_step"])
	if int(counts.get(String(RaceEvents.FLOW_LOST), 0)) > 1:
		problems.append("FLOW lost %d times" % counts[String(RaceEvents.FLOW_LOST)])
	if script_name == SKILL_SCRIPT:
		problems.append_array(_skill_problems(facts))
	return problems


## The problems of the skill script beyond those of every recovery script.
static func _skill_problems(facts: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var planned: Array = []
	for action: Dictionary in SKILL_PLAN:
		planned.append(int(action["id"]))
	if facts["perfect_ids"] != planned:
		problems.append("perfect actions %s, planned %s" % [facts["perfect_ids"], planned])
	var counts: Dictionary = facts["counts"]
	if (int(counts.get(String(RaceEvents.BOOST_STARTED), 0)) != 1
			or int(counts.get(String(RaceEvents.OVERDRIVE_STARTED), 0)) != 0):
		problems.append("boosts %s" % counts)
	var harms: Array = facts["harms"]
	if harms.size() != 1:
		return problems
	var harm: Dictionary = harms[0]
	@warning_ignore("integer_division")
	var kept: int = int(harm["meter_before"]) / 2
	# FLOW, the combo and the boost were active: the crash took FLOW, reset the combo and ended
	# the boost in its tick, in the order of the catalogue, with one record.
	var types: PackedStringArray = PackedStringArray([harm["type"], "combo_changed",
			"boost_ended", "flow_lost"])
	if (int(harm["flow_lost"]) <= 0 or not bool(harm["combo_reset"])
			or not bool(harm["boost_ended"]) or harm["types"] != types
			or int(harm["meter_tracked_before"]) != int(harm["meter_before"])):
		problems.append("not active at the crash: %s" % harm)
	if int(facts["meter_tracked_end"]) != int(facts["meter_end"]):
		problems.append("the meter %d, by its events %d" % [facts["meter_end"],
				facts["meter_tracked_end"]])
	var record: PackedStringArray = PackedStringArray(["fall/%d" % -int(harm["flow_lost"])])
	if (int(harm["meter_after"]) != kept or int(harm["combo_after"]) != 0
			or int(harm["boost_after"]) != int(BoostState.Kind.NONE)
			or harm["crash_records"] != record):
		problems.append("after the crash: %s" % harm)
	if int(counts.get(String(RaceEvents.FLOW_LOST), 0)) != 1:
		problems.append("FLOW lost %d times" % counts.get(String(RaceEvents.FLOW_LOST), 0))
	if int(harm["checkpoints_after"]) != int(harm["checkpoints_before"]):
		problems.append("the respawn changed the checkpoints: %s" % harm)
	return problems


## The state hashes of a second race of a script at a rate, taken where `CleanFinishChecker` takes
## them (a second checker).
static func repeat_hashes(recording: RaceInputScript, rate: int) -> PackedInt64Array:
	var checker: CleanFinishChecker = Kit.play(recording, rate)["checker"]
	return checker.get_hashes()


## The facts of a race for a log line, without the checker.
static func line_of(script_name: String, rate: int, facts: Dictionary) -> Dictionary:
	var summary: Dictionary = facts["summary"]
	return {
		"script": script_name, "rate": rate, "finish_tick": summary["finish_tick"],
		"finish_fraction": summary["finish_fraction"], "final_hash": summary["final_hash"],
		"hash_samples": summary["hash_samples"], "checkpoints": summary["checkpoints"],
		"harms": facts["harms"], "counts": facts["counts"], "perfect_ids": facts["perfect_ids"],
		"flow_granted": facts["flow_granted"], "meter_end": facts["meter_end"],
		"largest_step": facts["largest_step"],
	}
