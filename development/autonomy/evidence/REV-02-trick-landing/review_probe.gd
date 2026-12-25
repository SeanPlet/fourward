extends SceneTree
## Reviewer probe of REV-02-trick-landing (read-only use of the project's own helpers):
##   tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-trick-landing/review_probe.gd
## A: JUMP alone pressed in every tick for 10 s on the flat track of the fixture course (the case of
##    AC5 that tests/flow/test_trick_landing.gd covers as JUMP | JUMP_CONTEXT), at 60 and 120 ticks
##    per second and 12 and 18 m/s. Jump starts are counted as ticks in which the vertical speed
##    rises (a racer that lands and jumps again inside one tick is airborne at every sample).
## B: the LANDING_HIT variant of the suite (a low barricade where the racer comes down): the tick of
##    the hit against the predicted contact, and the launch records.
## C: a hit in the landing tick itself: a low barricade placed so that the racer reaches it only in
##    the predicted contact tick; the records of the launch must close unpaid with reason hit.
## Exit code 0 if every case holds, 1 otherwise.

const Launch := preload("res://tests/flow/launch_kit.gd")
const Kit := preload("res://tests/race/race_kit.gd")

const FLAT_S: float = 170.0
const SPAM_SECONDS: float = 10.0

var _failures: int = 0


func _initialize() -> void:
	for rate: int in Launch.RATES:
		for speed: float in Launch.SPEEDS:
			_jump_spam(rate, speed)
			_landing_hit(rate, speed)
			_hit_in_the_landing_tick(rate, speed)
	print("REVIEW_PROBE_SUMMARY failures=%d" % _failures)
	quit(1 if _failures > 0 else 0)


func _jump_spam(rate: int, speed: float) -> void:
	var simulation: RaceSimulation = Launch.race_at(rate, speed, Launch.fixture(), FLAT_S,
			Launch.FIXTURE_LANE)
	if simulation == null:
		_fail("A rate=%d speed=%s no race" % [rate, speed])
		return
	var events: Array[RaceEvent] = []
	var jumps: int = 0
	var airborne_ticks: int = 0
	var vertical: float = Launch.motion_now(simulation).vertical_speed
	var ticks: int = roundi(SPAM_SECONDS * float(rate))
	for index: int in ticks:
		var inputs: Array[InputFrame] = [InputFrame.create(simulation.get_tick(), InputFrame.JUMP)]
		events.append_array(simulation.step(inputs))
		var motion: MotionState = Launch.motion_now(simulation)
		if motion.vertical_speed > vertical + 0.000001:
			jumps += 1
		vertical = motion.vertical_speed
		if motion.mode == MotionState.Mode.AIRBORNE:
			airborne_ticks += 1
	var state: RaceState = Kit.read_state(simulation)
	var racer: RacerState = state.racers[0]
	var grants: int = Kit.events_of(events, RaceEvents.FLOW_GRANTED).size()
	var log_size: int = simulation.get_skill_log().size()
	var hits: int = Kit.events_of(events, RaceEvents.HIT).size()
	var launch_open: bool = racer.launch.is_open()
	var line: String = ("REVIEW_A rate=%d speed=%s jump_starts=%d airborne_ticks=%d/%d meter=%d"
			+ " combo=%d grants=%d records=%d hits=%d launch_open=%s s=%.2f") % [rate, speed, jumps,
			airborne_ticks, ticks, racer.flow.meter, racer.flow.combo_count, grants, log_size, hits,
			launch_open, racer.motion.s]
	print(line)
	if (jumps < 2 or racer.flow.meter != 0 or racer.flow.combo_count != 0 or grants != 0
			or log_size != 0 or hits != 0 or launch_open):
		_fail(line)


func _landing_hit(rate: int, speed: float) -> void:
	var plain: Dictionary = _take_off(rate, speed, Launch.fixture())
	if plain.is_empty():
		_fail("B rate=%d speed=%s no plain flight" % [rate, speed])
		return
	var free: Dictionary = Launch.fly(plain["simulation"], {})
	var landed: Variant = Launch.after_tick(free, "places", plain["windows"]["contact"])
	if landed == null:
		_fail("B rate=%d speed=%s no landing" % [rate, speed])
		return
	var course: RaceCourse = Launch.fixture(0.05, 140.0, PackedFloat64Array([landed]),
			PackedStringArray(["..L.."]))
	_report_hit("REVIEW_B", rate, speed, course)


func _hit_in_the_landing_tick(rate: int, speed: float) -> void:
	# The barricade lies just ahead of the place of the contact, so the swept body meets it in the
	# contact tick at the earliest; its row is the centre of the barricade.
	var plain: Dictionary = _take_off(rate, speed, Launch.fixture())
	if plain.is_empty():
		_fail("C rate=%d speed=%s no plain flight" % [rate, speed])
		return
	var free: Dictionary = Launch.fly(plain["simulation"], {})
	var contact: int = plain["windows"]["contact"]
	var before: Variant = Launch.after_tick(free, "places", contact - 1)
	var at: Variant = Launch.after_tick(free, "places", contact)
	if before == null or at == null:
		_fail("C rate=%d speed=%s no places" % [rate, speed])
		return
	var row: float = 0.5 * (float(before) + float(at)) + 0.5
	var course: RaceCourse = Launch.fixture(0.05, 140.0, PackedFloat64Array([row]),
			PackedStringArray(["..L.."]))
	_report_hit("REVIEW_C", rate, speed, course)


## Flies the course with a press on the first tick of the trick window and prints the hit against
## the contact and the launch records. Fails if FLOW is paid or a record is not closed by the hit.
func _report_hit(tag: String, rate: int, speed: float, course: RaceCourse) -> void:
	var flight: Dictionary = _take_off(rate, speed, course)
	if flight.is_empty():
		_fail("%s rate=%d speed=%s no take-off" % [tag, rate, speed])
		return
	var windows: Dictionary = flight["windows"]
	var simulation: RaceSimulation = flight["simulation"]
	var run: Dictionary = Launch.fly(simulation, {windows["trick_first"]: InputFrame.JUMP_CONTEXT})
	var hits: Array[RaceEvent] = Kit.events_of(run["events"], RaceEvents.HIT)
	var hit_tick: int = hits[0].tick if not hits.is_empty() else -1
	var records: PackedStringArray = PackedStringArray()
	var closed_by_hit: int = 0
	for entry: SkillLogEntry in Launch.records(simulation):
		records.append("%s/%s@%d+%d" % [entry.outcome, entry.reason, entry.tick, entry.flow_change])
		if entry.reason == SkillActionValidator.REASON_HIT and entry.tick == hit_tick:
			closed_by_hit += 1
	var height_before: Variant = Launch.after_tick(run, "heights", hit_tick - 1)
	var line: String = ("%s rate=%d speed=%s contact=%d hit=%d hit_minus_contact=%d hits=%d"
			+ " height_before_hit=%s paid=%d records=%s") % [tag, rate, speed, windows["contact"],
			hit_tick, hit_tick - int(windows["contact"]), hits.size(), str(height_before),
			Launch.paid(simulation), ",".join(records)]
	print(line)
	if hits.size() != 1 or Launch.paid(simulation) != 0 or closed_by_hit != 2:
		_fail(line)


## A race placed before the ramp of `course`, stepped to its take-off, with the windows of the
## suite's formulas. Empty if it does not take off.
func _take_off(rate: int, speed: float, course: RaceCourse) -> Dictionary:
	var simulation: RaceSimulation = Launch.race_before_ramp(rate, speed, course)
	if simulation == null:
		return {}
	var launch: LaunchState = Launch.step_to_take_off(simulation, 3 * rate)
	if not launch.is_open():
		return {}
	var motion: MotionState = Launch.motion_now(simulation)
	return {
		"simulation": simulation,
		"windows": Launch.windows(rate, launch.take_off_tick, Launch.launch_of(course), motion),
	}


func _fail(text: String) -> void:
	_failures += 1
	print("REVIEW_PROBE_FAIL %s" % text)
