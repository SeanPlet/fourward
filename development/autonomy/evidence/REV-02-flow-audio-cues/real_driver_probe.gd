extends SceneTree
## Reviewer probe of REV-02-flow-audio-cues (writes no file, changes no project file). It makes the
## AudioManager of task 02-flow-audio-cues on the audio driver that the process runs with, MUTES the
## Master bus (nothing is heard), publishes confirmed events of the local racer on a RaceEventBus
## and checks, against wall time, that each voice the manager chose is really playing on the
## driver (`AudioStreamPlayer.playing`, a playback position that advances) and that every voice
## has stopped once its cue has played out. Prints PROBE_* lines; exit code 0 only without a problem.
## Run: tools/dev/godot --headless --audio-driver WASAPI -s
##      res://development/autonomy/evidence/REV-02-flow-audio-cues/real_driver_probe.gd
## Revision 2: the events are published in the first frame, when the manager is inside the tree
## (in `_initialize` the root of a SceneTree script is not inside the tree yet: revision 1 printed
## `inside_tree` false and no player played).

const RACE_ID: int = 7
const SLOT: int = 0

var _audio: AudioManager = null
var _bus: RaceEventBus = null
var _next_id: int = 0
var _started_usec: int = 0
var _phase: int = -1
var _problems: int = 0
var _voices: Dictionary[int, String] = {}
var _first_positions: Dictionary[int, float] = {}


func _initialize() -> void:
	print("PROBE_DRIVER driver=%s mix_rate=%s output_latency=%s" % [AudioServer.get_driver_name(),
			AudioServer.get_mix_rate(), AudioServer.get_output_latency()])
	AudioServer.set_bus_mute(0, true)
	print("PROBE_MUTE bus0=%s muted=%s" % [AudioServer.get_bus_name(0), AudioServer.is_bus_mute(0)])
	_audio = AudioManager.new()
	_audio.name = "ProbeAudio"
	root.add_child(_audio)
	print("PROBE_INIT root_inside_tree=%s audio_inside_tree=%s" % [root.is_inside_tree(),
			_audio.is_inside_tree()])
	var flow: FlowConfig = load("res://resources/flow/flow_config.tres") as FlowConfig
	var found: PackedStringArray = _audio.configure(AudioCueSet.load_default(), flow)
	print("PROBE_CONFIGURE problems=%s voices=%d build_usec=%d" % [found, _audio.get_voice_cap(),
			_audio.get_bank().get_build_usec() if _audio.get_bank() != null else -1])
	if not found.is_empty():
		_problems += 1
	_bus = RaceEventBus.new()
	_audio.begin_race(_bus, SLOT, RACE_ID)
	_audio.cue_played.connect(func(cue_id: StringName, tier: int, voice: int) -> void:
			_voices[voice] = AudioCueBank.key_of(cue_id, tier))


func _process(_delta: float) -> bool:
	if _phase == -1:
		_phase = 0
		print("PROBE_FIRST_FRAME audio_inside_tree=%s player0_inside_tree=%s" % [
				_audio.is_inside_tree(), _audio.get_player(0).is_inside_tree()])
		_bus.publish(_event(RaceEvents.PERFECT_ACTION, &"perfect_dodge", 1.0))
		_bus.publish(_event(RaceEvents.COMBO_CHANGED, &"step", 1.0))
		_bus.publish(_event(RaceEvents.POWERSTEP_QUALIFIED, &"gold_step", 3.0))
		_bus.publish(_event(RaceEvents.OVERDRIVE_STARTED, &"overdrive", 100.0))
		_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0))
		print("PROBE_PUBLISHED played=%d dropped=%d voices=%s" % [_audio.get_played_count(),
				_audio.get_dropped_count(), _voices])
		if _audio.get_played_count() != 5:
			_problems += 1
		for voice: int in _voices:
			var player: AudioStreamPlayer = _audio.get_player(voice)
			print("PROBE_AT_PLAY voice=%d cue=%s playing=%s stream_is_cue=%s bus=%s volume_db=%s"
					% [voice, _voices[voice], player.playing,
					player.stream == _audio.get_bank().stream_of(_voices[voice]), player.bus,
					player.volume_db])
		_started_usec = Time.get_ticks_usec()
		return false
	var elapsed: float = float(Time.get_ticks_usec() - _started_usec) / 1000000.0
	if _phase == 0 and elapsed >= 0.05:
		_phase = 1
		for voice: int in _voices:
			var player: AudioStreamPlayer = _audio.get_player(voice)
			_first_positions[voice] = player.get_playback_position()
			print("PROBE_EARLY t=%.3f voice=%d cue=%s playing=%s position=%.4f" % [elapsed, voice,
					_voices[voice], player.playing, player.get_playback_position()])
			if not player.playing:
				_problems += 1
	elif _phase == 1 and elapsed >= 0.15:
		_phase = 2
		for voice: int in _voices:
			var player: AudioStreamPlayer = _audio.get_player(voice)
			var cue: AudioCue = _audio.get_bank().cue_of(_voices[voice])
			var advanced: bool = player.get_playback_position() > _first_positions[voice]
			print("PROBE_LATER t=%.3f voice=%d cue=%s length=%.3f playing=%s position=%.4f advanced=%s"
					% [elapsed, voice, _voices[voice], cue.seconds(), player.playing,
					player.get_playback_position(), advanced])
			# A cue shorter than 0.15 s may have ended; a longer one must still play and advance.
			if cue.seconds() > 0.2 and not (player.playing and advanced):
				_problems += 1
	elif _phase == 2 and elapsed >= 1.3:
		_phase = 3
		var still: int = 0
		for voice: int in _audio.get_voice_cap():
			if _audio.get_player(voice).playing:
				still += 1
		print("PROBE_END t=%.3f players_still_playing=%d pool_active=%d" % [elapsed, still,
				_audio.get_active_voices()])
		if still != 0:
			_problems += 1
		print("PROBE_RESULT problems=%d driver=%s" % [_problems, AudioServer.get_driver_name()])
		quit(0 if _problems == 0 else 1)
	elif elapsed > 5.0:
		print("PROBE_RESULT problems=timeout")
		quit(2)
	return false


func _event(type: StringName, tag: StringName, magnitude: float) -> RaceEvent:
	_next_id += 1
	var event: RaceEvent = RaceEvent.new()
	event.event_id = _next_id
	event.match_id = 1
	event.race_id = RACE_ID
	event.tick = 100
	event.type = type
	event.actor_slot = SLOT
	event.magnitude = magnitude
	event.context_tags.append(tag)
	return event
