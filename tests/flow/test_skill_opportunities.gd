extends "res://tests/harness/suite.gd"
## The skill opportunities of the greybox course (01 "Perfect actions"; docs/FLOW_SYSTEM.md section
## 14.2; TD-048): resources/maps/greybox_opportunities.tres is what the authoring rules of
## tests/flow/opportunity_author.gd derive from the course; the ids are unique and pinned; every
## opportunity names an existing proxy, its lanes and a reward group; every hazard of the course
## is an opportunity or stands in docs/FLOW_SYSTEM.md with the reason why it is none; a set with a
## problem is refused by the course; the verdicts that `SkillState` checks are those of the
## validator.

const Kit := preload("res://tests/race/race_kit.gd")
const Author := preload("res://tests/flow/opportunity_author.gd")

const FLOW_SYSTEM_PATH: String = "res://docs/FLOW_SYSTEM.md"
## The ids of the opportunities, pinned: the id of the proxy of each hazard (the write of
## development/autonomy/evidence/02-perfect-dodge-slide/write_opportunities.log). Stable as long
## as the course is: a changed course row is a change of this list on purpose.
const IDS: PackedInt32Array = [
	21, 23, 30, 34, 42, 61, 63, 70, 74, 82, 101, 102, 103, 111, 123, 150, 154, 161, 163, 172,
	191, 193, 202, 210, 212, 214, 230, 231, 233, 234, 242, 261, 263, 270, 274, 282, 291, 293,
	310, 312, 314,
]
const NOT_OPPORTUNITIES: PackedInt32Array = [
	12, 50, 51, 53, 54, 72, 90, 94, 110, 124, 131, 133, 142, 170, 174, 180, 184, 221, 223, 250,
	254, 272, 290, 294, 301, 302, 303, 321, 323,
]


func test_the_data_file_is_what_the_authoring_rules_derive_from_the_course() -> void:
	var course: RaceCourse = Kit.load_course()
	var stored: SkillOpportunitySet = course.opportunity_set
	check(stored != null, "the course refers to its opportunity set")
	if stored == null:
		return
	check_eq(stored.resource_path, Author.SET_PATH, "the set is the data file")
	check_eq(stored.course_id, course.course_id, "the set is authored for the course")
	var derived: Array[SkillOpportunity] = Author.derive(course)
	check_eq(stored.opportunities.size(), derived.size(), "as many opportunities as the rules give")
	for index: int in mini(derived.size(), stored.opportunities.size()):
		check_eq(Author.differences(derived[index], stored.opportunities[index]),
				PackedStringArray(), "opportunity %d equals the rules" % derived[index].id)
	check_eq(stored.problems(_proxy_ids(course), course.lane_count), PackedStringArray(),
			"no problem in the set")
	check_eq(course.problems(), PackedStringArray(), "the course with the set is valid")


func test_ids_are_unique_and_pinned_and_name_a_proxy_and_a_reward_group() -> void:
	var course: RaceCourse = Kit.load_course()
	var proxies: Dictionary[int, CollisionProxy] = {}
	for proxy: CollisionProxy in course.build_proxies():
		proxies[proxy.id] = proxy
	var ids: PackedInt32Array = PackedInt32Array()
	var slides: int = 0
	for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
		var note: String = "opportunity %d" % opportunity.id
		check(not ids.has(opportunity.id), "%s stands once" % note)
		ids.append(opportunity.id)
		check_eq(opportunity.proxy_ids, PackedInt32Array([opportunity.id]), "%s names its proxy"
				% note)
		check(proxies.has(opportunity.id), "%s: the proxy exists" % note)
		check_eq(opportunity.group_id, opportunity.id, "%s: the reward group of its hazard" % note)
		check_eq(opportunity.route_id, 0, "%s: the one route of Phase 02" % note)
		check_eq(opportunity.surfaces, [SkillOpportunity.SURFACE_GROUND], "%s: on the ground"
				% note)
		if not proxies.has(opportunity.id):
			continue
		var proxy: CollisionProxy = proxies[opportunity.id]
		check_eq(opportunity.lanes, PackedInt32Array([opportunity.id % RaceCourse.ROW_ID_STEP]),
				"%s: the lane of its proxy" % note)
		check_eq(opportunity.clearance_s, RaceCourse.reach_end(proxy), "%s: cleared at the end "
				% note + "of the reach of its proxy")
		check_eq(opportunity.approach_s, RaceCourse.reach_start(proxy) - Author.APPROACH_M,
				"%s: live 12 m before the reach of its proxy" % note)
		if opportunity.action == SkillOpportunity.Action.SLIDE:
			slides += 1
			check_eq(proxy.kind_tag(), CollisionProxy.TAG_OVERHEAD, "%s: a sign" % note)
			check_eq(opportunity.target_lanes, PackedInt32Array(), "%s: no direction" % note)
		else:
			check_eq(proxy.kind_tag(), CollisionProxy.TAG_BLOCKS, "%s: a blocker" % note)
			check_eq(opportunity.target_lanes, Author.free_lanes(course, proxy),
					"%s: its free lanes" % note)
	ids.sort()
	check_eq(ids, IDS, "the pinned ids")
	check_eq(slides, 22, "every overhead sign is a slide opportunity")
	check_eq(ids.size() - slides, 19, "the dodge opportunities")


func test_every_hazard_is_an_opportunity_or_listed_with_its_reason() -> void:
	var course: RaceCourse = Kit.load_course()
	var excluded: Dictionary[int, String] = Author.excluded(course)
	var listed: PackedInt32Array = PackedInt32Array(excluded.keys())
	listed.sort()
	check_eq(listed, NOT_OPPORTUNITIES, "the hazards that are no opportunity")
	var document: String = FileAccess.get_file_as_string(FLOW_SYSTEM_PATH)
	for proxy: CollisionProxy in course.build_proxies():
		var is_opportunity: bool = IDS.has(proxy.id)
		check(is_opportunity != excluded.has(proxy.id),
				"proxy %d is an opportunity or excluded, not both" % proxy.id)
		if excluded.has(proxy.id):
			check(document.contains("| %d | %s |" % [proxy.id, excluded[proxy.id]]),
					"docs/FLOW_SYSTEM.md lists proxy %d with its reason" % proxy.id)


func test_the_course_refuses_a_set_with_a_problem() -> void:
	for problem: String in ["an id twice", "a missing proxy", "no lane",
			"a dodge without a direction", "a target lane of the hazard",
			"the clearance before the approach", "a negative reward group", "another surface",
			"another course"]:
		var course: RaceCourse = Kit.load_course()
		var copy: SkillOpportunitySet = SkillOpportunitySet.new()
		copy.course_id = course.opportunity_set.course_id
		for opportunity: SkillOpportunity in course.opportunity_set.opportunities:
			copy.opportunities.append(opportunity.duplicate() as SkillOpportunity)
		_break_set(copy, problem)
		course.opportunity_set = copy
		check(not course.problems().is_empty(), "the course refuses %s" % problem)


## Gives the set one problem. Its first opportunity is the slide 21, its third the dodge 30.
func _break_set(broken: SkillOpportunitySet, problem: String) -> void:
	var slide: SkillOpportunity = broken.opportunities[0]
	var dodge: SkillOpportunity = broken.opportunities[2]
	if problem == "an id twice":
		broken.opportunities.append(slide.duplicate() as SkillOpportunity)
	elif problem == "a missing proxy":
		slide.proxy_ids = PackedInt32Array([999])
	elif problem == "no lane":
		slide.lanes = PackedInt32Array()
	elif problem == "a dodge without a direction":
		dodge.target_lanes = PackedInt32Array()
	elif problem == "a target lane of the hazard":
		dodge.target_lanes = dodge.lanes.duplicate()
	elif problem == "the clearance before the approach":
		slide.clearance_s = slide.approach_s - 1.0
	elif problem == "a negative reward group":
		slide.group_id = -1
	elif problem == "another surface":
		slide.surfaces = [&"wall"]
	elif problem == "another course":
		broken.course_id = &"another_course"


func test_the_verdicts_of_the_skill_state_are_those_of_the_validator() -> void:
	check_eq(SkillState.VERDICT_COUNT, SkillActionValidator.Verdict.size(), "the verdicts")
	check_eq(SkillState.VERDICT_IN_WINDOW, SkillActionValidator.Verdict.IN_WINDOW, "in window")
	check_eq(SkillState.VERDICT_LATE, SkillActionValidator.Verdict.LATE, "late")
	check_eq(SkillOpportunity.ACTION_COUNT, SkillOpportunity.Action.size(), "the actions")
	check_eq(SkillActionValidator.OUTCOMES.size(), SkillOpportunity.ACTION_COUNT, "an outcome each")


func _proxy_ids(course: RaceCourse) -> PackedInt64Array:
	var ids: PackedInt64Array = PackedInt64Array()
	for proxy: CollisionProxy in course.build_proxies():
		ids.append(proxy.id)
	return ids
