class_name BenchPreset
extends Resource
## Composition preset of the benchmark corridor (data: resources/benchmark/preset_<name>.tres).
##
## Every count is "per view": what the approved pictures show at once
## (docs/ART_ASSET_PLAN.md section 13.4). The harness maps one view to one corridor block of
## `view_length_m` metres (docs/BENCHMARKING.md section 7). The scenery counts are multiplied
## by `--density`; the other values are not.

const FOLDER: String = "res://resources/benchmark"
## The corridors that a preset can select (docs/BENCHMARKING.md sections 7 and 16).
const CORRIDOR_GREYBOX: String = "greybox"
const CORRIDOR_STRESS: String = "stress"
const CORRIDORS: PackedStringArray = [CORRIDOR_GREYBOX, CORRIDOR_STRESS]
## The counts that `--density` multiplies, by property name.
const SCENERY_COUNTS: PackedStringArray = [
	"facade_fronts_per_side", "overhead_structures", "banner_surfaces", "tree_crowns",
	"crowd_spectators", "skyline_towers",
]

@export var preset_name: String = ""
@export_multiline var description: String = ""
## The corridor that the preset builds: `greybox` (Phase 00, section 7) or `stress` (the
## representative stress corridor of Phase 01, section 16).
@export var corridor: String = CORRIDOR_GREYBOX
## Length of corridor that holds the counts of one view.
@export var view_length_m: float = 160.0
## Number of blocks after which the corridor repeats. The camera loops over this length.
@export var loop_blocks: int = 3

@export_group("Scenery per view (multiplied by --density)")
@export var facade_fronts_per_side: int = 0
@export var overhead_structures: int = 0
@export var banner_surfaces: int = 0
@export var tree_crowns: int = 0
@export var crowd_spectators: int = 0
@export var skyline_towers: int = 0

@export_group("Fixed per view")
@export var crowd_groups: int = 2
@export var skyline_depth_layers: int = 2
@export var track_barriers: int = 1
@export var track_ramps: int = 1
@export var track_tokens: int = 1

@export_group("Train and effects")
@export var train_cars: int = 3
@export var fx_trail_particles: int = 48
@export var fx_spark_particles: int = 24
@export var fx_streak_particles: int = 64
## Upper limit of the particles of all emitters together; the emitters are scaled down to it.
@export var fx_particle_cap: int = 512
## Particles of the glow of the token ahead (stress corridor only; the greybox has none).
@export var fx_token_glow_particles: int = 0

@export_group("FLOW (task 02-phase02-performance; stress corridor only)")
## The race of the corridor (`BenchStressRace`); empty: resources/benchmark/stress_race.tres, the
## race of Phase 01.
@export var race_path: String = ""
## The FLOW effects of task 02-flow-hud-feedback on all four racers (sparks, pips, trails, the
## accent of an Overdrive) and the boost field of view and shake of the camera, when `--flow-fx`
## is not given. Off keeps the corridor of Phase 01.
@export var flow_effects: bool = false
## The feedback cues of task 02-flow-audio-cues (`AudioManager`), when `--audio` is not given.
@export var audio_cues: bool = false


static func path_of(name_of_preset: String) -> String:
	return "%s/preset_%s.tres" % [FOLDER, name_of_preset]


## The preset with this name, or null if its file does not exist or is not a preset.
static func load_named(name_of_preset: String) -> BenchPreset:
	var path: String = path_of(name_of_preset)
	if not ResourceLoader.exists(path):
		return null
	return load(path) as BenchPreset


## A scenery count of this preset multiplied by the density, rounded to a whole number.
func scaled(count_name: String, density: float) -> int:
	var base: int = get(count_name)
	return maxi(roundi(float(base) * density), 0)


## The preset as a result file stores it.
func describe() -> Dictionary:
	var record: Dictionary = {
		"name": preset_name, "view_length_m": view_length_m, "loop_blocks": loop_blocks,
	}
	for count_name: String in SCENERY_COUNTS:
		record[count_name] = get(count_name)
	for other: String in [
		"crowd_groups", "skyline_depth_layers", "track_barriers", "track_ramps", "track_tokens",
		"train_cars", "fx_trail_particles", "fx_spark_particles", "fx_streak_particles",
		"fx_particle_cap",
	]:
		record[other] = get(other)
	# Added by task 01-stress-corridor; the greybox presets keep the defaults.
	record["corridor"] = corridor
	record["fx_token_glow_particles"] = fx_token_glow_particles
	# Added by task 02-phase02-performance, for a stress preset only: a greybox record is unchanged.
	if is_stress():
		record["race_path"] = race_path
		record["flow_effects"] = flow_effects
		record["audio_cues"] = audio_cues
	return record


func is_stress() -> bool:
	return corridor == CORRIDOR_STRESS
