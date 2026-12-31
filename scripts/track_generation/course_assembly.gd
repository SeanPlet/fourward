class_name CourseAssembly
extends RefCounted
## What `TrackAssembler` makes of an ordered list of segments (03 "Segment data and assembly";
## docs/TRACK_SEGMENT_GUIDE.md section 6; docs/TECHNICAL_PLAN.md TD-060): the course of a race, or
## the reasons why there is none, with the place of every segment in it and the presentation data
## that a `RaceCourse` does not hold (the branch previews and the knots of the centreline). Equal
## inputs give equal `to_bytes`: Phase 04 puts the fingerprint into its manifest (03
## "version/hash").

## The stored properties of a resource: what its script declares and its data file holds.
const _STORED: int = PROPERTY_USAGE_STORAGE | PROPERTY_USAGE_SCRIPT_VARIABLE
## The types that are written as a length and then each element.
const _LIST_TYPES: PackedInt32Array = [
	TYPE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT64_ARRAY,
	TYPE_PACKED_STRING_ARRAY,
]

## The course, or null if the segments could not be joined.
var course: RaceCourse = null
## Reasons why no race can run on the assembly: those of the layout, of the templates, of every
## pair of neighbours, and `RaceCourse.problems` of the course. Empty when one can.
var problems: PackedStringArray = PackedStringArray()
## One entry per segment of the list, in its order.
var placements: Array[SegmentPlacement] = []
## The previews of the forks in the coordinates of the course: `connector` is an index of
## `RaceCourse.connectors`, `marker_s` a position on the route that the fork leaves.
var previews: Array[BranchPreview] = []
## Knots of the heading of route 0 over the whole course, in degrees to the right of the start:
## the centrelines of the segments, one after the other. Presentation data.
var centerline_s: PackedFloat64Array = PackedFloat64Array()
var centerline_heading_deg: PackedFloat64Array = PackedFloat64Array()


## True if a race can run on the assembly.
func is_valid() -> bool:
	return course != null and problems.is_empty()


## The first placement of the segment with this id, or null.
func placement_of(segment_id: StringName) -> SegmentPlacement:
	for placement: SegmentPlacement in placements:
		if placement.segment_id == segment_id:
			return placement
	return null


## Reasons why a preview of the course breaks rule I4 at `speed_mps` with lane changes of
## `lane_change_seconds`. Empty when every preview holds. For an assembly with a course.
func preview_problems(speed_mps: float, lane_change_seconds: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for index: int in previews.size():
		var preview: BranchPreview = previews[index]
		var fork: RouteConnector = course.connectors[preview.connector]
		for problem: String in preview.problems(fork, course.lane_count_on(fork.from_route),
				speed_mps, lane_change_seconds):
			found.append("preview %d of connector %d: %s" % [index, preview.connector, problem])
	return found


## Every value of the assembly in the canonical byte layout, in a fixed order: the problems, the
## course with everything it holds, the placements, the previews and the centreline.
func to_bytes() -> PackedByteArray:
	var writer: CanonicalWriter = CanonicalWriter.new()
	_write(writer, problems)
	_write(writer, course)
	writer.write_s32(placements.size())
	for placement: SegmentPlacement in placements:
		placement.write_to(writer)
	_write(writer, previews)
	_write(writer, centerline_s)
	_write(writer, centerline_heading_deg)
	return writer.to_bytes()


## The hash of `to_bytes` (`SimHash.hash_bytes`).
func fingerprint() -> int:
	return SimHash.hash_bytes(to_bytes())


## Writes one value with its type: a number, a text, a list with its length, or a resource with
## the name and the value of each of its stored properties in the order of their declaration.
static func _write(writer: CanonicalWriter, value: Variant) -> void:
	var type: int = typeof(value)
	if type == TYPE_OBJECT and value == null:
		type = TYPE_NIL
	writer.write_u8(type)
	if type == TYPE_NIL:
		return
	if type == TYPE_BOOL:
		writer.write_bool(value)
	elif type == TYPE_INT:
		writer.write_s64(value)
	elif type == TYPE_FLOAT:
		writer.write_f64(value)
	elif type == TYPE_STRING or type == TYPE_STRING_NAME:
		writer.write_string(str(value))
	elif type == TYPE_OBJECT:
		var resource: Resource = value as Resource
		for property: Dictionary in resource.get_property_list():
			if (int(property["usage"]) & _STORED) == _STORED:
				writer.write_string(str(property["name"]))
				_write(writer, resource.get(str(property["name"])))
	elif _LIST_TYPES.has(type):
		writer.write_s32(value.size())
		for element: Variant in value:
			_write(writer, element)
	else:
		# A type that no course holds today: its text form, which names every component.
		writer.write_string(var_to_str(value))
