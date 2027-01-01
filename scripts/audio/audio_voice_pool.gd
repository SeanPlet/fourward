class_name AudioVoicePool
extends RefCounted
## Which voice plays a cue (task 02-flow-audio-cues; docs/ARCHITECTURE.md section 2.2: "pooled,
## capped playback of event-driven sounds"; TD-056). A plain model of a fixed number of voices,
## the cap: `AudioManager` has exactly as many players, so no more voices than the cap can ever
## play. A voice is busy for the playing time of its cue, counted in drawn frame time.
##
## A new cue takes a free voice, the one with the lowest index. When every voice is busy it takes
## the voice of the lowest priority, the oldest of them, but only one whose priority is at most
## its own: a skill cue never takes the voice of a hit, and a hit takes the voice of a skill cue
## (MASTER section 13: "Prioritise race hazard SFX"). When no such voice exists the new cue is
## dropped. Nothing is ducked: no cue changes the volume of another.

const NO_VOICE: int = -1

var _cap: int = 1
var _cue_ids: Array[StringName] = []
var _priorities: PackedInt32Array = PackedInt32Array()
var _left: PackedFloat64Array = PackedFloat64Array()
var _serials: PackedInt64Array = PackedInt64Array()
var _next_serial: int = 1


func _init(cap: int = 1) -> void:
	_cap = maxi(1, cap)
	_cue_ids.resize(_cap)
	_priorities.resize(_cap)
	_left.resize(_cap)
	_serials.resize(_cap)
	clear()


## The voice that plays a cue of `priority` for `seconds`, or `NO_VOICE` if it is dropped.
func request(cue_id: StringName, priority: int, seconds: float) -> int:
	var voice: int = NO_VOICE
	for index: int in _cap:
		if _left[index] <= 0.0:
			voice = index
			break
	if voice == NO_VOICE:
		for index: int in _cap:
			if _priorities[index] > priority:
				continue
			if (voice == NO_VOICE or _priorities[index] < _priorities[voice]
					or (_priorities[index] == _priorities[voice]
					and _serials[index] < _serials[voice])):
				voice = index
	if voice == NO_VOICE:
		return NO_VOICE
	_cue_ids[voice] = cue_id
	_priorities[voice] = priority
	# A cue of no length still holds its voice for the frame in which it starts.
	_left[voice] = seconds if is_finite(seconds) and seconds > 0.0 else 0.000001
	_serials[voice] = _next_serial
	_next_serial += 1
	return voice


## A voice that plays keeps its cue for `seconds` from now (task 03-traversal-audio-cues: the hold
## of a loop after a confirmation of its fact). Its priority and its age stay. Returns whether the
## voice played.
func renew(voice: int, seconds: float) -> bool:
	if not is_active(voice) or not is_finite(seconds) or seconds <= 0.0:
		return false
	_left[voice] = seconds
	return true


## A voice is free again at once (a loop that stopped). Returns whether it played.
func release(voice: int) -> bool:
	if not is_active(voice):
		return false
	_left[voice] = 0.0
	return true


## The number of the request that a voice plays, from 1 (0 before its first): the newest request
## has the highest. A cue that another cue replaced on its voice has lost it.
func serial_of(voice: int) -> int:
	return _serials[voice]


## One frame of `frame_seconds`: a voice whose cue has played out is free again.
func advance(frame_seconds: float) -> void:
	if not is_finite(frame_seconds) or frame_seconds <= 0.0:
		return
	for index: int in _cap:
		if _left[index] > 0.0:
			_left[index] = maxf(0.0, _left[index] - frame_seconds)


## Every voice is free.
func clear() -> void:
	for index: int in _cap:
		_cue_ids[index] = &""
		_priorities[index] = 0
		_left[index] = 0.0
		_serials[index] = 0


func get_cap() -> int:
	return _cap


## The voices that play now.
func active_count() -> int:
	var count: int = 0
	for index: int in _cap:
		if _left[index] > 0.0:
			count += 1
	return count


func is_active(voice: int) -> bool:
	return voice >= 0 and voice < _cap and _left[voice] > 0.0


## The cue and the priority of a voice (of the last cue it played, if it is free).
func cue_of(voice: int) -> StringName:
	return _cue_ids[voice]


func priority_of(voice: int) -> int:
	return _priorities[voice]


## The playing time that is left to a voice, in seconds.
func seconds_left(voice: int) -> float:
	return _left[voice]
