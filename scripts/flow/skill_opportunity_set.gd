class_name SkillOpportunitySet
extends Resource
## The skill opportunities of one course (docs/FLOW_SYSTEM.md sections 14 and 16): authored data
## under resources/maps/, referenced by the course (`RaceCourse.opportunity_set`).

## The course that the opportunities were authored for.
@export var course_id: StringName = &""
@export var opportunities: Array[SkillOpportunity] = []
## The marked launches with their eligible landing surfaces (TD-050): the ramp of each is part of
## the ground of the course, and its trick and its landing are two opportunities.
@export var launches: Array[LaunchOpportunity] = []


## Reasons why a race cannot use the set on a course with these proxy ids and lanes: the problems
## of every opportunity and every launch, an empty entry, an id that stands twice (the ids of the
## opportunities, of the tricks and of the landings are one name space), and a launch whose
## reward group is also the group of a hazard opportunity (a group has one kind) or of another
## launch.
func problems(proxy_ids_of_course: PackedInt64Array, lane_count: int) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var seen: Dictionary[int, bool] = {}
	var groups: Dictionary[int, bool] = {}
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
		groups[opportunity.group_id] = true
	for index: int in launches.size():
		var launch: LaunchOpportunity = launches[index]
		if launch == null:
			found.append("launch entry %d is empty" % index)
			continue
		var trick: int = launch.trick_id()
		for problem: String in launch.problems(lane_count):
			found.append("launch %d: %s" % [trick, problem])
		if launch.ramp == null:
			continue
		for id: int in [trick, launch.landing_id]:
			if seen.has(id):
				found.append("the opportunity id %d stands twice" % id)
			seen[id] = true
		if groups.has(launch.group_id):
			found.append("launch %d: its reward group %d is that of a hazard or another launch"
					% [trick, launch.group_id])
		groups[launch.group_id] = true
	return found
