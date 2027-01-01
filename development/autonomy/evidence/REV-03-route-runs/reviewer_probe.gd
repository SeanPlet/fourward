extends SceneTree
## Reviewer probe of REV-03-route-runs (evidence only, not a suite). An independent replay of the
## four committed scripts of resources/maps/phase03_scripts/ at 60 and 120 ticks per second with a
## plain step loop (no RouteRunKit, no CleanFinishChecker), each run twice with the state hash of
## EVERY tick compared, and an independent judgement of the four-racer race of
## tests/track_generation/route_race_kit.gd (its pilot inputs are taken from `RouteRaceKit.record`,
## the judging below is this probe's own):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-03-route-runs/reviewer_probe.gd
## Prints PROBE_RUN / PROBE_CHECK / PROBE_RACE / PROBE_SUMMARY lines; exit 0 only if every check holds.

const Kit := preload("res://tests/race/race_kit.gd")
const Segments := preload("res://tests/track_generation/segment_kit.gd")
const RaceKit := preload("res://tests/track_generation/route_race_kit.gd")

const FOLDER: String = "res://resources/maps/phase03_scripts/"
const SCRIPTS: PackedStringArray = ["route_safe", "route_safe_cap", "route_technical",
		"route_recovery"]
const RATES: PackedInt32Array = [60, 120]
const CAP: float = 18.0
const EPS: float = 0.000000001

var _failures: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	var course: RaceCourse = Segments.course().course
	var runs: Dictionary = {}
	for script_name: String in SCRIPTS:
		var recording: RaceInputScript = load(FOLDER + script_name + ".tres") as RaceInputScript
		if recording == null:
			_fail("%s: cannot load" % script_name)
			continue
		for rate: int in RATES:
			var first: Dictionary = _replay(recording, rate, course)
			var second: Dictionary = _replay(recording, rate, course)
			var same: bool = ((first["tick_hashes"] as PackedInt64Array)
					== (second["tick_hashes"] as PackedInt64Array))
			first["repeat_every_tick_equal"] = same
			first.erase("tick_hashes")
			runs["%s %d" % [script_name, rate]] = first
			print("PROBE_RUN %s %d %s" % [script_name, rate, JSON.stringify(first, "", true, true)])
			if not same:
				_fail("%s at %d: the repeat gives other per-tick hashes" % [script_name, rate])
	for rate: int in RATES:
		_judge_rate(runs, rate, course)
	_judge_race(course)
	print("PROBE_SUMMARY failures=%d %s" % [_failures.size(), _failures])
	quit(0 if _failures.is_empty() else 1)


func _fail(text: String) -> void:
	_failures.append(text)
	print("PROBE_FAIL %s" % text)


func _replay(recording: RaceInputScript, rate: int, course: RaceCourse) -> Dictionary:
	var race_setup: RaceSetup = Kit.make_setup(rate, PackedInt32Array([recording.slot]),
			recording.recorded_speed_mps)
	race_setup.course = course
	race_setup.race_seed = recording.race_seed
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var slot: int = recording.slot
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var start: int = simulation.get_start_tick()
	var last: int = start + simulation.get_limit_ticks()
	var before: RacerState = RacerState.new()
	var after: RacerState = RacerState.new()
	simulation.copy_racer_to(slot, before)
	var routes: PackedInt32Array = PackedInt32Array([before.motion.route_id])
	var changes: Array = []
	var max_forward: float = 0.0
	var max_same_route: float = 0.0
	var non_forward_same_route: int = 0
	var min_mapped_gain: float = INF
	var max_mapped_rate: float = 0.0
	var checkpoints: Array = []
	var hits: Array = []
	var recoveries: Array = []
	var grind_starts: int = 0
	var transfer_starts: int = 0
	var perfects: int = 0
	var boosts: int = 0
	var tick_hashes: PackedInt64Array = PackedInt64Array()
	var finish_event_tick: int = -1
	while simulation.get_tick() < last and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		player.write_frame(tick, inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		tick_hashes.append(simulation.state_hash())
		simulation.copy_racer_to(slot, after)
		for event: RaceEvent in events:
			if event.actor_slot != slot:
				continue
			if event.type == RaceEvents.CHECKPOINT_PASSED:
				checkpoints.append(roundi(event.magnitude))
			elif event.type == RaceEvents.HIT or event.type == RaceEvents.FELL:
				hits.append({"type": String(event.type), "proxy": roundi(event.magnitude),
						"route": after.motion.route_id, "s": after.motion.s,
						"stage": after.stage_index, "mapped": after.mapped_progress,
						"racing_tick": tick - start})
			elif event.type == RaceEvents.RECOVERED:
				recoveries.append({"route": after.motion.route_id, "s": after.motion.s,
						"stage": after.stage_index, "mapped": after.mapped_progress,
						"racing_tick": tick - start})
			elif event.type == RaceEvents.GRIND_STARTED:
				grind_starts += 1
			elif event.type == RaceEvents.TRANSFER_STARTED:
				transfer_starts += 1
			elif event.type == RaceEvents.PERFECT_ACTION:
				perfects += 1
			elif event.type == RaceEvents.BOOST_STARTED or event.type == RaceEvents.OVERDRIVE_STARTED:
				boosts += 1
			elif event.type == RaceEvents.FINISHED:
				finish_event_tick = tick
		if tick >= start and not before.finished:
			max_forward = maxf(max_forward, after.motion.forward_speed)
			var gain: float = after.mapped_progress - before.mapped_progress
			min_mapped_gain = minf(min_mapped_gain, gain)
			max_mapped_rate = maxf(max_mapped_rate, gain * float(rate))
			if after.motion.route_id == before.motion.route_id:
				var step: float = after.motion.s - before.motion.s
				max_same_route = maxf(max_same_route, step * float(rate))
				if step <= 0.0:
					non_forward_same_route += 1
			else:
				routes.append(after.motion.route_id)
				changes.append({"racing_tick": tick - start, "from": before.motion.route_id,
						"to": after.motion.route_id, "from_s": before.motion.s,
						"to_s": after.motion.s, "mapped_before": before.mapped_progress,
						"mapped_after": after.mapped_progress, "height_before": before.motion.height,
						"height_after": after.motion.height, "lane_after": after.motion.lane_to})
		var swap: RacerState = before
		before = after
		after = swap
	var granted: Dictionary = {}
	var granted_total: int = 0
	for entry: SkillLogEntry in simulation.get_skill_log():
		if entry.slot != slot or entry.outcome != SkillLog.OUTCOME_GRANTED:
			continue
		var id: SkillActionId = SkillActionId.from_key(entry.key)
		var name: String = "%d:%d" % [id.action, id.opportunity_id]
		granted[name] = int(granted.get(name, 0)) + 1
		granted_total += entry.flow_change
	var pressed: int = 0
	for value: int in recording.pressed:
		pressed |= value
	for value: int in recording.hold_bits:
		pressed |= value
	return {
		"finished": before.finished, "finish_tick": before.finish_tick,
		"finish_fraction": before.finish_fraction, "finish_event_tick": finish_event_tick,
		"race_seconds": (float(before.finish_tick - start) + before.finish_fraction) / float(rate),
		"checkpoints": checkpoints, "stage_at_end": before.stage_index, "routes": routes,
		"changes": changes, "max_forward_speed": max_forward,
		"max_same_route_speed": max_same_route, "non_forward_same_route_ticks": non_forward_same_route,
		"min_mapped_gain": min_mapped_gain, "max_mapped_rate": max_mapped_rate, "hits": hits,
		"recoveries": recoveries, "grind_starts": grind_starts, "transfer_starts": transfer_starts,
		"perfect_events": perfects, "boosts": boosts, "granted": granted,
		"granted_total": granted_total, "pressed_bits": pressed, "holds": recording.hold_count(),
		"recorded_speed": recording.recorded_speed_mps, "tick_hashes": tick_hashes,
		"skill_log_dropped": simulation.get_skill_log_dropped(),
	}


func _judge_rate(runs: Dictionary, rate: int, course: RaceCourse) -> void:
	var gates: int = course.checkpoints.size()
	var expected_checkpoints: Array = []
	for index: int in gates:
		expected_checkpoints.append(index + 1)
	for script_name: String in SCRIPTS:
		var facts: Dictionary = runs.get("%s %d" % [script_name, rate], {})
		var note: String = "%s at %d" % [script_name, rate]
		if facts.is_empty():
			_fail("%s: no run" % note)
			continue
		if not bool(facts["finished"]) or facts["checkpoints"] != expected_checkpoints:
			_fail("%s: no validated finish: %s" % [note, facts["checkpoints"]])
		if float(facts["max_forward_speed"]) > CAP:
			_fail("%s: forward speed %s" % [note, facts["max_forward_speed"]])
		if float(facts["max_same_route_speed"]) > CAP + EPS:
			_fail("%s: same-route way speed %s" % [note, facts["max_same_route_speed"]])
		if int(facts["non_forward_same_route_ticks"]) != 0:
			_fail("%s: ticks without forward way on one route: %d" % [note,
					facts["non_forward_same_route_ticks"]])
		if float(facts["min_mapped_gain"]) < 0.0:
			_fail("%s: mapped progress fell by %s" % [note, facts["min_mapped_gain"]])
		if (int(facts["pressed_bits"]) & InputFrame.ACTIVE_CARD) != 0:
			_fail("%s: a card" % note)
		if int(facts["skill_log_dropped"]) != 0:
			_fail("%s: skill log dropped" % note)
		var granted: Dictionary = facts["granted"]
		for key: String in granted:
			if int(granted[key]) > 1:
				_fail("%s: %s granted %d times" % [note, key, granted[key]])
		var hits: Array = facts["hits"]
		var recoveries: Array = facts["recoveries"]
		if script_name == "route_safe" or script_name == "route_safe_cap":
			var skill_bits: int = InputFrame.POWERSTEP | InputFrame.BOOST | InputFrame.JUMP_CONTEXT
			if (Array(facts["routes"] as PackedInt32Array) != [0] or not hits.is_empty()
					or not recoveries.is_empty() or int(facts["grind_starts"]) != 0
					or int(facts["perfect_events"]) != 0 or int(facts["granted_total"]) != 0
					or (int(facts["pressed_bits"]) & skill_bits) != 0 or int(facts["holds"]) != 0
					or int(facts["boosts"]) != 0):
				_fail("%s: not a safe baseline run: %s" % [note, facts])
			var speed: float = CAP if script_name == "route_safe_cap" else 12.0
			if float(facts["recorded_speed"]) != speed:
				_fail("%s: base speed %s" % [note, facts["recorded_speed"]])
		if script_name == "route_technical":
			if Array(facts["routes"] as PackedInt32Array) != [0, 1, 0, 2, 0] or not hits.is_empty():
				_fail("%s: routes or hits: %s %s" % [note, facts["routes"], hits])
			var wanted: PackedStringArray = PackedStringArray()
			for connector: RouteConnector in course.connectors:
				if connector.technical:
					wanted.append("8:%d" % connector.transition_id)
			for rail: GrindRail in course.rails:
				wanted.append("7:%d" % rail.id)
			for transfer: RailTransfer in course.rail_transfers:
				wanted.append("8:%d" % transfer.id)
			for launch: LaunchOpportunity in course.opportunity_set.launches:
				wanted.append("5:%d" % launch.trick_id())
				wanted.append("6:%d" % launch.landing_id)
			for key: String in wanted:
				if int(granted.get(key, 0)) != 1:
					_fail("%s: %s granted %d times, not once" % [note, key, granted.get(key, 0)])
			print("PROBE_CHECK %s technical ids wanted=%s granted=%s" % [note, wanted, granted])
		if script_name == "route_recovery":
			if hits.size() != 1 or recoveries.size() != 1:
				_fail("%s: %d hits %d recoveries" % [note, hits.size(), recoveries.size()])
			else:
				var hit: Dictionary = hits[0]
				var back: Dictionary = recoveries[0]
				if int(hit["route"]) != 1 or int(back["route"]) != 1:
					_fail("%s: crash or recovery not on the elevated branch: %s %s" % [note, hit,
							back])
				if int(back["stage"]) != int(hit["stage"]):
					_fail("%s: the recovery changed the stage" % note)
				var next_gate: float = INF
				if int(hit["stage"]) < gates:
					next_gate = course.checkpoints[int(hit["stage"])]
				else:
					next_gate = course.finish_s
				if float(back["mapped"]) > next_gate:
					_fail("%s: recovered beyond its next gate" % note)
				print("PROBE_CHECK %s recovery hit=%s recovered=%s next_gate_mapped=%s" % [note,
						hit, back, next_gate])
			var rejoined: bool = (facts["routes"] as PackedInt32Array).size() >= 3
			if not rejoined or (facts["routes"] as PackedInt32Array)[-1] != 0:
				_fail("%s: no rejoin: %s" % [note, facts["routes"]])
	var safe: Dictionary = runs.get("route_safe %d" % rate, {})
	var technical: Dictionary = runs.get("route_technical %d" % rate, {})
	if not safe.is_empty() and not technical.is_empty():
		var safe_value: float = float(safe["finish_tick"]) + float(safe["finish_fraction"])
		var technical_value: float = (float(technical["finish_tick"])
				+ float(technical["finish_fraction"]))
		print("PROBE_CHECK %d technical %s safe %s difference_seconds %s" % [rate,
				technical_value, safe_value, (technical_value - safe_value) / float(rate)])
		if not technical_value < safe_value:
			_fail("%d: technical finish not before the safe one" % rate)


## The four-racer race: inputs from `RouteRaceKit.record`; judged here tick by tick.
func _judge_race(course: RaceCourse) -> void:
	var recordings: Array[RaceInputScript] = RaceKit.record()
	var digests: Dictionary = {}
	for rate: int in RATES:
		for repeat: int in 2:
			var facts: Dictionary = _race(recordings, rate, course)
			var key: String = "%d" % rate
			if repeat == 0:
				digests[key] = facts["hashes"]
				facts.erase("hashes")
				print("PROBE_RACE %d %s" % [rate, JSON.stringify(facts, "", true, true)])
			elif (digests[key] as PackedInt64Array) != (facts["hashes"] as PackedInt64Array):
				_fail("race at %d: repeat differs" % rate)


func _race(recordings: Array[RaceInputScript], rate: int, course: RaceCourse) -> Dictionary:
	var slots: PackedInt32Array = PackedInt32Array([0, 1, 2, 3])
	var race_setup: RaceSetup = Kit.make_setup(rate, slots, 12.0)
	race_setup.course = course
	race_setup.race_seed = recordings[0].race_seed
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var flow: FlowConfig = simulation.get_flow_config()
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in recordings:
		players.append(InputScriptPlayer.new(recording, race_setup.config,
				simulation.get_start_tick()))
	var start: int = simulation.get_start_tick()
	var last: int = start + simulation.get_limit_ticks()
	var inputs: Array[InputFrame] = []
	var before: RaceState = RaceState.new()
	var after: RaceState = RaceState.new()
	simulation.copy_state_to(before)
	var hashes: PackedInt64Array = PackedInt64Array()
	var draft_by_slot: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
	var draft_violations: int = 0
	var cross_in_range_ticks: int = 0
	var merge_swaps: Array = []
	var merges: int = 0
	var fork_swaps: Array = []
	var rank_mismatch: int = 0
	var gap_at_grant: Array = []
	while simulation.get_tick() < last and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		for player: InputScriptPlayer in players:
			player.write_frame(tick, inputs)
		simulation.step(inputs)
		hashes.append(simulation.state_hash())
		simulation.copy_state_to(after)
		if tick >= start:
			if _order(after) != after.ranking:
				rank_mismatch += 1
			for index: int in after.racers.size():
				var racer: RacerState = after.racers[index]
				var earlier: RacerState = before.racers[index]
				if earlier.finished:
					continue
				var points: int = racer.draft.points_total - earlier.draft.points_total
				draft_by_slot[index] += points
				var same_route_leader: bool = false
				var best_gap: float = INF
				var cross: bool = false
				for rival: RacerState in after.racers:
					if rival.slot == racer.slot or rival.finished:
						continue
					if rival.motion.route_id == racer.motion.route_id:
						var gap: float = rival.motion.s - racer.motion.s
						if (gap >= flow.draft_min_gap_m - EPS and gap <= flow.draft_max_gap_m + EPS
								and absf(rival.motion.lateral - racer.motion.lateral)
								<= flow.draft_lateral_tolerance_m + EPS
								and absf(rival.motion.height - racer.motion.height)
								<= flow.draft_level_tolerance_m + EPS):
							same_route_leader = true
							best_gap = minf(best_gap, gap)
					else:
						var mapped: float = rival.mapped_progress - racer.mapped_progress
						if mapped >= flow.draft_min_gap_m and mapped <= flow.draft_max_gap_m:
							cross = true
				if cross and not same_route_leader:
					cross_in_range_ticks += 1
				var in_range: bool = racer.draft.verdict == DraftState.Verdict.IN_RANGE
				if (points > 0 or in_range) and not same_route_leader:
					draft_violations += 1
				if points > 0:
					gap_at_grant.append([tick, racer.slot, racer.motion.route_id, best_gap])
				if racer.motion.route_id != earlier.motion.route_id:
					var is_merge: bool = racer.motion.route_id < earlier.motion.route_id
					var swapped: Array = _swaps(before.ranking, after.ranking)
					if is_merge:
						merges += 1
						if not swapped.is_empty():
							merge_swaps.append([tick, racer.slot, swapped])
					elif not swapped.is_empty():
						fork_swaps.append([tick, racer.slot, swapped,
								earlier.mapped_progress, racer.mapped_progress])
		var swap: RaceState = before
		before = after
		after = swap
	if draft_violations != 0:
		_fail("race at %d: %d draft ticks without a same-route leader in range" % [rate,
				draft_violations])
	if not merge_swaps.is_empty():
		_fail("race at %d: swaps at merges %s" % [rate, merge_swaps])
	if rank_mismatch != 0:
		_fail("race at %d: %d ticks with a ranking other than the mapped-progress order" % [rate,
				rank_mismatch])
	var finishes: Array = []
	for racer: RacerState in before.racers:
		finishes.append([racer.slot, racer.finished, racer.finish_tick, racer.finish_fraction,
				racer.checkpoints_passed])
		if not racer.finished:
			_fail("race at %d: slot %d did not finish" % [rate, racer.slot])
	return {"draft_by_slot": draft_by_slot, "draft_violations": draft_violations,
			"cross_route_in_range_ticks": cross_in_range_ticks, "merges": merges,
			"merge_swaps": merge_swaps, "fork_swaps": fork_swaps, "rank_mismatch_ticks": rank_mismatch,
			"grants": gap_at_grant, "finishes": finishes, "final_ranking": before.ranking,
			"hashes": hashes}


## The pairs of `now` in the other order than in `was`.
static func _swaps(was: PackedInt32Array, now: PackedInt32Array) -> Array:
	var swapped: Array = []
	for first: int in was.size():
		for second: int in range(first + 1, was.size()):
			if now.find(was[first]) > now.find(was[second]):
				swapped.append([was[first], was[second]])
	return swapped


## The order by the progress rules as this probe reads them: finished racers by finish tick,
## fraction and slot; the others by stage (higher first), mapped progress (higher first), the
## earlier stage entry and slot.
static func _order(state: RaceState) -> PackedInt32Array:
	var racers: Array[RacerState] = state.racers.duplicate()
	racers.sort_custom(func(a: RacerState, b: RacerState) -> bool:
		if a.finished != b.finished:
			return a.finished
		if a.finished:
			if a.finish_tick != b.finish_tick:
				return a.finish_tick < b.finish_tick
			if a.finish_fraction != b.finish_fraction:
				return a.finish_fraction < b.finish_fraction
			return a.slot < b.slot
		if a.stage_index != b.stage_index:
			return a.stage_index > b.stage_index
		if a.mapped_progress != b.mapped_progress:
			return a.mapped_progress > b.mapped_progress
		if a.stage_entry_tick != b.stage_entry_tick:
			return a.stage_entry_tick < b.stage_entry_tick
		return a.slot < b.slot)
	var order: PackedInt32Array = PackedInt32Array()
	for racer: RacerState in racers:
		order.append(racer.slot)
	return order
