class_name HudViewModel
extends RefCounted
## What the race HUD shows (08 section 5), as plain values, taken from copies of the race state
## (`RaceState`, as `SimulationDriver` keeps them) and from confirmed race events
## (`RaceEventBus.event_confirmed`). It holds no node and writes no state (layer rule R6).
##
## Each group of values has a signal that is emitted only when a value of the group changed,
## so that a component assigns a text only then and never per frame (09: the HUD is updated
## "on relevant events, not by recreating nodes every frame").
##
## Sources: the rank, the rows, the race index, the running time, the progress, the speed and
## the countdown come from the state. The finish time of the local racer and the end of the
## race come from the confirmed `finished` and `race_ended` events (08 section 5: "placement,
## route progress, finish times ... use authoritative events"). From the local finish on, the
## time shows the confirmed finish time.

signal rank_changed
signal standings_changed
signal race_changed
signal time_changed
signal progress_changed
signal speed_changed
signal countdown_changed
signal result_changed

## The value of a group before the first update of a race: every real value differs from it.
const UNKNOWN: int = -2
## `get_finish_ms` while the local racer has no confirmed finish.
const NO_FINISH: int = -1
## The finish time of an event is in seconds: a time that is a whole number of milliseconds may
## lie just below it after the multiplication.
const FINISH_EPSILON_MS: float = 0.000001

var _course: RaceCourse = null
var _ticks_per_second: int = 60
var _go_ticks: int = 60
var _speed_digits: int = 3
var _local_slot: int = 0
var _race_id: int = UNKNOWN

var _place: int = UNKNOWN
var _count: int = UNKNOWN
var _ranking: PackedInt32Array = PackedInt32Array()
var _standings_known: bool = false
var _race_index: int = UNKNOWN
var _time_ms: int = UNKNOWN
var _finish_ms: int = NO_FINISH
var _stage_index: int = UNKNOWN
var _stage_progress: float = -1.0
var _progress: float = 0.0
var _progress_known: bool = false
var _kmh: int = UNKNOWN
var _countdown: int = UNKNOWN
var _ended: bool = false
var _result_known: bool = false


## The course of the race, the tick rate and the presentation tunables.
func configure(course: RaceCourse, simulation: SimulationConfig, config: HudConfig) -> void:
	_course = course
	_ticks_per_second = simulation.ticks_per_second
	_go_ticks = simulation.seconds_to_ticks(config.go_seconds)
	_speed_digits = config.speed_digits


## Forgets the race before: the next `update` emits every signal once. Events of another race
## than `race_id` are ignored.
func begin_race(local_slot: int, race_id: int) -> void:
	_local_slot = local_slot
	_race_id = race_id
	_place = UNKNOWN
	_count = UNKNOWN
	_ranking = PackedInt32Array()
	_standings_known = false
	_race_index = UNKNOWN
	_time_ms = UNKNOWN
	_finish_ms = NO_FINISH
	_stage_index = UNKNOWN
	_stage_progress = -1.0
	_progress = 0.0
	_progress_known = false
	_kmh = UNKNOWN
	_countdown = UNKNOWN
	_ended = false
	_result_known = false


## Takes the values of a state copy. Emits the signal of each group whose values changed.
func update(state: RaceState) -> void:
	if state == null:
		return
	var racer: RacerState = state.racer_of_slot(_local_slot)
	var place: int = state.place_of(_local_slot)
	var count: int = state.racers.size()
	if place != _place or count != _count:
		_place = place
		_count = count
		rank_changed.emit()
	if not _standings_known or state.ranking != _ranking:
		_standings_known = true
		_ranking = state.ranking.duplicate()
		standings_changed.emit()
	if state.race_id != _race_index:
		_race_index = state.race_id
		race_changed.emit()
	_set_time(_finish_ms if _finish_ms != NO_FINISH
			else HudFormat.time_ms(state.tick - state.start_tick, _ticks_per_second))
	# The progress is the shared mapped progress (task 03-traversal-feedback): it never jumps at a
	# merge. Its signal fires when the shown share changed, and once at the first update.
	_stage_index = racer.stage_index if racer != null else 0
	_stage_progress = racer.stage_progress if racer != null else 0.0
	var progress: float = HudFormat.mapped_share(_course, racer.mapped_progress
			if racer != null else 0.0)
	if progress != _progress or not _progress_known:
		_progress_known = true
		_progress = progress
		progress_changed.emit()
	var speed: int = HudFormat.kmh(racer.motion.forward_speed) if racer != null else 0
	if speed != _kmh:
		_kmh = speed
		speed_changed.emit()
	var countdown: int = HudFormat.countdown_value(state, _ticks_per_second, _go_ticks)
	if countdown != _countdown:
		_countdown = countdown
		countdown_changed.emit()
	if not _result_known:
		_result_known = true
		result_changed.emit()


## Takes a confirmed event of the race: the finish of the local racer and the end of the race.
func observe_event(event: RaceEvent) -> void:
	if event == null or event.race_id != _race_id:
		return
	if event.type == RaceEvents.FINISHED and event.actor_slot == _local_slot:
		_finish_ms = maxi(0, floori(event.magnitude * float(HudFormat.MS_PER_SECOND)
				+ FINISH_EPSILON_MS))
		_set_time(_finish_ms)
	elif event.type == RaceEvents.RACE_ENDED and not _ended:
		_ended = true
		_result_known = true
		result_changed.emit()


func get_local_slot() -> int:
	return _local_slot


## The place of the local racer, from 1 (0 if it is not in the race), and the racers.
func get_place() -> int:
	return maxi(0, _place)


func get_count() -> int:
	return maxi(0, _count)


## "3RD", "/ 4" and both together, "3RD / 4".
func get_ordinal_text() -> String:
	return HudFormat.ordinal_text(get_place())


func get_of_text() -> String:
	return HudFormat.of_text(get_count())


func get_rank_text() -> String:
	return HudFormat.rank_text(get_place(), get_count())


## The racer slots in the order of `RaceState.ranking`.
func get_ranking() -> PackedInt32Array:
	return _ranking.duplicate()


func get_race_index() -> int:
	return maxi(0, _race_index)


func get_race_text() -> String:
	return HudFormat.race_text(get_race_index())


func get_time_ms() -> int:
	return maxi(0, _time_ms)


func get_time_text() -> String:
	return HudFormat.time_text_ms(get_time_ms())


## The confirmed finish time of the local racer in milliseconds, or `NO_FINISH`.
func get_finish_ms() -> int:
	return _finish_ms


func get_stage_index() -> int:
	return maxi(0, _stage_index)


func get_stage_progress() -> float:
	return maxf(0.0, _stage_progress)


## The share of the course that the local racer has covered, from its mapped progress
## (`HudFormat.mapped_share`).
func get_progress() -> float:
	return _progress


## The share of the course at which each checkpoint gate and the finish gate stand.
func get_gate_shares() -> PackedFloat64Array:
	var shares: PackedFloat64Array = PackedFloat64Array()
	if _course != null:
		for stage: int in _course.stage_count():
			shares.append(HudFormat.gate_share(_course, stage))
	return shares


func get_kmh() -> int:
	return maxi(0, _kmh)


func get_speed_text() -> String:
	return HudFormat.speed_text(get_kmh(), _speed_digits)


## 3, 2, 1, `HudFormat.COUNTDOWN_GO` or `HudFormat.NO_COUNTDOWN`, and its text.
func get_countdown() -> int:
	return _countdown if _countdown != UNKNOWN else HudFormat.NO_COUNTDOWN


func get_countdown_text() -> String:
	return HudFormat.countdown_text(get_countdown())


## True from the confirmed end of the race on.
func is_ended() -> bool:
	return _ended


## The title of the end of the race: FINISH for a local racer with a confirmed finish, else
## TIME LIMIT; empty while the race runs.
func get_end_title() -> String:
	if not _ended:
		return ""
	return UiText.text(&"HUD_FINISH" if _finish_ms != NO_FINISH else &"HUD_TIME_LIMIT")


## The confirmed finish time under the title; empty without one.
func get_end_time_text() -> String:
	if not _ended or _finish_ms == NO_FINISH:
		return ""
	return HudFormat.time_text_ms(_finish_ms)


func _set_time(ms: int) -> void:
	if ms != _time_ms:
		_time_ms = ms
		time_changed.emit()
