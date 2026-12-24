class_name HudRankPanel
extends VBoxContainer
## The top-left panel of the live HUD (08 section 5): the prominent rank of the local racer
## ("3RD / 4") on a slanted plate, above one compact row per racer in the order of
## `RaceState.ranking`. It takes `rank_panel_width` of the theme: 18.75 % of a 16:9 width.
##
## There is one row per slot, made once; a row is never rebuilt. When the ranking changes, every
## row gets its new place and target in that same update, and slides there in
## `HudConfig.swap_seconds` (at most 250 ms; at once with reduced motion or at the start of a
## race). `advance` moves the rows; the owner calls it with the frame interval.

var _plate: PanelContainer = null
var _ordinal: Label = null
var _of: Label = null
var _rows_area: Control = null
var _rows: Array[HudRankRow] = []
var _model: HudViewModel = null
var _log: HudAssignmentLog = null
var _swap_seconds: float = 0.0
var _reduced_motion: bool = false
var _shown_place: int = -1
var _shown_count: int = -1
var _order: PackedInt32Array = PackedInt32Array()
var _from_y: PackedFloat32Array = PackedFloat32Array()
var _to_y: PackedFloat32Array = PackedFloat32Array()
var _elapsed: float = 0.0
var _animating: bool = false
var _snap_next: bool = true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	custom_minimum_size.x = UiTheme.measure(&"rank_panel_width")
	_plate = PanelContainer.new()
	_plate.name = "Plate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.theme_type_variation = UiTheme.PANEL_RANK_PLATE
	_plate.custom_minimum_size.y = UiTheme.measure(&"rank_plate_height")
	add_child(_plate)
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_m"))
	_plate.add_child(line)
	_ordinal = Label.new()
	_ordinal.name = "Ordinal"
	UiTheme.prepare_label(_ordinal, UiTheme.TYPE_RANK_ORDINAL)
	_ordinal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(_ordinal)
	_of = Label.new()
	_of.name = "Of"
	UiTheme.prepare_label(_of, UiTheme.TYPE_DISPLAY_M)
	_of.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(_of)
	_rows_area = Control.new()
	_rows_area.name = "Rows"
	_rows_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rows_area)
	for slot: int in RaceState.MAX_RACERS:
		var row: HudRankRow = HudRankRow.new()
		row.visible = false
		_rows_area.add_child(row)
		_rows.append(row)
		_from_y.append(0.0)
		_to_y.append(0.0)


## Binds the panel to its view model. Called once.
func bind(model: HudViewModel, log: HudAssignmentLog, config: HudConfig) -> void:
	_model = model
	_log = log
	_swap_seconds = config.swap_seconds
	for slot: int in _rows.size():
		_rows[slot].setup(slot, log)
	_model.rank_changed.connect(_on_rank_changed)
	_model.standings_changed.connect(_on_standings_changed)


## The names and the athlete colours of the slots.
func set_roster(roster: HudRoster) -> void:
	var width: float = float(UiTheme.measure(&"rank_panel_width"))
	for slot: int in _rows.size():
		_rows[slot].show_athlete(roster.name_of(slot), roster.color_of(slot), width)


## A new race: the local racer, and rows that take their first places without sliding.
func begin_race(local_slot: int) -> void:
	for row: HudRankRow in _rows:
		row.set_local(row.get_slot() == local_slot)
	_shown_place = -1
	_shown_count = -1
	_snap_next = true


func set_reduced_motion(reduced: bool) -> void:
	_reduced_motion = reduced


## Moves the rows by one frame of `frame_seconds` towards their places.
func advance(frame_seconds: float) -> void:
	if not _animating:
		return
	if is_finite(frame_seconds) and frame_seconds > 0.0:
		_elapsed += frame_seconds
	var share: float = 1.0 if _swap_seconds <= 0.0 else clampf(_elapsed / _swap_seconds, 0.0, 1.0)
	var eased: float = 1.0 - (1.0 - share) * (1.0 - share)
	for slot: int in _rows.size():
		_rows[slot].position.y = lerpf(_from_y[slot], _to_y[slot], eased)
	if share >= 1.0:
		_animating = false


## The slots of the shown rows, from the top place down.
func get_row_order() -> PackedInt32Array:
	return _order.duplicate()


func get_row(slot: int) -> HudRankRow:
	return _rows[slot] if slot >= 0 and slot < _rows.size() else null


## True while rows slide to new places.
func is_animating() -> bool:
	return _animating


## The place of a row in the panel, and where it is now.
func get_row_target_y(slot: int) -> float:
	return _to_y[slot]


func get_ordinal_text() -> String:
	return _ordinal.text


func get_of_text() -> String:
	return _of.text


## The plate with the rank, and the rank as one text, "3RD / 4".
func get_plate() -> PanelContainer:
	return _plate


func get_rank_text() -> String:
	return "%s %s" % [_ordinal.text, _of.text]


func _on_rank_changed() -> void:
	var place: int = _model.get_place()
	var count: int = _model.get_count()
	if place != _shown_place:
		_shown_place = place
		_log.set_text(_ordinal, &"rank_ordinal", _model.get_ordinal_text())
	if count != _shown_count:
		_shown_count = count
		_log.set_text(_of, &"rank_of", _model.get_of_text())


func _on_standings_changed() -> void:
	var ranking: PackedInt32Array = _model.get_ranking()
	var pitch: float = float(UiTheme.measure(&"row_height") + UiTheme.measure(&"space_s"))
	var row_size: Vector2 = Vector2(float(UiTheme.measure(&"rank_panel_width")),
			float(UiTheme.measure(&"row_height")))
	var snap: bool = _snap_next or _reduced_motion or _swap_seconds <= 0.0
	_snap_next = false
	for slot: int in _rows.size():
		var row: HudRankRow = _rows[slot]
		var index: int = ranking.find(slot)
		var shown: bool = index >= 0
		if row.visible != shown:
			row.visible = shown
			_log.count(&"row_visible")
		if not shown:
			continue
		if row.size != row_size:
			row.size = row_size
		if row.get_place_text() != str(index + 1):
			row.show_place(index + 1)
		_from_y[slot] = row.position.y
		_to_y[slot] = float(index) * pitch
		if snap:
			row.position.y = _to_y[slot]
	if _order.size() != ranking.size():
		_rows_area.custom_minimum_size = Vector2(row_size.x,
				maxf(0.0, float(ranking.size()) * pitch - float(UiTheme.measure(&"space_s"))))
	_order = ranking
	_log.count(&"row_order")
	_elapsed = 0.0
	_animating = not snap
