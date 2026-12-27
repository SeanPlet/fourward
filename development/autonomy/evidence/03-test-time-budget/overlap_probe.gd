extends SceneTree
## Evidence probe of task 03-test-time-budget (not a suite). Compares, at the end of every tick,
## the written-out `overlapped` of tests/movement/test_recovery.gd with the function as it was
## before (`old_overlapped` below, the code of HEAD: `Kit.volume`, `Kit.own_box`,
## `Kit.footprint_holds`, `Kit.boxes_overlap`), on the courses of the suite at both rates: the
## plain case of each recovery, the trains of every travel time, the fast train and the course of
## the two racers, each with presses that change lanes, jump and slide.
##     tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/overlap_probe.gd

const Suite := preload("res://tests/movement/test_recovery.gd")
const Fixture := preload("res://tests/movement/movement_fixture.gd")
const Kit := preload("res://tests/movement/hazard_kit.gd")


func _initialize() -> void:
	_main()


func _main() -> void:
	await process_frame
	var suite: Suite = Suite.new()
	var ticks: int = 0
	var differing: int = 0
	var overlapping: int = 0
	var gap_ticks: int = 0
	for rate: int in Fixture.RATES:
		var courses: Array[Dictionary] = []
		for kind: int in Suite.KINDS:
			var fx: Fixture = Fixture.new(rate)
			courses.append({"fx": fx, "proxies": [suite.basic_proxy(fx, kind)]})
		for travel: float in Suite.TRAIN_TRAVEL_SECONDS:
			var fx: Fixture = Fixture.new(rate)
			var half_track: float = 0.5 * float(fx.params.lane_count) * fx.config.lane_width_m
			var tags: Array[StringName] = [Suite.BLOCKS]
			var made: Dictionary = suite.returning_blocker(fx, travel, Suite.TRAIN_LENGTH,
					-half_track, half_track, tags)
			courses.append({"fx": fx, "proxies": [made["proxy"]]})
		var pair: Fixture = Fixture.new(rate)
		courses.append({"fx": pair, "proxies": suite.pair_course(pair)})
		for course: Dictionary in courses:
			var fx: Fixture = course["fx"]
			var proxies: Array[CollisionProxy] = Kit.listed(course["proxies"])
			fx.set_proxies(proxies)
			var presses: PackedInt32Array = [InputFrame.LANE_LEFT, InputFrame.JUMP,
					InputFrame.SLIDE, InputFrame.LANE_RIGHT, 0, 0, 0, 0]
			for tick: int in suite.quiet_ticks(fx):
				var pressed: int = presses[(tick / 7) % presses.size()] if tick % 7 == 0 else 0
				fx.step(pressed)
				var new_count: int = suite.overlapped(fx, proxies)
				var old_count: int = old_overlapped(fx, proxies)
				ticks += 1
				if new_count != old_count:
					differing += 1
				if old_count > 0:
					overlapping += 1
				for proxy: CollisionProxy in proxies:
					if proxy.has_tag(Suite.TAG_GAP) and old_count > 0:
						gap_ticks += 1
	print("OVERLAP_PROBE ticks=%d differing_ticks=%d ticks_with_an_overlap=%d gap_course_overlap_ticks=%d"
			% [ticks, differing, overlapping, gap_ticks])
	quit(0 if differing == 0 else 1)


## `overlapped` of tests/movement/test_recovery.gd at HEAD (1706b89).
func old_overlapped(fx: Fixture, proxies: Array[CollisionProxy]) -> int:
	var racer: PackedFloat64Array = Kit.volume([fx.state.s, fx.state.lateral, fx.state.height],
			fx.params, fx.state.low_profile)
	var count: int = 0
	for proxy: CollisionProxy in proxies:
		var box: PackedFloat64Array = Kit.own_box(proxy, fx.simulation, fx.tick)
		if proxy.has_tag(Suite.TAG_GAP):
			if Kit.footprint_holds(box, fx.state.s, fx.state.lateral):
				count += 1
		elif Kit.boxes_overlap(racer, box):
			count += 1
	return count
