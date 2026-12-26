extends "res://tests/harness/suite.gd"
## The screen-space feedback of task 02-flow-hud-feedback on the real HUD scene: the offscreen
## indicators of the rivals (`OffscreenIndicators` and `HudOffscreenMarkers`; MASTER section 6)
## appear only for rivals outside the view, in the colour and with the name of their athlete,
## inside the margin and clear of the corner panels; the speed lines (`HudBoostOverlay`) follow
## the boost of the local racer, never exceed their cap and stay outside the centre corridor at
## 1920x1080, 1280x720 and the ultrawide size; the Overdrive flash is brief and only for the
## local racer; reduced effects and reduced motion take the lines and the flash away.

const RaceKit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const RaceHudSuite := preload("res://tests/ui/test_race_hud.gd")

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720),
		Vector2i(2560, 1080)]
const CENTRE: Rect2 = Rect2(0.25, 0.20, 0.5, 0.6)
const RACER_S: float = 100.0
const LOCAL_SLOT: int = 0
const FRAME_SECONDS: float = 1.0 / 60.0
## The inset of the indicators that the race screen uses.
const INSET: Vector2 = RaceScreen.MARKER_INSET

var _holder: Control = null
var _hud: RaceHud = null
var _config: HudConfig = null
var _roster: HudRoster = null


func set_up() -> void:
	_config = HudConfig.load_default()
	_roster = load(HudRoster.PLACEHOLDER_PATH) as HudRoster
	_holder = Control.new()
	_holder.name = "FeedbackHolder"
	_holder.size = Vector2(1920.0, 1080.0)
	scene_tree().root.add_child(_holder)
	_hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
	_holder.add_child(_hud)
	_hud.configure(load(COURSE_PATH) as RaceCourse, RaceKit.load_simulation(60), _config, _roster,
			FlowKit.config())
	_hud.begin_race(RaceEventBus.new(), LOCAL_SLOT, RaceKit.RACE_ID)


func tear_down() -> void:
	if _holder != null:
		_holder.free()
		_holder = null


func test_an_indicator_appears_only_for_a_rival_outside_the_view() -> void:
	var course: RaceCourse = load(COURSE_PATH) as RaceCourse
	var config: FollowCameraConfig = load(FollowCamera.CONFIG_PATH) as FollowCameraConfig
	var model: FollowCameraModel = FollowCameraModel.new(config, course)
	var checked: int = 0
	var shown: int = 0
	var behind: int = 0
	for racer_lane: int in [0, 2, 4]:
		model.reset()
		model.advance(0, RACER_S, course.lane_center(racer_lane), 0.0, 0.0, false, 0.0)
		var camera: Transform3D = model.get_transform()
		for aspect: float in [16.0 / 9.0, 64.0 / 27.0]:
			for ahead: int in range(-40, 121, 4):
				for lane: int in course.lane_count:
					var point: Vector3 = course.to_world(0, RACER_S + float(ahead),
							course.lane_center(lane), RaceScreen.MARKER_HEIGHT_M)
					var placement: OffscreenIndicators.Placement = OffscreenIndicators.locate(
							camera, model.get_fov(), aspect, point, INSET)
					var inside: bool = ViewProjection.is_inside(ViewProjection.place_from(camera,
							model.get_fov(), aspect, point))
					checked += 1
					if not check(placement.shown != inside, "lane %d, %d m ahead, aspect %.2f: "
							% [lane, ahead, aspect] + "shown %s, inside %s" % [placement.shown,
							inside]):
						return
					if not placement.shown:
						continue
					shown += 1
					if placement.behind:
						behind += 1
					# On the rectangle `INSET` from the edges, and pointing out of the picture.
					var position: Vector2 = placement.position
					var on_edge: bool = (absf(position.x - INSET.x) < 0.0001
							or absf(position.x - (1.0 - INSET.x)) < 0.0001
							or absf(position.y - INSET.y) < 0.0001
							or absf(position.y - (1.0 - INSET.y)) < 0.0001)
					check(on_edge and not CENTRE.has_point(position)
							and is_equal_approx(placement.direction.length(), 1.0),
							"lane %d, %d m ahead: the indicator stands at %s" % [lane, ahead,
							position])
	check(checked > 0 and shown > 0 and behind > 0 and shown < checked,
			"%d places, %d outside the view, %d behind the camera" % [checked, shown, behind])


func test_the_markers_show_the_rivals_outside_in_their_colours_clear_of_the_panels() -> void:
	for window: Vector2i in WINDOW_SIZES:
		var canvas: Vector2 = RaceHudSuite.canvas_size_for(window)
		_holder.size = canvas
		await wait_frames(2)
		var note: String = "window %dx%d" % [window.x, window.y]
		var markers: HudOffscreenMarkers = _hud.get_markers()
		# Slot 1 in the view; slots 2 and 3 outside: behind, and beyond the left edge.
		var placements: Array[OffscreenIndicators.Placement] = [
			OffscreenIndicators.Placement.new(), _placement(Vector2(0.62, 1.0 - INSET.y),
			Vector2(0.3, 1.0)), _placement(Vector2(INSET.x, 0.5), Vector2(-1.0, 0.0)),
		]
		var slots: PackedInt32Array = PackedInt32Array([1, 2, 3])
		_hud.show_markers(slots, placements)
		var counts: Dictionary[StringName, int] = _hud.get_assignments()
		var shown: Array[HudOffscreenMarker] = markers.get_shown_markers()
		if not check_eq(shown.size(), 2, "%s: markers shown" % note):
			continue
		check(not markers.get_marker(0).visible, "%s: no marker for the rival in the view" % note)
		var margin: float = float(UiTheme.measure(&"margin"))
		var panels: Array[Control] = [_hud.get_rank_panel(), _hud.get_race_panel(),
				_hud.get_flow_panel(), _hud.get_callouts(), _hud.get_speed_panel()]
		for index: int in [1, 2]:
			var marker: HudOffscreenMarker = markers.get_marker(index)
			check(marker.get_fill() == _roster.color_of(slots[index]),
					"%s: marker %d in the colour of its athlete" % [note, index])
			check_eq(marker.get_name_label().text, _roster.name_of(slots[index]),
					"%s: marker %d names its athlete" % [note, index])
			var box: Rect2 = Rect2(marker.global_position - _holder.global_position, marker.size)
			check(Rect2(Vector2(margin, margin), canvas - 2.0 * Vector2(margin, margin)).encloses(
					box), "%s: marker %d inside the margin: %s" % [note, index, box])
			var share: Vector2 = box.get_center() / canvas
			check(not CENTRE.has_point(share), "%s: marker %d outside the centre at %s"
					% [note, index, share])
			for panel: Control in panels:
				var rect: Rect2 = Rect2(panel.global_position - _holder.global_position, panel.size)
				check(not rect.intersects(box), "%s: marker %d clear of %s" % [note, index,
						panel.name])
		# The same places again: nothing is assigned.
		_hud.show_markers(slots, placements)
		check_eq(_hud.get_assignments(), counts, "%s: the same places assign nothing" % note)
		_check_markers_apart(note, canvas, panels)
		var none: Array[OffscreenIndicators.Placement] = []
		_hud.show_markers(PackedInt32Array(), none)
		check_eq(markers.get_shown_markers().size(), 0, "%s: no rival, no marker" % note)


## Three rivals behind the camera point to nearly one place of the bottom edge (the captures of
## task 02-flow-hud-feedback showed their names on each other): the markers, arrow and name,
## stand apart, inside the margin, outside the centre and clear of the panels.
func _check_markers_apart(note: String, canvas: Vector2, panels: Array[Control]) -> void:
	var bottom: float = 1.0 - INSET.y
	var behind: Array[OffscreenIndicators.Placement] = [
		_placement(Vector2(0.5, bottom), Vector2(0.0, 1.0)),
		_placement(Vector2(0.505, bottom), Vector2(0.02, 1.0)),
		_placement(Vector2(0.495, bottom), Vector2(-0.02, 1.0)),
	]
	_hud.show_markers(PackedInt32Array([1, 2, 3]), behind)
	var markers: HudOffscreenMarkers = _hud.get_markers()
	var margin: Vector2 = Vector2.ONE * float(UiTheme.measure(&"margin"))
	var boxes: Array[Rect2] = []
	for index: int in HudOffscreenMarkers.MARKER_COUNT:
		var marker: HudOffscreenMarker = markers.get_marker(index)
		var label: Label = marker.get_name_label()
		var arrow: Rect2 = Rect2(marker.global_position - _holder.global_position, marker.size)
		var box: Rect2 = arrow.merge(Rect2(label.global_position - _holder.global_position,
				label.size))
		check(marker.visible and Rect2(margin, canvas - 2.0 * margin).encloses(box)
				and not CENTRE.has_point(arrow.get_center() / canvas),
				"%s: marker %d of a rival behind at %s" % [note, index, box])
		for panel: Control in panels:
			check(not Rect2(panel.global_position - _holder.global_position, panel.size).intersects(
					box), "%s: marker %d of a rival behind clear of %s" % [note, index, panel.name])
		for other: Rect2 in boxes:
			check(not other.intersects(box), "%s: marker %d at %s lies on another at %s"
					% [note, index, box, other])
		boxes.append(box)


func test_the_speed_lines_follow_the_boost_stay_capped_and_outside_the_centre() -> void:
	var overlay: HudBoostOverlay = _hud.get_boost_overlay()
	var cap: int = _config.speed_line_count
	check(cap > 0 and cap <= HudConfig.SPEED_LINES_MAX, "the cap %d of the data" % cap)
	for window: Vector2i in WINDOW_SIZES:
		var canvas: Vector2 = RaceHudSuite.canvas_size_for(window)
		_holder.size = canvas
		await wait_frames(2)
		var note: String = "window %dx%d" % [window.x, window.y]
		for kind: BoostState.Kind in [BoostState.Kind.NONE, BoostState.Kind.BOOST,
				BoostState.Kind.OVERDRIVE, BoostState.Kind.NONE]:
			overlay.show_state(_state_with(kind))
			var most: int = 0
			var inside: int = 0
			for frame: int in 120:
				_hud.advance(FRAME_SECONDS)
				var segments: PackedVector2Array = overlay.line_segments()
				most = maxi(most, segments.size() >> 1)
				for point: Vector2 in segments:
					if CENTRE.has_point(point / canvas):
						inside += 1
			await wait_frames(1)
			var running: bool = kind != BoostState.Kind.NONE
			check_eq(overlay.is_running(), running, "%s, kind %d: lines run" % [note, kind])
			check_eq(most, cap if running else 0, "%s, kind %d: most lines" % [note, kind])
			check_eq(overlay.get_drawn_line_count(), cap if running else 0,
					"%s, kind %d: lines of the last draw" % [note, kind])
			check_eq(inside, 0, "%s, kind %d: line points in the centre corridor" % [note, kind])
	# Reduced effects and reduced motion each take the lines away.
	overlay.show_state(_state_with(BoostState.Kind.OVERDRIVE))
	for flag: String in ["effects", "motion"]:
		if flag == "effects":
			_hud.set_reduced_effects(true)
		else:
			_hud.set_reduced_motion(true)
		_hud.advance(FRAME_SECONDS)
		check(overlay.is_reduced() and not overlay.is_running()
				and overlay.line_segments().is_empty(), "no lines with reduced %s" % flag)
		_hud.set_reduced_effects(false)
		_hud.set_reduced_motion(false)
		check(overlay.is_running(), "the lines come back without reduced %s" % flag)


func test_the_overdrive_flash_is_brief_and_only_for_the_local_racer() -> void:
	var overlay: HudBoostOverlay = _hud.get_boost_overlay()
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, LOCAL_SLOT, RaceKit.RACE_ID)
	bus.publish(_event(bus, 1, RaceEvents.OVERDRIVE_STARTED))
	check(not overlay.get_flash().visible, "no flash for the Overdrive of a rival")
	bus.publish(_event(bus, LOCAL_SLOT, RaceEvents.BOOST_STARTED))
	check(not overlay.get_flash().visible, "no flash for a boost")
	bus.publish(_event(bus, LOCAL_SLOT, RaceEvents.OVERDRIVE_STARTED))
	check(overlay.get_flash().visible, "a flash for the Overdrive of the local racer")
	var seconds: float = 0.0
	while overlay.get_flash().visible and seconds < 2.0:
		_hud.advance(FRAME_SECONDS)
		seconds += FRAME_SECONDS
	check(seconds >= _config.flash_seconds - 0.001 and seconds <= _config.flash_seconds
			+ FRAME_SECONDS + 0.001, "the flash lasts %.3f s of %.3f s" % [seconds,
			_config.flash_seconds])
	_hud.set_reduced_effects(true)
	bus.publish(_event(bus, LOCAL_SLOT, RaceEvents.OVERDRIVE_STARTED))
	check(not overlay.get_flash().visible, "no flash with reduced effects")
	_hud.set_reduced_effects(false)
	_hud.set_reduced_motion(true)
	bus.publish(_event(bus, LOCAL_SLOT, RaceEvents.OVERDRIVE_STARTED))
	check(not overlay.get_flash().visible, "no flash with reduced motion")


func test_the_feedback_tunables_are_data_and_checked() -> void:
	check_eq(_config.problems(), PackedStringArray(), "problems of %s" % HudConfig.CONFIG_PATH)
	var wrong: Dictionary[String, Variant] = {
		"speed_line_count": HudConfig.SPEED_LINES_MAX + 1, "speed_line_inner": 0.7,
		"speed_line_outer": 0.5, "speed_line_length": 0.0, "speed_line_seconds": 0.0,
		"boost_line_alpha": 1.5, "overdrive_line_alpha": -0.1, "flash_alpha": 2.0,
		"flash_seconds": HudConfig.FLASH_SECONDS_MAX + 0.1,
	}
	for value_name: String in wrong:
		var broken: HudConfig = _config.duplicate() as HudConfig
		broken.set(value_name, wrong[value_name])
		check(not broken.problems().is_empty(), "%s = %s is refused" % [value_name,
				wrong[value_name]])


func _placement(position: Vector2, direction: Vector2) -> OffscreenIndicators.Placement:
	var placement: OffscreenIndicators.Placement = OffscreenIndicators.Placement.new()
	placement.shown = true
	placement.position = position
	placement.direction = direction.normalized()
	return placement


func _state_with(kind: BoostState.Kind) -> RaceState:
	var state: RaceState = RaceState.new()
	var racer: RacerState = RacerState.new()
	racer.slot = LOCAL_SLOT
	racer.flow.boost.kind = kind
	state.racers.append(racer)
	return state


func _event(bus: RaceEventBus, slot: int, type: StringName) -> RaceEvent:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = bus.last_event_id() + 1
	event.race_id = RaceKit.RACE_ID
	event.type = type
	event.actor_slot = slot
	return event
