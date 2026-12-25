class_name HudCalloutStack
extends VBoxContainer
## The reserved region of the skill callouts (MASTER section 10: "Brief skill callouts ... use
## reserved safe regions"; 01: "Brief feedback, no giant notifications over hazards"): a column in
## the bottom-left corner, above the FLOW panel, narrower than a quarter of the 1920 px base, so
## that it stays outside the centre corridor (x 0.25 to 0.75, y 0.20 to 0.80) at every aspect that
## the stretch settings give. The newest callout stands at the bottom, next to the meter that its
## FLOW went into. The rows (`callout_rows` of the theme) are made once; a new callout only sets
## the texts and the shape of a row, and a row whose callout did not change is not touched.

var _rows: Array[HudCalloutRow] = []
var _shown: PackedInt64Array = PackedInt64Array()
var _model: HudCalloutModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	custom_minimum_size.x = UiTheme.measure(&"callout_width")
	var count: int = maxi(1, UiTheme.measure(&"callout_rows"))
	for index: int in count:
		var row: HudCalloutRow = HudCalloutRow.new()
		row.name = "Row%d" % index
		_rows.append(row)
		_shown.append(0)
	# Row 0 holds the newest callout and stands at the bottom.
	for index: int in range(count - 1, -1, -1):
		add_child(_rows[index])


func bind(model: HudCalloutModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.callouts_changed.connect(_on_changed)


func get_row_count() -> int:
	return _rows.size()


## The row of the `index`-th newest callout.
func get_row(index: int) -> HudCalloutRow:
	return _rows[index]


## The rows shown, newest first.
func get_shown_rows() -> Array[HudCalloutRow]:
	var shown: Array[HudCalloutRow] = []
	for row: HudCalloutRow in _rows:
		if row.visible:
			shown.append(row)
	return shown


func _on_changed() -> void:
	for index: int in _rows.size():
		var serial: int = _model.get_serial(index) if index < _model.get_count() else 0
		if serial == _shown[index]:
			continue
		_shown[index] = serial
		if serial == 0:
			_rows[index].clear()
		else:
			_rows[index].show_callout(_model.get_kind(index), _model.get_amount(index))
		_log.count(&"callout")
