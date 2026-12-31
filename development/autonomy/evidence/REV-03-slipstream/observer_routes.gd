extends "res://development/autonomy/evidence/REV-03-slipstream/observer_probe.gd"
## Reviewer probe of REV-03-slipstream: the observer of observer_probe.gd on the route fixture
## of tests/race/route_kit.gd only, with roles chosen so that racers on different routes come
## to the same track-local numbers (a slow racer on the main route while a fast one runs on a
## branch, whose positions count from 0 again) and so that a racer drops from the high branch
## above racers on the main route:
##   tools/dev/godot --headless -s
##       res://development/autonomy/evidence/REV-03-slipstream/observer_routes.gd
##       -- --out=<file> [--seeds=<n>]


func _scenarios() -> Array[Dictionary]:
	var own: PackedInt32Array = PackedInt32Array()
	return [
		{"name": "route fixture, two slow and two fast", "course": "routes", "lanes": own,
			"scales": PackedFloat64Array([0.16, 0.2, 1.0, 1.04]), "limit": 30.0, "meter": 0,
			"lane": 0.5, "jump": 0.2, "slide": 0.0, "boost": 0.0, "solo": true, "plain": true},
		{"name": "route fixture, one slow and three fast", "course": "routes", "lanes": own,
			"scales": PackedFloat64Array([1.0, 0.18, 1.02, 1.05]), "limit": 30.0, "meter": 0,
			"lane": 0.7, "jump": 0.1, "slide": 0.0, "boost": 0.0, "solo": true, "plain": true},
		{"name": "route fixture, close pack", "course": "routes", "lanes": own,
			"scales": PackedFloat64Array([1.0, 1.01, 1.02, 1.03]), "limit": 30.0, "meter": 0,
			"lane": 0.6, "jump": 0.3, "slide": 0.0, "boost": 0.0, "solo": true, "plain": true},
	]
