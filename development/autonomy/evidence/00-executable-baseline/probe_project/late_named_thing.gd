class_name ProbeLateThing
extends RefCounted
## Global class added AFTER the first import of the probe project (evidence only, not game code).
## It shows what a "-s" run sees when a class_name script is newer than the class cache.
## It also uses its own class name inside itself (type hint and constructor call).


static func marker() -> String:
	return "late-class-name-alive"


static func make() -> ProbeLateThing:
	return ProbeLateThing.new()


func instance_marker() -> String:
	return "late-instance-alive"
