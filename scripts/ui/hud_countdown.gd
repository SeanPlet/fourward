class_name HudCountdown
extends Label
## The big centred 3, 2, 1, GO of the start (08 section 4: "Authoritative countdown; big centred
## 3/2/1/GO appears briefly then clears"; section 5: "Countdown overlays only before race").
## From simulation ticks only (`HudFormat.countdown_value`); hidden whenever it has no text, so
## that it covers the centre corridor only before the start and for the GO after it.

var _model: HudViewModel = null
var _log: HudAssignmentLog = null


func _init() -> void:
	UiTheme.prepare_label(self, UiTheme.TYPE_COUNTDOWN)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	visible = false


func bind(model: HudViewModel, log: HudAssignmentLog) -> void:
	_model = model
	_log = log
	_model.countdown_changed.connect(_on_countdown_changed)


func _on_countdown_changed() -> void:
	_log.set_text(self, &"countdown", _model.get_countdown_text())
	visible = text != ""
