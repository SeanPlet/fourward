class_name SegmentPlacement
extends RefCounted
## Where one segment lies in an assembled course (03 "Manifest includes ordered segment IDs,
## transforms ... stable IDs ... branch mapping"; docs/TECHNICAL_PLAN.md TD-060): its position in
## the list, the route of the course that each of its tracks is a piece of, and where the piece
## starts on that route. Written by `TrackAssembler`, read through `CourseAssembly.placements`.
## The transform is presentation data (ARCHITECTURE R4).

## The index of the segment in the list of the course: with a local id it gives the id of the
## course (`TrackAssembler.course_id_of`).
var position: int = 0
var segment_id: StringName = &""
## True for the lead-in and the finish that `TrackAssembler.assemble_alone` generates.
var generated: bool = false
## The frame of the entrance of the segment in the world of the course.
var entrance: Transform3D = Transform3D.IDENTITY
## The height of the entrance of the main track, in metres above the start of the course.
var base_height_m: float = 0.0
## The stage of the course at the entrance of the segment: gate g of the segment ends the stage
## `first_stage + g`.
var first_stage: int = 0
## Per track of the segment: the route of the course, where the track starts on it in metres, and
## the index of its first hazard row among the rows of that route.
var route_ids: PackedInt32Array = PackedInt32Array()
var start_s: PackedFloat64Array = PackedFloat64Array()
var first_rows: PackedInt32Array = PackedInt32Array()
## The index in `RaceCourse.connectors` of connector 0 of the segment.
var first_connector: int = 0


## The position on its route of the course of a position `local_s` on track `track`.
func course_s(track: int, local_s: float) -> float:
	return start_s[track] + local_s


## The id in the course of the proxy that row `row` of track `track` places in `lane`
## (`RaceCourse.proxy_id_on`).
func proxy_id(track: int, row: int, lane: int) -> int:
	return (route_ids[track] * RaceCourse.ROUTE_ID_STEP
			+ (first_rows[track] + row + 1) * RaceCourse.ROW_ID_STEP + lane)


func write_to(writer: CanonicalWriter) -> void:
	writer.write_s32(position)
	writer.write_string(String(segment_id))
	writer.write_bool(generated)
	for axis: Vector3 in [entrance.basis.x, entrance.basis.y, entrance.basis.z, entrance.origin]:
		writer.write_f64(axis.x)
		writer.write_f64(axis.y)
		writer.write_f64(axis.z)
	writer.write_f64(base_height_m)
	writer.write_s32(first_stage)
	writer.write_s32(route_ids.size())
	for track: int in route_ids.size():
		writer.write_s32(route_ids[track])
		writer.write_f64(start_s[track])
		writer.write_s32(first_rows[track])
	writer.write_s32(first_connector)
