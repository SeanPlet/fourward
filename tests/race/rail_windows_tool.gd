extends SceneTree
## The windows of the rails of the fixture course of tests/race/rail_kit.gd, measured through
## the race (task 03-rail-grinding; docs/FLOW_SYSTEM.md section 20; docs/TECHNICAL_PLAN.md TD-058;
## docs/plans/PHASE_03.md section 4.3, I3 "Windows"):
##   tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=<file>
## At 60 and at 120 ticks per second and at 12 and at 18 m/s, `<file>` receives three Markdown
## tables, one row per rate and speed:
## 1. the entry of rail 701 by a jump from the ground: the stretch of take-off positions from
##    which the jump snaps, by the air step of the movement and the entry volume, and the
##    take-offs of a racer that come one tick of travel apart, each jumped in a race;
## 2. the transfer 711 from rail 701 to rail 702: the press ticks of a racer that rides rail 701
##    from before the window, each pressed in a race and ridden to the other rail;
## 3. the technical connector 721: the take-off ticks before the crossing of its point whose jump
##    is paid at its landing, each jumped in a race.
## Every window is confirmed on both sides: the tick before it and the tick after it do nothing.
##
## Exit code: 0 if every row holds (the race does what the data of the window says, the tick on
## each side of a window is outside it, and no window is shorter than the 0.30 s of TD-058 in
## ticks); 1 if not; 2 if the arguments are wrong or the file cannot be written.

const Kit := preload("res://tests/race/race_kit.gd")
const Rails := preload("res://tests/race/rail_kit.gd")
const UserArgsScript := preload("res://scripts/app/user_args.gd")

const TRANSITION: StringName = SkillActionValidator.OUTCOME_ROUTE_TRANSITION
const GRIND: StringName = SkillActionValidator.OUTCOME_RAIL_GRIND
## Where the racers of a sweep stand inside the way of one tick: half a tick from a bound of the
## window, so that the rounding of a position decides nothing.
const PHASE: float = 0.5
## The ticks that a racer of the transfer sweep rides before the first press.
const LEAD: int = 2
## The lane from which the fork of the fixture leads on to the branch without a gap.
const FORK_LANE: int = 4

## The verdict of the last row.
var _row_ok: bool = false


func _initialize() -> void:
	var arguments: UserArgsScript = UserArgsScript.new(OS.get_cmdline_user_args())
	var out_path: String = arguments.get_text("out")
	if out_path == "" or not arguments.unknown_names(PackedStringArray(["out"])).is_empty():
		print("RAIL_WINDOWS_ERROR usage: -- --out=<file>")
		quit(2)
		return
	var lines: PackedStringArray = _header()
	var rows: int = 0
	var good: int = 0
	for table: int in 3:
		lines.append_array(_table_header(table))
		for rate: int in Kit.RATES:
			for speed: float in Rails.SPEEDS:
				var row: String = ""
				match table:
					0:
						row = _entry_row(rate, speed)
					1:
						row = _transfer_row(rate, speed)
					_:
						row = _transition_row(rate, speed)
				lines.append(row)
				rows += 1
				good += 1 if _row_ok else 0
				if not _row_ok:
					print("RAIL_WINDOWS_FAIL table=%d %s" % [table + 1, row])
	var summary: String = "RAIL_WINDOWS_SUMMARY rows=%d holds=%d" % [rows, good]
	print(summary)
	lines.append("")
	lines.append("`%s`" % summary)
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file == null:
		print("RAIL_WINDOWS_ERROR cannot write %s" % out_path)
		quit(2)
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	quit(0 if good == rows and rows > 0 else 1)


func _header() -> PackedStringArray:
	return PackedStringArray([
		"# Rail windows of the fixture course (task 03-rail-grinding)",
		"",
		"Written by `tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd"
				+ " -- --out=<this file>`; the run is recorded in `COMMANDS.md` of this folder."
				+ " Rules: docs/FLOW_SYSTEM.md section 20 and docs/TECHNICAL_PLAN.md TD-058. The"
				+ " course is the fixture of `tests/race/rail_kit.gd`: rail 701 runs 0.8 m above"
				+ " lane 1 from 30 m to 80 m with its entry volume from 30 m to 34 m, the transfer"
				+ " 711 leads from it to rail 702 with a window that opens at 50 m, and the"
				+ " technical connector 721 forks at 110 m.",
		"",
		"Every number of a row comes from a race (`RaceSimulation.step`) at that tick rate and"
				+ " base speed, with one racer; nothing is computed from the code under test"
				+ " except where a column says so. A racer of a sweep stands half the way of one"
				+ " tick from a bound of the window, so the rounding of a position decides"
				+ " nothing; the bounds themselves are tried 1e-9 m to each side.",
	])


func _table_header(table: int) -> PackedStringArray:
	match table:
		0:
			return PackedStringArray([
				"",
				"## 1. Rail entry by a jump (rail 701)",
				"",
				"- *Band ticks*: the ticks of a jump from the ground, counted from 1 at the"
						+ " take-off, at whose end the racer is not rising and has passed the"
						+ " height band of the rail (0.8 m plus and minus the tolerance of 0.3 m),"
						+ " by the air step of `MovementParams`.",
				"- *Take-offs that snap*: the stretch of take-off positions from which one of"
						+ " those ticks ends inside the entry volume (30 m to 34 m): from 30 m less"
						+ " the way of the last band tick to 34 m less the way of the first.",
				"- *Bounds*: a jump from 1e-9 m before and behind each end of that stretch, in a"
						+ " race: snaps inside, not outside (4 jumps).",
				"- *Take-off ticks*: the take-offs of a racer that come one tick of travel apart,"
						+ " the first half a tick inside the stretch, each jumped in a race; *of*"
						+ " the number that the stretch holds. *One tick before* and *after*: the"
						+ " take-off one tick of travel before the first and behind the last.",
				"- *Least*: the take-off ticks of the least favourable phase, the length of the"
						+ " stretch in ticks of travel rounded down; *0.30 s* is the trick window"
						+ " of 01 in ticks, which the reason of `entry_s_tolerance_m` names.",
				"- *Holds*: the bounds and the sweep are as said, and *Least* is at least"
						+ " *0.30 s*.",
				"",
				"| Ticks/s | Speed (m/s) | Band ticks | Take-offs that snap (m) | Length (m) "
						+ "| Bounds | Take-off ticks | Window (s) | One tick before "
						+ "| One tick after | Least (ticks) | 0.30 s (ticks) | Holds |",
				"|---|---|---|---|---|---|---|---|---|---|---|---|---|",
			])
		1:
			return PackedStringArray([
				"",
				"## 2. Rail transfer (711, from rail 701 to rail 702)",
				"",
				"- *Window*: where the window opens and closes on rail 701, by the data: 50 m and"
						+ " 50 m plus the speed cap of the rail (18 m/s) times 0.3 s. A press"
						+ " counts by the position at the start of its tick.",
				"- *Press ticks*: a racer rides rail 701 from before the window and presses the"
						+ " lane input towards rail 702 in one tick; the ticks whose press starts"
						+ " the transfer (`transfer_started`), *of* the ticks that the racer starts"
						+ " inside the window, with the position of the first and the last press.",
				"- *One tick before* and *after*: the press one tick before the first and one tick"
						+ " behind the last: no transfer, a record `outside_window`.",
				"- *Completed and paid*: the transfers of those presses that end on rail 702"
						+ " after the lane change (`grind_started` 702 `transfer`) with the records"
						+ " `granted` for the transfer and for rail 701.",
				"- *Bounds*: a racer written 1e-9 m before the opening (no transfer), at it (a"
						+ " transfer), 1e-9 m before the closing (a transfer) and at it (none).",
				"- *Holds*: all of that, and the press ticks are at least *0.30 s* in ticks.",
				"",
				"| Ticks/s | Speed (m/s) | Window (m) | Press ticks | Window (s) "
						+ "| First / last press at (m) | One tick before | One tick after "
						+ "| Completed and paid | Bounds | 0.30 s (ticks) | Holds |",
				"|---|---|---|---|---|---|---|---|---|---|---|---|",
			])
		_:
			return PackedStringArray([
				"",
				"## 3. Technical connector (721, the fork at 110 m)",
				"",
				"- *Window*: `seconds_to_ticks(0.3)`, the take-off ticks up to and including the"
						+ " tick of the crossing.",
				"- *Crossing tick*: the race tick in which the racer, running in lane 4, crosses"
						+ " the fork point (on route 0 before it, on route 1 after it).",
				"- *Paid take-offs*: a jump pressed so many ticks before the crossing tick (0: in"
						+ " it) crosses the point in the air and is paid 20 FLOW at its landing"
						+ " (record `granted`); each offset is one race. *of* the window in ticks.",
				"- *One tick earlier*: the take-off one tick before the window, and one more"
						+ " before that: the record of each. *After the crossing*: the jump one"
						+ " tick after the crossing tick.",
				"- *Holds*: every take-off of the window is paid 20 FLOW once, the two before it"
						+ " are `outside_window` and the one after the crossing `not_airborne`,"
						+ " each without a payment.",
				"",
				"| Ticks/s | Speed (m/s) | Window (ticks) | Window (s) | Crossing tick "
						+ "| Paid take-offs (ticks before the crossing) | Paid "
						+ "| One tick earlier | Two ticks earlier | After the crossing | Holds |",
				"|---|---|---|---|---|---|---|---|---|---|---|",
			])


## The row of the entry of rail A by a jump at a rate and a speed. Sets `_row_ok`.
func _entry_row(rate: int, speed: float) -> String:
	_row_ok = false
	var simulation: RaceSimulation = Rails.make_race(rate, speed)
	if simulation == null:
		return "| %d | %s | the race cannot be set up |" % [rate, speed]
	var params: MovementParams = simulation.get_params()
	var step: float = speed * params.tick_seconds
	var band: Vector2i = _band_ticks(params)
	var near: float = Rails.A_ENTRY - Rails.S_TOLERANCE - float(band.y) * step
	var far: float = Rails.A_ENTRY + Rails.S_TOLERANCE - float(band.x) * step
	var limit: int = Rails.air_ticks(params, 0.0, params.jump_speed) + 2
	# The bounds of the stretch, 1e-9 m to each side.
	var bounds: int = 0
	bounds += 0 if _jump_snaps(simulation, near - Rails.EPSILON, speed, limit) else 1
	bounds += 1 if _jump_snaps(simulation, near + Rails.EPSILON, speed, limit) else 0
	bounds += 1 if _jump_snaps(simulation, far - Rails.EPSILON, speed, limit) else 0
	bounds += 0 if _jump_snaps(simulation, far + Rails.EPSILON, speed, limit) else 1
	# The take-offs of a racer, one tick of travel apart.
	var held: int = floori((far - near) / step - PHASE) + 1
	var snapped: int = 0
	for index: int in held:
		if _jump_snaps(simulation, near + (float(index) + PHASE) * step, speed, limit):
			snapped += 1
	var before: bool = _jump_snaps(simulation, near + (PHASE - 1.0) * step, speed, limit)
	var after: bool = _jump_snaps(simulation, near + (float(held) + PHASE) * step, speed, limit)
	var least: int = floori((far - near) / step)
	var wanted: int = Kit.load_simulation(rate).seconds_to_ticks(Rails.WINDOW_SECONDS)
	_row_ok = (band.x > 0 and bounds == 4 and snapped == held and not before and not after
			and least >= wanted)
	return ("| %d | %s | %d to %d | %.4f to %.4f | %.4f | %d of 4 | %d of %d | %.4f | %s | %s "
			+ "| %d | %d | %s |") % [rate, speed, band.x, band.y, near, far, far - near, bounds,
			snapped, held, float(snapped) / float(rate), "snaps" if before else "no snap",
			"snaps" if after else "no snap", least, wanted, "yes" if _row_ok else "NO"]


## The first (x) and the last (y) tick of a jump from the ground, counted from 1 at the take-off,
## at whose end the racer is not rising and has passed the height band of rail A, by the air step
## of the movement; (0, 0) if no tick does.
func _band_ticks(params: MovementParams) -> Vector2i:
	var height: float = 0.0
	var vertical: float = params.jump_speed
	var first: int = 0
	var last: int = 0
	for tick: int in range(1, 100000):
		var start: float = height
		height += vertical * params.tick_seconds - params.gravity_height_step
		vertical -= params.gravity_speed_step
		if (vertical <= 0.0 and start >= Rails.RAIL_HEIGHT - Rails.HEIGHT_TOLERANCE
				and height <= Rails.RAIL_HEIGHT + Rails.HEIGHT_TOLERANCE):
			if first == 0:
				first = tick
			last = tick
		if vertical <= 0.0 and height <= MovementIntegrator.LANDING_TOLERANCE:
			break
	return Vector2i(first, last)


## True if the jump of a racer that stands on the ground at `s` in the lane of rail A and presses
## in the next tick snaps on to rail A (`grind_started` 701 with the tag `jump`).
func _jump_snaps(simulation: RaceSimulation, s: float, speed: float, limit: int) -> bool:
	if Rails.put_on_ground(simulation, s, Rails.A_LANE, speed) != OK:
		return false
	var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.JUMP_CONTEXT)
	for _tick: int in limit:
		if not Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_A,
				GrindJudge.TAG_JUMP).is_empty():
			return true
		events = Rails.step(simulation)
	return false


## The row of the transfer from rail A to rail B at a rate and a speed. Sets `_row_ok`.
func _transfer_row(rate: int, speed: float) -> String:
	_row_ok = false
	var simulation: RaceSimulation = Rails.make_race(rate, speed)
	if simulation == null:
		return "| %d | %s | the race cannot be set up |" % [rate, speed]
	var params: MovementParams = simulation.get_params()
	var step: float = minf(speed, Rails.RAIL_CAP) * params.tick_seconds
	var opens: float = Rails.TRANSFER_S
	var closes: float = Rails.TRANSFER_S + Rails.RAIL_CAP * Rails.WINDOW_SECONDS
	# The ride: from `LEAD` ticks and half a tick before the opening. Every press starts from the
	# same snapshot, which also drops the records of the press before it from the skill log.
	Rails.put_on_rail(simulation, Rails.RAIL_A, opens + (PHASE - float(LEAD)) * step, speed)
	var base: PackedByteArray = simulation.snapshot()
	var held: int = ceili((closes - opens) / step - PHASE)
	var started: int = 0
	var completed: int = 0
	var first_s: float = 0.0
	var last_s: float = 0.0
	var outside: Array[bool] = [false, false]
	for index: int in range(-1, held + 1):
		if simulation.restore(base) != OK:
			break
		Kit.step_idle(simulation, LEAD + index)
		var at_s: float = Rails.racer(simulation).motion.s
		var events: Array[RaceEvent] = Rails.step(simulation, InputFrame.LANE_RIGHT)
		var starts: bool = _press_starts(events)
		if index < 0 or index >= held:
			# Outside the window: no transfer, and the record of the press.
			outside[0 if index < 0 else 1] = (not starts
					and (at_s < opens if index < 0 else at_s >= closes)
					and Rails.reasons(simulation, TRANSITION, Rails.TRANSFER) == "outside_window")
			continue
		if not starts or at_s < opens or at_s >= closes:
			continue
		started += 1
		if index == 0:
			first_s = at_s
		last_s = at_s
		for _tick: int in params.lane_change_ticks - 1:
			events = Rails.step(simulation)
		if (Rails.tagged(events, RaceEvents.GRIND_STARTED, Rails.RAIL_B,
				GrindJudge.TAG_TRANSFER).size() == 1
				and Rails.reasons(simulation, TRANSITION, Rails.TRANSFER) == "granted"
				and Rails.reasons(simulation, GRIND, Rails.RAIL_A) == "granted"
				and Rails.racer(simulation).grind.rail_id == Rails.RAIL_B):
			completed += 1
	# The bounds, by racers written on to the rail.
	var places: PackedFloat64Array = [opens - Rails.EPSILON, opens, closes - Rails.EPSILON, closes]
	var bounds: int = 0
	for index: int in places.size():
		Rails.put_on_rail(simulation, Rails.RAIL_A, places[index], speed)
		var pressed: bool = _press_starts(Rails.step(simulation, InputFrame.LANE_RIGHT))
		bounds += 1 if pressed == (index == 1 or index == 2) else 0
	var wanted: int = Kit.load_simulation(rate).seconds_to_ticks(Rails.WINDOW_SECONDS)
	_row_ok = (bounds == 4 and started == held and completed == held and outside[0]
			and outside[1] and held >= wanted)
	return ("| %d | %s | %.4f to %.4f | %d of %d | %.4f | %.4f / %.4f | %s | %s | %d of %d "
			+ "| %d of 4 | %d | %s |") % [rate, speed, opens, closes, started, held,
			float(started) / float(rate), first_s, last_s,
			"outside_window" if outside[0] else "NOT as said",
			"outside_window" if outside[1] else "NOT as said", completed, held, bounds, wanted,
			"yes" if _row_ok else "NO"]


## True if the events hold `transfer_started` of the transfer of the fixture to the right.
func _press_starts(events: Array[RaceEvent]) -> bool:
	return not Rails.tagged(events, RaceEvents.TRANSFER_STARTED, Rails.TRANSFER,
			GrindJudge.TAG_RIGHT).is_empty()


## The row of the technical connector at a rate and a speed. Sets `_row_ok`.
func _transition_row(rate: int, speed: float) -> String:
	_row_ok = false
	var simulation: RaceSimulation = Rails.make_race(rate, speed)
	if simulation == null:
		return "| %d | %s | the race cannot be set up |" % [rate, speed]
	var params: MovementParams = simulation.get_params()
	var step: float = speed * params.tick_seconds
	var window: int = Kit.load_simulation(rate).seconds_to_ticks(Rails.WINDOW_SECONDS)
	# The racer crosses the fork point in the tick `lead` after this state, half a tick before it
	# at the start of that tick.
	var lead: int = window + 3
	Rails.put_on_ground(simulation, Rails.FORK_S - (float(lead) + PHASE) * step, FORK_LANE, speed)
	var base: PackedByteArray = simulation.snapshot()
	Kit.step_idle(simulation, lead)
	var crossing_tick: int = simulation.get_tick()
	var before: RacerState = Rails.racer(simulation)
	Kit.step_idle(simulation, 1)
	var beyond: RacerState = Rails.racer(simulation)
	var crosses: bool = (before.motion.route_id == 0 and before.motion.s < Rails.FORK_S
			and beyond.motion.route_id == 1)
	var air: int = Rails.air_ticks(params, 0.0, params.jump_speed)
	var paid: int = 0
	var first: int = 0
	var last: int = 0
	for offset: int in range(window - 1, -1, -1):
		if _take_off_record(simulation, base, lead - offset, lead + air + 2) == "granted 20":
			paid += 1
			if paid == 1:
				first = offset
			last = offset
	var earlier: String = _take_off_record(simulation, base, lead - window, lead + air + 2)
	var two_earlier: String = _take_off_record(simulation, base, lead - window - 1,
			lead + air + 2)
	var after: String = _take_off_record(simulation, base, lead + 1, lead + air + 3)
	_row_ok = (crosses and paid == window and first == window - 1 and last == 0
			and earlier == "outside_window 0" and two_earlier == "outside_window 0"
			and after == "not_airborne 0")
	return "| %d | %s | %d | %.4f | %d | %d to %d | %d of %d | %s | %s | %s | %s |" % [rate,
			speed, window, float(window) / float(rate), crossing_tick, first, last, paid, window,
			earlier, two_earlier, after, "yes" if _row_ok else "NO"]


## A race from the snapshot `base` in which the racer presses JUMP_CONTEXT in the tick `press`
## after it and nothing else for `ticks` ticks. Returns the reasons of the records of the
## technical connector, and the FLOW that the racer has at the end.
func _take_off_record(simulation: RaceSimulation, base: PackedByteArray, press: int,
		ticks: int) -> String:
	if simulation.restore(base) != OK:
		return "the snapshot is refused"
	for index: int in ticks:
		Rails.step(simulation, InputFrame.JUMP_CONTEXT if index == press else 0)
	return "%s %d" % [Rails.reasons(simulation, TRANSITION, Rails.TRANSITION),
			Rails.racer(simulation).flow.meter]
