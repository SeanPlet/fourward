class_name LatencyCost
extends RefCounted
## The cost mode of the latency instrument (`--mode=cost`; docs/BENCHMARKING.md section 15;
## docs/TECHNICAL_PLAN.md TD-004 item 6): what the simulation costs inside rendered frames of
## the build that runs it. `time_frame` is called once in every rendered frame of the race screen
## and does two timed things on a separate race of four racers that is driven by recorded
## scripts of the greybox course:
##   1. one `RaceSimulation.step`;
##   2. a `restore` of the snapshot of `max_replay_ticks` ticks before, followed by the replay
##      of those ticks on a second race of the same set-up, as a client does after a correction.
## The replay is checked against the state of the first race (`state_hash`). The countdown of
## each race, the snapshots and the hashes are not timed. A race that ends is set up again.

## The recorded scripts of the racers of the slots 0 to 3 (as tests/race/step_cost.gd).
const FOUR_SCRIPTS: PackedStringArray = ["clean_01", "clean_05", "clean_07", "clean_09"]
const SLOTS: PackedInt32Array = [0, 1, 2, 3]
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
const MATCH_ID: int = 1
const RACE_ID: int = 1
const RACE_SEED: int = 20261224
## The FLOW tunables of the race: the data file, as the races of the application take it
## (KI-064; task 03-phase03-performance). It equals the defaults of `FlowConfig` value for value
## (tests/data/test_flow_defaults.gd), so the race behaves as before.
const FLOW_CONFIG_PATH: String = "res://resources/flow/flow_config.tres"
## The frame of the 120 FPS cap of the L3 condition, in microseconds: shares are of this frame.
const FRAME_USEC_AT_120: float = 1000000.0 / 120.0

var _setup: RaceSetup = null
var _recordings: Array[RaceInputScript] = []
var _race: RaceSimulation = null
var _replayer: RaceSimulation = null
## Per racing tick of a race: the list that `RaceSimulation.step` takes.
var _frames: Array[Array] = []
var _index: int = 0
var _ended: bool = false
var _replay_ticks: int = 0
## The snapshots before each of the last `_replay_ticks` steps, oldest first.
var _history: Array[PackedByteArray] = []
var _step_usec: PackedInt64Array = PackedInt64Array()
var _restore_usec: PackedInt64Array = PackedInt64Array()
var _replay_usec: PackedInt64Array = PackedInt64Array()
var _wrong_replays: int = 0
var _races: int = 0
var _problems: PackedStringArray = PackedStringArray()


## Takes the data of the race and loads the scripts. Returns what is missing; the cost mode then
## does not run.
func configure(config: SimulationConfig, movement: MovementConfig,
		course: RaceCourse) -> PackedStringArray:
	_problems.clear()
	_setup = RaceSetup.new()
	_setup.match_id = MATCH_ID
	_setup.race_id = RACE_ID
	_setup.race_seed = RACE_SEED
	_setup.config = config
	_setup.movement = movement
	_setup.course = course
	_setup.racer_slots = SLOTS
	_setup.flow = load(FLOW_CONFIG_PATH) as FlowConfig
	if _setup.flow == null:
		_problems.append("the FLOW tunables %s do not load" % FLOW_CONFIG_PATH)
	else:
		_problems.append_array(_setup.flow.problems())
	_replay_ticks = maxi(1, config.max_replay_ticks)
	_recordings.clear()
	for script_name: String in FOUR_SCRIPTS:
		var path: String = SCRIPT_FOLDER + script_name + ".tres"
		var recording: RaceInputScript = load(path) as RaceInputScript
		if recording == null:
			_problems.append("the script %s does not load" % script_name)
		_recordings.append(recording)
	_replayer = RaceSimulation.new()
	if _problems.is_empty() and _replayer.setup(_setup) != OK:
		_problems.append("the race of four cannot be set up: %s"
				% "; ".join(_replayer.get_setup_problems()))
	return _problems


## One rendered frame: one timed step and, once the history is long enough, one timed restore
## with its replay.
func time_frame() -> void:
	if not _problems.is_empty():
		return
	if _race == null or _ended or _index >= _frames.size():
		_start_race()
	_history.append(_race.snapshot())
	var began: int = Time.get_ticks_usec()
	var events: Array[RaceEvent] = _race.step(_frames[_index])
	_step_usec.append(Time.get_ticks_usec() - began)
	_index += 1
	_ended = not events.is_empty() and events[events.size() - 1].type == RaceEvents.RACE_ENDED
	if _history.size() < _replay_ticks:
		return
	var from: int = _index - _replay_ticks
	var replay_began: int = Time.get_ticks_usec()
	var restored: Error = _replayer.restore(_history[0])
	var restore_done: int = Time.get_ticks_usec()
	for offset: int in _replay_ticks:
		_replayer.step(_frames[from + offset])
	var replay_done: int = Time.get_ticks_usec()
	_restore_usec.append(restore_done - replay_began)
	_replay_usec.append(replay_done - replay_began)
	if restored != OK or _replayer.state_hash() != _race.state_hash():
		_wrong_replays += 1
	_history.pop_front()


## The record of the result: microseconds per timed thing and its share of a frame of 120 FPS.
func record(tick_rate: int) -> Dictionary:
	var ticks_per_frame_at_120: float = float(tick_rate) / 120.0
	return {
		"racers": SLOTS.size(),
		"scripts": Array(FOUR_SCRIPTS),
		"replay_ticks": _replay_ticks,
		"races_set_up": _races,
		"frame_usec_at_120": snappedf(FRAME_USEC_AT_120, 0.01),
		"ticks_per_frame_at_120": snappedf(ticks_per_frame_at_120, 0.001),
		"step_usec": _summary(_step_usec),
		"step_share_of_frame_at_120": _share(_step_usec, ticks_per_frame_at_120),
		"restore_usec": _summary(_restore_usec),
		"restore_and_replay_usec": _summary(_replay_usec),
		"restore_and_replay_share_of_frame_at_120": _share(_replay_usec, 1.0),
		"wrong_replays": _wrong_replays,
		"problems": Array(_problems),
	}


func get_timed_frames() -> int:
	return _step_usec.size()


func get_wrong_replays() -> int:
	return _wrong_replays


## Mean, median, p95, p99, max and min of whole microseconds (nearest rank, docs/BENCHMARKING.md
## section 3.2), in microseconds.
static func summarize(values: PackedInt64Array) -> Dictionary:
	var summary: Dictionary = {
		"samples": values.size(), "mean": null, "median": null, "p95": null, "p99": null,
		"max": null, "min": null,
	}
	if values.is_empty():
		return summary
	var sorted: PackedInt64Array = values.duplicate()
	sorted.sort()
	var total: int = 0
	for value: int in sorted:
		total += value
	var count: int = sorted.size()
	summary["mean"] = snappedf(float(total) / float(count), 0.01)
	summary["median"] = sorted[BenchStats.nearest_rank_index(count, 500)]
	summary["p95"] = sorted[BenchStats.nearest_rank_index(count, 950)]
	summary["p99"] = sorted[BenchStats.nearest_rank_index(count, 990)]
	summary["max"] = sorted[count - 1]
	summary["min"] = sorted[0]
	return summary


func _summary(values: PackedInt64Array) -> Dictionary:
	return summarize(values)


## Median, p99 and max as shares of the frame of 120 FPS, each multiplied by `per_frame` (the
## number of times that the timed thing happens in such a frame).
func _share(values: PackedInt64Array, per_frame: float) -> Dictionary:
	var summary: Dictionary = summarize(values)
	var shares: Dictionary = {}
	for key: String in ["median", "p99", "max"]:
		var value: Variant = summary[key]
		shares[key] = null if value == null else snappedf(
				float(value) * per_frame / FRAME_USEC_AT_120, 0.0001)
	return shares


## A new race of four, through its countdown (not timed), and the inputs of all its ticks.
func _start_race() -> void:
	_race = RaceSimulation.new()
	_race.setup(_setup)
	var no_inputs: Array[InputFrame] = []
	while _race.get_tick() < _race.get_start_tick():
		_race.step(no_inputs)
	var start_tick: int = _race.get_start_tick()
	var players: Array[InputScriptPlayer] = []
	for recording: RaceInputScript in _recordings:
		players.append(InputScriptPlayer.new(recording, _setup.config, start_tick))
	_frames.clear()
	for index: int in _race.get_limit_ticks():
		var inputs: Array[InputFrame] = []
		for player: InputScriptPlayer in players:
			player.write_frame(start_tick + index, inputs)
		_frames.append(inputs)
	_index = 0
	_ended = false
	_history.clear()
	_races += 1
