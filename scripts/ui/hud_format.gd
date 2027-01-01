class_name HudFormat
extends RefCounted
## The numbers and texts of the race HUD, computed from simulation values only (08 section 5:
## "UI state is real"; MASTER section 10). Static and free of nodes, so that the view models and
## the tests share one definition. Every text goes through a translation key (`UiText`).

const MS_PER_SECOND: int = 1000
const MS_PER_MINUTE: int = 60000
const SECONDS_PER_MINUTE: int = 60
## 08 section 5: speed "calculated from real motion (m/s x 3.6)".
const KMH_PER_MPS: float = 3.6
## `countdown_value` while no countdown text is shown, and for GO.
const NO_COUNTDOWN: int = -1
const COUNTDOWN_GO: int = 0
## The places that have a text of their own: the racers of a match (04).
const MAX_PLACE: int = 4


## The ordinal of a place: 1ST, 2ND, 3RD, 4TH. Empty for a place that a race cannot have.
static func ordinal_text(place: int) -> String:
	if place < 1 or place > MAX_PLACE:
		return ""
	return UiText.text(StringName("HUD_ORDINAL_%d" % place))


## The count after the ordinal: "/ 4".
static func of_text(count: int) -> String:
	return UiText.format(&"HUD_RANK_OF", {"count": count})


## The rank of the local racer as one text: "3RD / 4".
static func rank_text(place: int, count: int) -> String:
	return UiText.format(&"HUD_RANK", {"place": ordinal_text(place), "of": of_text(count)})


## "RACE 3": the index of the race, never a lap (MASTER 1B; 08 section 5).
static func race_text(race_index: int) -> String:
	return UiText.format(&"HUD_RACE", {"index": race_index})


## Whole milliseconds of a number of ticks, and of a share of one more tick, at a tick rate;
## rounded down, so that a time is never shown before it is reached. Zero before the start.
static func time_ms(ticks: int, ticks_per_second: int, fraction: float = 0.0) -> int:
	if ticks_per_second < 1 or ticks < 0:
		return 0
	# Exact for whole ticks: both factors are integers well inside the 53 bits of a float.
	return floori((float(ticks) + clampf(fraction, 0.0, 1.0)) * float(MS_PER_SECOND)
			/ float(ticks_per_second))


## mm:ss.mmm of a time in milliseconds.
static func time_text_ms(ms: int) -> String:
	var clamped: int = maxi(0, ms)
	@warning_ignore("integer_division")
	var minutes: int = clamped / MS_PER_MINUTE
	@warning_ignore("integer_division")
	var seconds: int = (clamped / MS_PER_SECOND) % SECONDS_PER_MINUTE
	return "%02d:%02d.%03d" % [minutes, seconds, clamped % MS_PER_SECOND]


## mm:ss.mmm of a number of ticks at a tick rate.
static func time_text(ticks: int, ticks_per_second: int, fraction: float = 0.0) -> String:
	return time_text_ms(time_ms(ticks, ticks_per_second, fraction))


## Whole km/h of a forward speed in m/s, rounded to the nearest: 12 m/s is 43, 18 m/s is 65.
static func kmh(forward_speed_mps: float) -> int:
	if not is_finite(forward_speed_mps):
		return 0
	return roundi(maxf(0.0, forward_speed_mps) * KMH_PER_MPS)


## The speed readout with leading zeros to `digits` places, as the pitch shows it ("087").
static func speed_text(speed_kmh: int, digits: int) -> String:
	return str(maxi(0, speed_kmh)).pad_zeros(maxi(1, digits))


## 3, 2, 1 while the countdown runs (the seconds left, rounded up), `COUNTDOWN_GO` from the
## first racing tick for `go_ticks` ticks, else `NO_COUNTDOWN`. From ticks only.
static func countdown_value(state: RaceState, ticks_per_second: int, go_ticks: int) -> int:
	if state == null or ticks_per_second < 1 or state.phase == RaceState.Phase.ENDED:
		return NO_COUNTDOWN
	var left: int = state.start_tick - state.tick
	if left > 0:
		@warning_ignore("integer_division")
		return (left + ticks_per_second - 1) / ticks_per_second
	if -left < go_ticks:
		return COUNTDOWN_GO
	return NO_COUNTDOWN


## The text of a countdown value: "3", "2", "1", "GO", or empty.
static func countdown_text(value: int) -> String:
	if value == COUNTDOWN_GO:
		return UiText.text(&"HUD_GO")
	return str(value) if value > 0 else ""


## The share of the course that a racer has covered, 0 to 1, from its stage and its mapped
## progress inside the stage (docs/TECHNICAL_PLAN.md TD-005): the stages count by their length
## along the route, so the checkpoint marks of the graphic stand at `gate_share`.
static func course_progress(course: RaceCourse, stage_index: int, stage_progress: float) -> float:
	if course == null or course.finish_s <= 0.0:
		return 0.0
	var stage: int = clampi(stage_index, 0, course.stage_count() - 1)
	var from: float = 0.0 if stage == 0 else course.gate_s(stage - 1)
	var to: float = course.gate_s(stage)
	var at: float = from + clampf(stage_progress, 0.0, 1.0) * (to - from)
	return clampf(at / course.finish_s, 0.0, 1.0)


## The share of the course that a racer has covered, 0 to 1, from its mapped progress
## (`RacerState.mapped_progress`: metres of route 0, shared by every route through the anchors of
## the route graph, TD-057), so that it runs on without a jump across a fork, a merge or a drop
## (task 03-traversal-feedback; 08 section 5: "real route progress"). On a course of one route it
## equals `course_progress`.
static func mapped_share(course: RaceCourse, mapped_progress: float) -> float:
	if course == null or course.finish_s <= 0.0 or not is_finite(mapped_progress):
		return 0.0
	return clampf(mapped_progress / course.finish_s, 0.0, 1.0)


## Where the gate that ends a stage lies, as a share of the course.
static func gate_share(course: RaceCourse, stage: int) -> float:
	if course == null or course.finish_s <= 0.0:
		return 0.0
	return clampf(course.gate_s(stage) / course.finish_s, 0.0, 1.0)
