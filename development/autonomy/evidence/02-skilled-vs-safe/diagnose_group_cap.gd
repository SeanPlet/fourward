extends SceneTree
## One-off diagnosis of task 02-skilled-vs-safe (not a suite): why the candidates of the 06
## experiment 3 rows group_cap_60 and group_cap_75 are not clean. It records each candidate as
## tests/flow/skill_comparison.gd does (closed loop at 120 ticks per second) and plays it at 60 and
## 120, printing every HIT or FELL event with the state of the racer, the proxy and the route step.
##   tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/diagnose_group_cap.gd

const Kit := preload("res://tests/race/race_kit.gd")
const Compare := preload("res://tests/flow/skill_comparison_kit.gd")
const Pilot := preload("res://tests/flow/skill_run_pilot.gd")


var _from: float = INF
var _to: float = -INF


func _initialize() -> void:
	var caps: Array[int] = [40, 60, 75]
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--cap="):
			caps = [int(argument.trim_prefix("--cap="))]
		elif argument.begins_with("--from="):
			_from = float(argument.trim_prefix("--from="))
		elif argument.begins_with("--to="):
			_to = float(argument.trim_prefix("--to="))
	for cap: int in caps:
		var flow: FlowConfig = FlowConfig.new()
		flow.group_cap_flow = cap
		var recorded: Dictionary = Compare.record(Pilot.Kind.SKILLED, flow,
				Pilot.PowerstepUse.CHAIN, "diag_%d" % cap, 0)
		var recording: RaceInputScript = recorded["recording"]
		print("DIAG cap=%d route=%s entries=%d holds=%d" % [cap, recorded["route_ids"],
				recording.entry_count(), recording.hold_count()])
		for rate: int in Kit.RATES:
			_play(recording, rate, flow, cap)
	quit(0)


func _play(recording: RaceInputScript, rate: int, flow: FlowConfig, cap: int) -> void:
	var race_setup: RaceSetup = Compare.setup_for(recording, rate, flow)
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var proxies: Dictionary[int, CollisionProxy] = {}
	for proxy: CollisionProxy in race_setup.course.build_proxies():
		proxies[proxy.id] = proxy
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var start_tick: int = simulation.get_start_tick()
	var inputs: Array[InputFrame] = []
	var racer: RacerState = RacerState.new()
	var before: RacerState = RacerState.new()
	var last_tick: int = start_tick + simulation.get_limit_ticks()
	var boosts: PackedStringArray = PackedStringArray()
	simulation.copy_racer_to(recording.slot, before)
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		var tick: int = simulation.get_tick()
		player.write_frame(tick, inputs)
		var pressed: int = inputs[recording.slot].pressed if inputs.size() > recording.slot else 0
		var events: Array[RaceEvent] = simulation.step(inputs)
		simulation.copy_racer_to(recording.slot, racer)
		var now: float = float(tick - start_tick) / float(rate)
		if pressed != 0 and now >= _from and now <= _to:
			print("DIAG_PRESS cap=%d rate=%d t=%.4f pressed=%d held=%d s=%.3f lane=%d->%d"
					% [cap, rate, now, pressed, inputs[recording.slot].held, racer.motion.s,
					racer.motion.lane_from, racer.motion.lane_to]
					+ " mode=%d meter=%d boost=%d cd=%d turbo=%d recovery=%d" % [
					racer.motion.mode, racer.flow.meter, racer.flow.boost.kind,
					racer.flow.boost.cooldown_ticks_left, racer.flow.powerstep.turbo_tier,
					racer.motion.recovery_ticks_left])
		for event: RaceEvent in events:
			if event.actor_slot != recording.slot:
				continue
			var seconds: float = float(tick - start_tick) / float(rate)
			if event.type in [RaceEvents.BOOST_STARTED, RaceEvents.OVERDRIVE_STARTED]:
				boosts.append("%s@%.3f" % [event.type, seconds])
			if seconds >= _from and seconds <= _to:
				print("DIAG_EVENT cap=%d rate=%d t=%.4f %s mag=%s tags=%s s=%.3f lane=%d->%d"
						% [cap, rate, seconds, event.type, event.magnitude, event.context_tags,
						racer.motion.s, racer.motion.lane_from, racer.motion.lane_to]
						+ " mode=%d meter=%d boost=%d cd=%d turbo=%d pressed=%d" % [
						racer.motion.mode, racer.flow.meter, racer.flow.boost.kind,
						racer.flow.boost.cooldown_ticks_left, racer.flow.powerstep.turbo_tier,
						pressed])
			if event.type != RaceEvents.HIT and event.type != RaceEvents.FELL:
				continue
			var id: int = roundi(event.magnitude)
			var proxy: CollisionProxy = proxies.get(id, null)
			var where: String = "?"
			if proxy != null:
				where = "%s s=[%.3f,%.3f] lat=[%.3f,%.3f]" % [proxy.kind_tag(), proxy.s_min,
						proxy.s_max, proxy.lateral_min, proxy.lateral_max]
			var m: MotionState = before.motion
			var n: MotionState = racer.motion
			print(("DIAG_HIT cap=%d rate=%d t=%.4f %s proxy=%d %s | before s=%.3f lat=%.3f"
					+ " lanes=%d->%d mode=%d v=%.3f h=%.3f | after s=%.3f lat=%.3f mode=%d"
					+ " | boost=%d meter=%d turbo=%d pressed=%d") % [cap, rate, seconds,
					event.type, id, where, m.s, m.lateral, m.lane_from, m.lane_to, m.mode,
					m.forward_speed, m.height, n.s, n.lateral, n.mode, racer.flow.boost.kind,
					racer.flow.meter, racer.flow.powerstep.turbo_tier, pressed])
		var swap: RacerState = before
		before = racer
		racer = swap
	print("DIAG_BOOSTS cap=%d rate=%d %s" % [cap, rate, " ".join(boosts)])
	for entry: SkillLogEntry in simulation.get_skill_log():
		var seconds: float = float(entry.tick - start_tick) / float(rate)
		if seconds < _from or seconds > _to:
			continue
		print(("DIAG_LOG cap=%d rate=%d t=%.4f outcome=%s reason=%s opportunity=%d start=%d"
				+ " last_safe=%d base=%d mult=%d change=%d meter=%d combo=%d") % [cap, rate,
				seconds, entry.outcome, entry.reason, entry.opportunity_id,
				entry.start_tick - start_tick if entry.start_tick >= 0 else -1,
				entry.last_safe_tick - start_tick if entry.last_safe_tick >= 0 else -1,
				entry.base_flow, entry.multiplier, entry.flow_change, entry.meter_after,
				entry.combo_after])
