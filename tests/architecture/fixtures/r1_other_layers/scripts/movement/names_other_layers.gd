class_name NamesOtherLayers
extends RefCounted
## Fixture: the lines listed in tests/architecture/test_architecture_scan.gd break rule R1.

const HUD_SCENE: String = "res://scenes/ui/hud.tscn"
const HUD_SCRIPT := preload("res://scripts/ui/hud_panel.gd")
const TEST_HELPER: String = "res://tests/movement/gap_ground.gd"
const UNKNOWN: String = "res://scripts/mystery/thing.gd"
const BY_UID: String = "uid://b0fixture0path"
const DATA: String = "res://resources/movement/movement_config.tres"

var panel: HudPanel = null
var tool: BootTool = null
var session: NetSession = null
## A comment may name HudPanel.
var note: String = "and a string may name BootTool"
