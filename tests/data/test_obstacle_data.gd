extends "res://tests/harness/suite.gd"
## The shapes of resources/obstacles/ (docs/TECHNICAL_PLAN.md TD-031): the five collision
## proxies of Phase 01, one for each kind of hazard. Every value of every file is compared
## with a table of this suite, and every row of the table must stand in TD-031, so the data and
## its document cannot drift apart unnoticed.
##
## The shapes are plan values, not pack values: the pack names the hazards (01 "Baseline
## movement": change lane, jump, slide) and gives no sizes. The suite also checks what makes
## each shape the hazard that its tag names, from the tunables of the movement: a jump clears
## the low barricade and nothing else does, a slide clears the overhead sign, only a lane
## change avoids the full blocker, a jump crosses the gap, and the scheduled blocker is no
## faster than the collision suites cover.

const DefaultTable := preload("res://tests/data/default_table.gd")

const FOLDER: String = "res://resources/obstacles/"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
## The proposed rate and the recorded alternative (docs/TECHNICAL_PLAN.md TD-002 item 7).
const RATES: PackedInt32Array = [60, 120]
## The fastest proxy that tests/movement/test_no_tunnelling.gd moves against a racer.
const FASTEST_PROXY_MPS: float = 30.0
## The five shapes stand this far apart in the field that the suite builds from them.
const SPACING: float = 40.0
## Seconds times the tick rate may miss a whole number by a rounding error, in ticks.
const WHOLE_TICK_TOLERANCE: float = 0.000000001

## One row per file: its id, its tags, and its box as the low and the high value along the
## route, across it and above it, in metres. The box of a gap has no height.
const SHAPES: Array[Dictionary] = [
	{"file": "low_barricade.tres", "id": 1, "tags": ["low"],
		"box": [-0.2, 0.2, -1.0, 1.0, 0.0, 0.6], "scheduled": false},
	{"file": "overhead_sign.tres", "id": 2, "tags": ["overhead"],
		"box": [-0.2, 0.2, -1.0, 1.0, 1.0, 3.0], "scheduled": false},
	{"file": "full_blocker.tres", "id": 3, "tags": ["blocks"],
		"box": [-0.5, 0.5, -1.0, 1.0, 0.0, 3.0], "scheduled": false},
	{"file": "gap.tres", "id": 4, "tags": ["gap"],
		"box": [-2.5, 2.5, -1.1, 1.1, 0.0, 0.0], "scheduled": false},
	{"file": "scheduled_blocker.tres", "id": 5, "tags": ["blocks", "major"],
		"box": [-0.5, 0.5, -1.0, 1.0, 0.0, 3.0], "scheduled": true},
]
## The schedule of the one shape that moves, as a table of `DefaultTable`.
const SCHEDULE_FILE: String = "scheduled_blocker.tres"
const SCHEDULE_ROWS: Array[Dictionary] = [
	{"property": "start_seconds", "value": 0.5, "file": PLAN, "clause": "TD-031",
		"fragment": "| `start_seconds` | 0.5 s |", "group": ""},
	{"property": "travel_seconds", "value": 2.0, "file": PLAN, "clause": "TD-031",
		"fragment": "| `travel_seconds` | 2.0 s |", "group": ""},
	{"property": "delta_s", "value": -24.0, "file": PLAN, "clause": "TD-031",
		"fragment": "| `delta_s` | -24.0 m |", "group": ""},
	{"property": "delta_lateral", "value": 0.0, "file": PLAN, "clause": "TD-031",
		"fragment": "| `delta_lateral` | 0.0 m |", "group": ""},
	{"property": "delta_height", "value": 0.0, "file": PLAN, "clause": "TD-031",
		"fragment": "| `delta_height` | 0.0 m |", "group": ""},
	{"property": "returns", "value": true, "file": PLAN, "clause": "TD-031",
		"fragment": "| `returns` | true |", "group": ""},
]


func test_the_folder_holds_exactly_the_shapes_of_the_table() -> void:
	var in_folder: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(FOLDER):
		if file.ends_with(".tres"):
			in_folder.append(file)
	in_folder.sort()
	var in_table: PackedStringArray = PackedStringArray()
	var ids: PackedInt32Array = PackedInt32Array()
	for shape: Dictionary in SHAPES:
		in_table.append(shape["file"])
		ids.append(shape["id"])
	in_table.sort()
	check_eq(in_folder, in_table, "data files of %s" % FOLDER)
	check_eq(ids, PackedInt32Array([1, 2, 3, 4, 5]), "ids of the shapes")


func test_every_shape_holds_the_values_of_its_row() -> void:
	for shape: Dictionary in SHAPES:
		var file: String = shape["file"]
		var proxy: CollisionProxy = load_shape(file)
		if not check_not_null(proxy, "%s is a CollisionProxy" % file):
			continue
		check_eq(proxy.id, int(shape["id"]), "id of %s" % file)
		check_eq(proxy.route_id, 0, "route of %s" % file)
		var tags: PackedStringArray = PackedStringArray()
		for tag: StringName in proxy.tags:
			tags.append(String(tag))
		check_eq(tags, PackedStringArray(shape["tags"]), "tags of %s" % file)
		check_eq(bounds_of(proxy), PackedFloat64Array(shape["box"]), "box of %s" % file)
		check_eq(proxy.schedule != null, bool(shape["scheduled"]), "%s has a schedule" % file)
		check_eq(proxy.problems(), PackedStringArray(), "problems of %s" % file)


func test_every_row_stands_in_the_technical_plan() -> void:
	var plan: String = DefaultTable.single_spaced(FileAccess.get_file_as_string(PLAN))
	check(not plan.is_empty(), "%s is read" % PLAN)
	for shape: Dictionary in SHAPES:
		var row: String = row_text(shape)
		check(plan.contains(row), "'%s' stands in %s" % [row, PLAN])


func test_every_file_writes_every_value() -> void:
	# A data file that left a value out would take it from the script default.
	for shape: Dictionary in SHAPES:
		var file: String = shape["file"]
		var proxy: CollisionProxy = load_shape(file)
		if proxy == null:
			continue
		var lines: PackedStringArray = FileAccess.get_file_as_string(FOLDER + file).split("\n")
		var exported: Dictionary[String, String] = DefaultTable.exported_properties(proxy)
		check_eq(exported.size(), 10, "exported properties of a proxy")
		for property: String in exported:
			if property == "schedule" and not bool(shape["scheduled"]):
				continue
			var written: bool = false
			for line: String in lines:
				if line.begins_with("%s = " % property):
					written = true
					break
			check(written, "%s writes %s" % [file, property])


func test_the_schedule_of_the_scheduled_blocker_holds_the_values_of_its_table() -> void:
	check_eq(DefaultTable.table_problems(SCHEDULE_ROWS), PackedStringArray(),
			"problems of the table")
	var proxy: CollisionProxy = load_shape(SCHEDULE_FILE)
	if not check(proxy != null and proxy.schedule != null, "%s has a schedule" % SCHEDULE_FILE):
		return
	var schedule: ProxySchedule = proxy.schedule
	check_eq(DefaultTable.value_problems(schedule, SCHEDULE_ROWS), PackedStringArray(),
			"values of the schedule that differ from the table")
	check_eq(DefaultTable.coverage_problems(schedule, SCHEDULE_ROWS), PackedStringArray(),
			"exported properties and rows that do not match")
	check_eq(DefaultTable.citation_problems(SCHEDULE_ROWS), PackedStringArray(),
			"citations that were not found")
	check_eq(DefaultTable.explicit_value_problems(FOLDER + SCHEDULE_FILE, SCHEDULE_ROWS),
			PackedStringArray(), "values that the data file does not write")
	check_eq(schedule.problems(), PackedStringArray(), "problems of the schedule")


func test_the_schedule_is_whole_ticks_and_one_straight_way_at_both_rates() -> void:
	var proxy: CollisionProxy = load_shape(SCHEDULE_FILE)
	if not check(proxy != null and proxy.schedule != null, "%s has a schedule" % SCHEDULE_FILE):
		return
	var schedule: ProxySchedule = proxy.schedule
	var speed: float = absf(schedule.delta_s) / schedule.travel_seconds
	check(speed > 0.0 and speed <= FASTEST_PROXY_MPS, "speed of the schedule: %s m/s" % speed)
	check(schedule.delta_s < 0.0, "the blocker comes towards the racers")
	check(schedule.returns, "the blocker goes back and forth")
	for rate: int in RATES:
		var simulation: SimulationConfig = simulation_at(rate)
		var note: String = "at %d ticks per second" % rate
		var start: int = schedule.start_tick(simulation)
		var way: int = schedule.travel_ticks(simulation)
		check_eq(start, simulation.seconds_to_ticks(schedule.start_seconds),
				"tick of the start, %s" % note)
		check_eq(way, simulation.seconds_to_ticks(schedule.travel_seconds),
				"ticks of one way, %s" % note)
		# In these data the seconds are whole ticks, so the speed in ticks is the authored one.
		check_near(schedule.start_seconds * float(rate), float(start), WHOLE_TICK_TOLERANCE,
				"the start is a whole tick, %s" % note)
		check_near(schedule.travel_seconds * float(rate), float(way), WHOLE_TICK_TOLERANCE,
				"one way is whole ticks, %s" % note)
		var field: HazardField = HazardField.new([proxy], simulation)
		check_eq(field.problems(), PackedStringArray(), "problems of the field, %s" % note)
		var authored: PackedFloat64Array = bounds_of(proxy)
		var displaced: PackedFloat64Array = bounds_of(proxy)
		displaced[HazardField.S_MIN] += schedule.delta_s
		displaced[HazardField.S_MAX] += schedule.delta_s
		check_eq(field.box_at(0, 0), authored, "box at the first tick, %s" % note)
		check_eq(field.box_at(0, start), authored, "box when the motion starts, %s" % note)
		check_eq(field.box_at(0, start + way), displaced, "box after one way, %s" % note)
		check_eq(field.box_at(0, start + 2 * way), authored, "box after the way back, %s"
				% note)
		check_eq(field.box_at(0, start + 3 * way), displaced, "box after the third way, %s"
				% note)
		var halfway: float = field.bound_at(0, HazardField.S_MIN, start + (way >> 1))
		check_eq(halfway, proxy.s_min + 0.5 * schedule.delta_s, "near face at half the way, %s"
				% note)


func test_the_shapes_are_the_hazards_that_their_tags_name() -> void:
	var config: MovementConfig = load(MOVEMENT_CONFIG_PATH) as MovementConfig
	if not check_not_null(config, "the movement tunables load"):
		return
	var speeds: PackedFloat64Array = [config.base_speed_mps, config.speed_cap_mps]
	var low: CollisionProxy = load_shape("low_barricade.tres")
	var overhead: CollisionProxy = load_shape("overhead_sign.tres")
	var blocker: CollisionProxy = load_shape("full_blocker.tres")
	var gap: CollisionProxy = load_shape("gap.tres")
	var scheduled: CollisionProxy = load_shape(SCHEDULE_FILE)
	if low == null or overhead == null or blocker == null or gap == null or scheduled == null:
		fail("a shape does not load")
		return
	# Low barricade: it stands on the ground, a slide does not pass under it, and at the base
	# speed and at the speed cap a jump is above it for longer than the racer needs to pass
	# it, by at least the jump buffer of the pack.
	check_eq(low.height_min, 0.0, "the low barricade stands on the ground")
	check(low.height_max < config.jump_apex_m, "the low barricade is lower than a jump")
	var above_seconds: float = (config.jump_air_seconds
			* sqrt(1.0 - low.height_max / config.jump_apex_m))
	for speed: float in speeds:
		var pass_seconds: float = (low.s_max - low.s_min + config.racer_length_m) / speed
		check(above_seconds - pass_seconds >= config.jump_buffer_seconds,
				"time to start a jump over the low barricade at %s m/s: %s s"
				% [speed, above_seconds - pass_seconds])
	# Overhead sign: a sliding racer passes under it, a standing one does not, no jump goes
	# over it, and at the base speed one slide lasts longer than the way under it, by at
	# least the slide buffer.
	check(overhead.height_min >= config.sliding_height_m,
			"a sliding racer passes under the overhead sign")
	check(overhead.height_min < config.standing_height_m,
			"a standing racer does not pass under the overhead sign")
	check(overhead.height_max > config.jump_apex_m, "no jump goes over the overhead sign")
	var under_seconds: float = ((overhead.s_max - overhead.s_min + config.racer_length_m)
			/ config.base_speed_mps)
	check(config.slide_seconds - under_seconds >= config.slide_buffer_seconds,
			"time to start a slide under the overhead sign: %s s"
			% (config.slide_seconds - under_seconds))
	# Full blocker: no slide passes under it and no jump goes over it; it fills the lane it
	# stands in and leaves the lanes beside it free.
	var walls: Array[CollisionProxy] = [blocker, scheduled]
	for wall: CollisionProxy in walls:
		var label: String = "the blocker with the id %d" % wall.id
		check(wall.height_min < config.sliding_height_m, "no slide passes under %s" % label)
		check(wall.height_max > config.jump_apex_m, "no jump goes over %s" % label)
		check(wall.lateral_min < -0.5 * config.racer_width_m
				and wall.lateral_max > 0.5 * config.racer_width_m,
				"a racer in the lane of %s does not pass beside it" % label)
		check(wall.lateral_max <= config.lane_width_m - 0.5 * config.racer_width_m
				and wall.lateral_min >= -config.lane_width_m + 0.5 * config.racer_width_m,
				"a racer in the centre of the next lane is clear of %s" % label)
	check_eq(bounds_of(scheduled), bounds_of(blocker),
			"the scheduled blocker has the box of the full blocker")
	check(scheduled.is_major() and not blocker.is_major(),
			"the scheduled blocker is the major impact of the two")
	# Gap: it takes the ground of a whole lane, and a jump at the base speed is longer than
	# the gap by at least the way of the jump buffer.
	check(gap.lateral_min <= -0.5 * config.lane_width_m
			and gap.lateral_max >= 0.5 * config.lane_width_m, "the gap is as wide as a lane")
	for speed: float in speeds:
		var spare: float = speed * config.jump_air_seconds - (gap.s_max - gap.s_min)
		check(spare / speed >= config.jump_buffer_seconds,
				"time to start a jump across the gap at %s m/s: %s s" % [speed, spare / speed])


func test_the_five_shapes_make_a_field_without_problems_at_both_rates() -> void:
	var proxies: Array[CollisionProxy] = []
	for shape: Dictionary in SHAPES:
		var proxy: CollisionProxy = load_shape(shape["file"])
		if not check_not_null(proxy, "%s loads" % shape["file"]):
			return
		proxies.append(proxy.placed(proxy.id, SPACING * float(proxies.size() + 1), 0.0))
	for rate: int in RATES:
		var field: HazardField = HazardField.new(proxies, simulation_at(rate))
		var note: String = "at %d ticks per second" % rate
		check_eq(field.problems(), PackedStringArray(), "problems of the field, %s" % note)
		check_eq(field.size(), SHAPES.size(), "proxies of the field, %s" % note)
		for index: int in field.size():
			var shape: Dictionary = SHAPES[index]
			var tags: PackedStringArray = PackedStringArray(shape["tags"])
			check_eq(field.id_at(index), int(shape["id"]), "id of proxy %d, %s" % [index, note])
			check_eq(String(field.kind_tag_at(index)), tags[0], "kind of proxy %d, %s"
					% [index, note])
			check_eq(field.is_gap(index), tags.has("gap"), "proxy %d is a gap, %s"
					% [index, note])
			check_eq(field.is_major(index), tags.has("major"), "proxy %d is major, %s"
					% [index, note])


## The shape of a file of the folder, or null.
func load_shape(file: String) -> CollisionProxy:
	return load(FOLDER + file) as CollisionProxy


func simulation_at(rate: int) -> SimulationConfig:
	var simulation: SimulationConfig = (load(SIMULATION_CONFIG_PATH)
			as SimulationConfig).duplicate() as SimulationConfig
	simulation.ticks_per_second = rate
	return simulation


## The six bounds of a proxy as authored, in the order of `HazardField.S_MIN` to `HEIGHT_MAX`.
func bounds_of(proxy: CollisionProxy) -> PackedFloat64Array:
	return PackedFloat64Array([proxy.s_min, proxy.s_max, proxy.lateral_min, proxy.lateral_max,
			proxy.height_min, proxy.height_max])


## The row of TD-031 for a shape: file, id, tags, and the three ranges of its box.
func row_text(shape: Dictionary) -> String:
	var box: PackedFloat64Array = PackedFloat64Array(shape["box"])
	var tags: PackedStringArray = PackedStringArray()
	for tag: String in shape["tags"]:
		tags.append("`%s`" % tag)
	var height: String = "%s to %s m" % [box[4], box[5]]
	if tags.has("`gap`"):
		height = "not used"
	return "| `%s` | %d | %s | %s to %s m | %s to %s m | %s |" % [shape["file"], shape["id"],
			", ".join(tags), box[0], box[1], box[2], box[3], height]
