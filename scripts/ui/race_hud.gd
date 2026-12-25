class_name RaceHud
extends Control
## The HUD of the live race (scenes/ui/race_hud.tscn; 08 section 5, pitch pages 2 and 6): the
## corner layout on the 1920x1080 base, inside the 32 px margin of the theme. Top left the rank
## and the standings, top right the race index, the time and the progress, bottom left the FLOW
## panel, bottom right the speed, the countdown in the centre before the start, and the end of
## the race at the bottom centre. Every colour, font and panel style comes from the theme
## (resources/ui/fourward_theme.tres); the athlete colours come as data (`HudRoster`).
##
## The owner (the race screen) hands over state copies and the event bus of its race; the HUD
## reads them and writes no state (layer rule R6). Nodes are made once, when the scene is
## instanced, and only updated: each text or value is assigned when its source changed
## (`HudViewModel`, `FlowViewModel`, `HudCalloutModel`), never rebuilt per frame (09).
##
## Task 02-flow-hud-feedback binds the FLOW panel to the FLOW of the local racer and adds the
## skill callouts in their reserved region above it (`HudCalloutStack`).

signal restart_pressed

const SCENE_PATH: String = "res://scenes/ui/race_hud.tscn"

var _model: HudViewModel = HudViewModel.new()
var _flow: FlowViewModel = FlowViewModel.new()
var _callout_model: HudCalloutModel = HudCalloutModel.new()
var _log: HudAssignmentLog = HudAssignmentLog.new()
var _config: HudConfig = null
var _roster: HudRoster = null
var _bus: RaceEventBus = null
var _local_slot: int = 0
var _bound: bool = false

@onready var _frame: Control = $Frame
@onready var _rank: HudRankPanel = $Frame/RankPanel
@onready var _race: HudRacePanel = $Frame/RacePanel
@onready var _flow_panel: HudFlowPanel = $Frame/FlowPanel
@onready var _callouts: HudCalloutStack = $Frame/Callouts
@onready var _speed: HudSpeedPanel = $Frame/SpeedPanel
@onready var _end: HudEndPanel = $Frame/EndPanel
@onready var _countdown: HudCountdown = $Frame/Countdown


func _ready() -> void:
	UiText.ensure_registered()
	theme = UiTheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var margin: float = float(UiTheme.measure(&"margin"))
	_frame.offset_left = margin
	_frame.offset_top = margin
	_frame.offset_right = -margin
	_frame.offset_bottom = -margin
	_end.restart_pressed.connect(func() -> void: restart_pressed.emit())
	_flow_panel.resized.connect(_place_callouts)
	_place_callouts()


## The course, the tick rate, the presentation tunables and the athletes, and the FLOW tunables
## of the race (the defaults of `FlowConfig` without them). Called once, before the first race;
## the roster may be replaced later with `set_roster`.
func configure(course: RaceCourse, simulation: SimulationConfig, config: HudConfig,
		roster: HudRoster, flow: FlowConfig = null) -> void:
	_config = config
	_model.configure(course, simulation, config)
	_flow.configure(flow if flow != null else FlowConfig.new(), _flow_panel.get_segment_count())
	_callout_model.configure(config.callout_seconds, _callouts.get_row_count())
	if not _bound:
		_bound = true
		_rank.bind(_model, _log, config)
		_race.bind(_model, _log)
		_flow_panel.bind(_flow, _log)
		_callouts.bind(_callout_model, _log)
		_speed.bind(_model, _log, config)
		_end.bind(_model, _log)
		_countdown.bind(_model, _log)
	_flow_panel.place_marker()
	set_roster(roster)


func set_roster(roster: HudRoster) -> void:
	_roster = roster
	_rank.set_roster(roster)
	_race.begin_race(_model.get_gate_shares(), roster.color_of(_local_slot))


## A new race: the event bus that publishes its confirmed events, the slot of the local racer
## and the id of the race. The next `show_state` shows every value of it.
func begin_race(bus: RaceEventBus, local_slot: int, race_id: int) -> void:
	var observers: Array[Callable] = [_model.observe_event, _flow.observe_event,
			_callout_model.observe_event]
	if _bus != null:
		for observer: Callable in observers:
			if _bus.event_confirmed.is_connected(observer):
				_bus.event_confirmed.disconnect(observer)
	_bus = bus
	if _bus != null:
		for observer: Callable in observers:
			_bus.event_confirmed.connect(observer)
	_local_slot = local_slot
	_model.begin_race(local_slot, race_id)
	_flow.begin_race(local_slot, race_id)
	_callout_model.begin_race(local_slot, race_id)
	_rank.begin_race(local_slot)
	_race.begin_race(_model.get_gate_shares(), _roster.color_of(local_slot) if _roster != null
			else UiTheme.color(&"white"))
	_end.show_restart(false)


## Shows a copy of the race state. Only what changed is assigned.
func show_state(state: RaceState) -> void:
	_model.update(state)
	_flow.update(state)


## One frame of `frame_seconds`: the rows slide on and the callouts run down.
func advance(frame_seconds: float) -> void:
	_rank.advance(frame_seconds)
	_callout_model.advance(frame_seconds)


func set_reduced_motion(reduced: bool) -> void:
	_rank.set_reduced_motion(reduced)


## Shows or hides the restart button of the end panel; a shown button takes the focus.
func show_restart(shown: bool) -> void:
	_end.show_restart(shown)


func get_view_model() -> HudViewModel:
	return _model


func get_flow_model() -> FlowViewModel:
	return _flow


func get_callout_model() -> HudCalloutModel:
	return _callout_model


func get_callouts() -> HudCalloutStack:
	return _callouts


func get_config() -> HudConfig:
	return _config


func get_roster() -> HudRoster:
	return _roster


## Every assignment of a text or value since the HUD was made, by key.
func get_assignments() -> Dictionary[StringName, int]:
	return _log.get_counts()


func get_frame() -> Control:
	return _frame


func get_rank_panel() -> HudRankPanel:
	return _rank


func get_race_panel() -> HudRacePanel:
	return _race


func get_flow_panel() -> HudFlowPanel:
	return _flow_panel


func get_speed_panel() -> HudSpeedPanel:
	return _speed


func get_end_panel() -> HudEndPanel:
	return _end


func get_countdown() -> HudCountdown:
	return _countdown


## The panels of the HUD by name, in the order of the corners, then the end and the countdown.
func get_panels() -> Dictionary[StringName, Control]:
	return {
		&"rank": _rank, &"race": _race, &"flow": _flow_panel, &"speed": _speed, &"end": _end,
		&"countdown": _countdown,
	}


func get_restart_button() -> Button:
	return _end.get_restart_button()


## The callouts stand above the FLOW panel, `space_m` from it.
func _place_callouts() -> void:
	var bottom: float = -(_flow_panel.size.y + float(UiTheme.measure(&"space_m")))
	if not is_equal_approx(_callouts.offset_bottom, bottom):
		_callouts.offset_top = bottom
		_callouts.offset_bottom = bottom
