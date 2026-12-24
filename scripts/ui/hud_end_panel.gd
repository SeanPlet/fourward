class_name HudEndPanel
extends PanelContainer
## The end of the race, at the bottom centre below the centre corridor (08 section 5: the
## middle stays clear): FINISH and the confirmed finish time of the local racer, or TIME LIMIT,
## and the restart button of the playable race. Shown from the confirmed end of the race on
## (`HudViewModel.is_ended`). It shows no large rank: the rank stays in its corner ("Do not
## duplicate large rank elsewhere"). Results screens are Phase 09.

signal restart_pressed

var _title: Label = null
var _time: Label = null
var _restart: Button = null
var _model: HudViewModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = UiTheme.PANEL_END
	custom_minimum_size.x = UiTheme.measure(&"end_panel_width")
	visible = false
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_l"))
	add_child(line)
	_title = Label.new()
	_title.name = "Title"
	UiTheme.prepare_label(_title, UiTheme.TYPE_DISPLAY_M)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(_title)
	_time = Label.new()
	_time.name = "Time"
	UiTheme.prepare_label(_time, UiTheme.TYPE_DISPLAY_M)
	_time.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.add_child(_time)
	_restart = Button.new()
	_restart.name = "Restart"
	_restart.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_restart.text = UiText.text(&"HUD_RESTART")
	_restart.visible = false
	_restart.pressed.connect(func() -> void: restart_pressed.emit())
	line.add_child(_restart)


func bind(model: HudViewModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.result_changed.connect(_on_result_changed)


## Shows or hides the restart button; a shown button takes the focus.
func show_restart(shown: bool) -> void:
	_restart.visible = shown
	if shown and is_visible_in_tree():
		_restart.grab_focus()


func get_title_text() -> String:
	return _title.text


func get_time_text() -> String:
	return _time.text


func get_restart_button() -> Button:
	return _restart


func _on_result_changed() -> void:
	var ended: bool = _model.is_ended()
	_log.set_text(_title, &"end_title", _model.get_end_title())
	_log.set_text(_time, &"end_time", _model.get_end_time_text())
	_time.visible = _time.text != ""
	if visible != ended:
		visible = ended
		_log.count(&"end_visible")
	if not ended:
		_restart.visible = false
