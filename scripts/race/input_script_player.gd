class_name InputScriptPlayer
extends RefCounted
## Plays a recorded input script in one race: the times of the script, converted once to the
## ticks of that race (docs/plans/PHASE_01.md section 3, item 2). An entry at `t` seconds
## belongs to the tick `start_tick + round(t * ticks per second)`; entries that fall into the
## same tick are pressed together.

var _slot: int = 0
var _presses: Dictionary[int, int] = {}
var _last_tick: int = -1


## `start_tick` is the first racing tick of the race (`RaceSimulation.get_start_tick`).
func _init(recording: RaceInputScript, simulation: SimulationConfig, start_tick: int) -> void:
	_slot = recording.slot
	var entries: int = mini(recording.times_seconds.size(), recording.pressed.size())
	for index: int in entries:
		var tick: int = start_tick + roundi(recording.times_seconds[index]
				* float(simulation.ticks_per_second))
		_presses[tick] = _presses.get(tick, 0) | recording.pressed[index]
		_last_tick = maxi(_last_tick, tick)


## The slot of the racer that the script drives.
func get_slot() -> int:
	return _slot


## The action bits that the script presses in a tick; 0 in most ticks.
func pressed_at(tick: int) -> int:
	return _presses.get(tick, 0)


## The input of the racer for a tick.
func frame_at(tick: int) -> InputFrame:
	return InputFrame.create(tick, _presses.get(tick, 0), 0)


## Puts the input of the racer for a tick at the place of its slot in a list that
## `RaceSimulation.step` takes; the list grows if it is too short.
func write_frame(tick: int, inputs: Array[InputFrame]) -> void:
	while inputs.size() <= _slot:
		inputs.append(null)
	inputs[_slot] = frame_at(tick)


## The last tick in which the script presses something; -1 for an empty script.
func last_tick() -> int:
	return _last_tick
