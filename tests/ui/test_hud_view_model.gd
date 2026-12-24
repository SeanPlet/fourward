extends "res://tests/harness/suite.gd"
## The numbers and texts of the race HUD and its view models (scripts/ui/hud_format.gd,
## hud_view_model.gd, flow_view_model.gd; task 01-hud-shell), headless and without nodes, on
## state copies and events made by hand: the rank texts for one to four racers, the ranking of
## the rows, the time from ticks at 60 and at 120 ticks per second, km/h from m/s, the progress
## from the stages of the real course, the countdown from ticks, the end of the race from
## confirmed events, and a FLOW model without a value until a source is set.

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const ORDINALS: PackedStringArray = ["1ST", "2ND", "3RD", "4TH"]
const RACE_ID: int = 7

var _course: RaceCourse = null
var _config: HudConfig = null


func set_up() -> void:
	_course = load(COURSE_PATH) as RaceCourse
	_config = HudConfig.load_default()


func test_the_rank_reads_the_ordinal_and_the_count_for_one_to_four_racers() -> void:
	for count: int in range(1, 5):
		for place: int in range(1, count + 1):
			check_eq(HudFormat.rank_text(place, count), "%s / %d" % [ORDINALS[place - 1], count],
					"rank text of place %d of %d" % [place, count])
	check_eq(HudFormat.ordinal_text(0), "", "no ordinal for place 0")
	check_eq(HudFormat.ordinal_text(5), "", "no ordinal for place 5")
	# The view model, with the local racer (slot 1) at every place of every field size.
	for count: int in range(1, 5):
		var model: HudViewModel = _model(_rate(60))
		model.begin_race(0 if count == 1 else 1, RACE_ID)
		var local: int = model.get_local_slot()
		for place: int in range(1, count + 1):
			var ranking: PackedInt32Array = PackedInt32Array()
			for slot: int in count:
				if slot != local:
					ranking.append(slot)
			ranking.insert(place - 1, local)
			model.update(_state(count, ranking, 0, 180))
			var note: String = "local slot %d at %s" % [local, str(ranking)]
			check_eq(model.get_rank_text(), "%s / %d" % [ORDINALS[place - 1], count], note)
			check_eq(model.get_ordinal_text(), ORDINALS[place - 1], "ordinal, %s" % note)
			check_eq(model.get_of_text(), "/ %d" % count, "count, %s" % note)
			check_eq(model.get_ranking(), ranking, "rows in the order of the ranking, %s" % note)


func test_each_group_signals_only_when_one_of_its_values_changed() -> void:
	var model: HudViewModel = _model(_rate(60))
	var heard: Dictionary[StringName, int] = {}
	for signal_name: StringName in [&"rank_changed", &"standings_changed", &"race_changed",
			&"time_changed", &"progress_changed", &"speed_changed", &"countdown_changed",
			&"result_changed"]:
		heard[signal_name] = 0
		model.connect(signal_name, func() -> void: heard[signal_name] += 1)
	model.begin_race(2, RACE_ID)
	var state: RaceState = _state(4, PackedInt32Array([0, 1, 2, 3]), 0, 180)
	model.update(state)
	for signal_name: StringName in heard:
		check_eq(heard[signal_name], 1, "%s at the first update of a race" % signal_name)
	model.update(state)
	for signal_name: StringName in heard:
		check_eq(heard[signal_name], 1, "%s after the same state again" % signal_name)
	# One second later in the countdown: only the countdown changes.
	state.tick = 60
	model.update(state)
	check_eq(heard[&"countdown_changed"], 2, "countdown_changed one second later")
	for signal_name: StringName in [&"rank_changed", &"standings_changed", &"time_changed",
			&"speed_changed", &"progress_changed"]:
		check_eq(heard[signal_name], 1, "%s in the countdown" % signal_name)
	# A swap of two racers that leaves the local place: the rows change, the rank does not.
	state.ranking = PackedInt32Array([1, 0, 2, 3])
	model.update(state)
	check_eq(heard[&"standings_changed"], 2, "standings_changed after a swap ahead")
	check_eq(heard[&"rank_changed"], 1, "rank_changed after a swap ahead")
	state.ranking = PackedInt32Array([1, 2, 0, 3])
	model.update(state)
	check_eq(heard[&"rank_changed"], 2, "rank_changed when the local racer moves up")
	check_eq(model.get_rank_text(), "2ND / 4", "rank after it")


func test_the_time_is_formatted_from_ticks_at_60_and_at_120_ticks_per_second() -> void:
	check_eq(HudFormat.time_text(0, 60), "00:00.000", "no tick")
	check_eq(HudFormat.time_text(1, 60), "00:00.016", "one tick at 60 (16.67 ms, rounded down)")
	check_eq(HudFormat.time_text(3, 60), "00:00.050", "three ticks at 60")
	check_eq(HudFormat.time_text(60, 60), "00:01.000", "one second at 60")
	check_eq(HudFormat.time_text(1474, 60), "00:24.566", "1474 ticks at 60")
	check_eq(HudFormat.time_text(3614, 60), "01:00.233", "3614 ticks at 60")
	check_eq(HudFormat.time_text(1, 120), "00:00.008", "one tick at 120 (8.33 ms)")
	check_eq(HudFormat.time_text(6, 120), "00:00.050", "six ticks at 120")
	check_eq(HudFormat.time_text(2949, 120), "00:24.575", "2949 ticks at 120")
	check_eq(HudFormat.time_text(7228, 120), "01:00.233", "7228 ticks at 120")
	check_eq(HudFormat.time_text(10, 60, 0.5), "00:00.175", "ten and a half ticks at 60")
	check_eq(HudFormat.time_text(-5, 60), "00:00.000", "before the start")
	check_eq(HudFormat.time_text(36059, 60), "10:00.983", "ten minutes")
	for rate: int in [60, 120]:
		var model: HudViewModel = _model(_rate(rate))
		model.begin_race(0, RACE_ID)
		var start: int = 3 * rate
		var state: RaceState = _state(1, PackedInt32Array([0]), 0, start)
		model.update(state)
		check_eq(model.get_time_text(), "00:00.000", "in the countdown at %d" % rate)
		state.tick = start + roundi(24.5 * float(rate))
		state.phase = RaceState.Phase.RACING
		model.update(state)
		check_eq(model.get_time_text(), "00:24.500", "24.5 s after the start at %d" % rate)
		check_eq(model.get_time_ms(), 24500, "milliseconds at %d" % rate)


func test_the_speed_is_the_forward_speed_in_km_per_hour() -> void:
	check_eq(HudFormat.kmh(12.0), 43, "12 m/s")
	check_eq(HudFormat.kmh(18.0), 65, "18 m/s")
	check_eq(HudFormat.kmh(0.0), 0, "standing")
	check_eq(HudFormat.kmh(-3.0), 0, "never below zero")
	check_eq(HudFormat.kmh(NAN), 0, "not a number")
	check_eq(HudFormat.speed_text(43, 3), "043", "three digits, as the pitch shows them")
	check_eq(HudFormat.speed_text(105, 3), "105", "three digits of three")
	var model: HudViewModel = _model(_rate(60))
	model.begin_race(1, RACE_ID)
	var state: RaceState = _state(2, PackedInt32Array([1, 0]), 300, 180)
	for case: Array in [[12.0, 43, "043"], [18.0, 65, "065"], [0.0, 0, "000"]]:
		state.racer_of_slot(1).motion.forward_speed = case[0]
		model.update(state)
		check_eq(model.get_kmh(), case[1], "value at %s m/s" % case[0])
		check_eq(model.get_speed_text(), case[2], "text at %s m/s" % case[0])


func test_the_progress_is_the_stage_progress_of_the_real_course() -> void:
	if not check_not_null(_course, "the course loads"):
		return
	# The greybox course of Phase 01: checkpoints at 190, 370 and 550 m, the finish at 720 m.
	check_eq(_course.checkpoints, PackedFloat64Array([190.0, 370.0, 550.0]), "checkpoints")
	check_eq(_course.finish_s, 720.0, "finish")
	var cases: Array[Array] = [[0, 0.0, 0.0], [0, 0.5, 95.0], [1, 0.5, 280.0], [2, 0.25, 415.0],
			[3, 0.0, 550.0], [3, 1.0, 720.0]]
	var model: HudViewModel = _model(_rate(60))
	model.begin_race(3, RACE_ID)
	var state: RaceState = _state(4, PackedInt32Array([3, 0, 1, 2]), 400, 180)
	for case: Array in cases:
		var note: String = "stage %d at %.2f" % [case[0], case[1]]
		check_near(HudFormat.course_progress(_course, case[0], case[1]), case[2] / 720.0,
				0.0000001, note)
		var racer: RacerState = state.racer_of_slot(3)
		racer.stage_index = case[0]
		racer.stage_progress = case[1]
		model.update(state)
		check_eq(model.get_stage_index(), racer.stage_index, "stage of the model, %s" % note)
		check_eq(model.get_stage_progress(), racer.stage_progress, "stage progress, %s" % note)
		check_near(model.get_progress(), case[2] / 720.0, 0.0000001, "progress, %s" % note)
	var gates: PackedFloat64Array = model.get_gate_shares()
	check_eq(gates.size(), 4, "gates: three checkpoints and the finish")
	for index: int in gates.size():
		check_near(gates[index], [190.0, 370.0, 550.0, 720.0][index] / 720.0, 0.0000001,
				"share of gate %d" % index)


func test_the_countdown_follows_the_countdown_ticks_and_clears_after_go() -> void:
	for rate: int in [60, 120]:
		var simulation: SimulationConfig = _rate(rate)
		var go_ticks: int = simulation.seconds_to_ticks(_config.go_seconds)
		var model: HudViewModel = _model(simulation)
		model.begin_race(0, RACE_ID)
		var start: int = 3 * rate
		var state: RaceState = _state(1, PackedInt32Array([0]), 0, start)
		var expected: Array[Array] = [[0, 3, "3"], [rate - 1, 3, "3"], [rate, 2, "2"],
				[rate + 1, 2, "2"], [2 * rate, 1, "1"], [start - 1, 1, "1"],
				[start, HudFormat.COUNTDOWN_GO, "GO"],
				[start + go_ticks - 1, HudFormat.COUNTDOWN_GO, "GO"],
				[start + go_ticks, HudFormat.NO_COUNTDOWN, ""]]
		for case: Array in expected:
			state.tick = case[0]
			state.phase = (RaceState.Phase.COUNTDOWN if state.tick < start
					else RaceState.Phase.RACING)
			model.update(state)
			var note: String = "tick %d at %d ticks per second" % [state.tick, rate]
			check_eq(model.get_countdown(), case[1], "value, %s" % note)
			check_eq(model.get_countdown_text(), case[2], "text, %s" % note)
		state.phase = RaceState.Phase.ENDED
		model.update(state)
		check_eq(model.get_countdown_text(), "", "no countdown after the race at %d" % rate)
	check(_config.go_seconds > 0.0 and _config.go_seconds <= 1.0,
			"GO clears within a second: %s s" % _config.go_seconds)


func test_the_race_label_reads_race_and_the_end_comes_from_confirmed_events() -> void:
	check_eq(HudFormat.race_text(3), "RACE 3", "race label")
	var model: HudViewModel = _model(_rate(60))
	model.begin_race(0, RACE_ID)
	var state: RaceState = _state(2, PackedInt32Array([0, 1]), 700, 180)
	state.race_id = RACE_ID
	state.tick = 180 + 3600
	state.phase = RaceState.Phase.RACING
	model.update(state)
	check_eq(model.get_race_text(), "RACE %d" % RACE_ID, "race label of the state")
	check(not model.get_race_text().contains("LAP"), "no LAP")
	check(not model.is_ended() and model.get_end_title() == "", "the race runs")
	# An event of another race and the finish of a rival change nothing.
	model.observe_event(_event(RaceEvents.FINISHED, 0, 59.9, RACE_ID + 1))
	model.observe_event(_event(RaceEvents.FINISHED, 1, 59.8, RACE_ID))
	check_eq(model.get_finish_ms(), HudViewModel.NO_FINISH, "no finish of the local racer yet")
	# The confirmed finish of the local racer stops the time at its finish time.
	model.observe_event(_event(RaceEvents.FINISHED, 0, (3594.0 + 0.25) / 60.0, RACE_ID))
	check_eq(model.get_finish_ms(), 59904, "finish time in milliseconds")
	check_eq(model.get_time_text(), "00:59.904", "the time shows the finish time")
	state.tick += 30
	model.update(state)
	check_eq(model.get_time_text(), "00:59.904", "and keeps it")
	check_eq(model.get_end_title(), "", "no end before race_ended")
	model.observe_event(_event(RaceEvents.RACE_ENDED, -1, 0.0, RACE_ID))
	check(model.is_ended(), "the race has ended")
	check_eq(model.get_end_title(), "FINISH", "end title of a finisher")
	check_eq(model.get_end_time_text(), "00:59.904", "end time of a finisher")
	# A race that the time limit ended before the local racer finished.
	model.begin_race(0, RACE_ID + 1)
	state.race_id = RACE_ID + 1
	model.update(state)
	check_eq(model.get_race_text(), "RACE %d" % (RACE_ID + 1), "the next race")
	check(not model.is_ended(), "a new race has not ended")
	model.observe_event(_event(RaceEvents.RACE_ENDED, -1, 0.0, RACE_ID + 1))
	check_eq(model.get_end_title(), "TIME LIMIT", "end title without a finish")
	check_eq(model.get_end_time_text(), "", "no end time without a finish")
	# A whole number of milliseconds survives the seconds of the event: 3 ticks are 50 ms.
	model.begin_race(0, RACE_ID)
	model.observe_event(_event(RaceEvents.FINISHED, 0, 3.0 * (1.0 / 60.0), RACE_ID))
	check_eq(model.get_finish_ms(), 50, "three ticks at 60")


func test_the_flow_model_exposes_no_value_until_a_source_is_set() -> void:
	var model: FlowViewModel = FlowViewModel.new()
	var changes: Array[int] = [0]
	model.changed.connect(func() -> void: changes[0] += 1)
	var state: RaceState = _state(1, PackedInt32Array([0]), 100, 180)
	model.update(state, 0)
	check(not model.has_source(), "no source in Phase 01")
	check(not model.has_value(), "no value without a source")
	check_null(model.get_value(), "the value is null without a source")
	check_eq(changes[0], 0, "no change without a source")
	# Phase 02 hands over a source; the value then comes from it and from nowhere else.
	model.set_source(func(_seen: RaceState, slot: int) -> float: return 40.0 + float(slot))
	check(not model.has_value(), "a source gives a value at the next update")
	model.update(state, 0)
	check(model.has_value(), "a value from the source")
	check_eq(model.get_value(), 40.0, "the value of the source")
	model.update(state, 0)
	check_eq(changes[0], 1, "an unchanged value is no change")
	model.clear()
	check(not model.has_value(), "a new race forgets the value")
	model.set_source(Callable())
	model.update(state, 0)
	check(not model.has_value() and not model.has_source(), "without a source again")


func _rate(ticks_per_second: int) -> SimulationConfig:
	var simulation: SimulationConfig = SimulationConfig.new()
	simulation.ticks_per_second = ticks_per_second
	return simulation


func _model(simulation: SimulationConfig) -> HudViewModel:
	var model: HudViewModel = HudViewModel.new()
	model.configure(_course, simulation, _config)
	return model


## A state of `count` racers in slots 0 to count - 1, at `s` metres, in the countdown.
func _state(count: int, ranking: PackedInt32Array, s: float, start_tick: int) -> RaceState:
	var state: RaceState = RaceState.new()
	state.race_id = RACE_ID
	state.start_tick = start_tick
	for slot: int in count:
		var racer: RacerState = RacerState.new()
		racer.slot = slot
		racer.motion.s = s
		state.racers.append(racer)
	state.ranking = ranking
	return state


func _event(type: StringName, actor: int, magnitude: float, race_id: int) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.type = type
	event.actor_slot = actor
	event.magnitude = magnitude
	event.race_id = race_id
	return event
