class_name CleanSession
extends RefCounted
## Fixture: a networking script may name simulation classes and an engine networking class;
## its caller passes the time.

const CORE_SCRIPT: String = "res://scripts/core/clean_types.gd"

var types: CleanTypes = null
var peer: ENetMultiplayerPeer = null


func poll(now_usec: int) -> int:
	return now_usec
