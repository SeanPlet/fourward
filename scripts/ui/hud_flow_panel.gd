class_name HudFlowPanel
extends PanelContainer
## The bottom-left panel of the live HUD (08 section 5): the angled dark FLOW panel with its
## segmented meter. Phase 01 has no FLOW (Phase 02 builds it), so the panel shows its empty
## state: the title and unlit segments, and no number (MASTER section 10). The combo, the value,
## the readiness text, the cyan-to-purple fill and the gold accent at full Overdrive come with
## the source of Phase 02 (`FlowViewModel.set_source`).

var _title: Label = null
var _segments: Array[Panel] = []
var _model: FlowViewModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = UiTheme.PANEL_FLOW
	custom_minimum_size.x = UiTheme.measure(&"flow_panel_width")
	var column: VBoxContainer = VBoxContainer.new()
	column.name = "Column"
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	add_child(column)
	_title = Label.new()
	_title.name = "Title"
	UiTheme.prepare_label(_title, UiTheme.TYPE_DISPLAY_S)
	_title.text = UiText.text(&"HUD_FLOW")
	column.add_child(_title)
	var meter: HBoxContainer = HBoxContainer.new()
	meter.name = "Meter"
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meter.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	column.add_child(meter)
	var empty: StyleBox = UiTheme.style(&"segment_empty")
	for index: int in UiTheme.measure(&"flow_segments"):
		var segment: Panel = Panel.new()
		segment.name = "Segment%d" % index
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.custom_minimum_size.y = UiTheme.measure(&"flow_segment_height")
		segment.add_theme_stylebox_override(&"panel", empty)
		meter.add_child(segment)
		_segments.append(segment)


func bind(model: FlowViewModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.changed.connect(_on_changed)


## True while the panel shows its empty state: its model has no value.
func is_empty_state() -> bool:
	return _model == null or not _model.has_value()


func get_title_text() -> String:
	return _title.text


func get_segment_count() -> int:
	return _segments.size()


## Every text that the panel shows.
func get_texts() -> PackedStringArray:
	return PackedStringArray([_title.text])


func _on_changed() -> void:
	# Phase 02 lights the segments from the value; until then nothing changes.
	_log.count(&"flow")
