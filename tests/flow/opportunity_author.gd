extends RefCounted
## The authoring rules of the skill opportunities of a course (docs/FLOW_SYSTEM.md section 14.2;
## TD-048), shared by the tool that writes resources/maps/greybox_opportunities.tres
## (tests/flow/write_opportunities.gd) and by the data suite that compares the file with them
## (tests/flow/test_skill_opportunities.gd). Bound by path:
## `preload("res://tests/flow/opportunity_author.gd")`.
##
## The table of 01 "Perfect actions" names a perfect dodge (a lane change) and a perfect slide,
## and no perfect jump. So an overhead sign is a slide opportunity; a full blocker, moving or not,
## is a dodge opportunity where a lane beside it in its row is free, with those lanes as its
## direction; every other hazard is listed with the reason why it is none. Each opportunity has
## the id of its proxy, which is also its reward group; it is live from `APPROACH_M` before the
## reach of its proxy, and its clearance boundary is the end of that reach.

## The approach trigger lies this far before the reach of the proxy: 0.67 s at the speed cap of
## 18 m/s, more than the window, a whole lane change and the distance to the last safe initiation
## at every speed of 12 to 18 m/s (WINDOWS.md of the task evidence shows every window inside it).
const APPROACH_M: float = 12.0
const SET_PATH: String = "res://resources/maps/greybox_opportunities.tres"
const REASON_LOW: String = ("low barricade: its authored safe option is a jump, and 01 has no "
		+ "perfect jump")
const REASON_GAP: String = ("gap: its authored safe option is a jump, and 01 has no perfect "
		+ "jump")
const REASON_NO_FREE_LANE: String = ("full blocker without a free lane beside it in its row: "
		+ "no single lane change clears it")


## The opportunities of the course by the rules, in the order of its proxies.
static func derive(course: RaceCourse) -> Array[SkillOpportunity]:
	var found: Array[SkillOpportunity] = []
	for proxy: CollisionProxy in course.build_proxies():
		var lane: int = proxy.id % RaceCourse.ROW_ID_STEP
		var kind: StringName = proxy.kind_tag()
		var opportunity: SkillOpportunity = SkillOpportunity.new()
		if kind == CollisionProxy.TAG_OVERHEAD:
			opportunity.action = SkillOpportunity.Action.SLIDE
		elif kind == CollisionProxy.TAG_BLOCKS and not free_lanes(course, proxy).is_empty():
			opportunity.action = SkillOpportunity.Action.DODGE
			opportunity.target_lanes = free_lanes(course, proxy)
		else:
			continue
		opportunity.id = proxy.id
		opportunity.route_id = proxy.route_id
		opportunity.approach_s = RaceCourse.reach_start(proxy) - APPROACH_M
		opportunity.clearance_s = RaceCourse.reach_end(proxy)
		opportunity.lanes = PackedInt32Array([lane])
		opportunity.proxy_ids = PackedInt32Array([proxy.id])
		opportunity.group_id = proxy.id
		found.append(opportunity)
	return found


## Every proxy of the course that is no opportunity, with the reason.
static func excluded(course: RaceCourse) -> Dictionary[int, String]:
	var found: Dictionary[int, String] = {}
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.is_gap():
			found[proxy.id] = REASON_GAP
		elif proxy.kind_tag() == CollisionProxy.TAG_LOW:
			found[proxy.id] = REASON_LOW
		elif proxy.kind_tag() == CollisionProxy.TAG_BLOCKS and free_lanes(course, proxy).is_empty():
			found[proxy.id] = REASON_NO_FREE_LANE
	return found


## The lanes beside the proxy whose cell in its row is free.
static func free_lanes(course: RaceCourse, proxy: CollisionProxy) -> PackedInt32Array:
	var row: int = proxy.id / RaceCourse.ROW_ID_STEP - 1
	var lane: int = proxy.id % RaceCourse.ROW_ID_STEP
	var cells: String = course.row_cells[row]
	var lanes: PackedInt32Array = PackedInt32Array()
	for side: int in [-1, 1]:
		var beside: int = lane + side
		if beside >= 0 and beside < course.lane_count and cells[beside] == RaceCourse.FREE_CELL:
			lanes.append(beside)
	return lanes


## The text of the data file of a set: one sub-resource per opportunity, with the id of its
## opportunity in its own id, so that writing the same set twice gives the same file. The marked
## launches (TD-050) are authored by hand, not derived: the tool hands over those of the file, and
## each is written as two sub-resources, its ramp and itself, after the opportunities.
static func set_text(course_id: StringName, opportunities: Array[SkillOpportunity],
		launches: Array[LaunchOpportunity] = []) -> String:
	var lines: PackedStringArray = PackedStringArray([
		"[gd_resource type=\"Resource\" script_class=\"SkillOpportunitySet\" format=3]",
		"",
		"[ext_resource type=\"Script\" path=\"res://scripts/flow/skill_opportunity_set.gd\" "
				+ "id=\"1_set\"]",
		"[ext_resource type=\"Script\" path=\"res://scripts/flow/skill_opportunity.gd\" "
				+ "id=\"2_opportunity\"]",
	])
	if not launches.is_empty():
		lines.append("[ext_resource type=\"Script\" "
				+ "path=\"res://scripts/flow/launch_opportunity.gd\" id=\"3_launch\"]")
		lines.append("[ext_resource type=\"Script\" "
				+ "path=\"res://scripts/movement/launch_ramp.gd\" id=\"4_ramp\"]")
	lines.append("")
	var references: PackedStringArray = PackedStringArray()
	for opportunity: SkillOpportunity in opportunities:
		var sub_id: String = "Resource_opportunity_%d" % opportunity.id
		references.append("SubResource(\"%s\")" % sub_id)
		lines.append("[sub_resource type=\"Resource\" id=\"%s\"]" % sub_id)
		lines.append("script = ExtResource(\"2_opportunity\")")
		lines.append("id = %d" % opportunity.id)
		lines.append("action = %d" % opportunity.action)
		lines.append("route_id = %d" % opportunity.route_id)
		lines.append("approach_s = %s" % float_text(opportunity.approach_s))
		lines.append("clearance_s = %s" % float_text(opportunity.clearance_s))
		lines.append("lanes = %s" % int_array_text(opportunity.lanes))
		lines.append("target_lanes = %s" % int_array_text(opportunity.target_lanes))
		lines.append("surfaces = Array[StringName]([&\"%s\"])" % SkillOpportunity.SURFACE_GROUND)
		lines.append("proxy_ids = %s" % int_array_text(opportunity.proxy_ids))
		lines.append("group_id = %d" % opportunity.group_id)
		lines.append("")
	var launch_references: PackedStringArray = PackedStringArray()
	for launch: LaunchOpportunity in launches:
		var ramp: LaunchRamp = launch.ramp
		lines.append("[sub_resource type=\"Resource\" id=\"Resource_ramp_%d\"]" % ramp.id)
		lines.append("script = ExtResource(\"4_ramp\")")
		lines.append("id = %d" % ramp.id)
		lines.append("route_id = %d" % ramp.route_id)
		lines.append("lanes = %s" % int_array_text(ramp.lanes))
		lines.append("start_s = %s" % float_text(ramp.start_s))
		lines.append("lip_s = %s" % float_text(ramp.lip_s))
		lines.append("lip_height_m = %s" % float_text(ramp.lip_height_m))
		lines.append("launch_speed_mps = %s" % float_text(ramp.launch_speed_mps))
		lines.append("")
		var sub_id: String = "Resource_launch_%d" % ramp.id
		launch_references.append("SubResource(\"%s\")" % sub_id)
		lines.append("[sub_resource type=\"Resource\" id=\"%s\"]" % sub_id)
		lines.append("script = ExtResource(\"3_launch\")")
		lines.append("ramp = SubResource(\"Resource_ramp_%d\")" % ramp.id)
		lines.append("landing_id = %d" % launch.landing_id)
		lines.append("landing_lanes = %s" % int_array_text(launch.landing_lanes))
		lines.append("landing_start_s = %s" % float_text(launch.landing_start_s))
		lines.append("landing_end_s = %s" % float_text(launch.landing_end_s))
		lines.append("trick_offset_seconds = %s" % float_text(launch.trick_offset_seconds))
		lines.append("group_id = %d" % launch.group_id)
		lines.append("")
	lines.append("[resource]")
	lines.append("script = ExtResource(\"1_set\")")
	lines.append("course_id = &\"%s\"" % course_id)
	lines.append("opportunities = Array[ExtResource(\"2_opportunity\")]([%s])"
			% ", ".join(references))
	if not launches.is_empty():
		lines.append("launches = Array[ExtResource(\"3_launch\")]([%s])"
				% ", ".join(launch_references))
	return "\n".join(lines) + "\n"


## A float as the data files write it (the text form of the engine, which reads back exactly).
static func float_text(value: float) -> String:
	return var_to_str(value)


static func int_array_text(values: PackedInt32Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for value: int in values:
		parts.append(str(value))
	return "PackedInt32Array(%s)" % ", ".join(parts)


## How two opportunities differ, as text; empty when every field is equal.
static func differences(expected: SkillOpportunity, actual: SkillOpportunity) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for field: String in ["id", "action", "route_id", "approach_s", "clearance_s", "lanes",
			"target_lanes", "surfaces", "proxy_ids", "group_id"]:
		if expected.get(field) != actual.get(field):
			found.append("%s: %s, the rules give %s" % [field, actual.get(field),
					expected.get(field)])
	return found
