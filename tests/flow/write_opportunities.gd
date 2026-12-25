extends SceneTree
## Writes the skill opportunities of the greybox course (docs/FLOW_SYSTEM.md section 14.2):
##   tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd
## The rules are those of tests/flow/opportunity_author.gd; the file is
## resources/maps/greybox_opportunities.tres, which resources/maps/greybox_course.tres refers to.
## The tool prints one line per proxy and exits non-zero if the file cannot be written or does not
## load back equal to the rules. tests/flow/test_skill_opportunities.gd compares the file with the
## rules on every run, so the file is written again only when the course or the rules change.

const Author := preload("res://tests/flow/opportunity_author.gd")

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"


func _initialize() -> void:
	var course: RaceCourse = load(COURSE_PATH) as RaceCourse
	if course == null:
		printerr("OPPORTUNITIES_FAIL the course %s does not load" % COURSE_PATH)
		quit(1)
		return
	var opportunities: Array[SkillOpportunity] = Author.derive(course)
	var excluded: Dictionary[int, String] = Author.excluded(course)
	for opportunity: SkillOpportunity in opportunities:
		print("OPPORTUNITY id=%d action=%s lanes=%s targets=%s approach_s=%s clearance_s=%s"
				% [opportunity.id, SkillActionValidator.OUTCOMES[opportunity.action],
				opportunity.lanes, opportunity.target_lanes, opportunity.approach_s,
				opportunity.clearance_s])
	for proxy_id: int in excluded:
		print("NOT_AN_OPPORTUNITY id=%d reason=%s" % [proxy_id, excluded[proxy_id]])
	var file: FileAccess = FileAccess.open(Author.SET_PATH, FileAccess.WRITE)
	if file == null:
		printerr("OPPORTUNITIES_FAIL cannot write %s" % Author.SET_PATH)
		quit(1)
		return
	# The marked launches are authored by hand (TD-050): the file keeps those it holds.
	var launches: Array[LaunchOpportunity] = []
	if course.opportunity_set != null:
		launches = course.opportunity_set.launches
	file.store_string(Author.set_text(course.course_id, opportunities, launches))
	file.close()
	var written: SkillOpportunitySet = (ResourceLoader.load(Author.SET_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as SkillOpportunitySet)
	var problems: PackedStringArray = PackedStringArray()
	if written == null or written.opportunities.size() != opportunities.size():
		problems.append("the file does not load back with %d opportunities" % opportunities.size())
	else:
		for index: int in opportunities.size():
			for difference: String in Author.differences(opportunities[index],
					written.opportunities[index]):
				problems.append("opportunity %d: %s" % [opportunities[index].id, difference])
		if Author.set_text(written.course_id, written.opportunities, written.launches) != (
				Author.set_text(course.course_id, opportunities, launches)):
			problems.append("the launches do not load back as they were written")
	for problem: String in problems:
		printerr("OPPORTUNITIES_FAIL %s" % problem)
	print("OPPORTUNITIES_SUMMARY opportunities=%d not_opportunities=%d proxies=%d launches=%d "
			% [opportunities.size(), excluded.size(), course.build_proxies().size(),
			launches.size()] + "file=%s" % Author.SET_PATH)
	quit(0 if problems.is_empty() else 1)
