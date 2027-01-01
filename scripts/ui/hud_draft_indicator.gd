class_name HudDraftIndicator
extends PanelContainer
## The draft indicator of the live HUD (task 03-traversal-feedback; TD-064; 01 "Slipstream /
## overtaking"; docs/FLOW_SYSTEM.md section 21): a small plate beside the FLOW panel with a wind
## mark and the label DRAFT, shown only while a draft of the local racer accrues FLOW: from its
## confirmed `draft_started` (the delay is over; it earns from the next tick on) to its confirmed
## `draft_ended` (the encounter holds its cap, the rival left the range, another route or level, a
## wall, or the finish). Subtle: small, at the bottom edge outside the centre corridor, no
## animation and no flash; off with reduced effects (MASTER 14). It reads confirmed events and
## writes no state (R6); its visibility is assigned only when it changes (09).

const UNKNOWN: int = -2

var _local_slot: int = 0
var _race_id: int = UNKNOWN
var _drafting: bool = false
var _reduced: bool = false
var _log: HudAssignmentLog = null
var _mark: Panel = null
var _label: Label = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = UiTheme.PANEL_CALLOUT
	visible = false
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", UiTheme.measure(&"space_s"))
	add_child(line)
	_mark = Panel.new()
	_mark.name = "Mark"
	_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = float(UiTheme.measure(&"callout_icon_size"))
	_mark.custom_minimum_size = Vector2(side, side)
	_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mark.add_theme_stylebox_override(&"panel", UiTheme.style(&"draft_mark"))
	line.add_child(_mark)
	_label = Label.new()
	_label.name = "Label"
	UiTheme.prepare_label(_label, UiTheme.TYPE_MARKER)
	line.add_child(_label)


## The log of assignments of the HUD; the label takes its text once.
func bind(log: HudAssignmentLog) -> void:
	_log = log
	_log.set_text(_label, &"draft_label", UiText.text(&"HUD_DRAFT"))


## A new race: hidden until a draft of the local racer of `race_id` starts.
func begin_race(local_slot: int, race_id: int) -> void:
	_local_slot = local_slot
	_race_id = race_id
	_drafting = false
	_apply()


## Takes a confirmed event of the race: the start and the end of a draft of the local racer.
func observe_event(event: RaceEvent) -> void:
	if event == null or event.race_id != _race_id or event.actor_slot != _local_slot:
		return
	if event.type == RaceEvents.DRAFT_STARTED:
		_drafting = true
	elif event.type == RaceEvents.DRAFT_ENDED:
		_drafting = false
	else:
		return
	_apply()


## Reduced effects: never shown.
func set_reduced(reduced: bool) -> void:
	_reduced = reduced
	_apply()


## True while a draft of the local racer accrues (whether or not it is shown).
func is_drafting() -> bool:
	return _drafting


func is_shown() -> bool:
	return visible


func get_label() -> Label:
	return _label


func get_mark() -> Panel:
	return _mark


func _apply() -> void:
	var shown: bool = _drafting and not _reduced
	if shown != visible:
		visible = shown
		if _log != null:
			_log.count(&"draft")
