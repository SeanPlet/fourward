class_name RacerEffectsConfig
extends Resource
## Tunables of the FLOW effects of a racer (task 02-flow-hud-feedback; docs/TECHNICAL_PLAN.md
## TD-053; 01 "HUD and audiovisual feedback", "Powerstep", "Boost and Overdrive"). Data:
## assets/effects/racer_effects.tres. Every value is a plan value: the pack names the effects
## and asks for fixed caps (09: "cap effects"), not numbers. Nothing here reaches the simulation
## (layer rule R7). Times are seconds of drawn race time; lengths are metres.
##
## The colours are names of the palette of the theme (`UiTheme.PALETTE_NAMES`), so the effects
## and the HUD share one palette: the tier colours of 01 (Powerstep blue, Hyperstep purple, Gold
## Step gold) are the cyan, purple and yellow of 08 section 3.

const CONFIG_PATH: String = "res://assets/effects/racer_effects.tres"
## The three tiers of the Powerstep chain (FLOW_SYSTEM section 15.4).
const TIER_COUNT: int = 3
## Three pips, one per tier (01: "small optional three-pip feedback").
const PIP_COUNT: int = 3
## The largest cap that `problems` accepts for one effect.
const CAP_MAX: int = 256

@export_group("Caps")
## Sparks alive at once, of all tiers together.
@export var spark_cap: int = 24
## Sparks alive at once with reduced effects: the sparks show the charge, so a few stay.
@export var reduced_spark_cap: int = 6
## Segments of the motion trail alive at once (skid, mini-turbo, boost, Overdrive).
@export var trail_cap: int = 20
## Segments of the accent band of an Overdrive alive at once.
@export var accent_cap: int = 20

@export_group("Sparks")
## Sparks per second while a skid runs, and while a chain holds its charge without a skid.
@export var spark_rate_hz: float = 60.0
@export var spark_idle_rate_hz: float = 12.0
## How long a spark lives.
@export var spark_seconds: float = 0.3
## How fast a spark leaves the shoe, and the share of the gravity of the world that pulls it.
@export var spark_speed_mps: float = 2.4
@export var spark_gravity_mps2: float = 6.0
## The edge of a spark, and how far above the ground the shoe throws it.
@export var spark_size_m: float = 0.09
@export var shoe_height_m: float = 0.08
## How far the two shoes stand from the middle of the racer.
@export var shoe_offset_m: float = 0.16

@export_group("Trails")
## One segment per this much drawn time while a trail source runs.
@export var trail_interval_seconds: float = 0.033
## How long a segment lives, fading out.
@export var trail_seconds: float = 0.4
## The width of one streak, the gap between the two streaks of the shoes, and their height above
## the ground (they lie flat, below the racer in the picture, and cover no hazard ahead).
@export var trail_width_m: float = 0.12
@export var trail_spacing_m: float = 0.32
@export var trail_height_m: float = 0.03
## The accent band of an Overdrive: wider than the gold streaks, beneath them.
@export var accent_width_m: float = 0.7
@export var accent_height_m: float = 0.02

@export_group("Pips")
## The three pips stand in a row across, this far behind the heels, at this height.
@export var pip_size_m: float = 0.14
@export var pip_spacing_m: float = 0.24
@export var pip_behind_m: float = 0.55
@export var pip_height_m: float = 0.12

@export_group("Colours")
## The palette names of the tiers 1 to 3, of a boost, of an Overdrive, and of an unlit pip.
@export var tier_colors: Array[StringName] = [&"cyan", &"purple", &"yellow"]
@export var boost_color: StringName = &"cyan"
@export var overdrive_color: StringName = &"yellow"
@export var unlit_color: StringName = &"secondary"

## The sparks of a rail grind (task 03-traversal-feedback; TD-064): they leave the shoes on the rail
## while the racer grinds, a pink star each (pitch page 7: pink sparks at the shoe on the rail), in
## a pool of their own. They live `spark_seconds` and fall by `spark_gravity_mps2`, as the sparks
## of the tiers (one material draws both). The values here are the shipped ones: no data file
## sets them (assets/effects/racer_effects.tres and the benchmark effects keep these defaults).
@export_group("Grind sparks")
## Grind sparks alive at once, and with reduced effects.
@export var grind_spark_cap: int = 16
@export var reduced_grind_spark_cap: int = 4
## Grind sparks per second while the racer grinds.
@export var grind_spark_rate_hz: float = 40.0
## How fast a grind spark leaves the rail, its size, and how far above the rail it is born.
@export var grind_spark_speed_mps: float = 3.0
@export var grind_spark_size_m: float = 0.12
@export var grind_spark_height_m: float = 0.03
@export var grind_spark_color: StringName = &"pink"


static func load_default() -> RacerEffectsConfig:
	return load(CONFIG_PATH) as RacerEffectsConfig


## The cap of the sparks with or without reduced effects.
func spark_cap_for(reduced: bool) -> int:
	return reduced_spark_cap if reduced else spark_cap


## The cap of the grind sparks with or without reduced effects.
func grind_spark_cap_for(reduced: bool) -> int:
	return reduced_grind_spark_cap if reduced else grind_spark_cap


## Reasons why no effect can run on these values. Empty when one can.
func problems() -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var caps: Dictionary[String, int] = {
		"spark_cap": spark_cap, "reduced_spark_cap": reduced_spark_cap, "trail_cap": trail_cap,
		"accent_cap": accent_cap, "grind_spark_cap": grind_spark_cap,
		"reduced_grind_spark_cap": reduced_grind_spark_cap,
	}
	for cap_name: String in caps:
		if caps[cap_name] < 1 or caps[cap_name] > CAP_MAX:
			found.append("%s must be 1 to %d" % [cap_name, CAP_MAX])
	if reduced_spark_cap > spark_cap:
		found.append("reduced_spark_cap must not exceed spark_cap")
	if reduced_grind_spark_cap > grind_spark_cap:
		found.append("reduced_grind_spark_cap must not exceed grind_spark_cap")
	var positive: Dictionary[String, float] = {
		"spark_rate_hz": spark_rate_hz, "spark_idle_rate_hz": spark_idle_rate_hz,
		"spark_seconds": spark_seconds, "spark_size_m": spark_size_m,
		"trail_interval_seconds": trail_interval_seconds, "trail_seconds": trail_seconds,
		"trail_width_m": trail_width_m, "accent_width_m": accent_width_m,
		"pip_size_m": pip_size_m, "grind_spark_rate_hz": grind_spark_rate_hz,
		"grind_spark_size_m": grind_spark_size_m,
	}
	for value_name: String in positive:
		if not is_finite(positive[value_name]) or positive[value_name] <= 0.0:
			found.append("%s must be a positive number" % value_name)
	var others: Dictionary[String, float] = {
		"spark_speed_mps": spark_speed_mps, "spark_gravity_mps2": spark_gravity_mps2,
		"shoe_height_m": shoe_height_m, "shoe_offset_m": shoe_offset_m,
		"trail_spacing_m": trail_spacing_m, "trail_height_m": trail_height_m,
		"accent_height_m": accent_height_m, "pip_spacing_m": pip_spacing_m,
		"pip_behind_m": pip_behind_m, "pip_height_m": pip_height_m,
		"grind_spark_speed_mps": grind_spark_speed_mps,
		"grind_spark_height_m": grind_spark_height_m,
	}
	for value_name: String in others:
		if not is_finite(others[value_name]) or others[value_name] < 0.0:
			found.append("%s must be a number of at least 0" % value_name)
	if tier_colors.size() != TIER_COUNT:
		found.append("tier_colors must name %d colours" % TIER_COUNT)
	var names: Array[StringName] = tier_colors.duplicate()
	names.append_array([boost_color, overdrive_color, unlit_color, grind_spark_color])
	for color_name: StringName in names:
		if not UiTheme.PALETTE_NAMES.has(color_name):
			found.append("%s is no colour of the palette of the theme" % color_name)
	return found
