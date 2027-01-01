extends "res://tests/harness/suite.gd"
## The feedback cues of task 02-flow-audio-cues (docs/TECHNICAL_PLAN.md TD-056; MASTER sections 10
## and 13): the data of resources/audio/feedback_cues.tres, the samples that `AudioCueSynth` makes
## from it (original, repeatable, below full scale), the binding of each confirmed event of the
## local racer to its cue (`AudioCueRouter` through an `AudioManager` on a `RaceEventBus`), no cue
## for a refused or a repeated grant, the rising pitch of the combo tiers, the three Powerstep
## tiers, the capped pool with the priority of a hit, and a scripted race with audio that gives the
## pinned hashes of the same race without it. Headless: the audio driver is the dummy one, so what
## a person hears is not tested here (docs/KNOWN_ISSUES.md KI-007).

const RaceKit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const SkilledSuite := preload("res://tests/flow/test_skilled_vs_safe.gd")

const LOCAL_SLOT: int = 0
const FRAME_SECONDS: float = 1.0 / 60.0
const SKILLED_SCRIPT: String = "skill_skilled"
const SKILLED_RATE: int = 60

var _audio: AudioManager = null
var _bus: RaceEventBus = null
var _cue_set: AudioCueSet = null
var _played: PackedStringArray = PackedStringArray()
var _dropped: PackedStringArray = PackedStringArray()
var _voices: PackedInt32Array = PackedInt32Array()
var _next_id: int = 0


func set_up() -> void:
	_cue_set = AudioCueSet.load_default()
	_audio = AudioManager.new()
	_audio.name = "AudioUnderTest"
	scene_tree().root.add_child(_audio)
	var problems: PackedStringArray = _audio.configure(_cue_set, FlowKit.config())
	check_eq(problems, PackedStringArray(), "the cues can play")
	_bus = RaceEventBus.new()
	_audio.begin_race(_bus, LOCAL_SLOT, RaceKit.RACE_ID)
	_audio.cue_played.connect(func(cue_id: StringName, tier: int, voice: int) -> void:
			_played.append(AudioCueBank.key_of(cue_id, tier))
			_voices.append(voice))
	_audio.cue_dropped.connect(func(cue_id: StringName, tier: int) -> void:
			_dropped.append(AudioCueBank.key_of(cue_id, tier)))


func tear_down() -> void:
	if _audio != null:
		_audio.free()
		_audio = null


## Every listed cue is in the data, made by project code at the rate of the set as 16-bit mono
## without a loop, with the length of its notes and a peak below full scale; two generations of a
## cue give the same bytes (CUES.md of the evidence holds the hashes of every stream).
func test_the_cues_are_data_made_by_project_code_repeatably_below_full_scale() -> void:
	check_eq(_cue_set.problems(), PackedStringArray(), "problems of the cue set")
	check_eq(_audio.get_voice_cap(), _cue_set.voice_cap, "players of the manager")
	check_eq(AudioServer.get_bus_index(_cue_set.bus), 0, "the cues play on the default bus")
	var bank: AudioCueBank = _audio.get_bank()
	check_eq(bank.keys().size(), AudioCueSet.REQUIRED_CUES.size() - 1
			+ _cue_set.combo_tier_count(), "one stream per cue and per combo tier")
	for key: String in bank.keys():
		var cue: AudioCue = bank.cue_of(key)
		var stream: AudioStreamWAV = bank.stream_of(key)
		var bytes: PackedByteArray = stream.data
		# Since task 03-traversal-audio-cues the grind loop repeats its one segment; every other
		# stream plays once.
		var loop_mode: AudioStreamWAV.LoopMode = (AudioStreamWAV.LOOP_FORWARD if cue.loop
				else AudioStreamWAV.LOOP_DISABLED)
		check(stream.format == AudioStreamWAV.FORMAT_16_BITS and not stream.stereo
				and stream.loop_mode == loop_mode, "%s: 16-bit mono, looped only if a loop" % key)
		check_eq(stream.mix_rate, _cue_set.sample_rate, "%s: sample rate" % key)
		check_eq(AudioCueSynth.sample_count(bytes), roundi(cue.note_seconds
				* _cue_set.sample_rate) * cue.notes_hz.size(), "%s: samples" % key)
		var peak: float = AudioCueSynth.peak_of(bytes)
		check(peak < 1.0 and peak <= AudioCue.PEAK_MAX, "%s: peak %s below full scale"
				% [key, peak])
		check_near(peak, cue.peak, 1.0 / AudioCueSynth.FULL_SCALE, "%s: peak of the data" % key)
	for key: String in ["hit", "gold_step", "combo_tier_5"]:
		var cue: AudioCue = bank.cue_of(key)
		var tier: int = bank.tier_of(key)
		var ratio: float = _cue_set.combo_tier_ratios[tier - 1] if tier > 0 else 1.0
		var again: PackedByteArray = AudioCueSynth.samples_of(cue, _cue_set.sample_rate, ratio)
		check_eq(AudioCueSynth.sha256_of(again), AudioCueSynth.sha256_of(bank.stream_of(key).data),
				"%s: a second generation gives the same samples" % key)
	check(AudioCueBank.for_set(_cue_set) == bank, "the screens of a process share one bank")
	# A value of the data changes the samples, and the seed of the noise is what makes it.
	var reseeded: AudioCue = (bank.cue_of("hit").duplicate() as AudioCue)
	reseeded.noise_seed += 1
	check_ne(AudioCueSynth.sha256_of(AudioCueSynth.samples_of(reseeded, _cue_set.sample_rate)),
			AudioCueSynth.sha256_of(bank.stream_of("hit").data), "another seed, other noise")
	var broken: AudioCueSet = _cue_set.duplicate() as AudioCueSet
	broken.voice_cap = 0
	broken.combo_tier_ratios = PackedFloat64Array([1.0, 1.0])
	check_eq(broken.problems().size(), 2, "a cap of 0 and a flat combo pitch are refused")
	var manager: AudioManager = AudioManager.new()
	check(not manager.configure(broken, FlowKit.config()).is_empty(), "the manager refuses it")
	manager.free()


## Every confirmed event of the local racer that the task lists plays its cue exactly once; events
## of another racer, another race, a prediction and every other type play nothing.
func test_every_listed_event_plays_its_cue_exactly_once() -> void:
	var listed: Array[Array] = [
		[RaceEvents.PERFECT_ACTION, &"perfect_dodge", 7.0, "perfect_dodge"],
		[RaceEvents.PERFECT_ACTION, &"perfect_slide", 8.0, "perfect_slide"],
		[RaceEvents.PERFECT_ACTION, &"trick", 9.0, "trick"],
		[RaceEvents.PERFECT_ACTION, &"perfect_landing", 10.0, "clean_landing"],
		[RaceEvents.POWERSTEP_QUALIFIED, &"powerstep", 1.0, "powerstep"],
		[RaceEvents.POWERSTEP_QUALIFIED, &"hyperstep", 2.0, "hyperstep"],
		[RaceEvents.POWERSTEP_QUALIFIED, &"gold_step", 3.0, "gold_step"],
		[RaceEvents.POWERSTEP_CASHOUT, &"mini_turbo", 3.0, "cashout"],
		[RaceEvents.COMBO_CHANGED, &"step", 1.0, "combo_tier_1"],
		[RaceEvents.BOOST_STARTED, &"boost", 40.0, "boost"],
		[RaceEvents.OVERDRIVE_STARTED, &"overdrive", 100.0, "overdrive"],
		[RaceEvents.HIT, RaceEvents.TAG_MINOR, 2.0, "hit"],
		[RaceEvents.HIT, RaceEvents.TAG_MAJOR, 3.0, "hit"],
	]
	var hits: int = 0
	for row: Array in listed:
		_played.clear()
		_bus.publish(_event(row[0], row[1], row[2]))
		check_eq(_played, PackedStringArray([row[3]]), "%s %s plays %s once" % [row[0], row[1],
				row[3]])
		hits += 1 if row[3] == "hit" else 0
	check_eq(_audio.get_count_of("hit"), hits, "both hits")
	check_eq(_audio.get_played_count(), listed.size(), "cues of the listed events")
	# Nothing else plays: other types, another racer, another race, a prediction.
	_played.clear()
	var others: Array[RaceEvent] = [
		_event(RaceEvents.FLOW_GRANTED, &"paid", 5.0),
		_event(RaceEvents.CHECKPOINT_PASSED, &"", 1.0),
		_event(RaceEvents.SKID_STARTED, &"pressed", 2.0), _event(RaceEvents.CHAIN_EXPIRED, &"gap"),
		_event(RaceEvents.BOOST_ENDED, &"expired"), _event(RaceEvents.SKILL_MISSED, &"trick"),
		_event(RaceEvents.COMBO_CHANGED, RaceEvents.TAG_MINOR, 0.0),
		_event(RaceEvents.PERFECT_ACTION, &"unknown_kind", 1.0),
		_event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0, LOCAL_SLOT + 1),
		_event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0, LOCAL_SLOT, RaceKit.RACE_ID + 1),
	]
	var predicted: RaceEvent = _event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0)
	predicted.validity = RaceEvent.Validity.PREDICTED
	others.append(predicted)
	for event: RaceEvent in others:
		_bus.publish(event)
	var router: AudioCueRouter = AudioCueRouter.new()
	router.configure(FlowKit.config(), _cue_set.combo_tier_count())
	router.begin_race(LOCAL_SLOT, RaceKit.RACE_ID)
	check_null(router.play_for_event(predicted), "the router ignores a prediction")
	check_eq(_played, PackedStringArray(), "no cue for the other events")
	# READY and OVERDRIVE READY come from the state copies of the frames.
	var simulation: RaceSimulation = FlowKit.open_race(60, PackedInt32Array([LOCAL_SLOT]))
	var state: RaceState = RaceKit.read_state(simulation)
	var flow: FlowConfig = FlowKit.config()
	var meters: PackedInt32Array = PackedInt32Array([0, flow.boost_threshold_flow - 1,
			flow.boost_threshold_flow, flow.boost_threshold_flow + 5, flow.overdrive_threshold_flow,
			flow.overdrive_threshold_flow, flow.boost_threshold_flow, 0])
	var expected: PackedStringArray = PackedStringArray(["", "", "ready", "", "overdrive_ready",
			"", "", ""])
	for index: int in meters.size():
		_played.clear()
		state.racer_of_slot(LOCAL_SLOT).flow.meter = meters[index]
		_audio.show_state(state)
		check_eq(_played, PackedStringArray([expected[index]]) if expected[index] != ""
				else PackedStringArray(), "a frame at %d FLOW" % meters[index])
	state.race_id = RaceKit.RACE_ID + 1
	state.racer_of_slot(LOCAL_SLOT).flow.meter = flow.overdrive_threshold_flow
	_played.clear()
	_audio.show_state(state)
	check_eq(_played, PackedStringArray(), "no chime from the state of another race")


## A refused grant publishes no event and plays nothing; a repeated event id plays nothing, at
## the bus and at the router. The grants are real ones of a race (test entry point).
func test_a_refused_or_repeated_grant_plays_nothing() -> void:
	var simulation: RaceSimulation = FlowKit.open_race(60, PackedInt32Array([LOCAL_SLOT]))
	var bus: RaceEventBus = RaceEventBus.new()
	_audio.begin_race(bus, LOCAL_SLOT, RaceKit.RACE_ID)
	_played.clear()
	simulation.submit_skill_event(LOCAL_SLOT, FlowKit.hazard(LOCAL_SLOT, 1, 10))
	var events: Array[RaceEvent] = RaceKit.step_idle(simulation, 1)
	check(FlowKit.types(events).has(String(RaceEvents.FLOW_GRANTED)), "the first grant is paid")
	bus.publish_all(events)
	check_eq(_played, PackedStringArray(["combo_tier_1"]), "the first grant begins the combo")
	_played.clear()
	simulation.submit_skill_event(LOCAL_SLOT, FlowKit.hazard(LOCAL_SLOT, 1, 10))
	var refused: Array[RaceEvent] = RaceKit.step_idle(simulation, 1)
	check_eq(FlowKit.records(simulation, &"refused").size(), 1, "the same key again is refused")
	check(not FlowKit.types(refused).has(String(RaceEvents.FLOW_GRANTED)), "no grant event")
	bus.publish_all(refused)
	bus.publish_all(events)
	check_eq(_played, PackedStringArray(), "no cue for the refused grant or the repeated events")
	# The router alone drops an id that is not above the last one it took.
	var router: AudioCueRouter = AudioCueRouter.new()
	router.configure(FlowKit.config(), _cue_set.combo_tier_count())
	router.begin_race(LOCAL_SLOT, RaceKit.RACE_ID)
	var dodge: RaceEvent = _event(RaceEvents.PERFECT_ACTION, &"perfect_dodge", 1.0)
	check_not_null(router.play_for_event(dodge), "a dodge plays")
	check_null(router.play_for_event(dodge), "the same event again plays nothing")
	var older: RaceEvent = _event(RaceEvents.PERFECT_ACTION, &"perfect_dodge", 1.0)
	older.event_id = dodge.event_id - 1
	check_null(router.play_for_event(older), "an older event plays nothing")


## MASTER section 10: "rising pitch for combo tiers". The ratios of the data rise strictly, the
## streams of tiers 1 to 5 cross zero strictly more often, and a combo that climbs plays each tier
## once and in order; a crash or the end of the grace lets the next combo begin at tier 1.
func test_the_combo_cue_pitch_rises_strictly_from_tier_1_to_tier_5() -> void:
	check_eq(_cue_set.combo_tier_count(), 5, "five combo tiers have a pitch")
	var bank: AudioCueBank = _audio.get_bank()
	var crossings: PackedInt32Array = PackedInt32Array()
	for tier: int in range(1, 6):
		if tier > 1:
			check(_cue_set.combo_tier_ratios[tier - 1] > _cue_set.combo_tier_ratios[tier - 2],
					"the ratio of tier %d is above tier %d" % [tier, tier - 1])
		crossings.append(_zero_crossings(bank.stream_of("combo_tier_%d" % tier).data))
		if tier > 1:
			check(crossings[tier - 1] > crossings[tier - 2],
					"tier %d crosses zero %d times, tier %d %d times" % [tier,
					crossings[tier - 1], tier - 1, crossings[tier - 2]])
	var flow: FlowConfig = FlowKit.config()
	_played.clear()
	for combo: int in range(1, 16):
		_bus.publish(_event(RaceEvents.COMBO_CHANGED, &"step", float(combo)))
	check_eq(_played, PackedStringArray(["combo_tier_1", "combo_tier_2", "combo_tier_3",
			"combo_tier_4", "combo_tier_5"]), "a climbing combo plays tiers 1 to 5 once each")
	var tiers_seen: PackedInt32Array = PackedInt32Array()
	for combo: int in range(1, 16):
		tiers_seen.append(FlowViewModel.tier_of(combo, flow.combo_tier_starts,
				flow.combo_multiplier_cap))
	check(tiers_seen.has(5), "the combo of the test reaches tier 5")
	_played.clear()
	_bus.publish(_event(RaceEvents.COMBO_CHANGED, RaceEvents.TAG_MAJOR, 0.0))
	_bus.publish(_event(RaceEvents.COMBO_CHANGED, &"step", 1.0))
	_bus.publish(_event(RaceEvents.COMBO_CHANGED, &"step", 2.0))
	_bus.publish(_event(RaceEvents.COMBO_EXPIRED, &"expired", 2.0))
	_bus.publish(_event(RaceEvents.COMBO_CHANGED, &"step", 1.0))
	check_eq(_played, PackedStringArray(["combo_tier_1", "combo_tier_1"]),
			"after a crash and after the grace the combo begins at tier 1 again")


## The cues of Powerstep, Hyperstep and Gold Step differ from each other and from every other cue.
func test_the_cues_of_the_three_powerstep_tiers_differ() -> void:
	var bank: AudioCueBank = _audio.get_bank()
	var hashes: Dictionary[String, String] = {}
	for key: String in bank.keys():
		hashes[key] = AudioCueSynth.sha256_of(bank.stream_of(key).data)
	var distinct: Dictionary[String, bool] = {}
	for key: String in hashes:
		distinct[hashes[key]] = true
	check_eq(distinct.size(), hashes.size(), "every stream has samples of its own")
	for pair: Array in [["powerstep", "hyperstep"], ["hyperstep", "gold_step"],
			["powerstep", "gold_step"]]:
		check_ne(hashes[pair[0]], hashes[pair[1]], "%s and %s differ" % pair)
	var powerstep: AudioCue = bank.cue_of("powerstep")
	var hyperstep: AudioCue = bank.cue_of("hyperstep")
	var gold_step: AudioCue = bank.cue_of("gold_step")
	check(powerstep.notes_hz.size() < hyperstep.notes_hz.size()
			and hyperstep.notes_hz.size() < gold_step.notes_hz.size(),
			"more notes for a higher tier")


## Under 100 events in one tick the playing voices never exceed the cap; a hit still plays when
## every voice plays a skill cue, at its own volume (nothing is ducked); a skill cue is dropped
## rather than take the voice of a hit; voices are free again when their cue has played out.
func test_the_pool_holds_its_cap_and_a_hit_plays_when_it_is_full_of_skill_cues() -> void:
	var cap: int = _audio.get_voice_cap()
	check(cap >= 2, "a cap of %d voices" % cap)
	var over: int = 0
	var players: int = 0
	for child: Node in _audio.get_children():
		players += 1 if child is AudioStreamPlayer else 0
	check_eq(players, cap, "the manager holds exactly the cap of players")
	_played.clear()
	for index: int in 100:
		var tag: StringName = [&"perfect_dodge", &"perfect_slide", &"trick"][index % 3]
		_bus.publish(_event(RaceEvents.PERFECT_ACTION, tag, float(index)))
		if _audio.get_active_voices() > cap:
			over += 1
	check_eq(over, 0, "events after which more voices than the cap played")
	check_eq(_audio.get_active_voices(), cap, "the pool is full of skill cues")
	check_eq(_audio.get_most_voices(), cap, "the most voices at once")
	check_eq(_played.size(), 100, "a new skill cue takes the oldest skill voice")
	for voice: int in cap:
		check(AudioCue.Priority.SKILL == _cue_set.cue_of(_audio.get_voice_cue(voice)).priority,
				"voice %d plays a skill cue" % voice)
	_played.clear()
	_voices.clear()
	_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MAJOR, 1.0))
	if check_eq(_played, PackedStringArray(["hit"]), "the hit plays in a full pool"):
		var player: AudioStreamPlayer = _audio.get_player(_voices[0])
		check(player.stream == _audio.get_bank().stream_of("hit"), "its voice plays the hit")
		check_eq(player.volume_db, _cue_set.cue_of(&"hit").volume_db, "at the volume of the hit")
	for voice: int in cap:
		var cue: AudioCue = _cue_set.cue_of(_audio.get_voice_cue(voice))
		check_eq(_audio.get_player(voice).volume_db, cue.volume_db,
				"voice %d is not ducked" % voice)
		check_eq(_audio.get_player(voice).bus, _cue_set.bus, "voice %d plays on the bus" % voice)
	check(_audio.get_active_voices() <= cap, "still within the cap")
	# Every voice a hit: a skill cue finds no voice, a hit takes the oldest hit.
	for index: int in cap - 1:
		_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MINOR, 1.0))
	_dropped.clear()
	_played.clear()
	_bus.publish(_event(RaceEvents.BOOST_STARTED, &"boost", 40.0))
	check_eq(_dropped, PackedStringArray(["boost"]), "a skill cue never takes the voice of a hit")
	check_eq(_played, PackedStringArray(), "nothing began")
	_bus.publish(_event(RaceEvents.HIT, RaceEvents.TAG_MINOR, 1.0))
	check_eq(_played, PackedStringArray(["hit"]), "a hit takes the voice of the oldest hit")
	check_eq(_audio.get_active_voices(), cap, "all voices play")
	_audio.advance(AudioCue.SECONDS_MAX + 0.01)
	check_eq(_audio.get_active_voices(), 0, "every voice is free when its cue played out")
	# The model alone: a cue holds its voice for its playing time.
	var pool: AudioVoicePool = AudioVoicePool.new(2)
	check_eq(pool.request(&"a", AudioCue.Priority.SKILL, 0.1), 0, "a free voice")
	check_eq(pool.request(&"b", AudioCue.Priority.HAZARD, 0.2), 1, "the next free voice")
	check_eq(pool.request(&"c", AudioCue.Priority.ALERT, 0.1), 0, "an alert takes the skill voice")
	check_eq(pool.request(&"d", AudioCue.Priority.SKILL, 0.1), AudioVoicePool.NO_VOICE,
			"a skill cue finds no voice")
	pool.advance(0.15)
	check(not pool.is_active(0) and pool.is_active(1), "the shorter cue played out first")


## The skilled script of Gate G2 at 60 ticks per second with an AudioManager on the bus of its
## events and the state copy of every tick: the race gives the pinned hashes of the same race
## without audio (tests/flow/test_skilled_vs_safe.gd `PINS`), and its perfect actions play their
## cues once each.
func test_a_scripted_race_with_audio_gives_the_hashes_of_the_race_without_it() -> void:
	var recording: RaceInputScript = RaceKit.load_recording(SKILLED_SCRIPT)
	var race_setup: RaceSetup = RaceKit.setup_for(recording, SKILLED_RATE)
	var simulation: RaceSimulation = RaceKit.make_race(race_setup)
	check_eq(_audio.configure(_cue_set, simulation.get_flow_config()), PackedStringArray(),
			"the cues can play")
	var bus: RaceEventBus = RaceEventBus.new()
	_audio.begin_race(bus, recording.slot, race_setup.race_id)
	var checker: CleanFinishChecker = CleanFinishChecker.new(race_setup, recording.slot)
	var player: InputScriptPlayer = InputScriptPlayer.new(recording, race_setup.config,
			simulation.get_start_tick())
	var inputs: Array[InputFrame] = []
	var state: RaceState = RaceState.new()
	var frame: float = race_setup.config.tick_seconds()
	var last_tick: int = simulation.get_start_tick() + simulation.get_limit_ticks()
	while simulation.get_tick() < last_tick and simulation.get_phase() != RaceState.Phase.ENDED:
		player.write_frame(simulation.get_tick(), inputs)
		var events: Array[RaceEvent] = simulation.step(inputs)
		checker.observe(simulation, events)
		bus.publish_all(events)
		simulation.copy_state_to(state)
		_audio.show_state(state)
		_audio.advance(frame)
	check_eq(take_engine_errors(), PackedStringArray(), "engine errors")
	check_eq(checker.problems(), PackedStringArray(), "the race is clean")
	var summary: Dictionary = checker.summary()
	var writer: CanonicalWriter = CanonicalWriter.new()
	for sample: int in checker.get_hashes():
		writer.write_s64(sample)
	var pin: Array = (SkilledSuite.PINS[SKILLED_RATE] as Dictionary)[SKILLED_SCRIPT]
	check_eq(summary["finish_tick"], pin[0], "the finish tick")
	check_eq(summary["final_hash"], pin[2], "the hash at the finish")
	check_eq(SimHash.to_hex(SimHash.hash_bytes(writer.to_bytes())), pin[3], "the hash samples")
	var perfect: Dictionary = SkilledSuite.SKILLED_PERFECT
	check_eq(_audio.get_count_of("perfect_dodge"), perfect["perfect_dodge"], "dodge cues")
	check_eq(_audio.get_count_of("perfect_slide"), perfect["perfect_slide"], "slide cues")
	check_eq(_audio.get_count_of("trick"), perfect["trick"], "trick cues")
	check_eq(_audio.get_count_of("clean_landing"), perfect["perfect_landing"], "landing cues")
	check_eq(_audio.get_count_of("hit"), 0, "no hit in a clean race")
	check(_audio.get_count_of("combo_tier_1") >= 1, "the combo began")
	check(_audio.get_most_voices() <= _audio.get_voice_cap(), "within the cap")
	check_eq(_audio.get_dropped_count(), 0, "no cue was dropped in the race")


## A confirmed event of the local racer in the race of the kit, with the next id.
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


## How often 16-bit mono samples change sign: a measure of their pitch.
func _zero_crossings(bytes: PackedByteArray) -> int:
	var count: int = 0
	var before: int = 0
	for index: int in AudioCueSynth.sample_count(bytes):
		var value: int = bytes.decode_s16(index * 2)
		if value == 0:
			continue
		var sign_now: int = 1 if value > 0 else -1
		if before != 0 and sign_now != before:
			count += 1
		before = sign_now
	return count
