extends "res://tests/harness/suite.gd"
## The traversal cues of task 03-traversal-audio-cues (docs/TECHNICAL_PLAN.md TD-065;
## docs/FLOW_SYSTEM.md sections 20 to 22; MASTER sections 10 and 13): grind start, the bounded grind
## loop, rail transfer, perfect route transition and the quiet draft start, synthesised at run
## time from resources/audio/feedback_cues.tres. Proven here: the data and the samples (repeatable,
## below full scale, the loop without a seam, the 18 streams of Phase 02 unchanged to the byte);
## each cue only for its confirmed event of the local racer (event fixtures: no rival, no other
## race, no prediction, no repeated id); the loop stops at the exit, the hop, a hit, a fall, the
## finish, the end of the race, a state copy off the rail and the end of its hold; the cap and the
## priority of a hit over every traversal cue; a refused and a repeated transfer grant of a real
## race play nothing; and a scripted race of two racers with a grind, a transfer, a draft and a hop
## gives the state hashes of the same race without audio in every tick. Headless: the audio driver
## is the dummy one, so what a person hears is not tested (docs/KNOWN_ISSUES.md KI-007).

const RaceKit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")

const LOCAL_SLOT: int = 0
const RIVAL_SLOT: int = 1
const RATE: int = 60
const SPEED: float = 12.0
const FRAME_SECONDS: float = 1.0 / 60.0
## The cues of this task, in the order of `AudioCueSet.REQUIRED_CUES`.
const TRAVERSAL_CUES: PackedStringArray = [
	"grind_start", "grind_loop", "rail_transfer", "route_transition", "draft_start",
]
## The 18 streams of task 02-flow-audio-cues, and the digest over their hashes that its evidence
## recorded in two processes (development/autonomy/evidence/02-flow-audio-cues/COMMANDS.md
## sections 3.4 and 4.3; tests/audio/cue_report.gd computes it the same way).
const PHASE_02_STREAMS: int = 18
const PHASE_02_DIGEST: String = "f979c7d97aea9613c662f720098b7b426cee184c8984587658a2b4112513912a"
## A technical connector id of the fixtures that no racer started as a transfer.
const CONNECTOR_ID: float = 721.0
## The rival of the scripted race runs this far ahead of the local racer on the same line.
const RIVAL_GAP_M: float = 5.0

var _audio: AudioManager = null
var _bus: RaceEventBus = null
var _cue_set: AudioCueSet = null
var _played: PackedStringArray = PackedStringArray()
var _dropped: PackedStringArray = PackedStringArray()
var _stopped: PackedStringArray = PackedStringArray()
var _voices: PackedInt32Array = PackedInt32Array()
var _next_id: int = 0


func set_up() -> void:
	_cue_set = AudioCueSet.load_default()
	_audio = AudioManager.new()
	_audio.name = "TraversalAudioUnderTest"
	scene_tree().root.add_child(_audio)
	check_eq(_audio.configure(_cue_set, FlowKit.config()), PackedStringArray(), "the cues can play")
	_audio.cue_played.connect(func(cue_id: StringName, tier: int, voice: int) -> void:
			_played.append(AudioCueBank.key_of(cue_id, tier))
			_voices.append(voice))
	_audio.cue_dropped.connect(func(cue_id: StringName, tier: int) -> void:
			_dropped.append(AudioCueBank.key_of(cue_id, tier)))
	_audio.cue_stopped.connect(func(cue_id: StringName, _voice: int) -> void:
			_stopped.append(String(cue_id)))
	_new_race()


func tear_down() -> void:
	if _audio != null:
		_audio.free()
		_audio = null


## The five cues are data, made at run time as 16-bit mono at the rate of the set, each below full
## scale with the peak of its data, the same bytes from a second generation; the grind loop is
## the one stream that repeats, over its whole segment, and its last sample runs on into its first
## no further than two neighbouring samples inside it; the 18 streams of Phase 02 are unchanged.
func test_the_traversal_cues_are_synthesised_repeatably_below_full_scale() -> void:
	var bank: AudioCueBank = _audio.get_bank()
	for key: String in TRAVERSAL_CUES:
		var cue: AudioCue = bank.cue_of(key)
		if not check_not_null(cue, "the bank has %s" % key):
			continue
		var stream: AudioStreamWAV = bank.stream_of(key)
		var bytes: PackedByteArray = stream.data
		check(stream.format == AudioStreamWAV.FORMAT_16_BITS and not stream.stereo
				and stream.mix_rate == _cue_set.sample_rate, "%s: 16-bit mono at the rate" % key)
		check_eq(AudioCueSynth.sample_count(bytes), roundi(cue.note_seconds * _cue_set.sample_rate)
				* cue.notes_hz.size(), "%s: samples" % key)
		var peak: float = AudioCueSynth.peak_of(bytes)
		check(peak < 1.0 and peak <= AudioCue.PEAK_MAX,
				"%s: peak %s below full scale" % [key, peak])
		check_near(peak, cue.peak, 1.0 / AudioCueSynth.FULL_SCALE, "%s: the peak of the data" % key)
		# Only the new streams are made again here (tests/audio/test_audio_cues.gd makes the set).
		var again: AudioStreamWAV = AudioCueSynth.stream_of(cue, _cue_set.sample_rate)
		check_eq(AudioCueSynth.sha256_of(again.data), AudioCueSynth.sha256_of(bytes),
				"%s: a second generation gives the same bytes" % key)
		check_eq(cue.priority, AudioCue.Priority.SKILL, "%s is a skill cue" % key)
		check_eq(cue.loop, key == "grind_loop", "%s: a loop only for the grind loop" % key)
	var loop: AudioStreamWAV = bank.stream_of("grind_loop")
	var count: int = AudioCueSynth.sample_count(loop.data)
	check(loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_begin == 0
			and loop.loop_end == count, "the grind loop repeats all of its %d samples" % count)
	var largest_step: int = 0
	for index: int in count - 1:
		largest_step = maxi(largest_step, absi(loop.data.decode_s16(index * 2 + 2)
				- loop.data.decode_s16(index * 2)))
	var seam: int = absi(loop.data.decode_s16(0) - loop.data.decode_s16((count - 1) * 2))
	check(seam <= largest_step, "the seam of the loop %d is no step larger than %d inside it"
			% [seam, largest_step])
	check_near(bank.cue_of("grind_loop").playing_seconds(), bank.cue_of("grind_loop").hold_seconds,
			0.0, "a voice holds the loop for its hold")
	# The streams of Phase 02, in their order, hash to the digest of its evidence.
	var digest: HashingContext = HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for index: int in PHASE_02_STREAMS:
		digest.update(AudioCueSynth.sha256_of(bank.stream_of(bank.keys()[index]).data)
				.to_utf8_buffer())
	check_eq(digest.finish().hex_encode(), PHASE_02_DIGEST, "the 18 streams of Phase 02")
	check_eq(bank.keys().size(), PHASE_02_STREAMS + TRAVERSAL_CUES.size(), "streams of the bank")
	# The rules of a loop and of the set.
	var broken: AudioCue = bank.cue_of("grind_loop").duplicate() as AudioCue
	broken.notes_hz = PackedFloat64Array([900.0, 950.0])
	broken.sweep_ratio = 1.1
	broken.hold_seconds = 0.0
	check_eq(broken.problems().size(), 3, "two notes, a glide and no hold are refused in a loop")
	var held: AudioCue = bank.cue_of("draft_start").duplicate() as AudioCue
	held.hold_seconds = 0.5
	held.tremolo_depth = 1.5
	check_eq(held.problems().size(), 2, "a hold without a loop and a depth above 1 are refused")
	var two_loops: AudioCueSet = _cue_set.duplicate(true) as AudioCueSet
	two_loops.cue_of(&"draft_start").loop = true
	two_loops.cue_of(&"draft_start").hold_seconds = 0.5
	check(not two_loops.problems().is_empty(), "the set has one loop only")


## Each traversal cue plays exactly once for its confirmed event of the local racer; the same
## events of a rival, of another race, as a prediction or again with an old id play nothing.
func test_each_traversal_cue_plays_only_for_its_confirmed_event_of_the_local_racer() -> void:
	var rows: Array[Array] = [
		[RaceEvents.GRIND_STARTED, &"jump", 701.0, ["grind_start", "grind_loop"]],
		[RaceEvents.TRANSFER_STARTED, &"right", 711.0, []],
		[RaceEvents.GRIND_ENDED, &"transfer", 701.0, []],
		[RaceEvents.GRIND_STARTED, &"transfer", 702.0, []],
		[RaceEvents.PERFECT_ACTION, &"rail_grind", 701.0, []],
		[RaceEvents.PERFECT_ACTION, &"route_transition", 711.0, ["rail_transfer"]],
		[RaceEvents.PERFECT_ACTION, &"route_transition", CONNECTOR_ID, ["route_transition"]],
		[RaceEvents.DRAFT_STARTED, &"started", 0.0, ["draft_start"]],
		[RaceEvents.DRAFT_ENDED, &"out_of_range", 1.0, []],
		[RaceEvents.GRIND_ENDED, &"completed", 702.0, []],
		[RaceEvents.GRIND_STARTED, &"route", 703.0, ["grind_start", "grind_loop"]],
	]
	for row: Array in rows:
		_played.clear()
		_bus.publish(_event(row[0], row[1], row[2]))
		check_eq(_played, PackedStringArray(row[3]), "%s %s %s" % [row[0], row[1], row[2]])
		if row[1] == &"transfer" or row[0] == RaceEvents.TRANSFER_STARTED:
			check(_audio.is_loop_playing(), "the loop plays on through the transfer")
	check_eq(_stopped, PackedStringArray(["grind_loop"]), "the loop stopped at the exit of rail B")
	check(_audio.is_loop_playing(), "the grind of rail C plays its loop")
	# A rival, another race and a prediction: nothing plays and nothing stops.
	_new_race()
	var others: Array[RaceEvent] = []
	for row: Array in rows:
		others.append(_event(row[0], row[1], row[2], RIVAL_SLOT))
		others.append(_event(row[0], row[1], row[2], LOCAL_SLOT, RaceKit.RACE_ID + 1))
	for event: RaceEvent in others:
		_bus.publish(event)
	var predicted: RaceEvent = _event(RaceEvents.GRIND_STARTED, &"jump", 701.0)
	predicted.validity = RaceEvent.Validity.PREDICTED
	_bus.publish(predicted)
	check_eq(_played, PackedStringArray(), "no cue for a rival, another race or a prediction")
	check(not _audio.is_loop_playing() and not _audio.is_grinding(), "no loop either")
	# The router drops an id that is not above the last one it took (the bus drops it as well).
	var router: AudioCueRouter = AudioCueRouter.new()
	router.configure(FlowKit.config(), _cue_set.combo_tier_count())
	router.begin_race(LOCAL_SLOT, RaceKit.RACE_ID)
	check_null(router.play_for_event(predicted), "the router ignores a prediction")
	for row: Array in [[RaceEvents.GRIND_STARTED, &"jump", 701.0],
			[RaceEvents.PERFECT_ACTION, &"route_transition", CONNECTOR_ID],
			[RaceEvents.DRAFT_STARTED, &"started", 0.0]]:
		var event: RaceEvent = _event(row[0], row[1], row[2])
		check_not_null(router.play_for_event(event), "%s plays" % row[0])
		check_null(router.play_for_event(event), "%s again plays nothing" % row[0])
	var rival_transfer: RaceEvent = _event(RaceEvents.TRANSFER_STARTED, &"right", 711.0,
			RIVAL_SLOT)
	router.play_for_event(rival_transfer)
	check_eq(router.transfer_ids(), PackedInt32Array(), "the transfer of a rival is not noted")


## The loop stops at the exit, the hop, a hit on the rail (both tags), a fall, a hit, the finish and
## the end of the race, once each; not at a transfer nor at an event of a rival. A state copy off
## the rail stops it, one on the rail renews its hold, and without a renewal it stops when its hold
## runs out. A stopped loop plays again from the next grind_started only.
func test_the_grind_loop_stops_at_exit_hop_fall_and_finish() -> void:
	var stops: Array[Array] = [
		[RaceEvents.GRIND_ENDED, &"completed"], [RaceEvents.GRIND_ENDED, &"hop"],
		[RaceEvents.GRIND_ENDED, RaceEvents.TAG_MINOR],
		[RaceEvents.GRIND_ENDED, RaceEvents.TAG_MAJOR],
		[RaceEvents.FELL, &""], [RaceEvents.HIT, RaceEvents.TAG_MAJOR], [RaceEvents.FINISHED, &""],
		[RaceEvents.RACE_ENDED, RaceEvents.TAG_TIME_LIMIT],
	]
	for stop: Array in stops:
		_new_race()
		_bus.publish(_event(RaceEvents.GRIND_STARTED, &"jump", 701.0))
		var voice: int = _audio.get_loop_voice()
		check(voice != AudioVoicePool.NO_VOICE and _audio.get_player(voice).stream
				== _audio.get_bank().stream_of("grind_loop"), "the loop plays before %s" % stop[0])
		_bus.publish(_event(RaceEvents.GRIND_ENDED, &"transfer", 701.0))
		_bus.publish(_event(RaceEvents.GRIND_ENDED, &"hop", 701.0, RIVAL_SLOT))
		check(_audio.is_loop_playing(), "a transfer and a rival keep it, before %s" % stop[0])
		var event: RaceEvent = _event(stop[0], stop[1], 1.0)
		if stop[0] == RaceEvents.RACE_ENDED:
			event.actor_slot = -1
		_bus.publish(event)
		# The hit may take the voice that the loop left; it plays the hit then.
		var freed: bool = (not _audio.is_voice_active(voice)
				or _audio.get_voice_cue(voice) != AudioCueSet.GRIND_LOOP_CUE)
		check(not _audio.is_loop_playing() and freed,
				"%s %s stops the loop and frees its voice" % stop)
		check_eq(_stopped, PackedStringArray(["grind_loop"]), "one stop at %s" % stop[0])
		check_eq(_played.count("hit"), 1 if stop[0] == RaceEvents.HIT else 0, "the hit still plays")
	# State copies: on the rail they renew the hold for seconds; off it they stop the loop.
	_new_race()
	# A plain state copy of the race with the local racer: only its mode matters here.
	var state: RaceState = RaceState.new()
	state.race_id = RaceKit.RACE_ID
	var racer: RacerState = RacerState.new()
	racer.slot = LOCAL_SLOT
	state.racers.append(racer)
	var motion: MotionState = racer.motion
	_bus.publish(_event(RaceEvents.GRIND_STARTED, &"route", 703.0))
	var hold: float = _cue_set.cue_of(&"grind_loop").hold_seconds
	motion.mode = MotionState.Mode.GRINDING
	for frame: int in ceili(3.0 * hold / FRAME_SECONDS):
		_audio.show_state(state)
		_audio.advance(FRAME_SECONDS)
	check(_audio.is_loop_playing(),
			"state copies on the rail hold the loop for %s s" % (3.0 * hold))
	motion.mode = MotionState.Mode.AIRBORNE
	_audio.show_state(state)
	check(not _audio.is_loop_playing() and not _audio.is_grinding(), "a copy off the rail stops it")
	motion.mode = MotionState.Mode.GRINDING
	_audio.show_state(state)
	check(not _audio.is_loop_playing(), "a copy on a rail never starts a loop")
	# Without a renewal the loop stops when its hold runs out.
	_stopped.clear()
	_bus.publish(_event(RaceEvents.GRIND_STARTED, &"jump", 701.0))
	_audio.advance(hold - 0.01)
	check(_audio.is_loop_playing(), "the loop plays within its hold")
	_audio.advance(0.02)
	check(not _audio.is_loop_playing(), "the loop stops when its hold ran out")
	check_eq(_stopped, PackedStringArray(["grind_loop"]), "one stop at the end of the hold")
	check_eq(_audio.get_loop_stop_count(), 2, "the stops of this race")


## Under 100 traversal events in one tick the voices never exceed the cap; a hit plays in a pool
## full of traversal cues, at its own volume, and nothing is ducked; in a pool full of hits every
## traversal cue and the loop are dropped and take no voice of a hit.
func test_the_cap_holds_and_a_hit_is_never_dropped_for_a_traversal_cue() -> void:
	var cap: int = _audio.get_voice_cap()
	var rows: Array[Array] = [
		[RaceEvents.GRIND_STARTED, &"jump", 701.0], [RaceEvents.GRIND_ENDED, &"hop", 701.0],
		[RaceEvents.PERFECT_ACTION, &"route_transition", CONNECTOR_ID],
		[RaceEvents.DRAFT_STARTED, &"started", 0.0],
	]
	var over: int = 0
	for index: int in 100:
		var row: Array = rows[index % rows.size()]
		_bus.publish(_event(row[0], row[1], row[2]))
		over += 1 if _audio.get_active_voices() > cap else 0
	check_eq(over, 0, "events after which more voices than the cap played")
	check_eq(_audio.get_active_voices(), cap, "the pool is full of traversal cues")
	check_eq(_dropped, PackedStringArray(), "a traversal cue takes the oldest skill voice")
	_bus.publish(_event(RaceEvents.GRIND_STARTED, &"jump", 701.0))
	check(_audio.is_loop_playing(), "the loop plays in the full pool")
	_played.clear()
	_voices.clear()
	_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0))
	if check_eq(_played, PackedStringArray(["hit"]), "the hit plays in a pool of traversal cues"):
		var player: AudioStreamPlayer = _audio.get_player(_voices[0])
		check(player.stream == _audio.get_bank().stream_of("hit"), "its voice plays the hit")
	check_eq(_dropped, PackedStringArray(), "the hit was not dropped")
	for voice: int in cap:
		var cue: AudioCue = _cue_set.cue_of(_audio.get_voice_cue(voice))
		check_eq(_audio.get_player(voice).volume_db, cue.volume_db,
				"voice %d is not ducked" % voice)
	# Every voice a hit: each traversal cue finds no voice.
	for index: int in cap:
		_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MINOR, 1.0))
	_played.clear()
	_dropped.clear()
	for row: Array in [[RaceEvents.GRIND_STARTED, &"jump", 701.0],
			[RaceEvents.PERFECT_ACTION, &"route_transition", CONNECTOR_ID],
			[RaceEvents.DRAFT_STARTED, &"started", 0.0]]:
		_bus.publish(_event(row[0], row[1], row[2]))
	check_eq(_played, PackedStringArray(), "no traversal cue began in a pool of hits")
	check_eq(_dropped, PackedStringArray(["grind_start", "grind_loop", "route_transition",
			"draft_start"]), "each was dropped")
	for voice: int in cap:
		check_eq(_audio.get_voice_cue(voice), &"hit", "voice %d still plays a hit" % voice)
	check(not _audio.is_loop_playing(), "no loop plays")
	check(_audio.get_active_voices() <= cap and _audio.get_most_voices() <= cap, "within the cap")


## A real race of the rail fixture (tests/race/rail_kit.gd) at 60 ticks per second: a hop during a
## transfer is refused (`not_cleared`) and plays no transfer cue; a completed transfer plays one,
## its events published again play nothing; the same transfer again is refused (`duplicate`) and
## plays nothing.
func test_a_refused_or_repeated_transfer_grant_plays_no_transfer_cue() -> void:
	var simulation: RaceSimulation = Rails.make_race(RATE, SPEED)
	if not check_not_null(simulation, "the race is set up"):
		return
	var bus: RaceEventBus = RaceEventBus.new()
	_audio.begin_race(bus, LOCAL_SLOT, RaceKit.RACE_ID)
	_played.clear()
	Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, SPEED)
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
	events.append_array(Rails.step(simulation, InputFrame.JUMP_CONTEXT))
	events.append_array(Rails.step_until(simulation, RaceEvents.PERFECT_ACTION, 120))
	bus.publish_all(events)
	check_eq(Rails.reasons(simulation, SkillActionValidator.OUTCOME_ROUTE_TRANSITION,
			Rails.TRANSFER), "not_cleared", "the hop during the transfer is refused")
	check_eq(Rails.tagged(events, RaceEvents.PERFECT_ACTION, Rails.RAIL_A, &"rail_grind").size(), 1,
			"the rail is paid at the landing")
	# The grant of the rail steps the combo, whose cue is of Phase 02: only traversal cues count.
	check_eq(_traversal(_played), PackedStringArray(),
			"no cue for the refused transfer nor for the rail grind")
	# A completed transfer: one cue; the same events again: nothing.
	_played.clear()
	events = _transfer(simulation)
	bus.publish_all(events)
	check_eq(Rails.tagged(events, RaceEvents.PERFECT_ACTION, Rails.TRANSFER,
			&"route_transition").size(), 1, "the transfer is paid")
	# The racer was written on to rail A: the grind_started of rail B starts the loop, no one-shot.
	var heard: PackedStringArray = _traversal(_played)
	check_eq(heard.count("rail_transfer"), 1, "one transfer cue in %s" % [heard])
	check_eq(heard.count("grind_start"), 0, "no grind start at the transfer in %s" % [heard])
	_played.clear()
	bus.publish_all(events)
	check_eq(_played, PackedStringArray(), "repeated events play nothing")
	# The same transfer a third time: the ledger refuses it and nothing plays.
	events = _transfer(simulation)
	bus.publish_all(events)
	check_eq(Rails.reasons(simulation, SkillActionValidator.OUTCOME_ROUTE_TRANSITION,
			Rails.TRANSFER), "not_cleared,granted,duplicate", "the records of the transfer")
	check_eq(_traversal(_played), PackedStringArray(), "no cue for the duplicate")
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors")


## The keys of `played` that are traversal cues, in their order.
func _traversal(played: PackedStringArray) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for key: String in played:
		if TRAVERSAL_CUES.has(key):
			found.append(key)
	return found


## A scripted race of two racers on the rail fixture at 60 ticks per second: the local racer runs
## 5 m behind its rival on the same line; both jump on to rail A, transfer to rail B at its window
## and the local racer drafts its rival; the local racer hops off rail B at `Rails.HOP_S` (as in
## `Rails.play_window`) while the rival rides on. Two copies of the race run in step with the same
## inputs (the pilot below presses them from the state of the heard copy): one without audio, one
## with an AudioManager on the bus of its events and the state copy of every tick. The state
## hashes of the two are the same after every tick up to the landing of the hop of the local
## racer. The cues of the local racer are exactly those of its events, nothing of the rival plays,
## and the loop plays in exactly the ticks in which the local racer grinds.
func test_a_scripted_race_with_a_grind_a_transfer_and_a_draft_gives_the_same_hashes() -> void:
	var quiet: RaceSimulation = _pair_race()
	var heard: RaceSimulation = _pair_race()
	if not check(quiet != null and heard != null, "the two races of two are set up"):
		return
	var bus: RaceEventBus = RaceEventBus.new()
	_audio.begin_race(bus, LOCAL_SLOT, RaceKit.RACE_ID)
	_played.clear()
	_dropped.clear()
	var events: Array[RaceEvent] = []
	var jump_s: float = Rails.A_ENTRY - float(Rails.jump_snap_ticks(quiet.get_params(),
			Rails.RAIL_HEIGHT)) * SPEED * quiet.get_params().tick_seconds
	var jumped: PackedInt32Array = PackedInt32Array([0, 0])
	var transferred: PackedInt32Array = PackedInt32Array([0, 0])
	var state: RaceState = RaceState.new()
	heard.copy_state_to(state)
	var inputs: Array[InputFrame] = [null, null]
	var ticks: int = 0
	var hashes_differ: int = 0
	var loop_ticks_wrong: int = 0
	var grind_ticks: int = 0
	var hopped: bool = false
	while (not (hopped and _local_mode(state) == MotionState.Mode.GROUNDED)
			and heard.get_phase() != RaceState.Phase.ENDED and ticks < Rails.LINE_LIMIT_TICKS):
		for slot: int in 2:
			var motion: MotionState = state.racer_of_slot(slot).motion
			var bits: int = 0
			if jumped[slot] == 0 and motion.s >= jump_s - Rails.EPSILON:
				bits = InputFrame.JUMP_CONTEXT
				jumped[slot] = 1
			elif (transferred[slot] == 0 and motion.mode == MotionState.Mode.GRINDING
					and motion.s >= Rails.TRANSFER_S):
				bits = InputFrame.LANE_RIGHT
				transferred[slot] = 1
			elif (slot == LOCAL_SLOT and transferred[slot] == 1 and not hopped
					and motion.mode == MotionState.Mode.GRINDING and motion.s >= Rails.HOP_S
					and not motion.is_changing_lane()):
				bits = InputFrame.JUMP_CONTEXT
				hopped = true
			inputs[slot] = InputFrame.create(quiet.get_tick(), bits)
		events.append_array(quiet.step(inputs))
		bus.publish_all(heard.step(inputs))
		heard.copy_state_to(state)
		_audio.show_state(state)
		_audio.advance(FRAME_SECONDS)
		ticks += 1
		hashes_differ += 1 if heard.state_hash() != quiet.state_hash() else 0
		var grinding: bool = (state.racer_of_slot(LOCAL_SLOT).motion.mode
				== MotionState.Mode.GRINDING)
		grind_ticks += 1 if grinding else 0
		loop_ticks_wrong += 1 if _audio.is_loop_playing() != grinding else 0
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors")
	check(hopped and _local_mode(state) == MotionState.Mode.GROUNDED,
			"the local racer hopped off rail B and landed in %d ticks" % ticks)
	check_eq(hashes_differ, 0, "ticks of %d whose state hash with audio differs" % ticks)
	check_eq(heard.get_tick(), quiet.get_tick(), "the two races stand at the same tick")
	# The race holds what the test is about, for the local racer and for its rival.
	var expected: Dictionary[String, int] = {
		"grind_start": 0, "rail_transfer": 0, "route_transition": 0, "draft_start": 0,
	}
	var rival_facts: int = 0
	var transfers: int = 0
	var hops: int = 0
	for event: RaceEvent in events:
		var tag: StringName = event.context_tags[0] if not event.context_tags.is_empty() else &""
		var traversal: bool = true
		var key: String = ""
		match event.type:
			RaceEvents.GRIND_STARTED:
				key = "" if tag == &"transfer" else "grind_start"
			RaceEvents.PERFECT_ACTION:
				if tag == &"route_transition":
					var of_transfer: bool = int(event.magnitude) == Rails.TRANSFER
					key = "rail_transfer" if of_transfer else "route_transition"
			RaceEvents.DRAFT_STARTED:
				key = "draft_start"
			RaceEvents.TRANSFER_STARTED, RaceEvents.GRIND_ENDED:
				pass
			_:
				traversal = false
		if not traversal:
			continue
		if event.actor_slot != LOCAL_SLOT:
			rival_facts += 1
			continue
		transfers += 1 if event.type == RaceEvents.TRANSFER_STARTED else 0
		hops += 1 if event.type == RaceEvents.GRIND_ENDED and tag == &"hop" else 0
		if key != "":
			expected[key] += 1
	check(expected["grind_start"] >= 1 and expected["rail_transfer"] >= 1
			and expected["draft_start"] >= 1 and transfers >= 1 and hops == 1,
			"the local racer grinds, transfers, drafts and hops: %s, %d transfer, %d hop"
			% [expected, transfers, hops])
	check(rival_facts >= 3, "the rival grinds and transfers too: %d traversal events" % rival_facts)
	for key: String in expected:
		check_eq(_audio.get_count_of(key), expected[key], "the %s cues of the local racer" % key)
	check_eq(_audio.get_count_of("grind_loop"), expected["grind_start"], "a loop per grind")
	check(grind_ticks > 0 and loop_ticks_wrong == 0, ("the loop plays exactly while the racer"
			+ " grinds: %d ticks on a rail, %d ticks differ") % [grind_ticks, loop_ticks_wrong])
	check(not _audio.is_loop_playing(), "no loop after the landing")
	check_eq(_dropped, PackedStringArray(), "no cue was dropped")
	check(_audio.get_most_voices() <= _audio.get_voice_cap(), "within the cap")


## The mode of the local racer in a state copy.
func _local_mode(state: RaceState) -> MotionState.Mode:
	return state.racer_of_slot(LOCAL_SLOT).motion.mode


## A new race on a new bus for the AudioManager; the signal logs are emptied.
func _new_race() -> void:
	_bus = RaceEventBus.new()
	_audio.begin_race(_bus, LOCAL_SLOT, RaceKit.RACE_ID)
	_played.clear()
	_dropped.clear()
	_stopped.clear()
	_voices.clear()


## A confirmed event in the race of the kit, of the local racer by default, with the next id.
func _event(type: StringName, tag: StringName = &"", magnitude: float = 0.0,
		slot: int = LOCAL_SLOT, race_id: int = RaceKit.RACE_ID) -> RaceEvent:
	_next_id += 1
	var event: RaceEvent = RaceEvent.new()
	event.event_id = _next_id
	event.match_id = RaceKit.MATCH_ID
	event.race_id = race_id
	event.tick = 100 + _next_id
	event.type = type
	event.actor_slot = slot
	event.magnitude = magnitude
	if tag != &"":
		event.context_tags.append(tag)
	return event


## Writes the racer on to rail A where the window of the transfer opens, presses towards rail B
## and steps to the tick in which the transfer completes (as tests/race/test_rail_rewards.gd).
func _transfer(simulation: RaceSimulation) -> Array[RaceEvent]:
	Rails.put_on_rail(simulation, Rails.RAIL_A, Rails.TRANSFER_S, SPEED)
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
	var ticks: int = simulation.get_params().lane_change_ticks - 1
	events.append_array(RaceKit.step_idle(simulation, ticks))
	return events


## The race of the local racer and its rival on the rail fixture after its first racing tick, both
## on the ground in the lane of rail A at the base speed: the rival where a jump in the next tick
## comes down on the entry volume of the rail, the local racer `RIVAL_GAP_M` behind it. Null if
## the set-up or the placement is refused.
func _pair_race() -> RaceSimulation:
	var race_setup: RaceSetup = RaceKit.make_setup(RATE, PackedInt32Array([LOCAL_SLOT, RIVAL_SLOT]),
			SPEED)
	race_setup.course = Rails.build()
	var simulation: RaceSimulation = RaceKit.make_race(race_setup)
	if simulation == null:
		return null
	RaceKit.skip_countdown(simulation)
	RaceKit.step_idle(simulation, 1)
	var params: MovementParams = simulation.get_params()
	var rival_s: float = Rails.A_ENTRY - float(Rails.jump_snap_ticks(params, Rails.RAIL_HEIGHT)) \
			* SPEED * params.tick_seconds
	var state: RaceState = RaceKit.read_state(simulation)
	for slot: int in 2:
		var racer: RacerState = state.racer_of_slot(slot)
		racer.motion.reset_to_lane(Rails.A_LANE, Rails.lane_center(0, Rails.A_LANE))
		racer.motion.route_id = 0
		racer.motion.s = rival_s - (RIVAL_GAP_M if slot == LOCAL_SLOT else 0.0)
		racer.motion.forward_speed = SPEED
		racer.grind.clear()
		racer.launch.clear()
	return simulation if RaceKit.write_state(simulation, state) == OK else null
