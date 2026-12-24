class_name HudPanel
extends Node
## Fixture: the lines listed in tests/architecture/test_architecture_scan.gd break rule R9.

const DEBUG_SCENE: String = "res://scenes/debug/debug_panel.tscn"
const BOOT_SCRIPT: String = "res://scripts/boot/boot_tool.gd"
const TEST_ENTRY: String = "res://tests/run_all.gd"
const BY_UID: String = "uid://b0fixture0path"
const OWN_SCENE: String = "res://scenes/ui/hud.tscn"
const DATA: String = "res://resources/ui/theme.tres"

var tool: BootTool = null
var panel: DebugPanel = null
## A comment may name DebugPanel.
var note: String = "and a string may name BootTool"


func leave() -> void:
	get_tree().change_scene_to_file(OWN_SCENE)
