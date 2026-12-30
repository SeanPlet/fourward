class_name MotionState
extends RefCounted
## Authoritative motion state of one racer after one tick (docs/ARCHITECTURE.md section 4.4).
## It lives in scripts/movement because of layer rule R12: the integrator may not refer to
## scripts/race, so `RacerState` owns one of these. Presentation reads a copy and never writes.
##
## Every field is part of the canonical bytes. A field added here is added to `write_to`,
## `read_from`, `copy_from` and `reset_to_lane`; tests/movement/test_motion_state_bytes.gd
## fails otherwise.

## Later tasks append values. A value is never renumbered: the canonical bytes hold it.
## `RECOVERING`: the racer waits on the ground and does not move (a crash, or the wait at a
## recovery anchor after a fall). `GRINDING` (TD-058): the racer rides a rail of the course, the
## one that the `GrindState` of its `RacerState` names.
enum Mode { GROUNDED, AIRBORNE, SLIDING, RECOVERING, GRINDING }
## The recovery that is running (docs/ARCHITECTURE.md section 4.14). Appended to, never
## renumbered, like `Mode`.
enum Recovery { NONE, MINOR, MAJOR, FALL }

const MODE_COUNT: int = 5
const RECOVERY_COUNT: int = 4
## The value of a proxy id field that names no proxy.
const NO_PROXY: int = -1
## Size of the canonical bytes of one state.
const BYTE_SIZE: int = 163

## Track-local position (TD-005): route, metres along its centreline, metres from it (positive
## to the right), metres above its surface.
var route_id: int = 0
var s: float = 0.0
var lateral: float = 0.0
var height: float = 0.0
## Metres per second along the route, and vertically.
var forward_speed: float = 0.0
var vertical_speed: float = 0.0
var mode: Mode = Mode.GROUNDED
## True while the racer volume has its sliding height.
var low_profile: bool = false
## A lane change has start, target and progress (01). `lane_to` equals `lane_from` when none
## is running.
var lane_from: int = 0
var lane_to: int = 0
var lane_change_ticks_done: int = 0
## Lane shifts that wait for the running change. Bit i of `queued_shift_bits` is the direction
## of the i-th waiting shift: 1 is to the right.
var queued_shift_count: int = 0
var queued_shift_bits: int = 0
## Ticks, the current one included, in which a kept jump press or slide press can still act.
var jump_buffer_ticks_left: int = 0
var slide_buffer_ticks_left: int = 0
## Coming ticks in which a racer that has run off the ground can still jump.
var coyote_ticks_left: int = 0
## Ticks that the running slide still moves in low profile.
var slide_ticks_left: int = 0
## The recovery that is running, and the coming ticks that it still lasts. No action starts
## while it runs.
var recovery: Recovery = Recovery.NONE
var recovery_ticks_left: int = 0
## Coming ticks of protection after a recovery. No proxy affects a racer that is in a recovery
## or protected.
var protection_ticks_left: int = 0
## The proxy of the last hit or fall of this racer, or `NO_PROXY`. It does not affect this
## racer again until another proxy has caused a recovery.
var spent_proxy_id: int = NO_PROXY
## Where the racer lost the ground under it: the gap proxy, and the position along the route
## that a recovery anchor must not lie ahead of. Read when the fall is declared.
var ground_lost_proxy_id: int = NO_PROXY
var ground_lost_s: float = 0.0


## Puts the racer at rest on the ground at the start of its route. `lane_lateral` is the centre
## of the lane (`MovementParams.lane_center`).
func reset_to_lane(lane: int, lane_lateral: float) -> void:
	route_id = 0
	s = 0.0
	lateral = lane_lateral
	height = 0.0
	forward_speed = 0.0
	vertical_speed = 0.0
	mode = Mode.GROUNDED
	low_profile = false
	lane_from = lane
	lane_to = lane
	lane_change_ticks_done = 0
	queued_shift_count = 0
	queued_shift_bits = 0
	jump_buffer_ticks_left = 0
	slide_buffer_ticks_left = 0
	coyote_ticks_left = 0
	slide_ticks_left = 0
	recovery = Recovery.NONE
	recovery_ticks_left = 0
	protection_ticks_left = 0
	spent_proxy_id = NO_PROXY
	ground_lost_proxy_id = NO_PROXY
	ground_lost_s = 0.0


func is_changing_lane() -> bool:
	return lane_to != lane_from


## True while no proxy affects the racer: in a recovery, and in the protection after it.
func is_protected() -> bool:
	return recovery_ticks_left > 0 or protection_ticks_left > 0


func copy_from(other: MotionState) -> void:
	route_id = other.route_id
	s = other.s
	lateral = other.lateral
	height = other.height
	forward_speed = other.forward_speed
	vertical_speed = other.vertical_speed
	mode = other.mode
	low_profile = other.low_profile
	lane_from = other.lane_from
	lane_to = other.lane_to
	lane_change_ticks_done = other.lane_change_ticks_done
	queued_shift_count = other.queued_shift_count
	queued_shift_bits = other.queued_shift_bits
	jump_buffer_ticks_left = other.jump_buffer_ticks_left
	slide_buffer_ticks_left = other.slide_buffer_ticks_left
	coyote_ticks_left = other.coyote_ticks_left
	slide_ticks_left = other.slide_ticks_left
	recovery = other.recovery
	recovery_ticks_left = other.recovery_ticks_left
	protection_ticks_left = other.protection_ticks_left
	spent_proxy_id = other.spent_proxy_id
	ground_lost_proxy_id = other.ground_lost_proxy_id
	ground_lost_s = other.ground_lost_s


## Appends the state in the canonical byte layout: the fields in the order declared above;
## every `int` as `write_s64`, metres and speeds as `write_f64` (the bit pattern is kept, so 0.0
## and -0.0 are different states), `mode` and `recovery` as `write_u8`, `low_profile` as
## `write_bool`.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(route_id)
	writer.write_f64(s)
	writer.write_f64(lateral)
	writer.write_f64(height)
	writer.write_f64(forward_speed)
	writer.write_f64(vertical_speed)
	writer.write_u8(mode)
	writer.write_bool(low_profile)
	writer.write_s64(lane_from)
	writer.write_s64(lane_to)
	writer.write_s64(lane_change_ticks_done)
	writer.write_s64(queued_shift_count)
	writer.write_s64(queued_shift_bits)
	writer.write_s64(jump_buffer_ticks_left)
	writer.write_s64(slide_buffer_ticks_left)
	writer.write_s64(coyote_ticks_left)
	writer.write_s64(slide_ticks_left)
	writer.write_u8(recovery)
	writer.write_s64(recovery_ticks_left)
	writer.write_s64(protection_ticks_left)
	writer.write_s64(spent_proxy_id)
	writer.write_s64(ground_lost_proxy_id)
	writer.write_f64(ground_lost_s)


## Takes every field from the reader. Returns false and changes nothing if the bytes end early
## or hold a mode or a recovery that does not exist.
func read_from(reader: CanonicalReader) -> bool:
	var new_route_id: int = reader.read_s64()
	var new_s: float = reader.read_f64()
	var new_lateral: float = reader.read_f64()
	var new_height: float = reader.read_f64()
	var new_forward_speed: float = reader.read_f64()
	var new_vertical_speed: float = reader.read_f64()
	var new_mode: int = reader.read_u8()
	var new_low_profile: bool = reader.read_bool()
	var new_lane_from: int = reader.read_s64()
	var new_lane_to: int = reader.read_s64()
	var new_lane_change_ticks_done: int = reader.read_s64()
	var new_queued_shift_count: int = reader.read_s64()
	var new_queued_shift_bits: int = reader.read_s64()
	var new_jump_buffer_ticks_left: int = reader.read_s64()
	var new_slide_buffer_ticks_left: int = reader.read_s64()
	var new_coyote_ticks_left: int = reader.read_s64()
	var new_slide_ticks_left: int = reader.read_s64()
	var new_recovery: int = reader.read_u8()
	var new_recovery_ticks_left: int = reader.read_s64()
	var new_protection_ticks_left: int = reader.read_s64()
	var new_spent_proxy_id: int = reader.read_s64()
	var new_ground_lost_proxy_id: int = reader.read_s64()
	var new_ground_lost_s: float = reader.read_f64()
	if reader.has_error() or new_mode >= MODE_COUNT or new_recovery >= RECOVERY_COUNT:
		return false
	route_id = new_route_id
	s = new_s
	lateral = new_lateral
	height = new_height
	forward_speed = new_forward_speed
	vertical_speed = new_vertical_speed
	mode = new_mode as Mode
	low_profile = new_low_profile
	lane_from = new_lane_from
	lane_to = new_lane_to
	lane_change_ticks_done = new_lane_change_ticks_done
	queued_shift_count = new_queued_shift_count
	queued_shift_bits = new_queued_shift_bits
	jump_buffer_ticks_left = new_jump_buffer_ticks_left
	slide_buffer_ticks_left = new_slide_buffer_ticks_left
	coyote_ticks_left = new_coyote_ticks_left
	slide_ticks_left = new_slide_ticks_left
	recovery = new_recovery as Recovery
	recovery_ticks_left = new_recovery_ticks_left
	protection_ticks_left = new_protection_ticks_left
	spent_proxy_id = new_spent_proxy_id
	ground_lost_proxy_id = new_ground_lost_proxy_id
	ground_lost_s = new_ground_lost_s
	return true


## The canonical bytes of this state alone: equal states give equal bytes.
func to_bytes() -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	write_to(writer)
	return writer.to_bytes()


## Project-owned hash of the canonical bytes (`SimHash`).
func state_hash() -> int:
	return SimHash.hash_bytes(to_bytes())
