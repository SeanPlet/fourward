# Handover: 01-race-simulation

_Session 2, 2026-12-24, HEAD `d44dec7`. Session 1 left no file at all (no handover, no code): the task
started from nothing in session 2._

## CHECKPOINT (supervisor message at 67 % context, session 2): READ THIS FIRST

**Nothing has been compiled or run yet. No Bash command was run in session 2.** Everything below is
written but unverified: the first `tools/dev/import` decides what must be fixed.

**Written (on disk, not compiled):**
- `scripts/race/race_events.gd` (`RaceEvents`: type constants, `ORDER`, tags, `order_of`)
- `scripts/race/race_event_bus.gd` (`RaceEventBus`: `event_confirmed`, `publish`, `publish_all`,
  `last_event_id`; delivers only an id above the last delivered one; drops non-confirmed events)
- `scripts/race/race_course.gd` (`RaceCourse` Resource: lanes, `route_length_m`, `finish_s`,
  `checkpoints`, `start_lanes`, `countdown_seconds`, `time_limit_seconds`, `shape_keys`, `shapes`,
  `row_s`, `row_cells`, `anchors`; `lane_center`, `stage_count`, `gate_s`, `proxy_id`,
  `build_proxies`, `centerline_transform`, `to_world`, `reach_start`, `reach_end`, `problems`)
- `scripts/race/racer_state.gd`, `race_state.gd` (canonical bytes; `Phase`; `racer_of_slot`,
  `place_of`), `race_setup.gd` (`problems()`), `race_progress_tracker.gd` (`advance`,
  `crossing_fraction`, `is_ahead`, `rank`, `stage_progress`), `race_simulation.gd` (setup, get_tick,
  get_start_tick, get_limit_ticks, get_params, get_setup_problems, step, copy_state_to, snapshot,
  restore, state_hash), `race_input_script.gd` (`RaceInputScript` Resource), `input_script_player.gd`
  (`InputScriptPlayer`), `clean_finish_checker.gd` (`CleanFinishChecker`: `observe(simulation, events)`,
  `problems`, `verdict(repeat, engine_errors)`, `summary`, `get_hashes`, `get_hits_by_proxy`)
- `resources/maps/greybox_course.tres` (32 rows from 40 m to 700 m, finish 720 m, checkpoints
  190/370/550, start lanes 2/1/3/0, gap in row 300 lane 2 with anchor at 290, scheduled blocker in
  row 424 lane 2, anchors at 195/290/375/555 in lane 2). **Risk:** the typed-array lines
  `shapes = Array[ExtResource("2_proxy")]([...])` and `anchors = Array[ExtResource("3_anchor")]([...])`
  were written by hand and may not load: if the import or a load fails, fix that syntax first.

**Not written yet (in this order):**
1. `tests/race/record_scripts.gd`: the recording pilot (a test tool, plan risk P12, not an AI). It
   drives a `RaceSimulation` on the greybox course with full knowledge of the proxies and writes
   `resources/maps/greybox_scripts/clean_01.tres` to `clean_10.tres` (slots varied), `clean_18.tres`
   (movement `base_speed_mps` 18), `recovery_minor.tres`, `recovery_major.tres`, `recovery_fall.tres`
   with `ResourceSaver`. Pilot rules: per proxy in its lane decide at a time lead of 0.67 s (lane
   change to the nearest free lane), jump at 0.30 s lead for `low` and `gap`, slide at 0.35 s lead for
   `overhead`; `blocks` and the scheduled blocker (lane 2, reach 399.5 to 424.5 m) only by lane change;
   seeded style choices make the ten scripts differ; the recovery scripts ignore one proxy id each.
   Command: `tools/dev/godot --headless -s res://tests/race/record_scripts.gd`.
2. Suites `tests/race/test_race_course.gd`, `test_race_progress.gd`, `test_race_simulation.gd`,
   `test_race_determinism.gd` (pins per rate, snapshot/restore/replay of 30 ticks),
   `test_race_events.gd`, `test_race_event_bus.gd`, `test_recorded_scripts.gd` (ten clean at 60 and
   120, one at 18 m/s, three recovery scenarios); `tests/data/test_course_data.gd` (lane width against
   01, lane count, 110 s of 04, countdown); architecture lists (`IMPLEMENTED` in
   `tests/architecture/test_interface_document.gd`; `KNOWN_SIMULATION_SCRIPTS` and the count in
   `test_layer_rules.gd`).
3. `tests/race/finish_runs.gd` (`--out=<file>`; ten scripts, each twice, one JSON line per race, exit
   non-zero unless all clean; engine errors counted with `tests/harness/engine_error_capture.gd` via
   `OS.add_logger`) and `tests/race/step_cost.gd` (microseconds per step for 1 and 4 racers at 60 and
   120; restore plus replay of 30 ticks).
4. Documents: ARCHITECTURE (1.1, 1.3 `resources/maps` first phase, 2.2 state note, 3.3, section 4
   state paragraph, 4.1 tick 0, 4.4 to 4.7 blocks rewritten to equal the scripts, 4.10 rows, new 4.16
   race section with blocks of every new class, section 5 Race row); TECHNICAL_PLAN appended (TD-033
   tick 0 / countdown / events / race rules; TD-034 A-022 evidence and TD-004 item 6 step and replay
   cost; new A entries that supersede A-022 and A-024); KNOWN_ISSUES (KI-013, KI-042);
   DEVELOPMENT_STATUS task log row and counts; TESTING_GUIDE section 9.
5. Evidence `development/autonomy/evidence/01-race-simulation/COMMANDS.md` (every command with its
   real output) and `finish_runs.jsonl` (written by the command of the task description).

**EXACT NEXT ACTION:** `tools/dev/import`; fix every parse error of `scripts/race` and the load of
`greybox_course.tres`. Then write item 1 and run it.

## Design (settled; implement as written)

- **Tick 0** is the first tick of the countdown. Countdown = `seconds_to_ticks(course.countdown_seconds)`
  ticks C (3.0 s); ticks 0..C-1 move nobody and drop every press. Tick C is the first racing tick (GO):
  its step returns `race_started`. Race time = (tick - C) ticks. Proxies and schedules are evaluated at
  the racing tick (tick - C), so the countdown length changes no race. Hard limit =
  `seconds_to_ticks(course.time_limit_seconds)` racing ticks (110 s, 04); then `race_ended`, unfinished
  racers `did_not_finish`. After the end `step` changes nothing. New entry TD-033.
- **Course**: proxy id = (row + 1) * 10 + lane. One centreline function (`centerline_transform`).
- **Progress**: gates crossed when `s0 < gate <= s1` in one tick, only the gate of the racer's stage;
  fraction = (gate - s0) / (s1 - s0). Ranking: finished first (tick, fraction, slot), then stage,
  progress, earlier stage entry tick, slot. Anchors given to the integrator: those not beyond the gate
  that ends the racer's stage.
- **Events** (fixed order in a tick): race_started, checkpoint_passed, hit, fell, recovered, finished,
  race_ended; inside a type by slot, `finished` by finish order. Ids from `RaceSetup.first_event_id`.
- **Inputs**: `inputs[slot]`; null, a missing entry or a frame of another tick is no input.
- **Tests must not hard-code tick counts** (plan section 3 item 2): derive from `SimulationConfig`;
  suites run at 60 and 120; pins per rate. Suites extend `res://tests/harness/suite.gd`; hygiene: tabs,
  100 columns, typed declarations. S scripts may name only `RefCounted`, `Resource`,
  `RandomNumberGenerator` engine classes (no `JSON`, `FileAccess`, `Time` in `scripts/race`).

## Commands run and outcomes

(none yet in session 2)
