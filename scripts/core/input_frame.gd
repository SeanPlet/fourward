class_name InputFrame
extends RefCounted
## The input of one racer for one tick (docs/ARCHITECTURE.md section 4.3).
## Human racers, AI racers, tests and client replay all drive the simulation with this type only.
## The standings key and the options key of 01 are interface inputs and have no bit here.

const LANE_LEFT: int = 1 << 0
const LANE_RIGHT: int = 1 << 1
## Normal jump (01 "Inputs": W or up).
const JUMP: int = 1 << 2
## Space or controller A. On the ground, and in the air without an open marked launch, it starts
## a normal jump, like `JUMP`. In the air after a marked launch a press goes first to the windows
## of the launch, and one that a window takes starts no jump (01 "Inputs", the airborne priority;
## docs/ARCHITECTURE.md section 4.10).
const JUMP_CONTEXT: int = 1 << 3
const SLIDE: int = 1 << 4
## Powerstep modifier; it matters in `held`.
const POWERSTEP: int = 1 << 5
## FLOW boost, or Overdrive at a full meter.
const BOOST: int = 1 << 6
const ACTIVE_CARD: int = 1 << 7
## Every action bit that exists.
const ALL_ACTIONS: int = (1 << 8) - 1

## Tick that this input belongs to.
var tick: int = 0
## Actions pressed since the previous tick (edges). A press shorter than one tick is not lost.
var pressed: int = 0
## Actions that are down when the tick is sampled.
var held: int = 0


static func create(for_tick: int, pressed_bits: int = 0, held_bits: int = 0) -> InputFrame:
	var frame: InputFrame = InputFrame.new()
	frame.tick = for_tick
	frame.pressed = pressed_bits
	frame.held = held_bits
	return frame


## True if at least one of the given action bits was pressed since the previous tick.
func has_pressed(action_bits: int) -> bool:
	return (pressed & action_bits) != 0


## True if at least one of the given action bits is down.
func is_held(action_bits: int) -> bool:
	return (held & action_bits) != 0
