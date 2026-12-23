class_name SimulationConfig
extends Resource
## Tick settings that host and clients share (docs/TECHNICAL_PLAN.md TD-002).
## Data: resources/movement/simulation_config.tres. The rate is data: no code holds a tick count.

## Proposed rate. Task 01-input-latency-tick-rate confirms it by measurement.
@export var ticks_per_second: int = 60
## Proposed cap of the ticks that the driver runs in one frame.
@export var max_ticks_per_frame: int = 4
## Proposed bound of the replay window of a client (TD-006).
@export var max_replay_ticks: int = 30


## Durations stay in seconds in the data; a race converts them once: nearest tick, at least one.
func seconds_to_ticks(seconds: float) -> int:
	return maxi(1, roundi(seconds * float(ticks_per_second)))


## Length of one tick in seconds.
func tick_seconds() -> float:
	return 1.0 / float(ticks_per_second)


func ticks_to_seconds(ticks: int) -> float:
	return float(ticks) / float(ticks_per_second)


## Reasons why these values cannot run a simulation. Empty when they can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if ticks_per_second < 1:
		found.append("ticks_per_second must be at least 1")
	if max_ticks_per_frame < 1:
		found.append("max_ticks_per_frame must be at least 1")
	if max_replay_ticks < 0:
		found.append("max_replay_ticks must not be negative")
	return found
