class_name SkillReadout
extends CanvasLayer
## The read-only skill read-out of the debug module (01 "Developer HUD shows approach timing,
## opportunity IDs, event results, charge, speed sources"; task 02-flow-hud-feedback item 5;
## docs/TECHNICAL_PLAN.md TD-014; layer rules R6 and R9). For the racer on the race screen it
## shows:
## - its FLOW, combo and grace, and its boost or Overdrive with the ticks left and the cooldown;
## - the Powerstep chain: the charge (the tier of a release now), the chain count, the last
##   qualifying transition and its opportunity, whether E is held, the skid and the lockout;
## - the active speed sources (`FlowEconomy.active_multipliers`) and the strongest of them as the
##   movement takes it (`FlowEconomy.speed_multiplier`, with the commitment of a skid);
## - the approach timing of its skill attempts (`SkillState`): per opportunity the tick of the
##   first move, the last safe initiation and the margin between them, and the verdict;
## - the newest records of the skill log with the outcome and the reason of each grant, refusal
##   and activation, the FLOW it changed and, for a perfect action, its approach timing;
## - since task 03-traversal-feedback its grind (`GrindState`: the rail, the transfer, the exit and
##   the route transition still undecided, with the mode of the motion) and its draft
##   (`DraftState`: the verdict, the ticks in range against the delay, whether it accrues FLOW now,
##   the encounter against its cap and the ticks outside the range against the renewal time).
## The host/prediction mismatch of 01 comes with Phase 05. It reads accessors and copies and
## writes nothing of a race; the debug module is loaded in a debug build alone, and so is this.

const LAYER: int = 91
## The newest records of the skill log that the text lists.
const LOG_LINES: int = 10
## The open attempts that the text lists, newest first.
const ATTEMPT_LINES: int = 4
const REFRESH_FRAMES: int = 10
const PANEL_MARGIN: float = 24.0
const PANEL_WIDTH: float = 760.0
const VERDICTS: PackedStringArray = ["in window", "early", "late"]

var _screen: RaceScreen = null
var _economy: FlowEconomy = null
var _economy_of: RaceSimulation = null
var _panel: PanelContainer = null
var _label: Label = null
var _frames_since_text: int = 0


func _init() -> void:
	layer = LAYER
	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.offset_left = -PANEL_WIDTH - PANEL_MARGIN
	_panel.offset_right = -PANEL_MARGIN
	_panel.offset_top = PANEL_MARGIN
	add_child(_panel)
	_label = Label.new()
	_label.name = "Text"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_label)


func _process(_delta: float) -> void:
	if not visible:
		return
	_frames_since_text += 1
	if _frames_since_text >= REFRESH_FRAMES:
		refresh()


## The race screen whose racer is read; null for a screen without a race.
func watch(screen: RaceScreen) -> void:
	_screen = screen
	refresh()


func refresh() -> void:
	_frames_since_text = 0
	_label.text = compose_text()


func get_text() -> String:
	return _label.text


## The whole text of the read-out.
func compose_text() -> String:
	var lines: PackedStringArray = PackedStringArray(["SKILL READ-OUT (debug build, read-only)"])
	var simulation: RaceSimulation = _screen.get_simulation() if _screen != null else null
	if simulation == null or simulation.get_flow_config() == null:
		lines.append("no race on the screen")
		return "\n".join(lines)
	var state: RaceState = _screen.get_driver().get_current_state()
	var racer: RacerState = state.racer_of_slot(_screen.get_racer_slot())
	if racer == null:
		lines.append("the race has no racer in slot %d" % _screen.get_racer_slot())
		return "\n".join(lines)
	var config: SimulationConfig = _screen.get_setup().config
	var tick_seconds: float = config.tick_seconds()
	lines.append("racer slot %d, race tick %d" % [racer.slot, state.tick - state.start_tick])
	lines.append(flow_line(racer.flow, simulation.get_flow_config()))
	lines.append(chain_line(racer.flow.powerstep))
	lines.append(source_line(racer.flow, _economy_for(simulation, config)))
	lines.append(grind_line(racer.motion, racer.grind))
	lines.append(draft_line(racer.draft, simulation.get_flow_config(), config))
	lines.append("approach timing (attempts, newest first):")
	lines.append_array(attempt_lines(racer.skills, tick_seconds, ATTEMPT_LINES))
	var entries: Array[SkillLogEntry] = simulation.get_skill_log()
	lines.append("skill log (newest %d of %d, %d dropped):" % [mini(LOG_LINES, entries.size()),
			entries.size(), simulation.get_skill_log_dropped()])
	lines.append_array(log_lines(entries, racer.slot, tick_seconds, LOG_LINES))
	return "\n".join(lines)


## FLOW, combo, grace and the boost of a racer.
static func flow_line(flow: FlowComponent, flow_config: FlowConfig) -> String:
	var boost: BoostState = flow.boost
	return "FLOW %d / %d, combo %d, grace %d ticks; boost %s (%d ticks left, cooldown %d)" % [
			flow.meter, flow_config.meter_max_flow, flow.combo_count, flow.grace_ticks_left,
			BoostState.Kind.keys()[boost.kind], boost.ticks_left, boost.cooldown_ticks_left]


## The Powerstep chain of a racer.
static func chain_line(powerstep: PowerstepState) -> String:
	return ("chain: charge %d, %d qualified, last tick %d (opportunity %d), E %s, skid %d, "
			% [powerstep.charge, powerstep.chain_count, powerstep.last_qualified_tick,
			powerstep.last_qualified_id, "held" if powerstep.modifier_held else "free",
			powerstep.skid_ticks_left] + "lockout %d, mini-turbo tier %d (%d ticks)"
			% [powerstep.lockout_ticks_left, powerstep.turbo_tier, powerstep.turbo_ticks_left])


## The speed sources of a racer that are active now, and the multiplier that the movement takes.
static func source_line(flow: FlowComponent, economy: FlowEconomy) -> String:
	var sources: PackedStringArray = PackedStringArray()
	if flow.boost.kind != BoostState.Kind.NONE:
		sources.append("%s (%d ticks)" % [BoostState.Kind.keys()[flow.boost.kind],
				flow.boost.ticks_left])
	if flow.powerstep.turbo_tier > 0:
		sources.append("mini-turbo tier %d (%d ticks)" % [flow.powerstep.turbo_tier,
				flow.powerstep.turbo_ticks_left])
	var active: PackedFloat64Array = economy.active_multipliers(flow)
	var factors: PackedStringArray = PackedStringArray()
	for value: float in active:
		factors.append("x%.3f" % value)
	return "speed sources: %s [%s]; strongest x%.3f, movement takes x%.3f" % [
			"none" if sources.is_empty() else ", ".join(sources), " ".join(factors),
			FlowEconomy.strongest_multiplier(active), economy.speed_multiplier(flow)]


## The grind of a racer: the mode of its motion, the rail that it grinds since its entry tick and
## the transfer that it makes, or the rail whose exit and the route transition whose landing are
## still undecided.
static func grind_line(motion: MotionState, grind: GrindState) -> String:
	var on_rail: String = "off the rails"
	if grind.is_grinding():
		on_rail = "on rail %d since tick %d, transfer %s" % [grind.rail_id, grind.entry_tick,
				_id_text(grind.transfer_id)]
	var exit: String = "none"
	if grind.exit_rail_id != GrindState.NONE:
		exit = "rail %d by %s" % [grind.exit_rail_id, "its end" if grind.exit_kind
				== GrindState.EXIT_END else "a hop"]
	return "grind: %s, %s; exit undecided %s, route transition %s, last take-off %s" % [
			MotionState.Mode.keys()[motion.mode], on_rail, exit, _id_text(grind.transition_id),
			_tick_text(grind.jump_tick)]


## The draft of a racer: the verdict of its last tick, its ticks in range against the delay,
## whether it accrues FLOW now (the delay is over and the encounter is below its cap), the part of
## the next point, the encounter against its cap and the ticks outside the range against the
## renewal time that closes it.
static func draft_line(draft: DraftState, flow_config: FlowConfig,
		config: SimulationConfig) -> String:
	var delay: int = config.seconds_to_ticks(flow_config.draft_delay_seconds)
	var cap: int = flow_config.draft_encounter_cap_flow
	var accrues: bool = draft.draft_ticks >= delay and draft.encounter_flow < cap
	return ("draft: %s, %d ticks in range (earns from %d), accruing %s, next point %d / %d; "
			% [DraftState.Verdict.keys()[draft.verdict], draft.draft_ticks, delay,
			"yes" if accrues else "no", draft.accrual, config.ticks_per_second]
			+ "encounter %d / %d FLOW, %d ticks outside (closes at %d), %d points this race"
			% [draft.encounter_flow, cap, draft.outside_ticks,
			config.seconds_to_ticks(flow_config.draft_renewal_seconds), draft.points_total])


## The newest skill attempts of a racer: opportunity, first move, last safe initiation, the
## margin (positive: before the last safe tick), the verdict and whether it is resolved.
static func attempt_lines(skills: SkillState, tick_seconds: float, count: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if skills.size() == 0:
		lines.append("  none")
		return lines
	for index: int in range(skills.size() - 1, maxi(-1, skills.size() - 1 - count), -1):
		var start: int = skills.start_ticks[index]
		var last_safe: int = skills.last_safe_ticks[index]
		var verdict: int = skills.verdicts[index]
		lines.append("  opportunity %d: started tick %d, last safe %s, %s, %s%s" % [
				skills.opportunity_ids[index], start, _tick_text(last_safe),
				_margin_text(start, last_safe, tick_seconds),
				VERDICTS[verdict] if verdict >= 0 and verdict < VERDICTS.size() else "?",
				", resolved" if skills.is_resolved(index) else ", open"])
	return lines


## The newest `count` records of the skill log of the racer in `slot`, newest first.
static func log_lines(entries: Array[SkillLogEntry], slot: int, tick_seconds: float,
		count: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var listed: int = 0
	for index: int in range(entries.size() - 1, -1, -1):
		if listed >= count:
			break
		var entry: SkillLogEntry = entries[index]
		if entry.slot != slot:
			continue
		lines.append("  " + record_line(entry, tick_seconds))
		listed += 1
	if listed == 0:
		lines.append("  none")
	return lines


## One record: tick, opportunity, outcome, reason, the FLOW it changed and its approach timing.
static func record_line(entry: SkillLogEntry, tick_seconds: float) -> String:
	var text: String = "tick %d opportunity %d: %s %s, FLOW %+d (base %d x%d) -> %d, combo %d" % [
			entry.tick, entry.opportunity_id, entry.outcome, entry.reason, entry.flow_change,
			entry.base_flow, entry.multiplier, entry.meter_after, entry.combo_after]
	if entry.start_tick >= 0:
		text += ", approach %s" % _margin_text(entry.start_tick, entry.last_safe_tick,
				tick_seconds)
	if entry.tier > 0:
		text += ", tier %d" % entry.tier
	return text


static func _tick_text(tick: int) -> String:
	return "none" if tick < 0 else "tick %d" % tick


static func _id_text(id: int) -> String:
	return "none" if id == GrindState.NONE else str(id)


static func _margin_text(start: int, last_safe: int, tick_seconds: float) -> String:
	if start < 0 or last_safe < 0:
		return "no margin"
	var ticks: int = last_safe - start
	return "%d ticks (%.0f ms) %s the last safe tick" % [absi(ticks),
			absf(float(ticks)) * tick_seconds * 1000.0, "before" if ticks >= 0 else "after"]


## The economy rules of the race, made once per race for its speed sources; it holds no state of
## the race and is never stepped.
func _economy_for(simulation: RaceSimulation, config: SimulationConfig) -> FlowEconomy:
	if _economy == null or _economy_of != simulation:
		_economy = FlowEconomy.new(simulation.get_flow_config(), config,
				_screen.get_setup().race_id)
		_economy_of = simulation
	return _economy
