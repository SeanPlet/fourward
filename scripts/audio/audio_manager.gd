class_name AudioManager
extends Node
## The AudioManager of the race (docs/ARCHITECTURE.md section 2.2; task 02-flow-audio-cues;
## docs/TECHNICAL_PLAN.md TD-056): the first audio feedback of the game. It plays the cues of
## `AudioCueSet` (resources/audio/feedback_cues.tres), synthesised at run time by
## `AudioCueSynth`, on confirmed events of the local racer from a `RaceEventBus` and on copies of
## the race state (`AudioCueRouter`). It writes no simulation state (layer rule R6), and nothing
## of it reaches the simulation or an input (R7; MASTER section 13).
##
## Playback is pooled and capped: the node has `AudioCueSet.voice_cap` players, made once, and
## `AudioVoicePool` chooses the voice of each cue by priority, so a hit is never dropped in favour
## of a skill cue. Every player plays on `AudioCueSet.bus`, the default bus of the engine until the
## buses of MASTER section 14 come with Phases 09 and 10; no bus is created and project.godot is
## not changed. Nothing is ducked.
##
## The owner hands it the frame time (`advance`) and the state copy of each frame (`show_state`),
## as the race screen does in `RaceScreen.refresh_view`.

## A cue began on a voice; `tier` is the combo tier (0 for every other cue).
signal cue_played(cue_id: StringName, tier: int, voice: int)
## A cue found no voice: every voice played a cue of a higher priority.
signal cue_dropped(cue_id: StringName, tier: int)

var _cue_set: AudioCueSet = null
var _bank: AudioCueBank = null
var _router: AudioCueRouter = AudioCueRouter.new()
var _pool: AudioVoicePool = AudioVoicePool.new(1)
var _players: Array[AudioStreamPlayer] = []
var _event_bus: RaceEventBus = null
var _played: int = 0
var _dropped: int = 0
var _most_voices: int = 0
var _counts: Dictionary[String, int] = {}


## Takes the cues and the FLOW tunables of the race, makes the streams (once per process for the
## same cues, `AudioCueBank.for_set`) and the players. Returns why the cues cannot play, or an
## empty list; with a problem the node plays nothing.
func configure(cue_set: AudioCueSet, flow: FlowConfig) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if cue_set == null:
		found.append("no cue set")
	else:
		found.append_array(cue_set.problems())
	if flow == null:
		found.append("no FLOW tunables")
	if not found.is_empty():
		_cue_set = null
		_bank = null
		return found
	_cue_set = cue_set
	_bank = AudioCueBank.for_set(cue_set)
	_router.configure(flow, cue_set.combo_tier_count())
	_pool = AudioVoicePool.new(cue_set.voice_cap)
	while _players.size() > cue_set.voice_cap:
		var extra: AudioStreamPlayer = _players.pop_back()
		extra.free()
	while _players.size() < cue_set.voice_cap:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "Voice%d" % _players.size()
		player.max_polyphony = 1
		add_child(player)
		_players.append(player)
	for player: AudioStreamPlayer in _players:
		player.bus = cue_set.bus
	return found


## Begins a race: the confirmed events of `event_bus` for the racer of `local_slot` in the race
## `race_id` play their cues; every voice of the race before is stopped.
func begin_race(event_bus: RaceEventBus, local_slot: int, race_id: int) -> void:
	if _event_bus != event_bus:
		if _event_bus != null and _event_bus.event_confirmed.is_connected(_on_event_confirmed):
			_event_bus.event_confirmed.disconnect(_on_event_confirmed)
		_event_bus = event_bus
		if _event_bus != null:
			_event_bus.event_confirmed.connect(_on_event_confirmed)
	_router.begin_race(local_slot, race_id)
	_pool.clear()
	for player: AudioStreamPlayer in _players:
		player.stop()
	_played = 0
	_dropped = 0
	_most_voices = 0
	_counts.clear()


## A copy of the race state of this frame: the readiness chimes.
func show_state(state: RaceState) -> void:
	_play(_router.play_for_state(state))


## One frame of `frame_seconds`: voices whose cue has played out are free again.
func advance(frame_seconds: float) -> void:
	_pool.advance(frame_seconds)


func get_cue_set() -> AudioCueSet:
	return _cue_set


func get_bank() -> AudioCueBank:
	return _bank


func get_voice_cap() -> int:
	return _players.size()


## The voices that play now, as the pool counts them.
func get_active_voices() -> int:
	return _pool.active_count()


## The most voices that played at once in this race.
func get_most_voices() -> int:
	return _most_voices


## The cues that began, and that were dropped, in this race.
func get_played_count() -> int:
	return _played


func get_dropped_count() -> int:
	return _dropped


## How often the stream of a key (`AudioCueBank.key_of`) began in this race.
func get_count_of(key: String) -> int:
	return _counts.get(key, 0)


func get_player(voice: int) -> AudioStreamPlayer:
	return _players[voice]


## The cue and the priority of the last cue of a voice, as the pool holds them.
func get_voice_cue(voice: int) -> StringName:
	return _pool.cue_of(voice)


func is_voice_active(voice: int) -> bool:
	return _pool.is_active(voice)


## The audio driver of the engine in this process ("Dummy" in a headless run).
static func get_audio_driver() -> String:
	return AudioServer.get_driver_name()


func _on_event_confirmed(event: RaceEvent) -> void:
	_play(_router.play_for_event(event))


func _play(request: AudioCueRouter.Play) -> void:
	if request == null or _bank == null:
		return
	var key: String = AudioCueBank.key_of(request.cue_id, request.tier)
	var stream: AudioStreamWAV = _bank.stream_of(key)
	var cue: AudioCue = _bank.cue_of(key)
	if stream == null or cue == null:
		return
	var voice: int = _pool.request(request.cue_id, cue.priority, cue.playing_seconds())
	if voice == AudioVoicePool.NO_VOICE:
		_dropped += 1
		cue_dropped.emit(request.cue_id, request.tier)
		return
	var player: AudioStreamPlayer = _players[voice]
	player.stop()
	player.stream = stream
	player.volume_db = cue.volume_db
	player.pitch_scale = cue.pitch_scale
	if player.is_inside_tree():
		player.play()
	_played += 1
	_counts[key] = _counts.get(key, 0) + 1
	_most_voices = maxi(_most_voices, _pool.active_count())
	cue_played.emit(request.cue_id, request.tier, voice)
