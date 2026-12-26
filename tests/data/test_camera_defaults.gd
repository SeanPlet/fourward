extends "res://tests/harness/suite.gd"
## The starting values of `FollowCameraConfig`, each compared with the document that gives it
## (docs/TECHNICAL_PLAN.md TD-007). The script default and the value of the data file
## resources/camera/follow_camera_config.tres are both compared, and every `fragment` must
## stand in its `file`, so a citation cannot go stale unnoticed.
##
## MASTER section 6 gives the four pack values as ranges to start in, not as numbers: the row
## of a pack value cites the range, `RANGES` holds it, and the number that was chosen inside
## it is recorded in TD-038 (`CHOSEN`). A pack value may leave its range only with a new entry
## in the technical plan, which then changes this table. Plan values are tunables that the
## camera needs and the pack does not give; TD-038 records them, and a later task that tunes
## one changes this table and that entry together.

const DefaultTable := preload("res://tests/data/default_table.gd")

const DATA_PATH: String = "res://resources/camera/follow_camera_config.tres"
const PACK_MASTER: String = "res://Fourward_Development_Pack_V5_3/MASTER_PROMPT.md"
const PLAN: String = "res://docs/TECHNICAL_PLAN.md"
const MASTER_6: String = "MASTER section 6"
const PACK_GROUP: String = "Pack values"
const PLAN_GROUP: String = "not pack values"

const ROWS: Array[Dictionary] = [
	{"property": "distance_behind_m", "value": 7.2, "file": PACK_MASTER, "clause": MASTER_6,
		"fragment": "Start 7–9m behind", "group": PACK_GROUP},
	{"property": "height_above_m", "value": 4.5, "file": PACK_MASTER, "clause": MASTER_6,
		"fragment": "4–5m above", "group": PACK_GROUP},
	{"property": "vertical_fov_degrees", "value": 62.0, "file": PACK_MASTER, "clause": MASTER_6,
		"fragment": "vertical FOV about 60–65°", "group": PACK_GROUP},
	{"property": "pitch_down_degrees", "value": 15.5, "file": PACK_MASTER, "clause": MASTER_6,
		"fragment": "downward pitch 15–22°", "group": PACK_GROUP},
	{"property": "lateral_follow_share", "value": 0.7, "file": PLAN, "clause": "TD-038",
		"fragment": "| `lateral_follow_share` | 0.7 |", "group": PLAN_GROUP},
	{"property": "lateral_rate", "value": 20.0, "file": PLAN, "clause": "TD-038",
		"fragment": "| `lateral_rate` | 20 per second |", "group": PLAN_GROUP},
	{"property": "jump_follow_share", "value": 0.35, "file": PLAN, "clause": "TD-038",
		"fragment": "| `jump_follow_share` | 0.35 |", "group": PLAN_GROUP},
	{"property": "slide_drop_m", "value": 0.06, "file": PLAN, "clause": "TD-038",
		"fragment": "| `slide_drop_m` | 0.06 m |", "group": PLAN_GROUP},
	{"property": "vertical_rate", "value": 10.0, "file": PLAN, "clause": "TD-038",
		"fragment": "| `vertical_rate` | 10 per second |", "group": PLAN_GROUP},
	{"property": "placement_lateral_speed_mps", "value": 40.0, "file": PLAN, "clause": "TD-038",
		"fragment": "| `placement_lateral_speed_mps` | 40 m/s |", "group": PLAN_GROUP},
	{"property": "focus_height_m", "value": 1.5, "file": PLAN, "clause": "TD-038",
		"fragment": "| `focus_height_m` | 1.5 m |", "group": PLAN_GROUP},
	{"property": "avoidance_radius_m", "value": 0.3, "file": PLAN, "clause": "TD-038",
		"fragment": "| `avoidance_radius_m` | 0.3 m |", "group": PLAN_GROUP},
	{"property": "avoidance_release_rate", "value": 4.0, "file": PLAN, "clause": "TD-038",
		"fragment": "| `avoidance_release_rate` | 4 per second |", "group": PLAN_GROUP},
	{"property": "collision_mask", "value": 2, "file": PLAN, "clause": "TD-038",
		"fragment": "| `collision_mask` | 2 |", "group": PLAN_GROUP},
	{"property": "boost_fov_degrees", "value": 1.5, "file": PLAN, "clause": "TD-052",
		"fragment": "| `boost_fov_degrees` | 1.5 degrees |", "group": PLAN_GROUP},
	{"property": "overdrive_fov_degrees", "value": 3.0, "file": PLAN, "clause": "TD-052",
		"fragment": "| `overdrive_fov_degrees` | 3.0 degrees |", "group": PLAN_GROUP},
	{"property": "fov_rate", "value": 6.0, "file": PLAN, "clause": "TD-052",
		"fragment": "| `fov_rate` | 6 per second |", "group": PLAN_GROUP},
	{"property": "shake_amplitude_m", "value": 0.06, "file": PLAN, "clause": "TD-052",
		"fragment": "| `shake_amplitude_m` | 0.06 m |", "group": PLAN_GROUP},
	{"property": "shake_seconds", "value": 0.35, "file": PLAN, "clause": "TD-052",
		"fragment": "| `shake_seconds` | 0.35 s |", "group": PLAN_GROUP},
	{"property": "shake_frequency_hz", "value": 17.0, "file": PLAN, "clause": "TD-052",
		"fragment": "| `shake_frequency_hz` | 17 Hz |", "group": PLAN_GROUP},
	{"property": "shake_vertical_frequency_hz", "value": 23.0, "file": PLAN, "clause": "TD-052",
		"fragment": "| `shake_vertical_frequency_hz` | 23 Hz |", "group": PLAN_GROUP},
]
## The ranges of MASTER section 6 for the four pack values: (least, most).
const RANGES: Dictionary[String, Vector2] = {
	"distance_behind_m": Vector2(7.0, 9.0),
	"height_above_m": Vector2(4.0, 5.0),
	"vertical_fov_degrees": Vector2(60.0, 65.0),
	"pitch_down_degrees": Vector2(15.0, 22.0),
}
## The rows of TD-038 that record the numbers chosen inside those ranges.
const CHOSEN: Array[Dictionary] = [
	{"property": "distance_behind_m", "file": PLAN,
		"fragment": "| `distance_behind_m` | 7.2 m |"},
	{"property": "height_above_m", "file": PLAN, "fragment": "| `height_above_m` | 4.5 m |"},
	{"property": "vertical_fov_degrees", "file": PLAN,
		"fragment": "| `vertical_fov_degrees` | 62 degrees |"},
	{"property": "pitch_down_degrees", "file": PLAN,
		"fragment": "| `pitch_down_degrees` | 15.5 degrees |"},
]


func test_the_table_is_well_formed() -> void:
	check_eq(DefaultTable.table_problems(ROWS), PackedStringArray(), "problems of the table")
	check_eq(ROWS.size(), 21, "rows")


func test_every_script_default_is_the_cited_value() -> void:
	check_eq(DefaultTable.value_problems(FollowCameraConfig.new(), ROWS), PackedStringArray(),
			"defaults of the script that differ from the table")


func test_the_data_file_holds_the_cited_values() -> void:
	var data: FollowCameraConfig = load(DATA_PATH) as FollowCameraConfig
	if not check_not_null(data, "%s is a FollowCameraConfig" % DATA_PATH):
		return
	check_eq(DefaultTable.value_problems(data, ROWS), PackedStringArray(),
			"values of the data file that differ from the table")
	check_eq(DefaultTable.explicit_value_problems(DATA_PATH, ROWS), PackedStringArray(),
			"values that the data file does not write")
	check_eq(FollowCamera.CONFIG_PATH, DATA_PATH, "the file that the game loads")


func test_every_exported_value_has_a_row_in_its_group() -> void:
	check_eq(DefaultTable.coverage_problems(FollowCameraConfig.new(), ROWS), PackedStringArray(),
			"exported properties and rows that do not match")


func test_every_cited_fragment_stands_in_its_source() -> void:
	check_eq(DefaultTable.citation_problems(ROWS), PackedStringArray(),
			"citations that were not found")
	check_eq(DefaultTable.citation_problems(CHOSEN), PackedStringArray(),
			"chosen pack values that TD-038 does not record")


func test_the_pack_values_are_the_four_of_master_6_and_lie_inside_their_ranges() -> void:
	var pack_rows: PackedStringArray = PackedStringArray()
	for row: Dictionary in ROWS:
		if row["group"] != PACK_GROUP:
			check_eq(row["file"], PLAN, "%s, a plan value, cites the technical plan"
					% row["property"])
			continue
		var property: String = row["property"]
		pack_rows.append(property)
		check_eq(row["file"], PACK_MASTER, "%s cites MASTER" % property)
		if check(RANGES.has(property), "%s has a range" % property):
			var value: float = row["value"]
			check(value >= RANGES[property].x and value <= RANGES[property].y,
					"%s is %s, MASTER 6 gives %s to %s" % [property, value, RANGES[property].x,
					RANGES[property].y])
	check_eq(pack_rows, PackedStringArray(["distance_behind_m", "height_above_m",
			"vertical_fov_degrees", "pitch_down_degrees"]), "pack values")
	check_eq(CHOSEN.size(), pack_rows.size(), "rows of the chosen numbers")


func test_the_values_can_run_a_camera_and_wrong_values_are_named() -> void:
	check_eq(FollowCameraConfig.new().problems(), PackedStringArray(), "problems of the defaults")
	var data: FollowCameraConfig = load(DATA_PATH) as FollowCameraConfig
	if check_not_null(data, "the data file loads"):
		check_eq(data.problems(), PackedStringArray(), "problems of the data file")
	var wrong: Dictionary[String, Variant] = {
		"distance_behind_m": 0.0, "height_above_m": -1.0, "vertical_fov_degrees": 180.0,
		"pitch_down_degrees": 90.0, "lateral_follow_share": 1.5, "lateral_rate": 0.0,
		"jump_follow_share": -0.1, "slide_drop_m": -0.01, "vertical_rate": NAN,
		"placement_lateral_speed_mps": 0.0, "focus_height_m": -1.0, "avoidance_radius_m": 0.0,
		"avoidance_release_rate": INF, "collision_mask": 0, "boost_fov_degrees": -1.0,
		"overdrive_fov_degrees": -1.0, "fov_rate": 0.0, "shake_amplitude_m": -0.1,
		"shake_seconds": 0.0, "shake_frequency_hz": 0.0, "shake_vertical_frequency_hz": 0.0,
	}
	check_eq(wrong.size(), ROWS.size(), "one wrong value per exported value")
	for property: String in wrong:
		var config: FollowCameraConfig = FollowCameraConfig.new()
		config.set(property, wrong[property])
		var problems: PackedStringArray = config.problems()
		check(problems.size() == 1 and problems[0].contains(property),
				"%s = %s is refused by name: %s" % [property, wrong[property], str(problems)])
