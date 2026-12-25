extends SceneTree
## The perfect windows of every skill opportunity of the greybox course (task
## 02-perfect-dodge-slide; docs/FLOW_SYSTEM.md section 14.3; TD-048; 01 "Acceptance tests"
## bullet 1):
##   tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=<file>
## For each opportunity, each direction of a dodge (`PerfectKit.lane_pairs`), at 12, 15 and 18
## m/s and at 60 and at 120 ticks per second, a racer stands on the ground in the lane of the
## hazard just after the approach trigger (`approach_s` plus 0.37 of the way of one tick), at the
## racing tick at which a racer at that speed from the start line would be there. `<file>`
## receives a Markdown table per rate: the last safe
## initiation of `SkillActionValidator` and of the formula of tests/flow/perfect_kit.gd, the
## window of `seconds_to_ticks(0.20)` ticks up to it in racing ticks and in race time, and what
## the movement integrator does with the action started one tick before the window, on every tick
## of it and one tick after it. The output names the rows that fail and the summary.
##
## Exit code: 0 if every window equals the formula, lies after the approach trigger and has its
## ticks, every action started inside it or one tick before it clears the hazard and one started
## one tick after it hits; 1 if not; 2 if the arguments are wrong or the file cannot be written.

const Kit := preload("res://tests/race/race_kit.gd")
const FlowKit := preload("res://tests/flow/flow_kit.gd")
const PerfectKit := preload("res://tests/flow/perfect_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const SPEEDS: PackedFloat64Array = [12.0, 15.0, 18.0]
## The horizon of a judgement of the tool: far beyond every hazard.
const HORIZON: int = 100000
const HARM: int = (MovementIntegrator.HIT_MINOR | MovementIntegrator.HIT_MAJOR
		| MovementIntegrator.FELL)
const ACTION_NAMES: PackedStringArray = ["dodge", "slide"]

## The verdict of the last `_row`.
var _row_ok: bool = false


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out"])).is_empty():
		print("WINDOWS_ERROR usage: -- --out=<file>")
		quit(2)
		return
	var course: RaceCourse = Kit.load_course()
	var lines: PackedStringArray = _header()
	var rows: int = 0
	var good: int = 0
	for rate: int in PerfectKit.RATES:
		var config: SimulationConfig = Kit.load_simulation(rate)
		var params: MovementParams = PerfectKit.params_of(rate)
		var window: int = config.seconds_to_ticks(PerfectKit.WINDOW_SECONDS)
		var validator: SkillActionValidator = SkillActionValidator.new(course.opportunity_set,
				HazardField.new(course.build_proxies(), config), params, FlowKit.economy(rate),
				config, Kit.RACE_ID)
		var rate_rows: int = 0
		var rate_good: int = 0
		lines.append("")
		lines.append("## %d ticks per second: window %d ticks (%.4f s), validator window %d"
				% [rate, window, float(window) / float(rate), validator.window_ticks()])
		lines.append("")
		lines.append("| Opportunity | Action | Proxies | Lane to target | Speed (m/s) "
				+ "| Approach tick | Contact (ticks) | Last safe: validator / formula "
				+ "| Window (racing ticks) | Window (race time, s) | One tick before "
				+ "| Window ticks clear | One tick after | Holds |")
		lines.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
		var pairs: int = 0
		for index: int in validator.opportunity_count():
			var opportunity: SkillOpportunity = validator.opportunity_at(index)
			for pair: Vector2i in PerfectKit.lane_pairs(opportunity):
				pairs += 1
				for speed: float in SPEEDS:
					lines.append(_row(course, validator, config, params, window, opportunity,
							pair, speed))
					rate_rows += 1
					rate_good += 1 if _row_ok else 0
					if not _row_ok:
						print("WINDOWS_FAIL rate=%d %s" % [rate, lines[lines.size() - 1]])
		var rate_summary: String = ("WINDOWS_RATE rate=%d window=%d opportunities=%d "
				+ "lane_pairs=%d rows=%d holds=%d") % [rate, window,
				validator.opportunity_count(), pairs, rate_rows, rate_good]
		print(rate_summary)
		lines.append("")
		lines.append("`%s`" % rate_summary)
		rows += rate_rows
		good += rate_good
	var summary: String = "WINDOWS_SUMMARY rows=%d holds=%d" % [rows, good]
	print(summary)
	lines.append("")
	lines.append("`%s`" % summary)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("WINDOWS_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	quit(0 if good == rows and rows > 0 else 1)


func _header() -> PackedStringArray:
	return PackedStringArray([
		"# Perfect windows of the greybox course (task 02-perfect-dodge-slide)",
		"",
		"Written by `tools/dev/godot --headless -s res://tests/flow/windows_tool.gd"
				+ " -- --out=<this file>`; the run is recorded in `COMMANDS.md` of this"
				+ " folder. Rules: docs/FLOW_SYSTEM.md section 14.3 and TD-048.",
		"",
		"Each row is one skill opportunity, one direction and one speed. The racer stands"
				+ " on the ground in the centre of the lane of the hazard at `approach_s` plus 0.37"
				+ " of the way of one tick (the approach trigger), at the racing tick at"
				+ " which a racer at that speed from the start line would be there (column"
				+ " *Approach tick*), running at the speed held constant.",
		"",
		"- *Contact*: the ticks from the approach until the front of the racer, running"
				+ " straight on, would meet the near face of the first proxy (the scheduled"
				+ " blocker 202: as the proxy moves on its schedule).",
		"- *Last safe*: the last start of the action, in ticks after the approach, by"
				+ " `SkillActionValidator.last_safe_offset` (the sweep of the race) and by"
				+ " the formula `last_safe` of `tests/flow/perfect_kit.gd` (a dodge: the"
				+ " contact less the ticks of lane change that carry the racer volume out of"
				+ " the lateral reach of the blocker; a slide: the contact; both rounded"
				+ " down).",
		"- *Window*: the `seconds_to_ticks(0.20)` ticks up to and including the last"
				+ " safe initiation, as racing ticks (race time in ticks), and as the race"
				+ " time of the start of its first and of its last tick.",
		"- *One tick before*, *Window ticks clear*, *One tick after*: the action run by"
				+ " the movement integrator on the proxies of the opportunity, pressed one"
				+ " tick before the window (safe, outside the window), on every tick of the"
				+ " window, and one tick after the last safe initiation (a hit).",
		"- *Lane to target*: a dodge has one row per target lane next to the lane of the"
				+ " hazard (a blocker with a free lane on both sides: two rows per speed); a"
				+ " slide stays in its lane.",
		"- *Holds*: validator and formula agree, the window lies after the approach"
				+ " trigger, every tick of it clears, the tick before it clears and the tick"
				+ " after it hits.",
	])


## One row of the table: the window of `opportunity` from the lane `pair.x` into the lane
## `pair.y` (a slide: its own lane) at `speed`. Sets `_row_ok`.
func _row(course: RaceCourse, validator: SkillActionValidator, config: SimulationConfig,
		params: MovementParams, window: int, opportunity: SkillOpportunity, pair: Vector2i,
		speed: float) -> String:
	var proxy: CollisionProxy = PerfectKit.proxy_of(course, opportunity.proxy_ids[0])
	var field: HazardField = PerfectKit.field_of(course, opportunity, config)
	var lane: int = pair.x
	var target: int = pair.y
	var step: float = speed * params.tick_seconds
	var s0: float = opportunity.approach_s + PerfectKit.OFFSET * step
	var tick0: int = floori(s0 / step)
	var last: int = validator.last_safe_offset(opportunity.id, tick0, s0, speed, lane, target,
			HORIZON)
	var formula: int = PerfectKit.last_safe(proxy, params, config, opportunity.action, s0, step,
			tick0)
	var contact: float = PerfectKit.entry_ticks(proxy, config, s0, step, tick0,
			0.5 * params.racer_length, HORIZON)
	var first: int = last - window + 1
	var clear_ticks: int = 0
	var before: String = "n/a"
	var before_ok: bool = true
	var after_hits: bool = false
	if last >= 0:
		var lead: int = maxi(0, last - window - 1)
		for start: int in range(maxi(0, last - window), last + 2):
			var bits: int = PerfectKit.sweep(opportunity, field, params, s0 + step * lead, lane,
					speed, tick0 + lead, start - lead, target)
			var harmed: bool = (bits & HARM) != 0
			if start == last - window:
				before = "hit" if harmed else "clear"
				before_ok = not harmed
			elif start <= last:
				clear_ticks += 0 if harmed else 1
			else:
				after_hits = harmed
	_row_ok = (last >= 0 and last == formula and first >= 0 and clear_ticks == window
			and before_ok and after_hits)
	var rate: float = float(config.ticks_per_second)
	var proxies: PackedStringArray = PackedStringArray()
	for proxy_id: int in opportunity.proxy_ids:
		proxies.append(str(proxy_id))
	return ("| %d | %s | %s | %d to %d | %.0f | %d | %.2f | %d / %d | %d to %d | %.4f to %.4f "
			+ "| %s | %d of %d | %s | %s |") % [opportunity.id, ACTION_NAMES[opportunity.action],
			", ".join(proxies), lane, target, speed, tick0, contact, last, formula, tick0 + first,
			tick0 + last, float(tick0 + first) / rate, float(tick0 + last) / rate, before,
			clear_ticks, window, "hit" if after_hits else "clear", "yes" if _row_ok else "NO"]
