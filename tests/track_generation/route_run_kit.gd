extends RefCounted
## Gate criterion G1 of docs/plans/PHASE_03.md section 4.1 (the safe baseline route and the
## technical route both finish) and the 06 experiment "Are routes meaningful?" without cards
## (docs/BALANCE_NOTES.md). The pilot tests/track_generation/route_run_pilot.gd presses the runs;
## `record` turns one race of it into a recorded script, which
## tests/track_generation/record_route_runs.gd writes under `SCRIPT_FOLDER`; `play` runs a script
## at a rate on the Phase 03 course under a `CleanFinishChecker` and measures what the comparison
## reports; `judge` applies plan section 4.1 to the runs of the four scripts at both rates, each
## twice; `play_race` plays several scripts in one race (the four-racer run). Shared by the
## recording tool, tests/track_generation/route_comparison.gd and
## tests/track_generation/test_route_runs.gd. Bound by path.
##
## Forward progress across routes. `CleanFinishChecker` counts a racing tick "without progress"
## when the position after it is not beyond the one before it. A fork puts the racer at the start
## of the branch (its position falls from the fork point to almost 0), so the checker counts every
## fork tick (docs/KNOWN_ISSUES.md). `play` measures the way of every racing tick along the route
## graph instead: on one route the change of position; across a connector the way to its point on
## the route left plus the way from its point on the route entered. A run is clean if the checker
## finds nothing else, every tick that the checker counted is a fork tick with a positive way, and
## no tick has a way of 0 or less. The effective forward speed of a tick is the larger of the
## forward speed after it and that way per tick time.

const Kit := preload("res://tests/race/race_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const Pilot := preload("res://tests/track_generation/route_run_pilot.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")

const SCRIPT_FOLDER: String = "res://resources/maps/phase03_scripts/"
const SAFE_SCRIPT: String = "route_safe"
const SAFE_CAP_SCRIPT: String = "route_safe_cap"
const TECHNICAL_SCRIPT: String = "route_technical"
const RECOVERY_SCRIPT: String = "route_recovery"
const SCRIPTS: PackedStringArray = [SAFE_SCRIPT, SAFE_CAP_SCRIPT, TECHNICAL_SCRIPT, RECOVERY_SCRIPT]
## The pilot records at this rate; the scripts hold seconds and play at every rate.
const RECORD_RATE: int = 120
const RACE_SEED: int = 20270101
const SLOT: int = 0
const SPEED: float = 12.0
## 03 "at least one baseline path at maximum supported speed"; 01: no effective forward speed above
## the cap.
const SPEED_CAP: float = 18.0
const TOLERANCE: float = 0.000000001
## The kind and the base speed of each committed script.
const KINDS: Dictionary[String, int] = {
	SAFE_SCRIPT: Pilot.Kind.SAFE, SAFE_CAP_SCRIPT: Pilot.Kind.SAFE,
	TECHNICAL_SCRIPT: Pilot.Kind.TECHNICAL, RECOVERY_SCRIPT: Pilot.Kind.RECOVERY,
}
const SPEEDS: Dictionary[String, float] = {
	SAFE_SCRIPT: SPEED, SAFE_CAP_SCRIPT: SPEED_CAP, TECHNICAL_SCRIPT: SPEED,
	RECOVERY_SCRIPT: SPEED,
}
const DESCRIPTIONS: Dictionary[String, String] = {
	SAFE_SCRIPT: ("Phase 03 course, slot 0, 12 m/s, no FLOW. The main route only: every blocker"
			+ " left by a lane change, every sign slid under and every barricade or gap jumped"
			+ " before its perfect window; never E, Shift, BOOST, a rail, a branch or the shortcut"
			+ " (G1 safe baseline run, tests/track_generation/route_run_pilot.gd)."),
	SAFE_CAP_SCRIPT: ("The rules of route_safe at the speed cap of 18 m/s, set through the base"
			+ " speed (G1 safe cap run, tests/track_generation/route_run_pilot.gd)."),
	TECHNICAL_SCRIPT: ("Phase 03 course, slot 0, 12 m/s, no cards. The technical connector of U06"
			+ " with its route transition, the rail of R02, the rail transfer of R03, the merge and"
			+ " the marked drop of R04 with trick and perfect landing, the shortcut of F01; perfect"
			+ " slides and dodges with E on the main route and BOOST when legal (G1 technical run,"
			+ " tests/track_generation/route_run_pilot.gd)."),
	RECOVERY_SCRIPT: ("route_technical without the transfer press and with one crash on the"
			+ " elevated branch: it rides the first rail of R03 to its end, runs into the barricade"
			+ " behind it, recovers on the branch and finishes (G1 recovery run,"
			+ " tests/track_generation/route_run_pilot.gd)."),
}
## The FLOW sources by the action code of the reward key (`SkillActionId`). Code 8 is shared by the
## rail transfers and the route transitions; they are told apart by the opportunity id.
const SOURCES: Dictionary[int, String] = {
	1: "dodge", 2: "slide", 3: "powerstep", 4: "cashout", 5: "trick", 6: "landing", 7: "rail",
	8: "transition", 9: "draft",
}


## The assembled Phase 03 course (read only).
static func course() -> RaceCourse:
	return Segments.course().course


## The set-up of a race on the Phase 03 course for `slots` at `rate`, with the base speed `speed`.
static func make_setup(rate: int, slots: PackedInt32Array, speed: float) -> RaceSetup:
	var race_setup: RaceSetup = Kit.make_setup(rate, slots, speed)
	race_setup.course = course()
	race_setup.race_seed = RACE_SEED
	return race_setup


## A copy of the committed script `script_name`, or null (`Kit.master_of`: read a rewritten file
## back only after writing it).
static func load_recording(script_name: String) -> RaceInputScript:
	var path: String = SCRIPT_FOLDER + script_name + ".tres"
	var master: RaceInputScript = Kit.master_of(path) as RaceInputScript
	return master.duplicate() as RaceInputScript if master != null else null


static func setup_for(recording: RaceInputScript, rate: int) -> RaceSetup:
	var race_setup: RaceSetup = make_setup(rate, PackedInt32Array([recording.slot]),
			recording.recorded_speed_mps)
	race_setup.race_seed = recording.race_seed
	return race_setup


## The script of a committed run, pressed by the pilot in one race at `RECORD_RATE`. Returns
## `recording` and `pilot`.
static func record(script_name: String) -> Dictionary:
	var race: Dictionary = record_race(PackedInt32Array([SLOT]), [KINDS[script_name]],
			SPEEDS[script_name], [[]])
	var recording: RaceInputScript = (race["recordings"] as Array)[0]
	recording.script_id = StringName(script_name)
	recording.description = DESCRIPTIONS[script_name]
	return {"recording": recording, "pilot": (race["pilots"] as Array)[0]}


## One race of a pilot per slot at `RECORD_RATE` (closed loop), the base speed `speed`, each pilot
## with the lane zones of its entry in `zones` (Dictionaries of `route`, `from_s`, `to_s`, `lanes`).
## The presses of each are stored with their race time in seconds, its holds of E as holds: down
## from the first tick in which the pilot holds E, up in the first tick in which it does not.
## Returns `recordings` and `pilots`, in the order of `slots`.
static func record_race(slots: PackedInt32Array, kinds: Array, speed: float,
		zones: Array) -> Dictionary:
	var race_setup: RaceSetup = make_setup(RECORD_RATE, slots, speed)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var pilots: Array = []
	var recordings: Array[RaceInputScript] = []
	var held_before: PackedInt32Array = PackedInt32Array()
	var inputs: Array[InputFrame] = []
	for index: int in slots.size():
		var pilot: Pilot = Pilot.new(kinds[index], race_setup.course, simulation.get_params(),
				race_setup.config, null)
		for zone: Dictionary in zones[index]:
			pilot.add_zone(zone["route"], zone["from_s"], zone["to_s"], zone["lanes"])
		pilots.append(pilot)
		var recording: RaceInputScript = RaceInputScript.new()
		recording.course_id = race_setup.course.course_id
		recording.slot = slots[index]
		recording.race_seed = race_setup.race_seed
		recording.recorded_speed_mps = speed
		recordings.append(recording)
		held_before.append(0)
		while inputs.size() <= slots[index]:
			inputs.append(null)
	var view: RaceState = RaceState.new()
	simulation.copy_state_to(view)
	var seconds: float = 0.0
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		seconds = float(tick - view.start_tick) / float(RECORD_RATE)
		for index: int in slots.size():
			var slot: int = slots[index]
			var racer: RacerState = view.racer_of_slot(slot)
			var recording: RaceInputScript = recordings[index]
			var bits: int = 0
			var held: int = 0
			if tick >= view.start_tick and not racer.finished:
				bits = (pilots[index] as Pilot).decide(tick, tick - view.start_tick, racer)
				held = (pilots[index] as Pilot).held_bits()
			var frame_pressed: int = bits
			if held != held_before[index]:
				if held_before[index] != 0:
					recording.hold_until_seconds.append(seconds)
				if held != 0:
					recording.hold_from_seconds.append(seconds)
					recording.hold_bits.append(held)
					frame_pressed |= held
			if bits != 0:
				recording.times_seconds.append(seconds)
				recording.pressed.append(bits)
			inputs[slot] = InputFrame.create(tick, frame_pressed, held)
			held_before[index] = held
		simulation.step(inputs)
		simulation.copy_state_to(view)
	for index: int in slots.size():
		if held_before[index] != 0:
			recordings[index].hold_until_seconds.append(seconds + 1.0 / float(RECORD_RATE))
	return {"recordings": recordings, "pilots": pilots}


## The race of one script at one rate, set up and not yet stepped (`run_prepared` steps it).
static func prepare(recording: RaceInputScript, rate: int) -> Dictionary:
	var race_setup: RaceSetup = setup_for(recording, rate)
	return {"recording": recording, "rate": rate, "setup": race_setup,
			"simulation": Kit.make_race(race_setup),
			"checker": CleanFinishChecker.new(race_setup, recording.slot)}


## Steps the prepared race `races[index]` to its end; its facts go to its `facts`.
static func run_prepared(index: int, races: Array[Dictionary]) -> void:
	var race: Dictionary = races[index]
	race["facts"] = _run(race)


## One race of a script at a rate (see the head of the file). Returns its facts.
static func play(recording: RaceInputScript, rate: int) -> Dictionary:
	var races: Array[Dictionary] = [prepare(recording, rate)]
	run_prepared(0, races)
	return races[0]["facts"]


## The races of several scripts, each at its rate (`rates[i]` for `recordings[i]`), set up one
## after the other and stepped side by side (`Kit.run_side_by_side`); their facts in that order.
static func play_all(recordings: Array[RaceInputScript],
		rates: PackedInt32Array) -> Array[Dictionary]:
	var races: Array[Dictionary] = []
	for index: int in recordings.size():
		races.append(prepare(recordings[index], rates[index]))
	Kit.run_side_by_side(run_prepared.bind(races), races.size())
	var facts: Array[Dictionary] = []
	for race: Dictionary in races:
		facts.append(race["facts"])
	return facts


static func _run(race: Dictionary) -> Dictionary:
	var recording: RaceInputScript = race["recording"]
	var rate: int = race["rate"]
	var race_setup: RaceSetup = race["setup"]
	var simulation: RaceSimulation = race["simulation"]
	var checker: CleanFinishChecker = race["checker"]
	var slot: int = recording.slot
	var params: MovementParams = simulation.get_params()
	var config: FlowConfig = simulation.get_flow_config()
	var the_course: RaceCourse = race_setup.course
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var window: int = race_setup.config.seconds_to_ticks(config.perfect_window_seconds)
	var start_tick: int = simulation.get_start_tick()
	var inputs: Array[InputFrame] = []
	var before: RacerState = RacerState.new()
	var after: RacerState = RacerState.new()
	simulation.copy_racer_to(slot, before)
	var facts: Dictionary = {
		"flow_granted": 0, "flow_spent": 0, "boosts": 0, "overdrives": 0, "mini_turbos": 0,
		"cashouts": 0, "landing_penalties": 0, "perfect": {}, "perfect_ids": [],
		"action_starts": 0, "window_starts": [], "grinds": [], "transfers": [], "hits": [],
		"recoveries": [], "route_changes": [], "spends": [],
	}
	var routes: PackedInt32Array = PackedInt32Array([before.motion.route_id])
	var marks: PackedFloat64Array = progress_marks(the_course)
	var splits: PackedFloat64Array = PackedFloat64Array()
	var max_speed: float = 0.0
	var max_way_speed: float = 0.0
	var stalled: int = 0
	var checker_like: int = 0
	var fork_resets: int = 0
	var rate_factor: float = float(params.ticks_per_second)
	var last_tick: int = start_tick + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		simulation.copy_racer_to(slot, after)
		for event: RaceEvent in events:
			if event.actor_slot == slot:
				_count(facts, event, after)
		if tick >= start_tick and not before.finished:
			var from: MotionState = before.motion
			var to: MotionState = after.motion
			var way: float = way_of(the_course, from, to)
			max_speed = maxf(max_speed, to.forward_speed)
			max_way_speed = maxf(max_way_speed, way * rate_factor)
			stalled += 1 if way <= 0.0 else 0
			if to.s <= from.s:
				checker_like += 1
				if to.route_id != from.route_id and way > 0.0:
					fork_resets += 1
			if to.route_id != from.route_id:
				routes.append(to.route_id)
				(facts["route_changes"] as Array).append({"racing_tick": tick - start_tick,
						"from_route": from.route_id, "to_route": to.route_id,
						"from_s": from.s, "to_s": to.s, "lane_before": from.lane_to,
						"lane_after": to.lane_to, "height_before": from.height,
						"height_after": to.height, "way": way})
			while (splits.size() < marks.size()
					and after.mapped_progress >= marks[splits.size()]):
				var share: float = 1.0
				if after.mapped_progress > before.mapped_progress:
					share = ((marks[splits.size()] - before.mapped_progress)
							/ (after.mapped_progress - before.mapped_progress))
				splits.append((float(tick - start_tick) + share) / float(rate))
			if from.route_id == 0 and to.route_id == 0 and (to.lane_to != from.lane_to
					or (to.mode != from.mode and (to.mode == MotionState.Mode.SLIDING
					or (to.mode == MotionState.Mode.AIRBORNE
					and from.mode == MotionState.Mode.GROUNDED)))):
				Compare._note_start(facts, the_course, params, race_setup.config, window,
						tick - start_tick, from, to)
		var swap: RacerState = before
		before = after
		after = swap
	var summary: Dictionary = checker.summary()
	var finish_tick: int = int(summary["finish_tick"])
	var fraction: float = float(summary["finish_fraction"])
	var hashes: PackedInt64Array = checker.get_hashes()
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in hashes:
		writer.write_s64(sample)
	var problems: PackedStringArray = PackedStringArray()
	var checker_stalls: int = int(summary["stalled_ticks"])
	for problem: String in checker.problems():
		# Every tick that the checker counted is a fork tick with a positive way (the head of the
		# file); any other stalled tick is counted below.
		if (problem.begins_with("racing ticks without progress") and checker_stalls == checker_like
				and checker_like == fork_resets and stalled == 0):
			continue
		problems.append(problem)
	if stalled > 0:
		problems.append("racing ticks without way along the route graph: %d" % stalled)
	var sources: Dictionary = flow_by_source(simulation, slot, the_course)
	facts.merge({
		"script": String(recording.script_id), "rate": rate, "summary": summary,
		"problems": problems, "clean": problems.is_empty(), "checker_problems": checker.problems(),
		"checker_stalled_ticks": checker_stalls, "fork_reset_ticks": fork_resets,
		"stalled_ticks": stalled, "finished": checker.has_finished(), "start_tick": start_tick,
		"finish_tick": finish_tick, "finish_fraction": fraction,
		"finish_value": float(finish_tick) + fraction,
		"race_seconds": (float(finish_tick - start_tick) + fraction) / float(rate),
		"hashes": hashes, "hash_samples": hashes.size(),
		"hash_digest": SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes())),
		"final_hash": summary["final_hash"], "routes": routes,
		"checkpoints_in_order": summary["checkpoints_in_order"],
		"checkpoints": summary["checkpoints"], "hit_count": summary["hits"],
		"fall_count": summary["falls"], "recovery_count": summary["recoveries"],
		"hits_by_proxy": checker.get_hits_by_proxy(), "splits_seconds": splits,
		"split_marks": marks, "max_speed_mps": max_speed, "max_way_speed_mps": max_way_speed,
		"effective_speed_mps": maxf(max_speed, max_way_speed),
		"flow_by_source": sources["flow_by_source"], "credited": sources["credited"],
		"flow_by_source_total": sources["total"], "grants": sources["grants"],
		"skill_log_dropped": simulation.get_skill_log_dropped(),
		"meter_end": Kit.read_state(simulation).racer_of_slot(slot).flow.meter,
		"pressed_bits": _pressed_bits(recording), "holds": recording.hold_count(),
		"entries": recording.entry_count(), "recorded_speed_mps": recording.recorded_speed_mps,
	})
	return facts


## The way of one tick from `from` to `to` along the route graph (see the head of the file).
static func way_of(the_course: RaceCourse, from: MotionState, to: MotionState) -> float:
	if to.route_id == from.route_id:
		return to.s - from.s
	for connector: RouteConnector in the_course.connectors:
		if connector.from_route == from.route_id and connector.to_route == to.route_id:
			return (connector.from_s - from.s) + (to.s - connector.to_s)
	return -INF


## The mapped progress at which `play` takes its split times: every connector point on the main
## route (forks and the places where merges join it), in order.
static func progress_marks(the_course: RaceCourse) -> PackedFloat64Array:
	var marks: PackedFloat64Array = PackedFloat64Array()
	for connector: RouteConnector in the_course.connectors:
		if connector.from_route == 0:
			marks.append(connector.from_s)
		elif connector.to_route == 0:
			marks.append(connector.to_s)
	marks.sort()
	return marks


## Counts one event of the racer into the facts; `after` is its state after the tick.
static func _count(facts: Dictionary, event: RaceEvent, after: RacerState) -> void:
	var amount: int = roundi(event.magnitude)
	match event.type:
		RaceEvents.FLOW_GRANTED:
			facts["flow_granted"] = int(facts["flow_granted"]) + amount
		RaceEvents.BOOST_STARTED:
			facts["boosts"] = int(facts["boosts"]) + 1
			facts["flow_spent"] = int(facts["flow_spent"]) + amount
			(facts["spends"] as Array).append([event.tick, "boost", amount])
		RaceEvents.OVERDRIVE_STARTED:
			facts["overdrives"] = int(facts["overdrives"]) + 1
			facts["flow_spent"] = int(facts["flow_spent"]) + amount
			(facts["spends"] as Array).append([event.tick, "overdrive", amount])
		RaceEvents.POWERSTEP_CASHOUT:
			facts["cashouts"] = int(facts["cashouts"]) + 1
			if event.context_tags.has(SkillLog.REASON_MINI_TURBO):
				facts["mini_turbos"] = int(facts["mini_turbos"]) + 1
		RaceEvents.LANDING_PENALTY:
			facts["landing_penalties"] = int(facts["landing_penalties"]) + 1
		RaceEvents.PERFECT_ACTION:
			var kind: String = ""
			if not event.context_tags.is_empty():
				kind = String(event.context_tags[0])
			var perfect: Dictionary = facts["perfect"]
			perfect[kind] = int(perfect.get(kind, 0)) + 1
			(facts["perfect_ids"] as Array).append(amount)
		RaceEvents.GRIND_STARTED:
			(facts["grinds"] as Array).append([event.tick, amount, _tags(event)])
		RaceEvents.TRANSFER_STARTED:
			(facts["transfers"] as Array).append([event.tick, amount, _tags(event)])
		RaceEvents.HIT, RaceEvents.FELL:
			(facts["hits"] as Array).append({"tick": event.tick, "type": String(event.type),
					"proxy": amount, "route": after.motion.route_id, "s": after.motion.s,
					"mapped": after.mapped_progress, "stage": after.stage_index,
					"tags": _tags(event)})
		RaceEvents.RECOVERED:
			(facts["recoveries"] as Array).append({"tick": event.tick, "proxy": amount,
					"route": after.motion.route_id, "s": after.motion.s,
					"mapped": after.mapped_progress, "stage": after.stage_index,
					"lane": after.motion.lane_to, "tags": _tags(event)})


static func _tags(event: RaceEvent) -> PackedStringArray:
	var tags: PackedStringArray = PackedStringArray()
	for tag: StringName in event.context_tags:
		tags.append(String(tag))
	return tags


## FLOW by source of the racer of `slot`: the records of the skill log with the outcome `granted`,
## summed by the action code of their key (`SOURCES`; code 8 by id: a rail transfer or a route
## transition), and how often each (source, id) was credited. `total` is the sum; `grants` lists
## every such record as [race tick, "source id", base, multiplier, paid, reason, meter after].
static func flow_by_source(simulation: RaceSimulation, slot: int,
		the_course: RaceCourse) -> Dictionary:
	var transfers: Dictionary[int, bool] = {}
	for transfer: RailTransfer in the_course.rail_transfers:
		transfers[transfer.id] = true
	var sources: Dictionary = {}
	var credited: Dictionary = {}
	var grants: Array = []
	var total: int = 0
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.slot != slot or entry.outcome != SkillLog.OUTCOME_GRANTED:
			continue
		var id: SkillActionId = SkillActionId.from_key(entry.key)
		var source: String = SOURCES.get(id.action, "other")
		if id.action == RailTransfer.ACTION_CODE and transfers.has(id.opportunity_id):
			source = "transfer"
		sources[source] = int(sources.get(source, 0)) + entry.flow_change
		total += entry.flow_change
		var name: String = "%s %d" % [source, id.opportunity_id]
		credited[name] = int(credited.get(name, 0)) + 1
		grants.append([entry.tick, name, entry.base_flow, entry.multiplier, entry.flow_change,
				String(entry.reason), entry.meter_after])
	return {"flow_by_source": sources, "credited": credited, "total": total, "grants": grants}


static func _pressed_bits(recording: RaceInputScript) -> int:
	var bits: int = 0
	for value: int in recording.pressed:
		bits |= value
	for value: int in recording.hold_bits:
		bits |= value
	return bits


## The facts of a race for a log line, without the checker summary and the hashes as numbers.
static func line_of(facts: Dictionary) -> Dictionary:
	var line: Dictionary = {}
	for key: String in facts:
		if key in ["summary", "hashes"]:
			continue
		line[key] = facts[key]
	var hex: PackedStringArray = PackedStringArray()
	for sample: int in facts["hashes"]:
		hex.append(SimHash.to_hex(sample))
	line["hash_list"] = hex
	return line


## What each committed script must show besides a finish (see `judge`): the problems of one run.
static func run_problems(facts: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var name: String = facts["script"]
	var note: String = "%s at %d" % [name, facts["rate"]]
	if float(facts["effective_speed_mps"]) > SPEED_CAP + TOLERANCE:
		problems.append("%s: effective speed %s m/s" % [note, facts["effective_speed_mps"]])
	if int(facts["skill_log_dropped"]) != 0:
		problems.append("%s: the skill log dropped records" % note)
	var routes: PackedInt32Array = facts["routes"]
	var bits: int = facts["pressed_bits"]
	if (bits & InputFrame.ACTIVE_CARD) != 0:
		problems.append("%s: a card" % note)
	if name == SAFE_SCRIPT or name == SAFE_CAP_SCRIPT:
		if not (facts["problems"] as PackedStringArray).is_empty():
			problems.append("%s: not clean: %s" % [note, facts["problems"]])
		if routes != PackedInt32Array([0]):
			problems.append("%s: routes %s, not the main route alone" % [note, routes])
		if (bits & (InputFrame.POWERSTEP | InputFrame.BOOST | InputFrame.JUMP_CONTEXT)) != 0:
			problems.append("%s: presses E, BOOST or JUMP_CONTEXT" % note)
		if int(facts["holds"]) != 0:
			problems.append("%s: holds a bit" % note)
		if not (facts["window_starts"] as Array).is_empty():
			problems.append("%s: starts inside a perfect window: %s" % [note,
					facts["window_starts"]])
		if not (facts["grinds"] as Array).is_empty() or int(facts["flow_granted"]) != 0:
			problems.append("%s: a rail or FLOW" % note)
		var expected: float = SPEED_CAP if name == SAFE_CAP_SCRIPT else SPEED
		if float(facts["recorded_speed_mps"]) != expected:
			problems.append("%s: recorded at %s m/s" % [note, facts["recorded_speed_mps"]])
	elif name == TECHNICAL_SCRIPT:
		if not (facts["problems"] as PackedStringArray).is_empty():
			problems.append("%s: not clean: %s" % [note, facts["problems"]])
		problems.append_array(technical_problems(facts, note))
	elif name == RECOVERY_SCRIPT:
		problems.append_array(recovery_problems(facts, note))
	return problems


## The technical run takes every technical alternative of the course, each paid once: the route
## transition of every technical connector, every rail, every transfer, the trick and the landing
## of the marked drop, and both branches (the main route, the elevated branch, the shortcut).
static func technical_problems(facts: Dictionary, note: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var the_course: RaceCourse = course()
	var credited: Dictionary = facts["credited"]
	var wanted: PackedStringArray = PackedStringArray()
	for connector: RouteConnector in the_course.connectors:
		if connector.technical:
			wanted.append("transition %d" % connector.transition_id)
	for rail: GrindRail in the_course.rails:
		wanted.append("rail %d" % rail.id)
	for transfer: RailTransfer in the_course.rail_transfers:
		wanted.append("transfer %d" % transfer.id)
	for launch: LaunchOpportunity in the_course.opportunity_set.launches:
		wanted.append("trick %d" % launch.trick_id())
		wanted.append("landing %d" % launch.landing_id)
	for name: String in wanted:
		if int(credited.get(name, 0)) != 1:
			problems.append("%s: %s credited %d times, not once" % [note, name,
					int(credited.get(name, 0))])
	for name: String in credited:
		if int(credited[name]) > 1:
			problems.append("%s: %s credited %d times" % [note, name, credited[name]])
	var routes: PackedInt32Array = facts["routes"]
	for route_id: int in the_course.route_count():
		if not routes.has(route_id):
			problems.append("%s: the route %d is not taken: %s" % [note, route_id, routes])
	return problems


## The recovery run: a validated finish (every checkpoint in order, then the finish gate), exactly
## one crash, on the elevated branch, and a recovery on that route: the racer is on the route of
## the crash when its recovery ends, in the stage of the crash, not ahead of where the crash put it
## by more than the way of the recovery.
static func recovery_problems(facts: Dictionary, note: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if not bool(facts["finished"]) or not bool(facts["checkpoints_in_order"]):
		problems.append("%s: no validated finish" % note)
	if float(facts["effective_speed_mps"]) > SPEED_CAP + TOLERANCE:
		problems.append("%s: effective speed" % note)
	if int(facts["stalled_ticks"]) != 0:
		problems.append("%s: ticks without way: %d" % [note, facts["stalled_ticks"]])
	var hits: Array = facts["hits"]
	var recoveries: Array = facts["recoveries"]
	if hits.size() != 1 or recoveries.size() != 1:
		problems.append("%s: %d crashes and %d recoveries, not one each" % [note, hits.size(),
				recoveries.size()])
		return problems
	var hit: Dictionary = hits[0]
	var recovered: Dictionary = recoveries[0]
	if int(hit["route"]) != 1:
		problems.append("%s: the crash is on route %d, not on the elevated branch" % [note,
				hit["route"]])
	if (int(recovered["route"]) != int(hit["route"])
			or int(recovered["stage"]) != int(hit["stage"])):
		problems.append(("%s: it recovers on route %d in stage %d after a crash on route %d"
				+ " in stage %d") % [note, recovered["route"], recovered["stage"], hit["route"],
				hit["stage"]])
	return problems


## Plan section 4.1 on the runs of the four scripts (`runs[script][rate]`: the facts of the first
## and of the second run): every run as `run_problems` asks, the second run of each with the
## hashes of the first, and at each rate the technical clean finish (tick plus fraction) strictly
## before the safe one. Returns `pass`, `problems` and per rate the finishes and the technical minus
## safe time.
static func judge(runs: Dictionary) -> Dictionary:
	var problems: PackedStringArray = PackedStringArray()
	var rates: Dictionary = {}
	for rate: int in Kit.RATES:
		var complete: bool = true
		for name: String in SCRIPTS:
			var pair: Array = (runs.get(name, {}) as Dictionary).get(rate, [])
			if pair.size() != 2:
				problems.append("%s at %d: two runs are needed" % [name, rate])
				complete = false
				continue
			for facts: Dictionary in pair:
				problems.append_array(run_problems(facts))
			var hashes: PackedInt64Array = (pair[0] as Dictionary)["hashes"]
			var repeat: PackedInt64Array = (pair[1] as Dictionary)["hashes"]
			if hashes.size() < 2 or hashes != repeat:
				problems.append("%s at %d: the repeat does not give the same hashes" % [name, rate])
		if not complete:
			continue
		var safe: Dictionary = (runs[SAFE_SCRIPT][rate] as Array)[0]
		var technical: Dictionary = (runs[TECHNICAL_SCRIPT][rate] as Array)[0]
		var recovery: Dictionary = (runs[RECOVERY_SCRIPT][rate] as Array)[0]
		var cap: Dictionary = (runs[SAFE_CAP_SCRIPT][rate] as Array)[0]
		if not (float(technical["finish_value"]) < float(safe["finish_value"])):
			problems.append(("%d ticks per second: the technical finish %s is not before the"
					+ " safe one %s") % [rate, technical["finish_value"], safe["finish_value"]])
		rates[str(rate)] = {
			"safe_finish": [safe["finish_tick"], safe["finish_fraction"]],
			"safe_cap_finish": [cap["finish_tick"], cap["finish_fraction"]],
			"technical_finish": [technical["finish_tick"], technical["finish_fraction"]],
			"recovery_finish": [recovery["finish_tick"], recovery["finish_fraction"]],
			"safe_seconds": safe["race_seconds"], "safe_cap_seconds": cap["race_seconds"],
			"technical_seconds": technical["race_seconds"],
			"recovery_seconds": recovery["race_seconds"],
			"technical_minus_safe_seconds": (float(technical["race_seconds"])
					- float(safe["race_seconds"])),
		}
	return {"pass": problems.is_empty(), "problems": problems, "rates": rates}
