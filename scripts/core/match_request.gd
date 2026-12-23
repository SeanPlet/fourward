class_name MatchRequest
extends RefCounted
## The envelope of everything a participant asks of the host that is not a per-tick input
## (docs/ARCHITECTURE.md section 4.8; 04 "State machine"). First sent over a transport in
## Phase 05.

var match_id: int = 0
var race_id: int = 0
var phase_epoch: int = 0
## Chosen by the sender. The host answers a repeated id once.
var request_id: int = 0
var sender_slot: int = 0
var type: StringName = &""
var payload: PackedByteArray = PackedByteArray()


## True if the request names the given match, race and phase. The host rejects every other
## request as stale.
func targets(current_match_id: int, current_race_id: int, current_phase_epoch: int) -> bool:
	return (match_id == current_match_id and race_id == current_race_id
			and phase_epoch == current_phase_epoch)


## Appends the request in the canonical byte layout: the fields in the order declared above;
## every `int` as `write_s64`, `type` as `write_string`, `payload` as `write_bytes`.
func write_to(writer: CanonicalWriter) -> void:
	writer.write_s64(match_id)
	writer.write_s64(race_id)
	writer.write_s64(phase_epoch)
	writer.write_s64(request_id)
	writer.write_s64(sender_slot)
	writer.write_string(String(type))
	writer.write_bytes(payload)


## Takes every field from the reader. Returns false and changes nothing if the bytes end early.
func read_from(reader: CanonicalReader) -> bool:
	var new_match_id: int = reader.read_s64()
	var new_race_id: int = reader.read_s64()
	var new_phase_epoch: int = reader.read_s64()
	var new_request_id: int = reader.read_s64()
	var new_sender_slot: int = reader.read_s64()
	var new_type: String = reader.read_string()
	var new_payload: PackedByteArray = reader.read_bytes()
	if reader.has_error():
		return false
	match_id = new_match_id
	race_id = new_race_id
	phase_epoch = new_phase_epoch
	request_id = new_request_id
	sender_slot = new_sender_slot
	type = StringName(new_type)
	payload = new_payload
	return true
