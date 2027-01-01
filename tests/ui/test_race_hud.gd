extends "res://tests/harness/suite.gd"
## The HUD scene of the live race (scenes/ui/race_hud.tscn with scripts/ui/race_hud.gd; task
## 01-hud-shell; 08 section 5): the corner layout at the canvas sizes that the stretch settings
## of project.godot give 1920x1080, 1280x720 and an ultrawide window; the rows of the standings
## and the rank swap; the texts (RACE, never LAP), the hidden module slot and the empty FLOW
## panel; the look taken from the theme; and, over 600 frames of a real race of four racers on
## recorded scripts, nodes that are never rebuilt and texts that are assigned only on frames
## whose source changed.

const COURSE_PATH: String = "res://resources/maps/greybox_course.tres"
const SIMULATION_CONFIG_PATH: String = "res://resources/movement/simulation_config.tres"
const MOVEMENT_CONFIG_PATH: String = "res://resources/movement/movement_config.tres"
const SCRIPT_FOLDER: String = "res://resources/maps/greybox_scripts/"
## The racers of the update test, by slot: slot 0 is hit early and falls back (a rank swap).
const RACE_SCRIPTS: PackedStringArray = ["recovery_minor", "clean_05", "clean_07", "clean_09"]
const LOCAL_SLOT: int = 2
## The window sizes of the layout test (08 section 3; docs/VISUAL_REFERENCE_MAP.md 4.1).
const WINDOW_SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720),
		Vector2i(2560, 1080)]
## The centre corridor that no HUD control may cover, except the countdown before the race.
const CENTRE: Rect2 = Rect2(0.25, 0.20, 0.5, 0.6)
## A name of 24 characters.
const LONG_NAME: String = "MAXIMILIANA-ALEXANDRA XV"
const FRAMES: int = 600
## Ticks stepped by consecutive frames of the update test: frames without a tick are included.
const TICK_PATTERN: PackedInt32Array = [1, 0, 2, 1, 1, 0]
const FRAME_SECONDS: float = 1.0 / 72.0
## The source of every key that the HUD counts during a race, and the keys set only by
## `configure`, `set_roster` and `begin_race`.
const KEY_SOURCES: Dictionary[StringName, String] = {
	&"rank_ordinal": "place", &"rank_of": "count", &"row_order": "ranking",
	&"row_number": "ranking", &"row_visible": "count", &"race": "race", &"time": "time",
	&"progress": "stage", &"speed": "kmh", &"countdown": "countdown", &"end_title": "ended",
	&"end_time": "ended",
}
## The keys of the FLOW panel and of the callouts are checked by tests/ui/test_flow_hud.gd.
const SET_UP_KEYS: Array[StringName] = [&"row_name", &"row_color", &"row_local"]

var _holder: Control = null
var _hud: RaceHud = null
var _course: RaceCourse = null
var _simulation: SimulationConfig = null
var _config: HudConfig = null
var _roster: HudRoster = null


func set_up() -> void:
	_course = load(COURSE_PATH) as RaceCourse
	_simulation = load(SIMULATION_CONFIG_PATH) as SimulationConfig
	_config = HudConfig.load_default()
	_roster = load(HudRoster.PLACEHOLDER_PATH) as HudRoster
	_holder = Control.new()
	_holder.name = "HudHolder"
	_holder.size = Vector2(1920.0, 1080.0)
	scene_tree().root.add_child(_holder)
	_hud = (load(RaceHud.SCENE_PATH) as PackedScene).instantiate() as RaceHud
	_holder.add_child(_hud)
	_hud.configure(_course, _simulation, _config, _roster)


func tear_down() -> void:
	if _holder != null:
		_holder.free()
		_holder = null


func test_the_corner_layout_holds_at_1920x1080_1280x720_and_ultrawide() -> void:
	check_eq(str(ProjectSettings.get_setting("display/window/stretch/mode")), "canvas_items",
			"stretch mode")
	check_eq(str(ProjectSettings.get_setting("display/window/stretch/aspect")), "expand",
			"stretch aspect")
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, LOCAL_SLOT, 1)
	var first_name: String = _roster.name_of(0)
	_hud.set_roster(_roster.with_name(0, LONG_NAME))
	check_eq(LONG_NAME.length(), 24, "the long name has 24 characters")
	check_eq(_roster.name_of(0), first_name, "with_name leaves the roster that it copies")
	check_ne(first_name, LONG_NAME, "the placeholder roster has its own name in slot 0")
	var state: RaceState = _state(4, PackedInt32Array([0, 1, 2, 3]))
	_hud.show_state(state)
	_publish_end(bus, 1)
	for window: Vector2i in WINDOW_SIZES:
		var canvas: Vector2 = canvas_size_for(window)
		_holder.size = canvas
		await wait_frames(2)
		_check_layout(canvas, "window %dx%d, canvas %dx%d" % [window.x, window.y, canvas.x,
				canvas.y])
	# The countdown is the one control in the centre, and only before the race.
	_hud.begin_race(bus, LOCAL_SLOT, 2)
	state.race_id = 2
	state.tick = 0
	state.phase = RaceState.Phase.COUNTDOWN
	_hud.show_state(state)
	await wait_frames(2)
	var countdown: HudCountdown = _hud.get_countdown()
	check(countdown.visible and countdown.text == "3", "the countdown shows 3: %s" % countdown.text)
	var canvas_now: Vector2 = _holder.size
	var centre: Rect2 = Rect2(CENTRE.position * canvas_now, CENTRE.size * canvas_now)
	check(countdown.get_global_rect().intersects(centre), "the countdown stands in the centre")
	check(absf(countdown.get_global_rect().get_center().x - 0.5 * canvas_now.x) <= 1.0,
			"the countdown is centred")
	check(not _hud.get_end_panel().visible, "a new race hides the end panel")


func test_the_rows_follow_the_ranking_for_one_to_four_racers_and_the_local_row_is_lit() -> void:
	var panel: HudRankPanel = _hud.get_rank_panel()
	var heights: Array[float] = []
	for count: int in range(1, 5):
		var ranking: PackedInt32Array = PackedInt32Array()
		for slot: int in count:
			ranking.insert(0, slot)
		var local: int = mini(1, count - 1)
		_hud.begin_race(RaceEventBus.new(), local, count)
		var state: RaceState = _state(count, ranking)
		_hud.show_state(state)
		await wait_frames(1)
		var note: String = "%d racers, ranking %s, local slot %d" % [count, ranking, local]
		check_eq(panel.get_row_order(), ranking, "rows in the order of the ranking, %s" % note)
		check_eq(panel.get_rank_text(), "%s / %d" % [HudFormat.ordinal_text(
				ranking.find(local) + 1), count], "rank plate, %s" % note)
		for slot: int in RaceState.MAX_RACERS:
			var row: HudRankRow = panel.get_row(slot)
			var index: int = ranking.find(slot)
			check_eq(row.visible, index >= 0, "row of slot %d shown, %s" % [slot, note])
			if index < 0:
				continue
			check_eq(row.get_place_text(), str(index + 1), "place of slot %d, %s" % [slot, note])
			check_eq(row.get_name_text(), _roster.name_of(slot), "name of slot %d" % slot)
			check_eq(row.is_local(), slot == local, "local highlight of slot %d, %s" % [slot, note])
			var athlete: Color = _roster.color_of(slot)
			if slot == local:
				check_eq(row.get_fill_color(), athlete, "the local row is filled with its colour")
			else:
				check_eq(row.get_accent_color(), athlete, "accent of slot %d" % slot)
				check_ne(row.get_fill_color(), athlete, "a rival row is not filled")
			check(row.position.y < panel.get_row(ranking[index + 1]).position.y
					if index + 1 < ranking.size() else true, "rows stand in order, %s" % note)
		heights.append(panel.size.y)
	check(heights[0] < heights[1] and heights[1] < heights[2] and heights[2] < heights[3],
			"the panel grows with the field: %s" % str(heights))


func test_a_rank_swap_reorders_the_rows_on_its_tick_and_slides_them_in_at_most_250_ms() -> void:
	var panel: HudRankPanel = _hud.get_rank_panel()
	_hud.begin_race(RaceEventBus.new(), LOCAL_SLOT, 1)
	var state: RaceState = _state(4, PackedInt32Array([0, 1, 2, 3]))
	_hud.show_state(state)
	_hud.advance(FRAME_SECONDS)
	check(not panel.is_animating(), "the first rows of a race do not slide")
	var start_y: Array[float] = []
	for slot: int in 4:
		start_y.append(panel.get_row(slot).position.y)
	check_eq(panel.get_rank_text(), "3RD / 4", "rank before the swap")
	# The tick on which slot 0 falls behind: the rows take their new places in that update.
	state.tick += 1
	state.ranking = PackedInt32Array([1, 2, 0, 3])
	_hud.show_state(state)
	check_eq(panel.get_row_order(), state.ranking, "row order on the tick of the swap")
	check_eq(panel.get_rank_text(), "2ND / 4", "rank on the tick of the swap")
	check_eq(panel.get_row(0).get_place_text(), "3", "place of the racer that fell back")
	check_eq(panel.get_row(2).get_place_text(), "2", "place of the local racer")
	check(panel.is_animating(), "the rows slide to their places")
	check_eq(panel.get_row(0).position.y, start_y[0], "no jump before the first frame")
	var seconds: float = 0.0
	var moving: bool = false
	while panel.is_animating() and seconds < 1.0:
		_hud.advance(FRAME_SECONDS)
		seconds += FRAME_SECONDS
		moving = moving or not is_equal_approx(panel.get_row(0).position.y, start_y[0])
	check(moving, "the row moves on the way")
	check(seconds <= 0.25 + 0.5 * FRAME_SECONDS, "the slide lasts %.3f s, at most 0.25 s" % seconds)
	check(_config.swap_seconds > 0.0 and _config.swap_seconds <= 0.25, "swap_seconds %.3f"
			% _config.swap_seconds)
	for slot: int in 4:
		check_eq(panel.get_row(slot).position.y, panel.get_row_target_y(slot),
				"slot %d stands at its place" % slot)
	check_eq(panel.get_row(1).position.y, start_y[0], "the new leader takes the top row")
	# With reduced motion the rows take their places at once.
	_hud.set_reduced_motion(true)
	state.tick += 1
	state.ranking = PackedInt32Array([0, 1, 2, 3])
	_hud.show_state(state)
	check(not panel.is_animating(), "no slide with reduced motion")
	for slot: int in 4:
		check_eq(panel.get_row(slot).position.y, start_y[slot], "slot %d at once" % slot)


func test_the_texts_never_say_lap_the_module_slot_is_hidden_and_flow_is_empty() -> void:
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, 0, 3)
	var state: RaceState = _state(4, PackedInt32Array([0, 1, 2, 3]))
	state.race_id = 3
	state.racer_of_slot(0).motion.forward_speed = 12.0
	_hud.show_state(state)
	_publish_end(bus, 3)
	var texts: PackedStringArray = _texts_of(_hud)
	check(texts.size() >= 12, "texts of the HUD: %s" % str(texts))
	for text: String in texts:
		check(not text.to_upper().contains("LAP"), "no LAP in \"%s\"" % text)
	check_eq(_hud.get_race_panel().get_race_text(), "RACE 3", "race label")
	check_eq(_hud.get_speed_panel().get_speed_text(), "043", "speed of 12 m/s")
	check_eq(_hud.get_speed_panel().get_unit_text(), "KM/H", "unit")
	var module_slot: Control = _hud.get_speed_panel().get_module_slot()
	check(not module_slot.visible and not module_slot.is_visible_in_tree(), "module slot hidden")
	var flow: HudFlowPanel = _hud.get_flow_panel()
	check(flow.visible and flow.is_empty_state(), "the FLOW panel shows its empty state")
	check_eq(flow.get_texts(), PackedStringArray(["FLOW"]), "texts of the FLOW panel")
	check_eq(flow.get_segment_count(), UiTheme.measure(&"flow_segments"), "segments")
	check(_hud.get_flow_model().is_empty(), "before the first grant the FLOW model is empty")
	check_null(_hud.get_flow_model().get_value(), "and exposes no value")
	var digits: RegEx = RegEx.create_from_string("[0-9]")
	for text: String in flow.get_texts():
		check_null(digits.search(text), "no number in the FLOW panel: %s" % text)
	check_eq(_hud.get_end_panel().get_title_text(), "TIME LIMIT", "end title without a finish")


func test_the_components_take_colours_fonts_and_panels_from_the_theme() -> void:
	_hud.begin_race(RaceEventBus.new(), LOCAL_SLOT, 1)
	_hud.show_state(_state(4, PackedInt32Array([0, 1, 2, 3])))
	check(_hud.theme == UiTheme.get_theme(), "the HUD root carries the theme")
	var panel_types: Array[StringName] = [UiTheme.PANEL, UiTheme.PANEL_RANK_PLATE,
			UiTheme.PANEL_FLOW, UiTheme.PANEL_SPEED, UiTheme.PANEL_END, UiTheme.PANEL_CALLOUT]
	# The styles of the theme, and the lit segments of the FLOW panel (a style of the theme with
	# the cyan-to-purple colour of its place, from the palette of the theme).
	var styles: Array[StyleBox] = []
	for style_name: StringName in UiTheme.get_theme().get_stylebox_list(UiTheme.STYLES):
		styles.append(UiTheme.style(style_name))
	for index: int in _hud.get_flow_panel().get_segment_count():
		styles.append(_hud.get_flow_panel().get_lit_style(index))
	var labels: int = 0
	for node: Node in _all_nodes(_hud):
		var path: String = str(_hud.get_path_to(node))
		if node is Label:
			labels += 1
			var label: Label = node as Label
			check(UiTheme.TYPE_SCALE.has(label.theme_type_variation), "type of %s: %s"
					% [path, label.theme_type_variation])
			for item: StringName in [&"font_color", &"font_outline_color"]:
				check(not label.has_theme_color_override(item), "%s keeps %s of the theme"
						% [path, item])
			check(not label.has_theme_font_override(&"font"), "%s keeps its font" % path)
		elif node is HudRankRow:
			var row: HudRankRow = node as HudRankRow
			var box: StyleBox = row.get_theme_stylebox(&"panel")
			if row.is_local():
				var local_box: StyleBoxFlat = box as StyleBoxFlat
				check(local_box != null and local_box.skew == (UiTheme.style(&"local_row")
						as StyleBoxFlat).skew, "%s is the local style of the theme" % path)
				check_eq(row.get_fill_color(), _roster.color_of(row.get_slot()), "fill of %s"
						% path)
			else:
				check(box == UiTheme.style(&"row"), "%s has the row style of the theme" % path)
		elif node is PanelContainer:
			check(panel_types.has((node as PanelContainer).theme_type_variation),
					"panel type of %s" % path)
		elif node is Panel:
			check(styles.has((node as Panel).get_theme_stylebox(&"panel")),
					"%s has a style of the theme" % path)
	check(labels >= 12, "labels checked: %d" % labels)


func test_over_600_frames_no_node_is_rebuilt_and_values_are_set_only_when_they_change() -> void:
	var race_setup: RaceSetup = RaceSetup.new()
	race_setup.match_id = 1
	race_setup.race_id = 1
	race_setup.race_seed = 20261207
	race_setup.config = _simulation
	race_setup.movement = load(MOVEMENT_CONFIG_PATH) as MovementConfig
	race_setup.course = _course
	race_setup.racer_slots = PackedInt32Array([0, 1, 2, 3])
	var simulation: RaceSimulation = RaceSimulation.new()
	if not check_eq(simulation.setup(race_setup), OK, "the race of four is set up"):
		return
	var players: Array[InputScriptPlayer] = []
	for script_name: String in RACE_SCRIPTS:
		var recording: RaceInputScript = load(SCRIPT_FOLDER + script_name + ".tres")
		players.append(InputScriptPlayer.new(recording, _simulation, simulation.get_start_tick()))
	var bus: RaceEventBus = RaceEventBus.new()
	_hud.begin_race(bus, LOCAL_SLOT, race_setup.race_id)
	var state: RaceState = RaceState.new()
	simulation.copy_state_to(state)
	var ids_before: Array[int] = _instance_ids(_hud)
	var nodes_before: int = scene_tree().get_node_count()
	var counts: Dictionary[StringName, int] = _hud.get_assignments()
	var previous: Dictionary = {}
	var mismatches: PackedStringArray = PackedStringArray()
	var changes: Dictionary[String, int] = {}
	var inputs: Array[InputFrame] = []
	var idle_frames: int = 0
	for frame: int in FRAMES:
		var ticks: int = TICK_PATTERN[frame % TICK_PATTERN.size()]
		if ticks == 0:
			idle_frames += 1
		for index: int in ticks:
			for player: InputScriptPlayer in players:
				player.write_frame(simulation.get_tick(), inputs)
			bus.publish_all(simulation.step(inputs))
			simulation.copy_state_to(state)
		_hud.show_state(state)
		_hud.advance(FRAME_SECONDS)
		var sources: Dictionary = _sources(state)
		var now: Dictionary[StringName, int] = _hud.get_assignments()
		for key: StringName in KEY_SOURCES:
			var source: String = KEY_SOURCES[key]
			var changed: bool = frame == 0 or sources[source] != previous[source]
			var assigned: bool = now.get(key, 0) > counts.get(key, 0)
			if changed and frame > 0:
				changes[source] = changes.get(source, 0) + 1
			if changed != assigned and mismatches.size() < 12:
				mismatches.append("frame %d tick %d: %s %s, its source %s %s" % [frame, state.tick,
						key, "assigned" if assigned else "not assigned", source,
						"changed" if changed else "did not change"])
		for key: StringName in SET_UP_KEYS:
			if now.get(key, 0) != counts.get(key, 0) and mismatches.size() < 12:
				mismatches.append("frame %d: %s was assigned during the race" % [frame, key])
		previous = sources
		counts = now
	check_eq(mismatches, PackedStringArray(), "assignments that do not follow their source")
	check(state.tick > state.start_tick + 240, "the frames reach into the race: tick %d"
			% state.tick)
	check(idle_frames >= 150, "frames without a tick: %d" % idle_frames)
	check(changes.get("ranking", 0) >= 1, "the ranking changed during the frames: %s"
			% str(changes))
	check(changes.get("countdown", 0) >= 4, "countdown changes: %s" % str(changes))
	check(changes.get("time", 0) > 200 and changes.get("time", 0) < FRAMES - idle_frames,
			"time changes: %s" % str(changes))
	check(changes.get("kmh", 0) >= 2, "speed changes: %s" % str(changes))
	check_eq(_instance_ids(_hud), ids_before, "instance ids of the HUD nodes after %d frames"
			% FRAMES)
	check_eq(scene_tree().get_node_count(), nodes_before, "nodes in the tree")


## The canvas that the stretch settings give a window: `canvas_items` with `expand` keeps the
## 1920x1080 base and widens the canvas of a wider window (docs/TECHNICAL_PLAN.md A-036).
static func canvas_size_for(window: Vector2i) -> Vector2:
	var base: Vector2 = Vector2(
			float(ProjectSettings.get_setting("display/window/size/viewport_width")),
			float(ProjectSettings.get_setting("display/window/size/viewport_height")))
	var scale: float = minf(float(window.x) / base.x, float(window.y) / base.y)
	return (Vector2(window) / scale).round()


func _check_layout(canvas: Vector2, note: String) -> void:
	var margin: float = float(UiTheme.measure(&"margin"))
	var safe: Rect2 = Rect2(Vector2(margin, margin), canvas - 2.0 * Vector2(margin, margin))
	var centre: Rect2 = Rect2(CENTRE.position * canvas, CENTRE.size * canvas)
	var rank: Rect2 = _hud.get_rank_panel().get_global_rect()
	var race: Rect2 = _hud.get_race_panel().get_global_rect()
	var flow: Rect2 = _hud.get_flow_panel().get_global_rect()
	var speed: Rect2 = _hud.get_speed_panel().get_global_rect()
	var end: Rect2 = _hud.get_end_panel().get_global_rect()
	check(_hud.get_end_panel().visible, "the end panel is shown for the check, %s" % note)
	check(not _hud.get_countdown().visible, "no countdown in the race, %s" % note)
	check(rank.position.is_equal_approx(Vector2(margin, margin)), "rank top left, %s: %s"
			% [note, rank])
	check(is_equal_approx(race.end.x, canvas.x - margin) and is_equal_approx(race.position.y,
			margin), "race and time top right, %s: %s" % [note, race])
	check(is_equal_approx(flow.position.x, margin) and is_equal_approx(flow.end.y,
			canvas.y - margin), "FLOW bottom left, %s: %s" % [note, flow])
	check(speed.end.is_equal_approx(canvas - Vector2(margin, margin)), "speed bottom right, %s: %s"
			% [note, speed])
	check(absf(end.get_center().x - 0.5 * canvas.x) <= 1.0 and is_equal_approx(end.end.y,
			canvas.y - margin), "end panel bottom centre, %s: %s" % [note, end])
	if absf(canvas.x / canvas.y - 16.0 / 9.0) < 0.01:
		var share: float = rank.size.x / canvas.x
		check(share >= 0.15 and share <= 0.20, "rank panel takes %.4f of the width, %s"
				% [share, note])
	var named: Dictionary[String, Rect2] = {"rank": rank, "race": race, "flow": flow,
			"speed": speed, "end": end}
	var keys: Array = named.keys()
	for index: int in keys.size():
		var rect: Rect2 = named[keys[index]]
		check(not rect.intersects(centre), "%s stays out of the centre, %s: %s" % [keys[index],
				note, rect])
		for other: int in range(index + 1, keys.size()):
			check(not rect.intersects(named[keys[other]]), "%s and %s do not overlap, %s"
					% [keys[index], keys[other], note])
	# What the slanted styles draw stays inside the margin and inside the panel of each part.
	for part: Control in [_hud.get_rank_panel(), _hud.get_race_panel(), _hud.get_flow_panel(),
			_hud.get_speed_panel(), _hud.get_end_panel()]:
		var own: Rect2 = part.get_global_rect()
		for drawn: Rect2 in _drawn_rects(part):
			check(safe.encloses(drawn), "%s draws inside the margin, %s: %s" % [part.name, note,
					drawn])
			check(own.grow(0.5).encloses(drawn), "%s draws inside its rect, %s: %s"
					% [part.name, note, drawn])
	_check_names(note)


## Every name fits its row at the size that it is shown at; the long name too.
func _check_names(note: String) -> void:
	var panel: HudRankPanel = _hud.get_rank_panel()
	var font: Font = UiTheme.type_font(UiTheme.TYPE_ROW_NAME)
	for slot: int in RaceState.MAX_RACERS:
		var row: HudRankRow = panel.get_row(slot)
		var label: Label = row.get_name_label()
		var width: float = HudRankRow.text_width(row.get_name_text(), font, row.get_name_size())
		check(row.is_name_fitted(), "the name of slot %d fits, %s" % [slot, note])
		check(width <= label.size.x + 0.5, "%s fits its label: %.1f of %.1f px, %s"
				% [row.get_name_text(), width, label.size.x, note])
		check(row.get_name_size() >= UiTheme.measure(&"name_size_min"), "size of %s: %d"
				% [row.get_name_text(), row.get_name_size()])
		check(panel.get_global_rect().grow(0.5).encloses(row.get_global_rect()),
				"row of slot %d inside the panel, %s" % [slot, note])
	check_eq(panel.get_row(0).get_name_text(), LONG_NAME, "the long name is shown in full")


## The rects that the slanted panels inside a part draw: each rect grown by the reach of its
## style (`UiTheme.overhang`).
func _drawn_rects(part: Control) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for node: Node in [part] + _all_nodes(part):
		var control: Control = node as Control
		if control == null or not control.is_visible_in_tree():
			continue
		if not (control is PanelContainer or control is Panel):
			continue
		var rect: Rect2 = control.get_global_rect()
		var reach: float = UiTheme.overhang(control.get_theme_stylebox(&"panel"), rect.size.y)
		found.append(rect.grow_individual(reach, 0.0, reach, 0.0))
	return found


func _state(count: int, ranking: PackedInt32Array) -> RaceState:
	var state: RaceState = RaceState.new()
	state.race_id = 1
	state.start_tick = 180
	state.tick = 400
	state.phase = RaceState.Phase.RACING
	for slot: int in count:
		var racer: RacerState = RacerState.new()
		racer.slot = slot
		state.racers.append(racer)
	state.ranking = ranking
	return state


func _publish_end(bus: RaceEventBus, race_id: int) -> void:
	var event: RaceEvent = RaceEvent.new()
	event.event_id = bus.last_event_id() + 1
	event.race_id = race_id
	event.type = RaceEvents.RACE_ENDED
	event.context_tags.append(RaceEvents.TAG_TIME_LIMIT)
	bus.publish(event)


## The values that each key of the HUD shows, computed from the state.
func _sources(state: RaceState) -> Dictionary:
	var racer: RacerState = state.racer_of_slot(LOCAL_SLOT)
	return {
		"place": state.place_of(LOCAL_SLOT), "count": state.racers.size(),
		"ranking": state.ranking.duplicate(), "race": state.race_id,
		"time": HudFormat.time_ms(state.tick - state.start_tick, _simulation.ticks_per_second),
		# The progress bar shows the mapped progress (task 03-traversal-feedback).
		"stage": HudFormat.mapped_share(_course, racer.mapped_progress),
		"kmh": HudFormat.kmh(racer.motion.forward_speed),
		"countdown": HudFormat.countdown_value(state, _simulation.ticks_per_second,
				_simulation.seconds_to_ticks(_config.go_seconds)),
		"ended": state.phase == RaceState.Phase.ENDED,
	}


func _all_nodes(root: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in root.get_children(true):
		found.append(child)
		found.append_array(_all_nodes(child))
	return found


func _instance_ids(root: Node) -> Array[int]:
	var ids: Array[int] = [root.get_instance_id()]
	for node: Node in _all_nodes(root):
		ids.append(node.get_instance_id())
	return ids


func _texts_of(root: Node) -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for node: Node in _all_nodes(root):
		if node is Label:
			texts.append((node as Label).text)
		elif node is Button:
			texts.append((node as Button).text)
	return texts
