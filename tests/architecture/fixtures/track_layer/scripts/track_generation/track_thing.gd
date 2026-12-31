class_name TrackThing
extends RefCounted
## Fixture of the track generation layer: it may name race and the folders before it (lines 5
## and 6); R2 finds the engine, the clock and the unseeded random call (lines 7 and 11).
var race_value: RaceThing = null
var race_path: String = "res://scripts/race/race_thing.gd"
var node: Node = null


func now() -> int:
	return Time.get_ticks_msec() + randi()
