class_name SegmentRegistry
extends Resource
## The segment templates that courses are assembled from (03 "Segment data and assembly";
## docs/TRACK_SEGMENT_GUIDE.md section 5; docs/TECHNICAL_PLAN.md TD-060): each
## `TrackSegmentDefinition` once, found by its id. Data: resources/maps/segments/registry.tres
## names the template files; a caller loads that one file and hands the registry to
## `TrackAssembler` (the simulation layer loads nothing itself). No node, no clock, no random
## source.

## The templates, in the order in which they were added: the district order of 03 in the data.
@export var definitions: Array[TrackSegmentDefinition] = []


## Adds a template. Returns why it was refused, or an empty text if it was added: a registry
## holds every id once.
func add(definition: TrackSegmentDefinition) -> String:
	if definition == null:
		return "a registry holds definitions, not an empty entry"
	if definition.id == &"":
		return "a definition needs an id"
	if has_id(definition.id):
		return "duplicate id: the registry already holds the segment '%s'" % definition.id
	definitions.append(definition)
	return ""


func has_id(id: StringName) -> bool:
	return find(id) != null


## The template with this id (the first one, in a registry with `problems`), or null.
func find(id: StringName) -> TrackSegmentDefinition:
	for definition: TrackSegmentDefinition in definitions:
		if definition != null and definition.id == id:
			return definition
	return null


## The ids of the templates, in the order of `definitions`.
func ids() -> Array[StringName]:
	var found: Array[StringName] = []
	for definition: TrackSegmentDefinition in definitions:
		if definition != null:
			found.append(definition.id)
	return found


## Reasons why the registry cannot be used, for lanes of `lane_width_m`: an empty entry, an id
## that stands twice, a neighbour in `allowed_next` that the registry does not hold, and the
## problems of every template. Empty when it can.
func problems(lane_width_m: float) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[StringName, bool] = _listed_ids(found)
	for definition: TrackSegmentDefinition in definitions:
		if definition == null:
			continue
		found.append_array(_neighbour_problems(definition, seen))
		for problem: String in definition.problems(lane_width_m):
			found.append("segment '%s': %s" % [definition.id, problem])
	return found


## The reasons of `problems` that lie in the registry itself and in no template: an empty entry, an
## id that stands twice (`find` returns the first of the two) and a neighbour that the registry does
## not hold. `TrackAssembler` lists them among the problems of every assembly, so that a broken
## registry file yields no course; the problems of a template are named with the template.
func entry_problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[StringName, bool] = _listed_ids(found)
	for definition: TrackSegmentDefinition in definitions:
		if definition != null:
			found.append_array(_neighbour_problems(definition, seen))
	return found


## The ids that the registry holds; `found` gets the empty entries and the ids that stand twice.
func _listed_ids(found: PackedStringArray) -> Dictionary[StringName, bool]:
	var seen: Dictionary[StringName, bool] = {}
	for index: int in definitions.size():
		var definition: TrackSegmentDefinition = definitions[index]
		if definition == null:
			found.append("entry %d of the registry is empty" % index)
			continue
		if seen.has(definition.id):
			found.append("duplicate id: the segment '%s' stands twice in the registry"
					% definition.id)
		seen[definition.id] = true
	return seen


## The neighbours of a template that are none of the ids `seen`.
func _neighbour_problems(definition: TrackSegmentDefinition,
		seen: Dictionary[StringName, bool]) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for neighbour: StringName in definition.allowed_next:
		if not seen.has(neighbour):
			found.append("unknown neighbour: the segment '%s' allows '%s', which the registry"
					% [definition.id, neighbour] + " does not hold")
	return found
