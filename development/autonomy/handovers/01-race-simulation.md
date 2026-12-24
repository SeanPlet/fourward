# Handover: 01-race-simulation

## END OF SESSION 2: STATUS PARTIAL (supervisor's 75 % context message). READ THIS FIRST

_2026-12-24, HEAD `d44dec7`. Session 1 left nothing on disk; all work below is from session 2. Trust the
files on disk. Do not re-read the big documents in full (ARCHITECTURE is 1600 lines; rows of
DEVELOPMENT_STATUS are thousands of words): use Grep and anchors._

### What exists and how far it is verified

| Item | Files | Verified by |
|---|---|---|
| Race code (S layer) | `scripts/race/`: `race_events.gd`, `race_event_bus.gd`, `race_course.gd`, `racer_state.gd`, `race_state.gd`, `race_setup.gd`, `race_progress_tracker.gd`, `race_simulation.gd`, `race_input_script.gd`, `input_script_player.gd`, `clean_finish_checker.gd` | `tools/dev/import` exit 0 (11 classes registered). All but `race_event_bus.gd` were loaded and run by the recording tool. **No suite exists for any of it** |
| Greybox course | `resources/maps/greybox_course.tres` | Loads and passes `RaceCourse.problems()` (the recording tool set up 84 races on it). No structure suite yet |
| Recorded scripts | `resources/maps/greybox_scripts/`: `clean_01` to `clean_10`, `clean_18`, `recovery_minor`, `recovery_major`, `recovery_fall` (`.tres`) | Recording tool: ten clean at 60 and 120 ticks/s, `clean_18` clean at 18 m/s, the three recovery scripts finish with exactly 1 hit or 1 fall; hashes equal on the repeat; `RECORD_SUMMARY scripts=14 failed=0` (COMMANDS.md 2.2). Engine errors were **not** counted there |
| Test helpers and tool | `tests/race/race_kit.gd`, `recording_pilot.gd`, `record_scripts.gd` | Ran once, exit 0 |
| Evidence | `development/autonomy/evidence/01-race-simulation/COMMANDS.md` (sections 2.1, 2.2) | Real outputs |

**`tools/dev/run_tests` was NOT run in session 2.** Expected to fail until the documents follow (not
verified): `tests/architecture/test_interface_document.gd`, because the blocks of `RacerState`,
`RaceState`, `RaceSetup`, `RaceSimulation` and `RaceEventBus` in ARCHITECTURE section 4 still say
"Proposed" and differ from the scripts. `tests/hygiene` has not seen the new scripts (possible: a line
over 100 columns, a missing `.uid` for `tests/race/*.gd` until the next import).

Measured facts (COMMANDS.md 2.2): countdown 180 ticks at 60/s; clean finish in tick 3794 at 60/s and
7589 at 120/s (about 60.2 s of race time); at 18 m/s tick 2594 / 5189; recovery finishes at 60/s: minor
3801, major 3881, fall 3942.

### EXACT NEXT ACTION (session 3), in this order

0. `tools/dev/import`, then `tools/dev/run_tests`: record both in COMMANDS.md as section 3.1; note which
   suites fail (expected: interface document only).
1. Suites in `tests/race/` (extend `res://tests/harness/suite.gd`; use
   `const Kit := preload("res://tests/race/race_kit.gd")`; loop over `Kit.RATES`; no literal tick
   count; give long suites `get_timeout_msec()`):
   - `test_race_course.gd`: greybox structure (5 lanes, 2.2 m, finish at least 600 m, every kind tag
     `low`/`overhead`/`blocks`/`gap` present, exactly one gap, exactly one proxy with a schedule, at
     least three stages, finish gate, anchors, `problems()` empty), `to_world` through
     `centerline_transform`, safe option per hazard (every `blocks` proxy has a free lane in its row;
     rows at least 18 m apart except the scheduled blocker row), and `problems()` on broken copies
     (gap without anchor, proxy between gap and anchor, anchor inside a proxy, unknown key, gates too
     close).
   - `test_race_progress.gd`: a state placed beyond a checkpoint without crossing it (snapshot ->
     read into `RaceState` after the s32 version -> change `racers[0].motion.s` -> rebuild bytes ->
     `restore`) keeps its stage and cannot finish; finish tick and fraction against a hand-computed
     crossing ((gate - s0) / (s1 - s0) at constant speed); ranking with `RaceSetup.speed_multipliers`
     equals the order by stage and progress at every tick; ties by stage entry tick, then slot; finish
     order by tick and fraction.
   - `test_race_simulation.gd`: `setup` errors and `get_setup_problems`; countdown (nobody moves,
     presses dropped, `race_started` in tick `get_start_tick()`); `copy_state_to` gives a copy (change
     it, `state_hash` unchanged); a frame of another tick is no input; hard limit with a short
     `time_limit_seconds` on a course copy: `race_ended` with tag `time_limit`, every racer
     `did_not_finish`, ranking by progress; limit and countdown come from the course data; a step after
     the end changes nothing; four racers in one race each equal their solo run.
   - `test_race_determinism.gd`: four recorded scripts in one race (slots 0 to 3: `clean_01`,
     `clean_05`, `clean_07`, `clean_09`), hash at every 60th tick and at the end, two runs equal,
     `PINNED` per rate (run once, copy the printed values, record them in COMMANDS.md); snapshot at
     several ticks -> `restore` into a fresh `RaceSimulation` with the same set-up -> replay
     `config.max_replay_ticks` (30) ticks -> the hash of every replayed tick equals the first run;
     `restore` rejects bad bytes (`ERR_INVALID_DATA`) and `ERR_UNCONFIGURED` before a set-up.
   - `test_race_events.gd`: every type on its tick, ids rising by one from `first_event_id`, order
     inside a tick as `RaceEvents.ORDER` (use the recovery scripts for `hit`, `fell`, `recovered`);
     `test_race_event_bus.gd`: once, in id order, repeated id dropped, predicted event dropped.
   - `test_recorded_scripts.gd`: ten clean scripts by `CleanFinishChecker.verdict` at 60 and 120
     (engine errors: `take_engine_errors()` of the suite must stay empty), scripts differ pairwise,
     `clean_18` clean with `recorded_speed_mps` 18 and highest speed 18; recovery scripts: finish,
     `get_hits_by_proxy()` values all 1, `summary()["misplaced_recoveries"]` 0. Budget: the default run
     must stay under 60 s (it was 26.7 s before this task); one clean race costs roughly a second or
     less per run (not measured), so measure after writing.
   - `tests/data/test_course_data.gd` with `tests/data/default_table.gd`: lane width 2.2 against 01
     (copy the fragment of the `lane_width_m` row of `tests/data/test_movement_defaults.gd`), lane
     count, `time_limit_seconds` 110 against 04 ("hard limit (e.g. 110 seconds)"), `countdown_seconds`
     3.0 as a plan value citing TD-033 (the fragment must stand in the new TD-033).
   - `tests/architecture/test_interface_document.gd` `IMPLEMENTED` += `RacerState`, `RaceState`,
     `RaceSetup`, `RaceSimulation`, `RaceEventBus`, `RaceCourse`, `RaceProgressTracker`, `RaceEvents`,
     `RaceInputScript`, `InputScriptPlayer`, `CleanFinishChecker`; `test_layer_rules.gd`: the eleven
     scripts in `KNOWN_SIMULATION_SCRIPTS`, `scripts.size() >= 30`.
2. `tests/race/finish_runs.gd` (`extends SceneTree`; `--out=<file>` through
   `res://scripts/boot/user_args.gd`; registers `tests/harness/engine_error_capture.gd` with
   `OS.add_logger`; rate = the data file's `ticks_per_second`; for each of `Kit.CLEAN_SCRIPTS`:
   `Kit.play` twice, `verdict(second, engine errors)`, one JSON line with script, seed, tick_rate,
   finish_tick, finish_fraction, checkpoints, hits, recoveries, stalled_ticks, overlap_ticks,
   engine_errors, hashes_equal, clean; exit 1 unless all ten are clean). Run exactly:
   `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/01-race-simulation/finish_runs.jsonl`
   and put the command, its output and exit code into COMMANDS.md.
3. `tests/race/step_cost.gd` (`Time.get_ticks_usec`; microseconds per step for 1 and 4 racers at 60 and
   120; `restore` plus replay of 30 ticks), labelled "headless editor-binary numbers, not frame times".
4. Documents (append-only registers): `docs/ARCHITECTURE.md` (1.1 state column; 1.3 `resources/maps`
   first phase 01; 2.2 state note; 3.3 determinism bullet; section 4 state paragraph; 4.1 tick 0; 4.4,
   4.6, 4.7 blocks rewritten to every public declaration and `_init` of the scripts, marked
   "Implemented by task `01-race-simulation`"; 4.5 last sentence; 4.10 rows; new 4.16 "Race" with the
   blocks of the six other classes and the rules; 4.17 refinements; section 5 row "Race").
   `docs/TECHNICAL_PLAN.md` after TD-032: **TD-033** (tick 0, countdown in ticks, hard limit, events
   and their order, race rules, plan values), **TD-034** (A-022 evidence; TD-004 item 6 step and replay
   cost with the log), new A entries after A-047 that supersede A-022 and A-024. `docs/KNOWN_ISSUES.md`
   KI-013 and KI-042 (course validation now exists: `RaceCourse.problems`).
   `docs/DEVELOPMENT_STATUS.md` task log row and counts. `docs/TESTING_GUIDE.md` section 9.
5. Final `tools/dev/import` and `tools/dev/run_tests` (exit 0, under 60 s), outputs into COMMANDS.md.

### Design as built (the code is the truth)

- **Tick 0** is the first tick of the countdown. Countdown C = `seconds_to_ticks(course.countdown_seconds)`
  (3.0 s). Ticks 0 to C-1 move nobody and drop every press. Tick C is the first racing tick: its step
  returns `race_started`. Proxies and schedules are evaluated at the racing tick (tick - C). Hard limit
  = `seconds_to_ticks(course.time_limit_seconds)` racing ticks (110 s); the race ends in the tick in
  which the last racer finishes or in the last tick of the limit (`race_ended` with `all_finished` or
  `time_limit`; unfinished racers get `did_not_finish`). After the end `step` returns nothing and
  changes nothing. A finished racer takes no input and runs out with multiplier 0.
- **Course**: rows of cells (`row_s`, `row_cells`, `shape_keys`, `shapes`); proxy id = (row + 1) * 10 +
  lane (row 300 m lane 2 = gap 142; scheduled blocker = 202; first low barricade = 12).
  `problems()` holds the KI-042 rule (no proxy between a gap and its anchor).
- **Progress**: a gate is crossed when `s0 < gate <= s1`, only the gate of the racer's stage; fraction
  = (gate - s0) / (s1 - s0). Ranking: finished first (tick, fraction, slot), then stage, progress,
  earlier stage entry tick, slot. Anchors passed to the integrator: those with `s` at most the gate
  that ends the racer's stage.
- **Events** in a tick: race_started, checkpoint_passed, hit, fell, recovered, finished, race_ended;
  inside a type by slot, `finished` by fraction then slot. Ids from `RaceSetup.first_event_id`, +1 each.
  `hit`/`fell`/`recovered` carry the proxy id in `magnitude`; `finished` the race time in seconds.
- **Inputs**: `inputs[slot]`; null, a missing entry or a frame whose `tick` is not the simulated tick
  is no input. **Snapshot**: s32 `SNAPSHOT_VERSION` then `RaceState` bytes; `restore` checks version,
  match, race, start tick, racer slots, stage range.
- **Scripts**: times are seconds after the first racing tick; `InputScriptPlayer` maps them to
  `start_tick + round(t * rate)`. `CleanFinishChecker.observe(simulation, events)` after every step;
  overlap is tested against a field of the solid proxies only; hashes after every 60th tick and at
  the end; `verdict(repeat, engine_errors)`.
- S scripts may name only the engine classes `RefCounted`, `Resource`, `RandomNumberGenerator`.

### Open questions and risks

- `RaceSetup.speed_multipliers` is a set-up value that this task adds for "independent speed" (tests
  and rivals at different speeds); record it in TD-033 as a refinement.
- The event catalogue is a table of constants in `scripts/race/race_events.gd` (no data folder for it
  is in the write scope); say so in TD-033.
- The recording pilot is a test tool (plan risk P12), not an AI; say so in TESTING_GUIDE.
- Default-run time after the new suites is not measured.

## Commands run in session 2

1. `tools/dev/import`: exit 0 (COMMANDS.md 2.1).
2. `tools/dev/godot --headless -s res://tests/race/record_scripts.gd`: exit 0,
   `RECORD_SUMMARY scripts=14 failed=0` (COMMANDS.md 2.2).
