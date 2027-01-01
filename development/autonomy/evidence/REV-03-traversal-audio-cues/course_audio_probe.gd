extends SceneTree
## Reviewer probe of REV-03-traversal-audio-cues (writes no file, changes no project file). Plays the
## committed scripts route_technical and route_recovery of the Phase 03 course (the pattern of
## tests/track_generation/route_run_kit.gd) at 60 and 120 ticks per second twice in lockstep: one race
## without audio, one with an AudioManager on the bus of its events, a state copy and advance(1/rate)
## after every tick (one frame per tick, as RaceScreen.refresh_view). Per run it checks:
## - the state hash with audio equals the one without in every tick (presentation writes no state);
## - the cue counts equal those derived from the local racer's events, where a route_transition grant
##   is told a rail transfer by the course's own transfer ids (as the HUD does, TD-064), not by the
##   router's transfer_started rule, so the two rules are compared on the real course;
## - the grind loop plays in exactly the ticks in which the racer is in the mode GRINDING;
## - no cue is dropped and no route_transition id is unknown to the course.
## Prints PROBE_RUN lines and PROBE_RESULT; exit code 0 only without a problem.
## Run: tools/dev/godot --headless -s
##      res://development/autonomy/evidence/REV-03-traversal-audio-cues/course_audio_probe.gd

const RunKit := preload("res://tests/track_generation/route_run_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const SCRIPTS: PackedStringArray = ["route_technical", "route_recovery"]
const RATES: PackedInt32Array = [60, 120]
const KEYS: PackedStringArray = [
	"grind_start", "grind_loop", "rail_transfer", "route_transition", "draft_start",
]

var _done: bool = false
var _problems: int = 0


func _process(_delta: float) -> bool:
	if _done:
		return false
	_done = true
	for script_name: String in SCRIPTS:
		for rate: int in RATES:
			_run(script_name, rate)
	print("PROBE_RESULT problems=%d driver=%s" % [_problems, AudioServer.get_driver_name()])
	quit(0 if _problems == 0 else 1)
	return false


func _run(script_name: String, rate: int) -> void:
	var recording: RaceInputScript = RunKit.load_recording(script_name)
	var quiet_setup: RaceSetup = RunKit.setup_for(recording, rate)
	var heard_setup: RaceSetup = RunKit.setup_for(recording, rate)
	var quiet: RaceSimulation = Kit.make_race(quiet_setup)
	var heard: RaceSimulation = Kit.make_race(heard_setup)
	if quiet == null or heard == null:
		_problems += 1
		print("PROBE_PROBLEM %s %d: the races are not set up" % [script_name, rate])
		return
	var slot: int = recording.slot
	var audio: AudioManager = AudioManager.new()
	audio.name = "ProbeAudio"
	root.add_child(audio)
	var found: PackedStringArray = audio.configure(AudioCueSet.load_default(),
			heard.get_flow_config())
	if not found.is_empty():
		_problems += 1
		print("PROBE_PROBLEM configure %s" % [found])
	var bus: RaceEventBus = RaceEventBus.new()
	audio.begin_race(bus, slot, heard_setup.race_id)
	var course: RaceCourse = heard_setup.course
	var transfer_ids: Dictionary[int, bool] = {}
	for transfer: RailTransfer in course.rail_transfers:
		if transfer != null:
			transfer_ids[transfer.id] = true
	var connector_ids: Dictionary[int, bool] = {}
	for connector: RouteConnector in course.connectors:
		if connector != null and connector.technical:
			connector_ids[connector.transition_id] = true
	var quiet_player: InputScriptPlayer = InputScriptPlayer.new(recording, quiet_setup.config,
			quiet.get_start_tick())
	var heard_player: InputScriptPlayer = InputScriptPlayer.new(recording, heard_setup.config,
			heard.get_start_tick())
	var quiet_inputs: Array[InputFrame] = []
	var heard_inputs: Array[InputFrame] = []
	var state: RaceState = RaceState.new()
	var expected: Dictionary[String, int] = {
		"grind_start": 0, "rail_transfer": 0, "route_transition": 0, "draft_start": 0,
	}
	var unknown_ids: int = 0
	var ticks: int = 0
	var differ: int = 0
	var grind_ticks: int = 0
	var loop_wrong: int = 0
	var hops: int = 0
	var transfers_started: int = 0
	var frame_seconds: float = 1.0 / float(rate)
	var last_tick: int = heard.get_start_tick() + heard.get_limit_ticks()
	while heard.get_tick() < last_tick and heard.get_phase() != RaceState.Phase.ENDED:
		quiet_player.write_frame(quiet.get_tick(), quiet_inputs)
		heard_player.write_frame(heard.get_tick(), heard_inputs)
		quiet.step(quiet_inputs)
		var events: Array[RaceEvent] = heard.step(heard_inputs)
		bus.publish_all(events)
		heard.copy_state_to(state)
		audio.show_state(state)
		audio.advance(frame_seconds)
		ticks += 1
		differ += 1 if heard.state_hash() != quiet.state_hash() else 0
		var grinding: bool = (state.racer_of_slot(slot).motion.mode
				== MotionState.Mode.GRINDING)
		grind_ticks += 1 if grinding else 0
		loop_wrong += 1 if audio.is_loop_playing() != grinding else 0
		for event: RaceEvent in events:
			if event.actor_slot != slot:
				continue
			var tag: StringName = (event.context_tags[0] if not event.context_tags.is_empty()
					else &"")
			if event.type == RaceEvents.GRIND_STARTED and tag != &"transfer":
				expected["grind_start"] += 1
			elif event.type == RaceEvents.PERFECT_ACTION and tag == &"route_transition":
				var id: int = roundi(event.magnitude)
				if transfer_ids.has(id):
					expected["rail_transfer"] += 1
				elif connector_ids.has(id):
					expected["route_transition"] += 1
				else:
					unknown_ids += 1
			elif event.type == RaceEvents.DRAFT_STARTED:
				expected["draft_start"] += 1
			elif event.type == RaceEvents.GRIND_ENDED and tag == &"hop":
				hops += 1
			elif event.type == RaceEvents.TRANSFER_STARTED:
				transfers_started += 1
	var heard_counts: Dictionary[String, int] = {}
	for key: String in KEYS:
		heard_counts[key] = audio.get_count_of(key)
	var line: Dictionary = {
		"script": script_name, "rate": rate, "ticks": ticks, "ended": heard.get_phase()
				== RaceState.Phase.ENDED, "hashes_differ": differ, "grind_ticks": grind_ticks,
		"loop_ticks_wrong": loop_wrong, "expected": expected, "heard": heard_counts,
		"dropped": audio.get_dropped_count(), "loop_stops": audio.get_loop_stop_count(),
		"most_voices": audio.get_most_voices(), "unknown_ids": unknown_ids, "hops": hops,
		"transfers_started": transfers_started, "final_hash_equal":
				heard.state_hash() == quiet.state_hash(),
	}
	print("PROBE_RUN %s" % JSON.stringify(line))
	var problems: PackedStringArray = PackedStringArray()
	if not line["ended"]:
		problems.append("the race did not end")
	if differ != 0:
		problems.append("%d ticks with a different state hash" % differ)
	if loop_wrong != 0:
		problems.append("%d ticks in which the loop and the mode GRINDING differ" % loop_wrong)
	if grind_ticks == 0 or expected["grind_start"] == 0:
		problems.append("no grind in the run")
	for key: String in expected:
		if heard_counts[key] != expected[key]:
			problems.append("%s: heard %d, expected %d" % [key, heard_counts[key], expected[key]])
	if heard_counts["grind_loop"] != expected["grind_start"]:
		problems.append("loops %d for %d grinds" % [heard_counts["grind_loop"],
				expected["grind_start"]])
	if script_name == "route_technical" and (expected["rail_transfer"] == 0
			or expected["route_transition"] == 0):
		problems.append("the technical run holds no transfer or no route transition grant")
	if audio.get_dropped_count() != 0 or unknown_ids != 0:
		problems.append("dropped %d, unknown ids %d" % [audio.get_dropped_count(), unknown_ids])
	if audio.get_most_voices() > audio.get_voice_cap():
		problems.append("more voices than the cap")
	for problem: String in problems:
		print("PROBE_PROBLEM %s %d: %s" % [script_name, rate, problem])
	_problems += problems.size()
	audio.free()
