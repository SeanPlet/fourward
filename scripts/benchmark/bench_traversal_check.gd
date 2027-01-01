class_name BenchTraversalCheck
extends RefCounted
## The check of the traversal items of Phase 03 in a run of the stress corridor on a course with
## rails or branches (task 03-phase03-performance; docs/BENCHMARKING.md section 16.15; its rule is
## in the COMMANDS.md of the task's evidence): what the measured frames showed of the pieces of the
## course and the preview arrows, the split of the racers over the routes, the grinds, transfers and
## lean of the racers, the traversal callouts and the draft indicator of the HUD, the traversal cues
## and the FLOW effects at their caps. It reads built nodes and copies of the state and changes
## nothing. `BenchStressActors` feeds it with the frames, ticks and cues of the measured interval.

## The callout kinds of Phase 03 (TD-064), by the names of the record.
const CALLOUT_KINDS: Dictionary = {
	"GRIND": HudCalloutModel.Kind.GRIND, "RAIL_TRANSFER": HudCalloutModel.Kind.RAIL_TRANSFER,
	"ROUTE_TRANSITION": HudCalloutModel.Kind.ROUTE_TRANSITION,
}
## The cues of Phase 03 (task 03-traversal-audio-cues), by their ids.
const CUES: PackedStringArray = [
	"grind_start", "grind_loop", "rail_transfer", "route_transition", "draft_start",
]
## The events counted per racer.
const EVENTS: Dictionary = {
	"grinds": RaceEvents.GRIND_STARTED, "transfers": RaceEvents.TRANSFER_STARTED,
	"drafts": RaceEvents.DRAFT_STARTED,
}
## A racer leans in a frame when its drawn roll is at least this many degrees.
const LEANING_DEG: float = 1.0
## The piece batches that the traversal items add (TD-063); the check needs every one of them that
## the course has in view, and a preview arrow. The batches of route 0 (surface, lines, gates) are
## seen but not judged.
const TRAVERSAL_BATCHES: Array[StringName] = [
	RoutePieces.BATCH_WALLS, RoutePieces.BATCH_DIVIDERS, RoutePieces.BATCH_SUPPORTS,
	RoutePieces.BATCH_RAILS, RoutePieces.BATCH_RAIL_POSTS, RoutePieces.BATCH_TRANSFERS,
	RoutePieces.BATCH_DROPS,
]
## The batches that the course must draw and show besides (the items of the preset
## `stress_traversal`: an elevated branch with supports, a fork and a merge with dividers, rails
## with transfers); a missing one counts as never in view.
const REQUIRED_BATCHES: Array[StringName] = [
	RoutePieces.BATCH_DIVIDERS, RoutePieces.BATCH_SUPPORTS, RoutePieces.BATCH_RAILS,
	RoutePieces.BATCH_RAIL_POSTS, RoutePieces.BATCH_TRANSFERS,
]

## The switches of the run: `track`, `simulation`, `racers`, `flow_effects`, `hud`, `audio`.
var switches: Dictionary = {}
var _slots: PackedInt32Array = PackedInt32Array()
var _frames: int = 0
var _split_frames: int = 0
var _grinding_frames: int = 0
var _leaning_frames: int = 0
var _roll_max_deg: PackedFloat64Array = PackedFloat64Array()
var _target_max_deg: PackedFloat64Array = PackedFloat64Array()
var _routes: Dictionary = {}
var _events: Dictionary = {}
var _callout_frames: Dictionary = {}
var _full_stack_frames: int = 0
var _draft_frames: int = 0
var _cues: Dictionary = {}
var _loop_frames: int = 0
var _view_frames: Dictionary = {}
var _arrow_frames: int = 0


func configure(slots: PackedInt32Array, run_switches: Dictionary) -> void:
	_slots = slots
	switches = run_switches
	_roll_max_deg.resize(slots.size())
	_target_max_deg.resize(slots.size())
	for slot: int in slots:
		_routes[slot] = []
		var counts: Dictionary = {}
		for key: String in EVENTS:
			counts[key] = 0
		_events[slot] = counts
	for kind: String in CALLOUT_KINDS:
		_callout_frames[kind] = 0
	for cue: String in CUES:
		_cues[cue] = 0


## One measured frame, after the camera, the racers, the HUD and the cues took it. Null parts are
## skipped.
func observe_frame(current: RaceState, racers: Array[RacerVisual], camera: Camera3D,
		hud: RaceHud, audio: AudioManager, visuals: CourseVisuals, previews: int) -> void:
	_frames += 1
	var off_route_0: int = 0
	var grinding: int = 0
	for racer: RacerState in current.racers:
		off_route_0 += 1 if racer.motion.route_id != 0 else 0
		grinding += 1 if racer.motion.mode == MotionState.Mode.GRINDING else 0
		var routes: Array = _routes.get(racer.slot, [])
		if not routes.has(racer.motion.route_id):
			routes.append(racer.motion.route_id)
	var count: int = current.racers.size()
	_split_frames += 1 if count > 1 and off_route_0 * 2 == count else 0
	_grinding_frames += 1 if count > 0 and grinding == count else 0
	var leaning: int = 0
	for index: int in mini(racers.size(), _roll_max_deg.size()):
		var lean: RacerLean = racers[index].get_lean()
		var roll: float = absf(rad_to_deg(lean.get_roll()))
		_roll_max_deg[index] = maxf(_roll_max_deg[index], roll)
		_target_max_deg[index] = maxf(_target_max_deg[index], absf(rad_to_deg(lean.get_target())))
		leaning += 1 if roll >= LEANING_DEG else 0
	_leaning_frames += 1 if not racers.is_empty() and leaning == racers.size() else 0
	if hud != null:
		var model: HudCalloutModel = hud.get_callout_model()
		_full_stack_frames += 1 if model.get_count() >= model.get_capacity() else 0
		for kind: String in CALLOUT_KINDS:
			for row: int in model.get_count():
				if model.get_kind(row) == int(CALLOUT_KINDS[kind]):
					_callout_frames[kind] = int(_callout_frames[kind]) + 1
					break
		_draft_frames += 1 if hud.get_draft_indicator().is_shown() else 0
	if audio != null and audio.is_loop_playing():
		_loop_frames += 1
	if visuals != null and visuals.route_pieces() != null and camera != null:
		_observe_view(camera, visuals, previews)


func _observe_view(camera: Camera3D, visuals: CourseVisuals, previews: int) -> void:
	var planes: Array[Plane] = camera.get_frustum()
	var inside: Vector3 = camera.global_position - camera.global_basis.z * (camera.near + 1.0)
	for batch: StringName in visuals.route_pieces().batches():
		var node: MeshInstance3D = visuals.piece_node(batch)
		if node != null and node.mesh != null and box_in_view(planes, inside,
				node.global_transform * node.get_aabb()):
			_view_frames[String(batch)] = int(_view_frames.get(String(batch), 0)) + 1
		elif not _view_frames.has(String(batch)):
			_view_frames[String(batch)] = 0
	var arrow_seen: bool = false
	for preview: int in previews:
		for lane: int in visuals.get_course().lane_count:
			var arrow: MeshInstance3D = visuals.arrow_node(preview, lane)
			if arrow != null and arrow.mesh != null and box_in_view(planes, inside,
					arrow.global_transform * arrow.get_aabb()):
				arrow_seen = true
	_arrow_frames += 1 if arrow_seen else 0


## A confirmed event of a tick of the measured interval.
func observe_event(event: RaceEvent) -> void:
	var counts: Dictionary = _events.get(event.actor_slot, {})
	for key: String in EVENTS:
		if not counts.is_empty() and event.type == EVENTS[key]:
			counts[key] = int(counts[key]) + 1


## A cue played inside the measured interval.
func observe_cue(cue_id: StringName) -> void:
	if _cues.has(String(cue_id)):
		_cues[String(cue_id)] = int(_cues[String(cue_id)]) + 1


## True if a world box may be drawn by a camera with these frustum planes: for each plane the box
## has a corner on the side of `inside` (a point just ahead of the camera). A box outside one plane
## is outside the view; one that meets every half space is counted as in view.
static func box_in_view(planes: Array[Plane], inside: Vector3, box: AABB) -> bool:
	for plane: Plane in planes:
		var side: float = 1.0 if plane.distance_to(inside) >= 0.0 else -1.0
		var normal: Vector3 = plane.normal * side
		var corner: Vector3 = box.position + Vector3(box.size.x if normal.x > 0.0 else 0.0,
				box.size.y if normal.y > 0.0 else 0.0, box.size.z if normal.z > 0.0 else 0.0)
		if plane.distance_to(corner) * side < 0.0:
			return false
	return true


## The record: per item whether it applies to the switches of the run, what was seen and whether it
## holds; `holds` is true when every item that applies holds. `effects` is the `effects` part of
## `BenchStressActors.flow_effects_record` (empty without the FLOW effects).
func record(effects: Dictionary, local_slot: int) -> Dictionary:
	var simulation: bool = bool(switches.get("simulation", false))
	var flow: bool = bool(switches.get("flow_effects", false)) and simulation
	var items: Dictionary = {}
	var track: bool = bool(switches.get("track", false))
	var all_in_view: bool = true
	for batch: String in _view_frames:
		if TRAVERSAL_BATCHES.has(StringName(batch)):
			all_in_view = all_in_view and int(_view_frames[batch]) > 0
	var missing: PackedStringArray = PackedStringArray()
	for batch: StringName in REQUIRED_BATCHES:
		if int(_view_frames.get(String(batch), 0)) <= 0:
			missing.append(String(batch))
	all_in_view = all_in_view and missing.is_empty()
	items["pieces_in_view"] = _item(track, all_in_view, {
		"measured_frames_per_batch": _view_frames.duplicate(),
		"required_batches_never_in_view": missing})
	# The arrows stand before the fork, where the camera of the race is only at the start of the
	# measured interval; without the simulation the stand-ins run at 18 m/s from the end of the
	# countdown and their camera is past the arrows by then.
	items["preview_arrows_in_view"] = _item(track and simulation, _arrow_frames > 0, {
		"measured_frames_with_a_preview_arrow": _arrow_frames})
	var routes_good: bool = _split_frames > 0
	items["route_split"] = _item(simulation, routes_good, {
		"measured_frames_two_and_two": _split_frames, "routes_per_slot": _routes.duplicate(true)})
	var every_racer: bool = not _slots.is_empty()
	for slot: int in _slots:
		var counts: Dictionary = _events[slot]
		every_racer = every_racer and int(counts["grinds"]) > 0 and int(counts["transfers"]) > 0
	items["four_grinding"] = _item(simulation, _grinding_frames > 0 and every_racer, {
		"measured_frames_all_grinding": _grinding_frames,
		"events_per_slot": _events.duplicate(true)})
	var lean_good: bool = _leaning_frames > 0
	for index: int in _target_max_deg.size():
		lean_good = lean_good and is_equal_approx(_target_max_deg[index], RacerLean.MAX_LEAN_DEG)
	items["lean"] = _item(simulation and bool(switches.get("racers", false)), lean_good, {
		"measured_frames_all_leaning": _leaning_frames, "roll_max_deg": _rounded(_roll_max_deg),
		"target_max_deg": _rounded(_target_max_deg), "cap_deg": RacerLean.MAX_LEAN_DEG,
		"leaning_deg": LEANING_DEG})
	var at_cap: int = 0
	for part: String in effects:
		var effect: Dictionary = effects[part]
		at_cap += 1 if bool(effect.get("at_cap", false)) and int(effect.get(
				"measured_frames_at_cap_all_racers", 0)) > 0 else 0
	items["effects_at_cap"] = _item(flow, not effects.is_empty() and at_cap == effects.size(), {
		"parts": effects.size(), "parts_at_cap": at_cap})
	var hud_on: bool = flow and bool(switches.get("hud", false))
	var kinds_good: bool = _full_stack_frames > 0
	for kind: String in CALLOUT_KINDS:
		kinds_good = kinds_good and int(_callout_frames[kind]) > 0
	items["callouts"] = _item(hud_on, kinds_good, {
		"measured_frames_per_kind": _callout_frames.duplicate(),
		"measured_frames_full_stack": _full_stack_frames})
	var local: Dictionary = _events.get(local_slot, {})
	var drafted: bool = _draft_frames > 0 and int(local.get("drafts", 0)) > 0
	items["draft_indicator"] = _item(hud_on, drafted, {
		"measured_frames_shown": _draft_frames, "local_slot": local_slot})
	var cues_good: bool = _loop_frames > 0
	for cue: String in CUES:
		var played: bool = int(_cues[cue]) > 0 or (cue == "grind_loop" and _loop_frames > 0)
		cues_good = cues_good and played
	items["cues"] = _item(simulation and bool(switches.get("audio", false)), cues_good, {
		"played_in_measured_interval": _cues.duplicate(),
		"measured_frames_loop_playing": _loop_frames})
	var holds: bool = true
	for key: String in items:
		holds = holds and (not bool(items[key]["applies"]) or bool(items[key]["holds"]))
	return {"measured_frames": _frames, "switches": switches.duplicate(), "items": items,
			"holds": holds}


static func _item(applies: bool, good: bool, seen: Dictionary) -> Dictionary:
	return {"applies": applies, "holds": good if applies else true, "seen": seen}


static func _rounded(values: PackedFloat64Array) -> Array:
	var out: Array = []
	for value: float in values:
		out.append(snappedf(value, 0.001))
	return out
