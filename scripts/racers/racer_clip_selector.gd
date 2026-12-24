class_name RacerClipSelector
extends RefCounted
## Chooses the clip of the racer visual, and the time inside that clip, from simulation state
## (task 01-placeholder-racer-rig; docs/ARCHITECTURE.md section 5, "Racer visual"). It reads
## copies of `MotionState` and writes nothing of them (R6). Animation follows the simulation and
## never the reverse (01): no clip decides anything of the race. The clock of every clip is the
## drawn simulation time, so nothing here depends on the wall clock or on the frame rate.
##
## The clip, by the first rule that holds:
## 1. A major recovery (`Recovery.MAJOR`): `crash` from the hit on (its last pose is held), then
##    `recover`, placed so that it ends with the recovery.
## 2. The wait after a fall (`Recovery.FALL`): `recover`, held at its first pose (down) until it
##    can end with the wait.
## 3. A slide (`Mode.SLIDING`): `slide`, looped from the start of the slide. It comes before a
##    minor hit because no other clip is as low as the sliding volume.
## 4. A minor recovery (`Recovery.MINOR`): `stumble` from the hit on.
## 5. In the air: `jump` while rising, its time taken from the vertical speed, so that it ends at
##    the apex; `fall` while not rising, looped.
## 6. On the ground: `land` for its length after a landing, `idle` below `IDLE_SPEED_MPS`, else
##    `run`, whose cycle follows the distance run: its cadence follows the speed.
##
## The only memory is the tick of the last landing: `MotionState` has no field for it. It is
## found by `choose` from the ticks that it was shown, and `reset` clears it for a new race.

const IDLE: StringName = &"idle"
const RUN: StringName = &"run"
const JUMP: StringName = &"jump"
const FALL: StringName = &"fall"
const LAND: StringName = &"land"
const SLIDE: StringName = &"slide"
const STUMBLE: StringName = &"stumble"
const CRASH: StringName = &"crash"
const RECOVER: StringName = &"recover"
## The nine clips that the placeholder racer must have, and the four of them that loop.
const CLIP_NAMES: Array[StringName] = [IDLE, RUN, JUMP, FALL, LAND, SLIDE, STUMBLE, CRASH, RECOVER]
const LOOPED_CLIPS: Array[StringName] = [IDLE, RUN, FALL, SLIDE]
## Below this forward speed a racer on the ground stands (the countdown, the first ticks).
const IDLE_SPEED_MPS: float = 0.5
const NO_TICK: int = -1
## Seconds by which a time may miss the end of a clip and still count as at the end: a sum of
## tick intervals is not exact (12 ticks of 1/60 s may come out just under 0.2 s).
const TIME_EPSILON: float = 0.000001

var _lengths: Dictionary[StringName, float] = {}
var _tick_seconds: float = 1.0 / 60.0
var _jump_speed: float = 1.0
var _gravity: float = 1.0
var _slide_ticks: int = 1
var _major_ticks: int = 1
var _minor_ticks: int = 1
## Metres of one run cycle: the distance that the base speed covers in the length of `run`.
var _run_stride_m: float = 1.0
var _last_tick: int = NO_TICK
var _last_mode: MotionState.Mode = MotionState.Mode.GROUNDED
var _landed_tick: int = NO_TICK
var _clip: StringName = IDLE
var _clip_time: float = 0.0


## Takes the tunables of the race and the length of every clip in seconds. Returns what is
## wrong (a clip that is missing or has no length); the selector is then not to be used.
func configure(params: MovementParams, lengths: Dictionary[StringName, float]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	_lengths.clear()
	for clip: StringName in CLIP_NAMES:
		var length: float = lengths.get(clip, 0.0)
		if length <= 0.0:
			problems.append("the clip %s is missing or has no length" % clip)
		_lengths[clip] = maxf(length, 0.000001)
	_tick_seconds = params.tick_seconds
	_jump_speed = params.jump_speed
	_gravity = maxf(params.gravity, 0.000001)
	_slide_ticks = params.slide_ticks
	_major_ticks = params.major_recovery_ticks
	_minor_ticks = params.minor_recovery_ticks
	_run_stride_m = maxf(params.base_speed * _lengths[RUN], 0.000001)
	reset()
	return problems


## Forgets the race before: the ticks seen and the last landing.
func reset() -> void:
	_last_tick = NO_TICK
	_last_mode = MotionState.Mode.GROUNDED
	_landed_tick = NO_TICK
	_clip = IDLE
	_clip_time = 0.0


## Chooses the clip for the moment that is drawn: between `previous`, the motion of the tick
## before `current_tick`, and `current`, the motion of `current_tick`, at `fraction` (0 to 1).
## Returns the clip; `get_clip_time` gives the time in it.
func choose(previous: MotionState, current: MotionState, current_tick: int,
		fraction: float) -> StringName:
	var weight: float = clampf(fraction, 0.0, 1.0)
	_observe(current_tick - 1, previous)
	_observe(current_tick, current)
	# Ticks from the tick of `current` back to the moment that is drawn: 1 at fraction 0.
	var behind: float = 1.0 - weight
	if current.recovery == MotionState.Recovery.MAJOR:
		var remaining: float = maxf(float(current.recovery_ticks_left) - weight,
				0.0) * _tick_seconds
		if remaining > _lengths[RECOVER]:
			var since_hit: float = maxf(float(_major_ticks - current.recovery_ticks_left) - behind,
					0.0) * _tick_seconds
			return _pick(CRASH, minf(since_hit, _lengths[CRASH]))
		return _pick(RECOVER, _lengths[RECOVER] - remaining)
	if current.recovery == MotionState.Recovery.FALL:
		var left: float = maxf(float(current.recovery_ticks_left) - weight, 0.0) * _tick_seconds
		return _pick(RECOVER, maxf(_lengths[RECOVER] - left, 0.0))
	if current.mode == MotionState.Mode.SLIDING:
		var sliding: float = maxf(float(_slide_ticks - current.slide_ticks_left) - behind,
				0.0) * _tick_seconds
		return _pick(SLIDE, fmod(sliding, _lengths[SLIDE]))
	if current.recovery == MotionState.Recovery.MINOR:
		var since_stumble: float = maxf(float(_minor_ticks - current.recovery_ticks_left) - behind,
				0.0) * _tick_seconds
		return _pick(STUMBLE, minf(since_stumble, _lengths[STUMBLE]))
	if current.mode == MotionState.Mode.AIRBORNE:
		var vertical: float = current.vertical_speed
		if previous.mode == MotionState.Mode.AIRBORNE:
			vertical = lerpf(previous.vertical_speed, current.vertical_speed, weight)
		if vertical > 0.0:
			var rising: float = (_jump_speed - vertical) / _gravity
			return _pick(JUMP, clampf(rising, 0.0, _lengths[JUMP]))
		return _pick(FALL, fmod(-vertical / _gravity, _lengths[FALL]))
	if current.mode != MotionState.Mode.GROUNDED:
		return _pick(IDLE, 0.0)
	if _landed_tick != NO_TICK:
		var since_landing: float = maxf(float(current_tick - _landed_tick) - behind,
				0.0) * _tick_seconds
		if since_landing < _lengths[LAND] - TIME_EPSILON:
			return _pick(LAND, since_landing)
	var speed: float = lerpf(previous.forward_speed, current.forward_speed, weight)
	if speed < IDLE_SPEED_MPS:
		var drawn: float = maxf(float(current_tick) - behind, 0.0) * _tick_seconds
		return _pick(IDLE, fmod(drawn, _lengths[IDLE]))
	var distance: float = current.s
	if previous.route_id == current.route_id and previous.s <= current.s:
		distance = lerpf(previous.s, current.s, weight)
	return _pick(RUN, fposmod(distance / _run_stride_m, 1.0) * _lengths[RUN])


## The clip and the time in it that the last `choose` gave.
func get_clip() -> StringName:
	return _clip


func get_clip_time() -> float:
	return _clip_time


## The length of a clip in seconds, as `configure` took it.
func get_clip_length(clip: StringName) -> float:
	return _lengths.get(clip, 0.0)


## The tick of the last landing that was seen, or `NO_TICK`.
func get_landed_tick() -> int:
	return _landed_tick


## Notes one tick that is shown. A tick that was seen before, or an older one, is skipped: the
## pair of states of a frame repeats the tick of the frame before. A landing is the first tick
## on the ground after a tick in the air; if frames skipped ticks, it is the first one seen.
func _observe(tick: int, motion: MotionState) -> void:
	if tick <= _last_tick:
		return
	if (_last_tick != NO_TICK and _last_mode == MotionState.Mode.AIRBORNE
			and motion.mode == MotionState.Mode.GROUNDED):
		_landed_tick = tick
	_last_tick = tick
	_last_mode = motion.mode


func _pick(clip: StringName, time: float) -> StringName:
	_clip = clip
	_clip_time = time
	return clip
