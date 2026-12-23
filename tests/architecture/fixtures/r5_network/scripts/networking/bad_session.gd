class_name BadSession
extends Node
## Fixture: the lines listed in tests/architecture/test_architecture_scan.gd break rule R5.

const HUD_SCRIPT: String = "res://scripts/ui/hud_panel.gd"
const CORE_SCRIPT: String = "res://scripts/core/input_frame.gd"

var panel: HudPanel = null
var tool: BootTool = null
var timer: Timer = null
var peer: ENetMultiplayerPeer = null


func poll() -> int:
	get_tree().quit()
	var _child: Node3D = $Child
	return Time.get_ticks_usec()
