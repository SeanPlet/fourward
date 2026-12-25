class_name FlowThing
extends RefCounted
## Fixture of the flow layer: it may name core and movement (lines 5 and 6); R12 finds race
## (lines 7 and 8), R1 finds the other layers (lines 9 to 11), R2 the engine (lines 12 and 16).
var core_value: CoreType = null
var motion_value: MotionThing = null
var race_value: RaceThing = null
var race_path: String = "res://scripts/race/race_thing.gd"
var hud: HudPanel = null
var session: NetSession = null
var hud_path: String = "res://scripts/ui/hud_panel.gd"
var node: Node = null


func now() -> int:
	return Time.get_ticks_msec() + randi()
