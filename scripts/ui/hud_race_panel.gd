class_name HudRacePanel
extends VBoxContainer
## The top-right panel of the live HUD (08 section 5): the race index ("RACE 3", never a lap:
## MASTER 1B), the elapsed time from simulation ticks (mm:ss.mmm) and the slim progress graphic
## of the real course. Narrow: `race_panel_width` of the theme. The pills keep their width while
## the time runs, so nothing around them moves.

## The widest time and race texts that a pill is sized for.
const WIDEST_TIME: String = "00:00.000"

var _race_pill: PanelContainer = null
var _race: Label = null
var _time_pill: PanelContainer = null
var _time: Label = null
var _progress: HudProgressBar = null
var _model: HudViewModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	custom_minimum_size.x = UiTheme.measure(&"race_panel_width")
	_race_pill = _make_pill("RacePill")
	_race = _make_pill_label(_race_pill, "Race")
	_time_pill = _make_pill("TimePill")
	_time = _make_pill_label(_time_pill, "Time")
	var font: Font = UiTheme.type_font(UiTheme.TYPE_DISPLAY_S)
	_time.custom_minimum_size.x = ceilf(HudRankRow.text_width(WIDEST_TIME, font,
			UiTheme.font_size(UiTheme.TYPE_DISPLAY_S)))
	_progress = HudProgressBar.new()
	_progress.name = "Progress"
	add_child(_progress)


func bind(model: HudViewModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.race_changed.connect(_on_race_changed)
	_model.time_changed.connect(_on_time_changed)
	_model.progress_changed.connect(_on_progress_changed)


## A new race: the gates of its course and the colour of the local racer.
func begin_race(gates: PackedFloat64Array, marker_color: Color) -> void:
	_progress.set_course(gates, marker_color)


func get_race_text() -> String:
	return _race.text


func get_time_text() -> String:
	return _time.text


func get_progress_bar() -> HudProgressBar:
	return _progress


func _on_race_changed() -> void:
	_log.set_text(_race, &"race", _model.get_race_text())


func _on_time_changed() -> void:
	_log.set_text(_time, &"time", _model.get_time_text())


func _on_progress_changed() -> void:
	_progress.set_progress(_model.get_progress())
	_log.count(&"progress")


func _make_pill(pill_name: String) -> PanelContainer:
	var pill: PanelContainer = PanelContainer.new()
	pill.name = pill_name
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.theme_type_variation = UiTheme.PANEL
	pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	pill.custom_minimum_size.y = UiTheme.measure(&"pill_height")
	add_child(pill)
	return pill


func _make_pill_label(pill: PanelContainer, label_name: String) -> Label:
	var label: Label = Label.new()
	label.name = label_name
	UiTheme.prepare_label(label, UiTheme.TYPE_DISPLAY_S)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pill.add_child(label)
	return label
