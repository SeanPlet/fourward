extends SceneTree
## Records the recovery script with skill actions of the greybox course and writes it as data
## (docs/plans/PHASE_02.md section 4.3; docs/FLOW_SYSTEM.md section 17.3):
##   tools/dev/godot --headless -s res://tests/flow/record_skill_recovery.gd
## One race of the skill pilot (tests/flow/skill_pilot.gd) with the plan of
## tests/flow/guard_recovery_kit.gd at `RECORD_RATE` ticks per second; its presses are stored with
## their race time in seconds in resources/maps/greybox_scripts/recovery_skill.tres, beside the
## scripts of tests/race/record_scripts.gd. The script is then played at each tick rate of the
## suites, twice, and judged by `GuardRecoveryKit.script_problems`; the tool prints one
## `SKILL_SCRIPT` line per rate and exits 0 only if both rates give a validated finish with equal
## hashes, 1 if not. The file is committed: the suites read it, not this tool. Run it again only
## when the course, the tunables or the rules change on purpose, and say so in the evidence.

const Kit := preload("res://tests/race/race_kit.gd")
const SkillPilot := preload("res://tests/flow/skill_pilot.gd")
const RecoveryKit := preload("res://tests/flow/guard_recovery_kit.gd")

const RECORD_RATE: int = 120
## The seed after those of the 14 scripts of tests/race/record_scripts.gd (20261201 to 20261214).
const RACE_SEED: int = 20261215
const SLOT: int = 0
const SPEED: float = 12.0
const DESCRIPTION: String = ("Middle start. Perfect slides and dodges (42, 82, 103, 123), BOOST,"
		+ " then the gap 142 with FLOW, combo and boost: a fall and a respawn at the anchor;"
		+ " a perfect slide under 172 after it.")


func _initialize() -> void:
	var recording: RaceInputScript = record()
	var path: String = Kit.SCRIPT_FOLDER + RecoveryKit.SKILL_SCRIPT + ".tres"
	var saved: Error = ResourceSaver.save(recording, path)
	print("RECORDED %s entries=%d saved=%s problems=%s" % [RecoveryKit.SKILL_SCRIPT,
			recording.entry_count(), error_string(saved), recording.problems()])
	var failed: int = 0 if saved == OK and recording.problems().is_empty() else 1
	var loaded: RaceInputScript = Kit.load_recording(RecoveryKit.SKILL_SCRIPT)
	for rate: int in Kit.RATES:
		var facts: Dictionary = RecoveryKit.play_script(loaded, rate)
		var problems: PackedStringArray = RecoveryKit.script_problems(RecoveryKit.SKILL_SCRIPT,
				facts)
		if RecoveryKit.repeat_hashes(loaded, rate) != facts["hashes"]:
			problems.append("the second run does not give the same state hashes")
		var line: Dictionary = RecoveryKit.line_of(RecoveryKit.SKILL_SCRIPT, rate, facts)
		line["problems"] = problems
		print("SKILL_SCRIPT %s" % JSON.stringify(line))
		failed += 0 if problems.is_empty() else 1
	print("SKILL_SCRIPT_SUMMARY rates=%d failed=%d" % [Kit.RATES.size(), failed])
	quit(1 if failed > 0 else 0)


## One race of the skill pilot; its presses as a recorded script.
func record() -> RaceInputScript:
	var race_setup: RaceSetup = Kit.make_setup(RECORD_RATE, PackedInt32Array([SLOT]), SPEED)
	race_setup.race_seed = RACE_SEED
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var pilot: SkillPilot = SkillPilot.new(race_setup.course, simulation.get_params(),
			race_setup.config, RACE_SEED)
	pilot.plan = RecoveryKit.SKILL_PLAN.duplicate(true)
	pilot.boost_at_s = RecoveryKit.SKILL_BOOST_AT_S
	pilot.crash_ids = RecoveryKit.SKILL_CRASH_IDS.duplicate()
	pilot.prepare()
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = StringName(RecoveryKit.SKILL_SCRIPT)
	recording.description = DESCRIPTION
	recording.course_id = race_setup.course.course_id
	recording.slot = SLOT
	recording.race_seed = RACE_SEED
	recording.recorded_speed_mps = SPEED
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(SLOT + 1)
	simulation.copy_state_to(view)
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		var racer: RacerState = view.racer_of_slot(SLOT)
		var bits: int = 0
		if tick >= view.start_tick and not racer.finished:
			bits = pilot.decide(tick - view.start_tick, racer.motion, racer.flow)
		if bits != 0:
			recording.times_seconds.append(float(tick - view.start_tick) / float(RECORD_RATE))
			recording.pressed.append(bits)
		inputs[SLOT] = InputFrame.create(tick, bits, 0)
		simulation.step(inputs)
		simulation.copy_state_to(view)
	print("SKILL_PILOT press_ticks=%s" % pilot.press_ticks())
	return recording
