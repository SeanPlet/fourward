extends SceneTree
## Records the input scripts of the greybox course and writes them as data
## (docs/plans/PHASE_01.md section 4.4 and risk P12):
##   tools/dev/godot --headless -s res://tests/race/record_scripts.gd
## Each plan of `PLANS` is one race of the recording pilot (tests/race/recording_pilot.gd) at
## `RECORD_RATE` ticks per second. Its presses are stored with their race time in seconds in
## resources/maps/greybox_scripts/<id>.tres. Every script is then played at each tick rate of
## the suites, twice, and judged by `CleanFinishChecker`; the tool prints one line per script
## and exits non-zero if a clean script is not clean or a recovery script does not finish.
## The files are committed: the suites and tests/race/finish_runs.gd read the files, not this
## tool. Run it again only when the course, the tunables or the rules of the movement change
## on purpose, and say so in the evidence of that task.

const Kit := preload("res://tests/race/race_kit.gd")
const Pilot := preload("res://tests/race/recording_pilot.gd")

const RECORD_RATE: int = 120
const FIRST_RACE_SEED: int = 20261201
## `clean`: false for a recovery scenario, whose pilot is blind to the proxies of `ignored`.
const PLANS: Array[Dictionary] = [
	{"id": "clean_01", "slot": 0, "speed": 12.0, "dodge": 0.0, "wander": 0.0, "hop": 0.0,
		"home": -1, "ignored": [], "clean": true,
		"text": "Middle start. Jumps and slides in its lane; changes lane for blockers only."},
	{"id": "clean_02", "slot": 0, "speed": 12.0, "dodge": 1.0, "wander": 0.0, "hop": 0.0,
		"home": -1, "ignored": [], "clean": true,
		"text": "Middle start. Changes lane wherever a lane beside it is free."},
	{"id": "clean_03", "slot": 0, "speed": 12.0, "dodge": 0.5, "wander": 0.3, "hop": 0.0,
		"home": -1, "ignored": [], "clean": true,
		"text": "Middle start. Mixes dodges with jumps and slides, and wanders."},
	{"id": "clean_04", "slot": 0, "speed": 12.0, "dodge": 0.3, "wander": 0.2, "hop": 0.4,
		"home": -1, "ignored": [], "clean": true,
		"text": "Middle start. Adds jumps and slides on free stretches."},
	{"id": "clean_05", "slot": 1, "speed": 12.0, "dodge": 0.0, "wander": 0.0, "hop": 0.3,
		"home": -1, "ignored": [], "clean": true,
		"text": "Start in lane 1. Jumps and slides in its lane, with some for no reason."},
	{"id": "clean_06", "slot": 1, "speed": 12.0, "dodge": 0.6, "wander": 0.4, "hop": 0.0,
		"home": -1, "ignored": [], "clean": true,
		"text": "Start in lane 1. Dodges often and wanders."},
	{"id": "clean_07", "slot": 2, "speed": 12.0, "dodge": 0.2, "wander": 0.5, "hop": 0.2,
		"home": -1, "ignored": [], "clean": true,
		"text": "Start in lane 3. Wanders on every second free stretch."},
	{"id": "clean_08", "slot": 2, "speed": 12.0, "dodge": 0.8, "wander": 0.1, "hop": 0.0,
		"home": 3, "ignored": [], "clean": true,
		"text": "Start in lane 3. Dodges, and returns to lane 3 on free stretches."},
	{"id": "clean_09", "slot": 3, "speed": 12.0, "dodge": 0.4, "wander": 0.3, "hop": 0.3,
		"home": -1, "ignored": [], "clean": true,
		"text": "Start in lane 0. A mix of every answer."},
	{"id": "clean_10", "slot": 3, "speed": 12.0, "dodge": 0.0, "wander": 0.6, "hop": 0.2,
		"home": -1, "ignored": [], "clean": true,
		"text": "Start in lane 0. Wanders a lot; jumps and slides at hazards."},
	{"id": "clean_18", "slot": 0, "speed": 18.0, "dodge": 0.3, "wander": 0.2, "hop": 0.0,
		"home": -1, "ignored": [], "clean": true,
		"text": "Middle start at the speed cap of 18 m/s, set through the base speed."},
	{"id": "recovery_minor", "slot": 0, "speed": 12.0, "dodge": 0.0, "wander": 0.0, "hop": 0.0,
		"home": 2, "ignored": [12], "clean": false,
		"text": "Runs into the low barricade of the first row (proxy 12): a minor hit."},
	{"id": "recovery_major", "slot": 0, "speed": 12.0, "dodge": 0.0, "wander": 0.0, "hop": 0.0,
		"home": 2, "ignored": [202], "clean": false,
		"text": "Stays in the lane of the scheduled blocker (proxy 202): a major hit."},
	{"id": "recovery_fall", "slot": 0, "speed": 12.0, "dodge": 0.0, "wander": 0.0, "hop": 0.0,
		"home": 2, "ignored": [142], "clean": false,
		"text": "Does not jump the gap (proxy 142): a fall and a respawn at the anchor."},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Kit.SCRIPT_FOLDER))
	var failed: int = 0
	for index: int in PLANS.size():
		var plan: Dictionary = PLANS[index]
		var recording: RaceInputScript = record(plan, FIRST_RACE_SEED + index)
		var path: String = Kit.SCRIPT_FOLDER + str(plan["id"]) + ".tres"
		var saved: Error = ResourceSaver.save(recording, path)
		var line: String = "RECORDED %s entries=%d saved=%s" % [plan["id"],
				recording.entry_count(), error_string(saved)]
		var good: bool = saved == OK and recording.problems().is_empty()
		for rate: int in Kit.RATES:
			var first: CleanFinishChecker = Kit.play(recording, rate)["checker"]
			var second: CleanFinishChecker = Kit.play(recording, rate)["checker"]
			var verdict: PackedStringArray = first.verdict(second, 0)
			var summary: Dictionary = first.summary()
			line += " | %d/s finish_tick=%d hits=%d falls=%d verdict=%s" % [rate,
					summary["finish_tick"], summary["hits"], summary["falls"],
					"clean" if verdict.is_empty() else str(verdict)]
			if bool(plan["clean"]):
				good = good and verdict.is_empty()
			else:
				good = good and first.has_finished() and first.get_hashes() == second.get_hashes()
		print(line)
		failed += 0 if good else 1
	print("RECORD_SUMMARY scripts=%d failed=%d" % [PLANS.size(), failed])
	quit(1 if failed > 0 else 0)


## One race of the pilot; its presses as a recorded script.
func record(plan: Dictionary, race_seed: int) -> RaceInputScript:
	var slot: int = plan["slot"]
	var speed: float = plan["speed"]
	var race_setup: RaceSetup = Kit.make_setup(RECORD_RATE, PackedInt32Array([slot]), speed)
	race_setup.race_seed = race_seed
	var simulation: RaceSimulation = Kit.make_race(race_setup)
	var pilot: Pilot = Pilot.new(race_setup.course, simulation.get_params(), race_seed)
	pilot.dodge_share = plan["dodge"]
	pilot.wander_share = plan["wander"]
	pilot.hop_share = plan["hop"]
	pilot.home_lane = plan["home"]
	pilot.ignored = PackedInt32Array(plan["ignored"])
	var recording: RaceInputScript = RaceInputScript.new()
	recording.script_id = StringName(str(plan["id"]))
	recording.description = plan["text"]
	recording.course_id = race_setup.course.course_id
	recording.slot = slot
	recording.race_seed = race_seed
	recording.recorded_speed_mps = speed
	var view: RaceState = RaceState.new()
	var inputs: Array[InputFrame] = []
	inputs.resize(slot + 1)
	simulation.copy_state_to(view)
	while view.phase != RaceState.Phase.ENDED:
		var tick: int = view.tick
		var racer: RacerState = view.racer_of_slot(slot)
		var bits: int = 0
		if tick >= view.start_tick and not racer.finished:
			bits = pilot.decide(racer.motion)
		if bits != 0:
			recording.times_seconds.append(float(tick - view.start_tick) / float(RECORD_RATE))
			recording.pressed.append(bits)
		inputs[slot] = InputFrame.create(tick, bits, 0)
		simulation.step(inputs)
		simulation.copy_state_to(view)
	return recording
