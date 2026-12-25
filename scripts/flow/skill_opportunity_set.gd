class_name SkillOpportunitySet
extends Resource
## The skill opportunities of one course (docs/FLOW_SYSTEM.md section 14): authored data under
## resources/maps/, referenced by the course (`RaceCourse.opportunity_set`).

## The course that the opportunities were authored for.
@export var course_id: StringName = &""
@export var opportunities: Array[SkillOpportunity] = []


## Reasons why a race cannot use the set on a course with these proxy ids and lanes: the problems
## of every opportunity, an empty entry, and an id that stands twice.
func problems(proxy_ids_of_course: PackedInt64Array, lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[int, bool] = {}
	for index: int in opportunities.size():
		var opportunity: SkillOpportunity = opportunities[index]
		if opportunity == null:
			found.append("opportunity entry %d is empty" % index)
			continue
		for problem: String in opportunity.problems(proxy_ids_of_course, lane_count):
			found.append("opportunity %d: %s" % [opportunity.id, problem])
		if seen.has(opportunity.id):
			found.append("the opportunity id %d stands twice" % opportunity.id)
		seen[opportunity.id] = true
	return found
