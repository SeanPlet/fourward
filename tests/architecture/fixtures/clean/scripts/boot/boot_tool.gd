class_name BootTool
extends Node
## Fixture: a tools script may use everything, the other layers included.

var panel: HudPanel = null
var session: CleanSession = null
var started_msec: int = Time.get_ticks_msec()
