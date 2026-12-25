class_name HudFlowPanel
extends PanelContainer
## The bottom-left panel of the live HUD (08 section 5; pitch pages 2, 6 and 7): the angled dark
## FLOW panel, "segmented cyan-to-purple meter, combo xN, real value and readiness text, gold
## accent at full Overdrive. One meter only". It shows what its `FlowViewModel` holds and assigns
## a text or a style only when the model signals that its source changed (09).
##
## First line: the title FLOW, the combo tier ("×2") and the value ("64 / 100"). Then the meter of
## `flow_segments` segments (10 of 10 FLOW each with the tunables of 01) with a marker at the
## boundary that the boost threshold fills, so that READY lights with the fourth segment. Last
## line: the readiness (READY, OVERDRIVE READY) or the running boost (BOOST, OVERDRIVE), and the
## combo count. Lit segments run from cyan to purple; a full meter turns them gold, and a full
## meter or a running Overdrive turns the accent of the panel gold. Each state has its own text as
## well as its colour (01: "tier colour plus shape/label communicates state"). In the empty state
## the panel shows the title and unlit segments, and no number.

var _title: Label = null
var _tier: Label = null
var _value: Label = null
var _meter: HBoxContainer = null
var _segments: Array[Panel] = []
var _marker: Panel = null
var _status: Label = null
var _combo: Label = null
var _lit_styles: Array[StyleBox] = []
var _model: FlowViewModel = null
var _log: HudAssignmentLog = null
var _shown_lit: int = 0
var _shown_full: bool = false
var _shown_gold: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = UiTheme.PANEL_FLOW
	custom_minimum_size.x = UiTheme.measure(&"flow_panel_width")
	var column: VBoxContainer = _box(VBoxContainer.new(), "Column", self) as VBoxContainer
	var header: HBoxContainer = _box(HBoxContainer.new(), "Header", column) as HBoxContainer
	_title = _label("Title", UiTheme.TYPE_DISPLAY_S, header)
	_title.text = UiText.text(&"HUD_FLOW")
	_tier = _label("Tier", UiTheme.TYPE_DISPLAY_S, header)
	_value = _label("Value", UiTheme.TYPE_PLAIN_M, header)
	_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_meter = _box(HBoxContainer.new(), "Meter", column) as HBoxContainer
	var empty: StyleBox = UiTheme.style(&"segment_empty")
	var count: int = UiTheme.measure(&"flow_segments")
	var lit: StyleBoxFlat = UiTheme.style(&"segment_lit") as StyleBoxFlat
	for index: int in count:
		var segment: Panel = Panel.new()
		segment.name = "Segment%d" % index
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.custom_minimum_size.y = UiTheme.measure(&"flow_segment_height")
		segment.add_theme_stylebox_override(&"panel", empty)
		_meter.add_child(segment)
		_segments.append(segment)
		# Cyan to purple along the meter (08 section 5), from the colours of the theme.
		var style: StyleBoxFlat = lit.duplicate() as StyleBoxFlat
		style.bg_color = UiTheme.color(&"cyan").lerp(UiTheme.color(&"purple"),
				float(index) / float(maxi(1, count - 1)))
		_lit_styles.append(style)
	_marker = Panel.new()
	_marker.name = "ThresholdMarker"
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.custom_minimum_size = Vector2(UiTheme.measure(&"flow_marker_width"),
			UiTheme.measure(&"flow_segment_height"))
	_marker.add_theme_stylebox_override(&"panel", UiTheme.style(&"flow_marker"))
	_meter.add_child(_marker)
	var footer: HBoxContainer = _box(HBoxContainer.new(), "Footer", column) as HBoxContainer
	_status = _label("Status", UiTheme.TYPE_FLOW_READY, footer)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_combo = _label("Combo", UiTheme.TYPE_PLAIN_M, footer)
	_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func bind(model: FlowViewModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.meter_changed.connect(_on_meter_changed)
	_model.status_changed.connect(_on_status_changed)
	_model.combo_changed.connect(_on_combo_changed)
	place_marker()


## Puts the threshold marker at the boundary that the boost threshold of the model fills; hidden
## if that boundary is an end of the meter. Called when the model gets its tunables.
func place_marker() -> void:
	var threshold: int = _model.get_threshold_segments() if _model != null else 0
	_meter.move_child(_marker, clampi(threshold, 0, _segments.size()))
	_marker.visible = threshold > 0 and threshold < _segments.size()


## True while the panel shows its empty state: its model has no value.
func is_empty_state() -> bool:
	return _model == null or _model.is_empty()


func get_title_text() -> String:
	return _title.text


func get_tier_text() -> String:
	return _tier.text


func get_value_text() -> String:
	return _value.text


func get_status_text() -> String:
	return _status.text


func get_combo_text() -> String:
	return _combo.text


func get_status_label() -> Label:
	return _status


func get_segment_count() -> int:
	return _segments.size()


func get_segment(index: int) -> Panel:
	return _segments[index]


func get_marker() -> Panel:
	return _marker


## The segments drawn lit, and whether they are drawn gold.
func get_lit_count() -> int:
	return _shown_lit


func is_gold_meter() -> bool:
	return _shown_full


## True while the accent of the panel is gold (a full meter or a running Overdrive).
func is_gold_accent() -> bool:
	return _shown_gold


## The style of a lit segment at `index` below a full meter.
func get_lit_style(index: int) -> StyleBox:
	return _lit_styles[index]


## Every text that the panel shows.
func get_texts() -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray([_title.text])
	for label: Label in [_tier, _value, _status, _combo]:
		if label.text != "":
			texts.append(label.text)
	return texts


func _on_meter_changed() -> void:
	_log.set_text(_value, &"flow_value", _model.get_value_text())
	var lit: int = _model.get_lit_segments()
	var full: bool = _model.is_full()
	if lit != _shown_lit or full != _shown_full:
		var empty: StyleBox = UiTheme.style(&"segment_empty")
		var gold: StyleBox = UiTheme.style(&"segment_gold")
		for index: int in _segments.size():
			var style: StyleBox = empty
			if index < lit:
				style = gold if full else _lit_styles[index]
			if _segments[index].get_theme_stylebox(&"panel") != style:
				_segments[index].add_theme_stylebox_override(&"panel", style)
		_shown_lit = lit
		_shown_full = full
		_log.count(&"flow_segments")
	_update_accent()


func _on_status_changed() -> void:
	var status: FlowViewModel.Status = _model.get_status()
	var gold: bool = (status == FlowViewModel.Status.OVERDRIVE_READY
			or status == FlowViewModel.Status.OVERDRIVE)
	_status.theme_type_variation = UiTheme.TYPE_FLOW_GOLD if gold else UiTheme.TYPE_FLOW_READY
	_log.set_text(_status, &"flow_status", _model.get_status_text())
	_update_accent()


func _on_combo_changed() -> void:
	_log.set_text(_combo, &"flow_combo", _model.get_combo_text())
	var tier: String = _model.get_tier_text()
	if tier != _tier.text:
		_log.set_text(_tier, &"flow_tier", tier)


## The gold accent of the panel: at a full meter and while an Overdrive runs.
func _update_accent() -> void:
	var gold: bool = _model.is_full() or _model.get_status() == FlowViewModel.Status.OVERDRIVE
	if gold == _shown_gold:
		return
	_shown_gold = gold
	if gold:
		add_theme_stylebox_override(&"panel", UiTheme.style(&"flow_gold"))
	else:
		remove_theme_stylebox_override(&"panel")
	_log.count(&"flow_accent")


func _box(box: BoxContainer, box_name: String, parent: Node) -> BoxContainer:
	box.name = box_name
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	parent.add_child(box)
	return box


func _label(label_name: String, type: StringName, parent: Node) -> Label:
	var label: Label = Label.new()
	label.name = label_name
	UiTheme.prepare_label(label, type)
	parent.add_child(label)
	return label
