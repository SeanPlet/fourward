class_name BenchQualityProfile
extends Resource
## PROVISIONAL quality profile of the benchmark (data: resources/benchmark/quality_<name>.tres;
## docs/TECHNICAL_PLAN.md TD-011 item 4). A profile changes exactly the settings below, at run
## time, and nothing else: four of the root viewport, five of the environment and five of the
## directional shadow. It cannot reach collision, timing or any other simulation value.
## The values are placeholders until task 00-performance-baseline measures them.

const FOLDER: String = "res://resources/benchmark"
const VIEWPORT_SETTINGS: PackedStringArray = [
	"msaa_3d", "screen_space_aa", "use_taa", "use_debanding",
]
const ENVIRONMENT_SETTINGS: PackedStringArray = [
	"ssao_enabled", "ssil_enabled", "sdfgi_enabled", "glow_enabled", "volumetric_fog_enabled",
]
const SHADOW_ATLAS_SETTING: String = "rendering/lights_and_shadows/directional_shadow/size"
const SHADOW_FILTER_SETTING: String = (
		"rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality")

@export var profile_name: String = ""
## Always true in Phase 00: the values are not measured yet.
@export var provisional: bool = true
@export_multiline var description: String = ""

@export_group("Root viewport")
@export var msaa_3d: Viewport.MSAA = Viewport.MSAA_DISABLED
@export var screen_space_aa: Viewport.ScreenSpaceAA = Viewport.SCREEN_SPACE_AA_DISABLED
@export var use_taa: bool = false
@export var use_debanding: bool = false

@export_group("Environment")
@export var ssao_enabled: bool = false
@export var ssil_enabled: bool = false
@export var sdfgi_enabled: bool = false
@export var glow_enabled: bool = false
@export var volumetric_fog_enabled: bool = false

@export_group("Directional shadow")
@export var shadow_enabled: bool = true
@export var shadow_mode: DirectionalLight3D.ShadowMode = DirectionalLight3D.SHADOW_ORTHOGONAL
@export var shadow_max_distance: float = 100.0
@export var shadow_atlas_size: int = 2048
@export var shadow_filter_quality: RenderingServer.ShadowQuality = (
		RenderingServer.SHADOW_QUALITY_HARD)


static func path_of(name_of_profile: String) -> String:
	return "%s/quality_%s.tres" % [FOLDER, name_of_profile]


## The profile with this name, or null if its file does not exist or is not a profile.
static func load_named(name_of_profile: String) -> BenchQualityProfile:
	var path: String = path_of(name_of_profile)
	if not ResourceLoader.exists(path):
		return null
	return load(path) as BenchQualityProfile


## Applies the profile. Returns what was set, read back where the engine offers a getter.
func apply(viewport: Viewport, environment: Environment, sun: DirectionalLight3D) -> Dictionary:
	var applied: Dictionary = {"name": profile_name, "provisional": provisional}
	var viewport_record: Dictionary = {}
	for setting: String in VIEWPORT_SETTINGS:
		viewport.set(setting, get(setting))
		viewport_record[setting] = viewport.get(setting)
	var environment_record: Dictionary = {}
	for setting: String in ENVIRONMENT_SETTINGS:
		environment.set(setting, get(setting))
		environment_record[setting] = environment.get(setting)
	sun.shadow_enabled = shadow_enabled
	sun.directional_shadow_mode = shadow_mode
	sun.directional_shadow_max_distance = shadow_max_distance
	RenderingServer.directional_shadow_atlas_set_size(shadow_atlas_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(shadow_filter_quality)
	applied["viewport"] = viewport_record
	applied["environment"] = environment_record
	applied["directional_shadow"] = {
		"shadow_enabled": sun.shadow_enabled,
		"directional_shadow_mode": sun.directional_shadow_mode,
		"directional_shadow_max_distance": sun.directional_shadow_max_distance,
		"atlas_size": shadow_atlas_size,
		"soft_shadow_filter_quality": shadow_filter_quality,
	}
	return applied


## The viewport values that `apply` and the render scale change, to put back with `restore`.
static func remember(viewport: Viewport) -> Dictionary:
	var remembered: Dictionary = {"scaling_3d_scale": viewport.scaling_3d_scale}
	for setting: String in VIEWPORT_SETTINGS:
		remembered[setting] = viewport.get(setting)
	return remembered


## Puts the remembered viewport values back and the two shadow settings of the rendering server
## to the values of the project settings. For a scene that runs inside another run (tests).
static func restore(viewport: Viewport, remembered: Dictionary) -> void:
	for setting: String in remembered:
		viewport.set(setting, remembered[setting])
	var atlas_size: int = ProjectSettings.get_setting(SHADOW_ATLAS_SETTING, 4096)
	var filter_quality: int = ProjectSettings.get_setting(SHADOW_FILTER_SETTING, 2)
	RenderingServer.directional_shadow_atlas_set_size(atlas_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(
			filter_quality as RenderingServer.ShadowQuality)
