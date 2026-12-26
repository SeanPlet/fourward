extends SceneTree
## Writes the skill opportunities of the stress course (task 02-phase02-performance; docs/
## BENCHMARKING.md section 16.13):
##   tools/dev/godot --headless -s res://tests/benchmark/write_stress_opportunities.gd
## The rules are those of the greybox course (tests/flow/opportunity_author.gd; docs/FLOW_SYSTEM.md
## section 14.2), with one exclusion of this course: a proxy on a tick schedule (the cars of the
## train) moves, and an opportunity holds fixed places on the route, so it is no opportunity. The
## file is resources/maps/stress_corridor_opportunities.tres, which
## resources/maps/stress_corridor_course.tres refers to; the course has no marked launch. The tool
## prints one line per proxy and exits non-zero if the file cannot be written or does not load
## back equal to the rules. tests/benchmark/test_bench_flow_corridor.gd compares the file with the
## rules on every run.

const Author := preload("res://tests/flow/opportunity_author.gd")

const COURSE_PATH: String = "res://resources/maps/stress_corridor_course.tres"
const SET_PATH: String = "res://resources/maps/stress_corridor_opportunities.tres"
const REASON_SCHEDULED: String = ("moving proxy (a car of the train on its tick schedule): an "
		+ "opportunity holds fixed places on the route")


## The opportunities of the stress course: those of the rules, without the scheduled proxies.
static func derive(course: RaceCourse) -> Array[SkillOpportunity]:
	var scheduled: Dictionary[int, bool] = scheduled_ids(course)
	var found: Array[SkillOpportunity] = []
	for opportunity: SkillOpportunity in Author.derive(course):
		if not scheduled.has(opportunity.id):
			found.append(opportunity)
	return found


## Every proxy of the stress course that is no opportunity, with the reason.
static func excluded(course: RaceCourse) -> Dictionary[int, String]:
	var found: Dictionary[int, String] = Author.excluded(course)
	for proxy_id: int in scheduled_ids(course):
		found[proxy_id] = REASON_SCHEDULED
	return found


static func scheduled_ids(course: RaceCourse) -> Dictionary[int, bool]:
	var found: Dictionary[int, bool] = {}
	for proxy: CollisionProxy in course.build_proxies():
		if proxy.schedule != null:
			found[proxy.id] = true
	return found


func _initialize() -> void:
	var course: RaceCourse = load(COURSE_PATH) as RaceCourse
	if course == null:
		printerr("OPPORTUNITIES_FAIL the course %s does not load" % COURSE_PATH)
		quit(1)
		return
	var opportunities: Array[SkillOpportunity] = derive(course)
	var not_opportunities: Dictionary[int, String] = excluded(course)
	for opportunity: SkillOpportunity in opportunities:
		print("OPPORTUNITY id=%d action=%s lanes=%s targets=%s approach_s=%s clearance_s=%s"
				% [opportunity.id, SkillActionValidator.OUTCOMES[opportunity.action],
				opportunity.lanes, opportunity.target_lanes, opportunity.approach_s,
				opportunity.clearance_s])
	for proxy_id: int in not_opportunities:
		print("NOT_AN_OPPORTUNITY id=%d reason=%s" % [proxy_id, not_opportunities[proxy_id]])
	var file: FileAccess = FileAccess.open(SET_PATH, FileAccess.WRITE)
	if file == null:
		printerr("OPPORTUNITIES_FAIL cannot write %s" % SET_PATH)
		quit(1)
		return
	file.store_string(Author.set_text(course.course_id, opportunities))
	file.close()
	var written: SkillOpportunitySet = (ResourceLoader.load(SET_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as SkillOpportunitySet)
	var problems: PackedStringArray = PackedStringArray()
	if written == null or written.opportunities.size() != opportunities.size():
		problems.append("the file does not load back with %d opportunities" % opportunities.size())
	else:
		for index: int in opportunities.size():
			for difference: String in Author.differences(opportunities[index],
					written.opportunities[index]):
				problems.append("opportunity %d: %s" % [opportunities[index].id, difference])
	for problem: String in problems:
		printerr("OPPORTUNITIES_FAIL %s" % problem)
	print("OPPORTUNITIES_SUMMARY opportunities=%d not_opportunities=%d proxies=%d file=%s"
			% [opportunities.size(), not_opportunities.size(), course.build_proxies().size(),
			SET_PATH])
	quit(0 if problems.is_empty() else 1)
