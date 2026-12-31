extends SceneTree
## Writes the data of the eight segment templates and of the fixed Phase 03 course from the table
## tests/track_generation/segment_table.gd (docs/TRACK_SEGMENT_GUIDE.md section 7):
##   tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd
## Files: resources/maps/shapes/major_blocker.tres, the eight files of resources/maps/segments/,
## resources/maps/segments/registry.tres and resources/maps/phase03_course.tres. The tool then
## loads the registry and the layout back, assembles the course and each template alone, prints
## one line per segment and exits non-zero if a file cannot be written or an assembly has a
## problem. tests/track_generation/test_segment_registry.gd compares the files with the table on
## every run, so the files are written again only when the table changes.

const Table := preload("res://tests/track_generation/segment_table.gd")


func _initialize() -> void:
	var failures: PackedStringArray = PackedStringArray()
	for folder: String in [Table.SEGMENT_FOLDER, Table.MAJOR_SHAPE_PATH.get_base_dir()]:
		DirAccess.make_dir_recursive_absolute(folder)
	var major: CollisionProxy = Table.major_shape()
	failures.append_array(_save(major, Table.MAJOR_SHAPE_PATH))
	var shapes: Array[CollisionProxy] = Table.load_shapes(major)
	var movement: MovementConfig = load(Table.MOVEMENT_CONFIG_PATH) as MovementConfig
	var registry: SegmentRegistry = SegmentRegistry.new()
	for definition: TrackSegmentDefinition in Table.build_all(shapes, movement.base_speed_mps):
		failures.append_array(_save(definition, Table.SEGMENT_FOLDER + Table.FILES[definition.id]))
		var refused: String = registry.add(definition)
		if refused != "":
			failures.append(refused)
	failures.append_array(_save(registry, Table.REGISTRY_PATH))
	failures.append_array(_save(Table.build_layout(shapes), Table.LAYOUT_PATH))
	if failures.is_empty():
		failures.append_array(_check())
	for failure: String in failures:
		printerr("SEGMENTS_FAIL %s" % failure)
	print("SEGMENTS_SUMMARY segments=%d failures=%d registry=%s layout=%s" % [
			registry.definitions.size(), failures.size(), Table.REGISTRY_PATH, Table.LAYOUT_PATH])
	quit(0 if failures.is_empty() else 1)


## Saves a resource and gives it the path of its file, so that a file written after it refers to
## it instead of holding a copy.
func _save(resource: Resource, path: String) -> PackedStringArray:
	var error: Error = ResourceSaver.save(resource, path)
	if error != OK:
		return PackedStringArray(["cannot write %s: error %d" % [path, error]])
	resource.take_over_path(path)
	return PackedStringArray()


## Loads the written files back and assembles the course and every template alone.
func _check() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var registry: SegmentRegistry = (ResourceLoader.load(Table.REGISTRY_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as SegmentRegistry)
	var layout: SegmentCourseLayout = (ResourceLoader.load(Table.LAYOUT_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as SegmentCourseLayout)
	if registry == null or layout == null:
		found.append("the registry or the layout does not load back")
		return found
	for problem: String in registry.problems(layout.lane_width_m):
		found.append("registry: %s" % problem)
	var assembly: CourseAssembly = TrackAssembler.assemble(layout, registry)
	for problem: String in assembly.problems:
		found.append("course: %s" % problem)
	if assembly.course != null:
		var course: RaceCourse = assembly.course
		print("SEGMENTS_COURSE id=%s length_m=%s finish_s=%s checkpoints=%s routes=%d proxies=%d"
				% [course.course_id, course.route_length_m, course.finish_s, course.checkpoints,
				course.route_count(), course.build_proxies().size()]
				+ " connectors=%d rails=%d transfers=%d anchors=%d opportunities=%d launches=%d"
				% [course.connectors.size(), course.rails.size(), course.rail_transfers.size(),
				course.anchors.size(), course.opportunity_set.opportunities.size(),
				course.opportunity_set.launches.size()]
				+ " fingerprint=%s" % SimHash.to_hex(assembly.fingerprint()))
		for placement: SegmentPlacement in assembly.placements:
			print("SEGMENTS_PLACED position=%d id=%s routes=%s start_s=%s first_stage=%d origin=%s"
					% [placement.position, placement.segment_id, placement.route_ids,
					placement.start_s, placement.first_stage, placement.entrance.origin])
	for id: StringName in registry.ids():
		var alone: CourseAssembly = TrackAssembler.assemble_alone(id, layout, registry)
		for problem: String in alone.problems:
			found.append("%s alone: %s" % [id, problem])
		if alone.course != null:
			print("SEGMENTS_ALONE id=%s course=%s finish_s=%s routes=%d proxies=%d fingerprint=%s"
					% [id, alone.course.course_id, alone.course.finish_s,
					alone.course.route_count(), alone.course.build_proxies().size(),
					SimHash.to_hex(alone.fingerprint())])
	return found
