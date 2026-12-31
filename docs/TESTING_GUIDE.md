# Testing guide

_Written by task `00-executable-baseline` on 2026-12-22 (Phase 00). It describes the test entry point
`tests/run_all.gd`, the in-repo harness in `tests/harness/` and the boot scene, as they exist after that task.
Every command in section 1 was run by that task; the outputs are in
`development/autonomy/evidence/00-executable-baseline/` (`COMMANDS.md` and the log files), called **EB** below.
Decisions behind this guide: `docs/TECHNICAL_PLAN.md` TD-012, TD-013, TD-014 and TD-021 to TD-024._

_Updated by task `01-sim-core-movement` on 2026-12-23 (Phase 01): the list of areas in section 3, the note
under the table of section 1, and the new section 9 on the suites of the simulation layer (decisions TD-028 to
TD-030). Sections 1, 2 and 4 to 8 keep the record of 2026-12-22. The outputs of that task are in
`development/autonomy/evidence/01-sim-core-movement/COMMANDS.md`._

_Updated by task `01-race-simulation` on 2026-12-24 (Phase 01): the note under the table of section 1, the
list of areas in section 3, and in section 9 the area `tests/race`, the pinned hashes of the race, the data
suite of the course and the new section 9.6 on the race tools (decisions TD-033 and TD-034). The outputs of
that task are in `development/autonomy/evidence/01-race-simulation/COMMANDS.md`, called **RS** in section 9._

_Updated by task `01-playable-race-loop` on 2026-12-24 (Phase 01): the notes under the table of section 1
(the place of `UserArgs`, the count and the time of the default run), the list of areas in section 3, the
two sentences on `UserArgs` in section 6, section 7 (the boot scene now hands over; `--run=<target>`), the
row `tests/architecture` of section 9.1 and the scans of R9 and R10 in section 9.5, and the new section 10 on
the playable race, its rendered commands and the suites of the presentation layer (decisions TD-035 to
TD-037). The outputs of that task are in `development/autonomy/evidence/01-playable-race-loop/COMMANDS.md`,
called **PR** in sections 7 and 10. Sections 2, 4, 5 and 8 keep their earlier record._

_Updated by task `01-follow-camera` on 2026-12-24 (Phase 01): the last note under the table of section 1 (the
count and the time of the default run), the row `tests/data` of section 9.1, the last sentence of rule 4 in
section 10.2, the rows `tests/app`, `tests/camera`, `tests/environment` and `tests/capture` of section 10.4, and the new
section 11 on the follow camera: its suites, its report tool and its capture fixture (decision TD-038). The
outputs of that task are in `development/autonomy/evidence/01-follow-camera/COMMANDS.md`, called **FC** in
section 11._

_Updated by task `01-placeholder-racer-rig` on 2026-12-24 (Phase 01): the last note under the table of
section 1 (the count and the time of the default run), the row `tests/architecture` of section 9.1 and the
scan of R6 in section 9.5, the run of that task in rule 4 of section 10.2, the notes on the labels in
sections 10.3 and 11.3, the rows `tests/racers` and `tests/capture` of section 10.4, and the new section 12
on the placeholder racer: its generator, its import, its suites and its capture fixture (decision TD-039,
assumption A-050). The outputs of that task are in
`development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md`, called **RIG** in section 12._

_Updated by task `01-hud-shell` on 2026-12-24 (Phase 01): the last note under the table of section 1 (the
count and the time of the default run), the rows `tests/app` and `tests/capture` and the new row `tests/ui`
of section 10.4, and the new section 13 on the HUD shell: its suites and its capture fixture (decision
TD-040). The outputs of that task are in `development/autonomy/evidence/01-hud-shell/COMMANDS.md`, called
**HUD** in section 13._

_Updated by task `01-performance-baseline` on 2026-12-25 (Phase 01): a last note under the table of section 1
(the count and the time of the default run) and the new section 15 on its two suites of the benchmark folder
(`docs/BENCHMARKING.md` sections 16.11 and 16.12). The outputs of that task are in
`development/autonomy/evidence/01-performance-baseline/COMMANDS.md`, called **PB** in sections 1 and 15.
No other section was changed._

_Updated by task `02-test-time-budget` on 2026-12-25 (Phase 02, KI-059): a last note under the table of
section 1 (the time of the default run before and after the task, the long run and the time rule of Phase
02), the row `--long` of the table of arguments, the markers `TEST_SUITE_TIME`, `TESTS_SLOWEST` and
`TESTS_LONG` in section 2, a paragraph on fixtures made once per suite in section 3, the rows of the
duration lines and of the long run in the table of section 4, rule 5 of section 5 (the constant
`LONG_TESTS` and the time rule), and a paragraph after "The time of the default run" in section 9.6 (its
three savings are made). The outputs of
that task are in `development/autonomy/evidence/02-test-time-budget/`, called **TT**: `COMMANDS.md` and
`SUITE_TIMES.md` (the twenty slowest suites before and after, and one row for every test that the task
changed or moved). No other section was changed._

_Updated by task `02-flow-meter-boost` on 2026-12-25 (Phase 02): the list of areas in section 3 item 1, the
heading and the new row `tests/flow` of section 9.1 with notes in the rows `tests/data`, `tests/race` and
`tests/architecture`, a note on the re-pin of the race in section 9.3, and the scan of R12 in section 9.5
(decisions TD-044 to TD-047; the rules as built are in `docs/FLOW_SYSTEM.md`). The outputs of that task are in
`development/autonomy/evidence/02-flow-meter-boost/COMMANDS.md`, called **FM** in section 9. No other section
was changed._

_Updated by task `02-perfect-dodge-slide` on 2026-12-25 (Phase 02): the rows `tests/data`, `tests/race`,
`tests/flow` and `tests/architecture` of section 9.1, a note on its re-pin of the race and on the pin of the
finishes in section 9.3, and the new section 9.7 (the three FLOW tools). Decision TD-048; the rules as built are
in `docs/FLOW_SYSTEM.md` section 14. The outputs of that task are in
`development/autonomy/evidence/02-perfect-dodge-slide/`, called **PDS** in section 9: `COMMANDS.md`,
`WINDOWS.md`, `script_flow.log` and `write_opportunities.log`. No other section was changed._

_Updated by task `02-trick-landing` on 2026-12-25 (Phase 02): a note on its re-pin of the race in section 9.3
(snapshot version 5). Decision TD-050; the rules as built are in `docs/FLOW_SYSTEM.md` section 16. The outputs of
that task are in `development/autonomy/evidence/02-trick-landing/`, called **TL** in section 9: `COMMANDS.md` and
`repin_first_run.txt`. No other section was changed._

_Updated by task `02-skill-gate-suites` on 2026-12-25 (Phase 02, gate criteria G1 and G3): the list of long
tests in rule 5 of section 5, the rows `tests/race` and `tests/flow` of section 9.1, a note on the fifteenth
recorded script in section 9.3, the probe tool in section 9.6, the guard tool and the recording tool in section
9.7, and the new section 9.8 (the suites of E1 to E5 and of G3). The rules and where each guard is proven are in
`docs/FLOW_SYSTEM.md` section 17. The outputs of that task are in
`development/autonomy/evidence/02-skill-gate-suites/`, called **SG** in section 9: `COMMANDS.md`,
`skill_guards.jsonl`, `skill_guards_injected.jsonl` and `step_cost_before.log`. No other section was changed._

_Updated by task `02-skilled-vs-safe` on 2026-12-26 (Phase 02, gate criterion G2): a last note under the table of
section 1 (the time of the default run before and after the task), the list of long tests in rule 5 of section 5,
the rows `tests/race` and `tests/flow` of section 9.1, a note on the sixteenth and seventeenth recorded scripts and on
the holds of a script in section 9.3, and the new section 9.9 (the comparison tool of G2, its recording tool, the
table tool of `docs/BALANCE_NOTES.md` and the suite `test_skilled_vs_safe.gd`). The rules as built are in
`docs/FLOW_SYSTEM.md` section 18, the numbers and findings in `docs/BALANCE_NOTES.md`, the decision on the cashout
variant in TD-051. The outputs of that task are in `development/autonomy/evidence/02-skilled-vs-safe/`, called
**SVS** in section 9: `COMMANDS.md`, `skill_comparison.jsonl` and `experiments/e1.jsonl` to `e3.jsonl`. No other
section was changed._

_Updated by task `02-flow-audio-cues` on 2026-12-26 (Phase 02): a last note under the table of section 1 (the time of
the default run before and after the task), the scan of R6 in section 9.5 (`scripts/audio`), the two keys of the
scripted mode and the run of that task in rule 4 of section 10.2, the rows `tests/app` and the new row `tests/audio`
of section 10.4, and the new section 16 (the suite of the feedback cues and the report tool). Decision TD-056. The
outputs of that task are in `development/autonomy/evidence/02-flow-audio-cues/`, called **FAC**: `COMMANDS.md`,
`CUES.md`, `rendered_finish_runs.jsonl` and `finish_runs.jsonl`. No other section was changed._

_Updated by task `03-test-time-budget` on 2026-12-27 (Phase 03, KI-066): a last note under the table of section 1
(the time of the default run before and after the task, the method and the margin), the marker `TESTS_HELD` in
section 2, and the held data files and the time rule of Phase 03 in rule 5 of section 5. The outputs of that task
are in `development/autonomy/evidence/03-test-time-budget/`, called **TB**: `COMMANDS.md`, `final_runs.txt`,
`test_times_before.txt`, `test_times_after.txt` and `suite_table.md` (every suite before and after). No other
section was changed._

_Updated by task `03-route-graph` on 2026-12-30 (Phase 03, TD-057, the routes of a course): a dated note at the end
of the time notes of section 1, and in section 9 the additions that its header names (the route suites in section
9.1, the re-pin with its table of old and new values in section 9.3, the progress report in section 9.6). The
outputs of that task are in `development/autonomy/evidence/03-route-graph/`; **RG** is its `COMMANDS.md`, beside
`progress_continuity.txt`, `repin_first_run.txt` and `skill_comparison.jsonl`. No other section was changed._

_Updated by task `03-rail-grinding` on 2026-12-30 (Phase 03, TD-058, rails and route transitions): a dated note at
the end of the time notes of section 1, and in section 9 the additions that its header names (the rail suites and
their kit in section 9.1, the re-pin with its two tables of old and new values in section 9.3, the data suite of the
rails in section 9.4, the tool of the rail windows in section 9.6). The outputs of that task are in
`development/autonomy/evidence/03-rail-grinding/`; **RL** is its `COMMANDS.md`, beside `RAIL_WINDOWS.md`,
`repin_first_run.txt` (**RR** in section 9.3) and the command files of its sessions 3, 4, 5 and 7. No other
section was changed._

_Updated by repair task `03-rail-grinding-fix1-1` on 2026-12-31 (review finding REV-03-rail-grinding-1, the record of
a lane press that misses a rail transfer): a dated note at the end of the time notes of section 1, and the entry of
`test_rail_grinding.gd` in the list of section 9.1 (13 tests). The outputs of that task are in
`development/autonomy/evidence/03-rail-grinding-fix1-1/` (`COMMANDS.md`). No other section was changed._

_Updated by task `03-slipstream` on 2026-12-31 (Phase 03, TD-059, the slipstream): a dated note at the end of the
time notes of section 1, two more long tests in rule 5 of section 5, and in section 9 the additions that its header
names (the slipstream suites and their kit in section 9.1, the re-pin of the races with rivals with its table of old
and new values at the end of section 9.3), and the words "equal bytes of the state" in the row of
`test_skill_guard_repeat.gd` of the table of the guard suites, whose kit now compares bytes (section 1, last
note). The outputs of that task are in `development/autonomy/evidence/03-slipstream/`; **SL** is its
`COMMANDS.md`. No other section was changed._

No third-party test framework is used; none can be downloaded. The harness is about 600 lines of typed GDScript
(`tests/run_all.gd` and the five files `runner.gd`, `suite.gd`, `report.gd`, `case_record.gd` and
`engine_error_capture.gd` in `tests/harness/`).

## 1. Commands

All commands run from the repository root, through the wrappers in `tools/dev/`.

| Purpose | Command | Result on 2026-12-22 |
|---|---|---|
| Import check. Writes the class cache that `class_name` needs (section 6) | `tools/dev/import` | Exit 0, no `SCRIPT ERROR:` or `Parse Error:` text |
| **All tests** (the supervisor's check) | `tools/dev/run_tests` | Exit 0, `TESTS_SUMMARY suites=8 tests=70 failed=0`, under one second (EB `run_tests.log`) |
| Only tests whose name contains a text | `tools/dev/run_tests -- --filter=test_user_args` | Exit 0, `TESTS_SUMMARY suites=1 tests=11 failed=0` |
| A filter that matches nothing | `tools/dev/run_tests -- --filter=no_test_has_this_name` | Exit 1, `TEST_FAIL <run>::<harness> -- no test was selected` |
| A wrong argument | `tools/dev/run_tests -- --bogus` | Exit 1, `TEST_FAIL <run>::<arguments> -- unknown argument: --bogus` |
| Proof of the non-zero exit: also runs the deliberately failing fixture | `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-fail` | **Exit 1**, three `TEST_FAIL` lines that name `fixture_failing.gd` (EB `self_test_fail.log`) |
| Also runs the fixtures with a real script error and a real parse error | `tools/dev/godot --headless -s res://tests/run_all.gd -- --self-test-errors` | **Exit 1**; the script error fails its test, the parse error counts as a suite that failed to load |
| Boot smoke check, headless | `tools/dev/godot --headless -- --smoke-frames=120` | Exit 0, one `BOOT_OK` line (EB `boot_headless.log`) |
| Boot smoke check, rendered, main scene from the project setting | `tools/dev/godot --resolution 1920x1080 -- --smoke-frames=120` | Exit 0, `BOOT_OK ... root=1920x1080` (EB `boot_rendered.log`) |
| Rendered boot run with a capture | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --smoke-frames=120 --capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png` | Exit 0, `BOOT_OK ... capture_size=1920x1080`; the image shows the placeholder (EB `boot_rendered.log`, `boot_1080p.png`) |
| A wrong boot argument | `tools/dev/godot --headless -- --bogus` | Exit 1, `BOOT_FAILED unknown argument: --bogus` |

The last column is the record of the day the harness was written. On 2026-12-23, after task
`01-sim-core-movement`, the default run prints `TESTS_SUMMARY suites=37 tests=335 failed=0` and takes about six
seconds (`TESTS_DURATION run_msec=6253`); a folder is selected with a filter such as
`tools/dev/run_tests -- --filter=tests/movement` (10 suites, 89 tests, about four seconds).

On 2026-12-24, after task `01-race-simulation`, the default run prints `TESTS_SUMMARY suites=55 tests=496
failed=0` and takes about 48 seconds (`TESTS_DURATION run_msec=48257`). The eight suites of `tests/race` take
about 22 of them (`tools/dev/run_tests -- --filter=tests/race`: 70 tests, `run_msec=22538`). **The default run
must stay under 60 seconds** (TD-022; `docs/plans/PHASE_01.md` section 3 item 6), so a task that adds suites
has about 12 seconds left; section 9.6 says where time can be saved first, and a longer run goes behind an
argument with its output stored as evidence.

Later on 2026-12-24, after task `01-playable-race-loop`, the default run prints `TESTS_SUMMARY suites=67
tests=585 failed=0` and takes about 51 seconds (`TESTS_DURATION run_msec=51446`; PR section 9.2). One of the
67 suites is the stub `tests/boot/test_user_args.gd` with one test, which that task handed to the supervisor
for deletion: without it the run has 66 suites and 584 tests. **About eight seconds are left of the 60.** The
run is about three seconds longer than before that task (48.3 s then); how the three seconds divide between
the new suites was not measured. A later task that adds suites saves time by section 9.6 first. Rows of the
table whose result has changed since 2026-12-22:

- `tools/dev/run_tests -- --filter=test_user_args` now selects `tests/app/test_user_args.gd` with 14 tests
  (and the stub with one test while it exists): `TESTS_SUMMARY suites=2 tests=15 failed=0` (PR section 9.5).
- The two boot smoke checks and the capture run still print `BOOT_OK`, and `-- --bogus` still prints
  `BOOT_FAILED unknown argument: --bogus` with exit code 1 (PR section 9.5). What is new is the start
  **without any user argument**: it no longer stays on the placeholder but starts the greybox race (section 7).

Still later on 2026-12-24, after task `01-follow-camera`, the default run prints `TESTS_SUMMARY suites=71
tests=621 failed=0` and takes about 53 seconds (`TESTS_DURATION run_msec=52622`, run alone; FC section
13.5). One of the 71 suites is `tests/camera/test_chase_camera.gd` with four tests, which that task handed
to the supervisor for deletion together with the chase camera: without it the run has 70 suites and 617
tests. The 37 tests that the task added (26 in `tests/camera`, 7 in `tests/data`, 2 in `tests/capture`, one
each in `tests/environment` and `tests/app`) cost about 1.5 seconds (51.1 s before the task, FC section 1).
**About seven seconds are left of the 60**: the next task that adds suites saves time by section 9.6 first.

Still later on 2026-12-24, after task `01-placeholder-racer-rig`, the default run prints `TESTS_SUMMARY
suites=74 tests=639 failed=0` and takes about 54 seconds (`TESTS_DURATION run_msec=53622`, run alone; RIG
section 6.2, file `full_tests_session6_final.log`). The chase camera suite was deleted with the commit of
task `01-follow-camera`, so the task started from 70 suites and 617 tests and added 4 suites and 22 tests:
4 in `tests/racers/test_placeholder_racer_asset.gd`, 8 in `test_racer_clip_selector.gd`, 6 in
`test_racer_visual.gd`, 2 in `tests/capture/test_racer_capture.gd`, and one each in
`tests/architecture/test_layer_rules.gd` and `test_architecture_scan.gd`; one test of
`tests/app/test_race_screen.gd` got four more checks. The run is about one second longer than the last one
recorded before the task (52.6 s, which still held the chase camera suite); the run of 70 suites alone and
the split of the second between the new suites were not measured. **About six seconds are left of the 60**:
the next task that adds suites saves time by section 9.6 first.

Still later on 2026-12-24, after task `01-hud-shell`, the default run prints `TESTS_SUMMARY suites=78
tests=661 failed=0` and takes about 55 seconds (`TESTS_DURATION run_msec=55114`, run alone; HUD section
5.5, file `run_tests_final.log`). The task added 4 suites and 22 tests: 5 in `tests/ui/test_ui_theme.gd`, 8
in `test_hud_view_model.gd`, 6 in `test_race_hud.gd` and 3 in `tests/capture/test_hud_capture.gd`; in
`tests/app/test_race_screen.gd` the test of the countdown text was replaced by a test of the HUD on the
screen (11 tests as before). The run is about 1.5 seconds longer than the last one recorded before the task
(53.6 s). **About five seconds are left of the 60**: the next task that adds suites saves time by section 9.6
first.

On 2026-12-25, after task `01-performance-baseline`, the default run prints `TESTS_SUMMARY suites=86
tests=703 failed=0` and takes about 58 seconds (`TESTS_DURATION run_msec=57729`, run alone; PB section 8).
The task added 2 suites and 7 tests, neither of which builds a corridor: 3 in
`tests/benchmark/test_bench_races.gd` and 4 in `tests/benchmark/test_bench_budget_phase01.gd` (section 15).
The tasks between `01-hud-shell` and this one added suites as well; KI-059 of `docs/KNOWN_ISSUES.md` records
their runs (57.4 s after `01-stress-corridor`, 57.2 s after `01-renderer-repeat`). **About two seconds are
left of the 60** (KI-059): the next task that adds suites saves time by section 9.6 first.

Later on 2026-12-25, task `02-test-time-budget` (the first task of Phase 02, KI-059) made room for the suites
of Phase 02. Its run before the first change printed `TESTS_DURATION run_msec=57372` with `TESTS_SUMMARY
suites=86 tests=703 failed=0` (TT section 1.2). On its final tree the default run has 86 suites and 707 tests
(five self-tests of the harness are new, one test moved to the long run) and takes about 47.5 seconds
(`run_msec=47543` and `47517` on the final code tree, TT section 4.4; the two runs after its last edit are in
TT section 5); every proof of the run before the task is kept (TT `SUITE_TIMES.md` section 3). Where the
time came from: the three savings of section 9.6, one run of each clean script per rate in the default run,
fixtures of the free run and of the run on a course made once per suite, the reference search of
`test_hazard_field.gd` over lists made once per rate, and failure texts of the check functions built only
for a check that fails (`tests/harness/suite.gd`). Five tests of whole-race length or of a second run in one
process moved into **the long run**, `tools/dev/run_tests -- --long`: the default run and the long run
together run every test, and the default run prints `TESTS_LONG held_back=5 included=0`. The long run has
712 tests and took about 55 seconds (`run_msec=54862`, exit 0; TT section 4.4).

**The time rule of Phase 02** (`docs/plans/PHASE_02.md` section 3 item 5). Every task of Phase 02 records
`run_msec` of the default run before its first change and after its last one in its evidence, and the
default run stays **under 60 seconds**; the ten `TESTS_SLOWEST` lines show where a task added time. A check
that does not fit goes into the long run (a name in `LONG_TESTS`, rule 5 of section 5) or into a tool whose
output the task keeps, never out of existence. A task that changes the simulation, a tunable, the course or
a recorded script also runs `tools/dev/run_tests -- --long` on its final tree and keeps the output, because
the second runs of the determinism suites are there. The finish of each of the 14 recorded scripts of
`resources/maps/greybox_scripts/` at 60 and at 120 ticks per second stays in the default run: its pinned
hash, whose bytes hold the finish tick and the fraction of the finish, is the regression anchor of Phase 02
(plan section 3 item 4).

On 2026-12-26 task `02-skilled-vs-safe` (gate criterion G2) found the default run at `run_msec=59145` (107 suites,
817 tests; **SVS** section 1). Its suite `tests/flow/test_skilled_vs_safe.gd` (5 tests in the default run, about
1.1 s, and 2 long tests) and one test of the holds in `tests/race/test_recorded_scripts.gd` took the run to 60358,
over the limit (**SVS** section 5). Six savings followed, each with the same arithmetic and the same results to the
bit, every pin passing unchanged: the progress tracker and the input script player written out, the queued grants and
the FLOW events of `RaceSimulation.step` handled only when there are any, the overlap query of `CleanFinishChecker`
asked only where the racer meets the merged reach of a solid proxy, `CanonicalWriter` growing its bytes itself, and
the counters of the comparison kit kept in locals (**SVS** section 5). On its final tree the default run prints
`TESTS_SUMMARY suites=108 tests=823 failed=0` with `TESTS_LONG held_back=14` and takes `run_msec=56377`, 3.6 s below
60 s; the long run has 837 tests and took `run_msec=98160` (**SVS** section 9).

On 2026-12-26 task `02-flow-audio-cues` found the default run at `run_msec=58695` (114 suites, 847 tests; **FAC**
section 1.2). Its suites `tests/audio/test_audio_cues.gd` (7 tests, about 0.46 s, of which the synthesis of the cue
bank takes about 0.11 s once per process) and `tests/data/test_audio_cue_defaults.gd` (2 tests, 42 ms) and the audio
checks of `tests/app/test_race_screen.gd` added about 0.5 s; no saving was made. One run on the way took 58973 and
failed a hygiene check, since fixed (**FAC** sections 3.8 and 3.9). On its final tree the default run prints
`TESTS_SUMMARY suites=116 tests=857 failed=0` with `TESTS_LONG held_back=15` and takes `run_msec=58822`, 1.18 s below
60 s (**FAC** section 4.7), and 59222 and 59064 in two runs after the last document edits, 0.78 s and 0.94 s below 60 s
(**FAC** sections 5.2 and 5.3). The long run was not run: the task changes no simulation code, tunable, course or
recorded script.

On 2026-12-26 task `02-phase02-performance` found the default run at `run_msec=59010` (116 suites, 857 tests; its
`COMMANDS.md` section 1.2, in `development/autonomy/evidence/02-phase02-performance/`). Its suites
`tests/benchmark/test_bench_flow_corridor.gd` (4 tests in the default run, about 0.31 s, and one long test: the
skill opportunities of the stress course, the preset `stress_flow` and its FLOW race beside `stress_representative`,
the switches `--flow-fx` and `--audio`, and what a FLOW corridor and a FLOW race record) and
`tests/benchmark/test_bench_budget_phase02.gd` (2 tests, 15 ms: the form of
`resources/benchmark/budget_phase02_flow_additions.json`), one more test each in `test_bench_races.gd` (the reserved
storage of the recorder, KI-061) and `test_bench_stress_corridor.gd` (the hazard checked before the tick after the
interval, KI-062), and the new `network.status` in `test_bench_result.gd` added about 0.4 s; no saving was made. On
its final tree the default run prints `TESTS_SUMMARY suites=118 tests=865 failed=0` with `TESTS_LONG held_back=16`
and takes `run_msec=59403` and `59573`, 0.60 s and 0.43 s below 60 s (KI-066); the long run has 881 tests and took
`run_msec=105999` (its `COMMANDS.md` sections 17.4 to 17.6). The commands and records of the FLOW corridor are
`docs/BENCHMARKING.md` section 16.13.

On 2026-12-26 the repair `02-phase02-performance-fix1-1` (review REV-02-phase02-performance) made no default run
before its first change: its tree before is the final tree of task `02-phase02-performance` above
(`run_msec=59573`). One run on the way took 59660 and failed a hygiene check (nine lines over 100 columns in files of
the repair), since fixed (section 2.3 of its `COMMANDS.md`, in
`development/autonomy/evidence/02-phase02-performance-fix1-1/`). Its one new test,
`test_the_benchmark_tunables_change_only_the_chain_gap_and_the_effect_clocks` of
`tests/benchmark/test_bench_flow_corridor.gd`, takes 3 ms (`test_times_session6.txt` of that folder, written by the
tool of task `02-test-time-budget`); no saving was made. On its final tree the default run prints
`TESTS_SUMMARY suites=118 tests=866 failed=0` with `TESTS_LONG held_back=16` and takes `run_msec=59773`, `59846` and
`59525`, 0.23 s, 0.15 s and 0.48 s below 60 s: the margin is that of the tree before and of the variation between
runs, not of the repair (KI-066). Because the repair rewrote the four recorded scripts of the FLOW race and added benchmark tunables,
it ran the long run on its final tree: `TESTS_SUMMARY suites=118 tests=882 failed=0`,
`TESTS_LONG held_back=0 included=16`, `run_msec=106496` (section 10 of its `COMMANDS.md`). Its second repair
campaign changed `scripts/racers/racer_effects.gd` and `scripts/racers/racer_effects_model.gd` (KI-071) and extended
the checks inside the three tests of `tests/racers/test_racer_effects.gd` (no new test; 275 ms in the final run).
The default run took `run_msec=59656` on the tree of that change (section 11.3 of its `COMMANDS.md`); on the final
tree it took 59835 in a run that failed one hygiene check (a line of 102 columns in
`tests/benchmark/test_bench_budget_phase02.gd`, since fixed with the same checks) and then `run_msec=59508` with
`TESTS_SUMMARY suites=118 tests=866 failed=0`, 0.49 s below 60 s; the long run took `run_msec=106566` with
`TESTS_SUMMARY suites=118 tests=882 failed=0` (`run_tests_session10.log` of that folder; section 14.7 of its
`COMMANDS.md`). No saving was made (KI-066).

On 2026-12-26 the follow-up repair `02-phase02-performance-fix1-2` (decision D-029) changed the FLOW effects again
(they are animated on the GPU; KI-071) and added two tests to `tests/racers/test_racer_effects.gd` (the shader
tunables, custom data and bounds with the frames that hand nothing over, and the write of the born particles alone at
full rings, which checks every 16th frame; 5 tests, 310 ms in the final run), and it extended the checks inside the
tests of `tests/benchmark/test_bench_flow_corridor.gd` for its diagnostic arguments (no new test; 355 ms). The
default run took `run_msec=59943` after the change (section 5.4 of its `COMMANDS.md`), 60059 on the same tree in a
later session (59 ms above 60 s, no test changed; section 8.2) and 59945 on its final tree with `TESTS_SUMMARY
suites=118 tests=868 failed=0` (`run_tests_session7.log` of
`development/autonomy/evidence/02-phase02-performance-fix1-2/`; section 9.8). No saving was made, and the long run was
not made (KI-066).

On 2026-12-27 task `03-test-time-budget` (the first task of Phase 03, KI-066) set out to bring the default run to
**at most 50 seconds** with every proof kept (`docs/plans/PHASE_03.md` section 5, task 1). Its run before the
first change printed `TESTS_DURATION run_msec=59649` with `TESTS_SUMMARY suites=118 tests=868 failed=0` (**TB**
section 1.2; PLAN-03 read 59745). The method is the one of task `02-test-time-budget`: measure per test and per
suite first (**TB** `test_times_before.txt`, probes of **TB** sections 2, 4.2, 5.2 and 6.1), then save only where
the same arithmetic and the same comparisons give the same results, every pin and tolerance unchanged:

- **Shared master copies of the data files.** A `load()` of a `.tres` or `.tscn` that nothing holds parses the
  file again (~0.7 to 10 ms a time, **TB** section 5.2). The default run now loads the 73 data files and scenes
  of `res://resources` and `res://scenes` once at its start and holds them to its end (`tests/harness/data_hold.gd`,
  `hold_paths` of `runner.gd`; a filtered run holds nothing), and fails for every held file that a test changed in
  place (`TESTS_HELD`, section 2). A test that changes what it loaded changes a copy (`duplicate()`), as
  `RaceCourse`, `MovementConfig` and the kits already did. The shape and recording kits copy a held master
  (`Kit.shape`, `RaceKit.load_recording`).
- **Written-out hot loops in test helpers**: the no-tunnelling geometry (`hazard_kit.gd`, the random cases),
  the overlap per tick of `test_recovery.gd`, the reference search of `test_hazard_field.gd`, the expected ranking
  of `race_kit.gd`, the recording pilot of `tests/race/recording_pilot.gd` (asked in 162000 ticks beside the old
  code: `differing_ticks=0`), the trace of `test_hazard_run.gd`, the tools scan of `architecture_scan.gd`; one
  state, racer or input frame reused per tick where a test read a whole new copy.
- **Cheaper set-ups**: kept snapshots instead of replays from tick 0 (`test_flow_crash.gd`, every 64th tick; the
  changed script of `test_free_run.gd` goes on from the plain run's state at its last press), each script file read
  once by the hygiene suite.
- **The long run**: one test left the default run, the second run of the four-racer race of
  `test_race_determinism.gd`; the default run checks the one run per rate against its pinned hashes and the new pin
  `END_TICKS` (**TB** section 7).

On its final tree the default run prints `TESTS_SUMMARY suites=119 tests=872 failed=0` with
`TESTS_HELD files=73 changed=0` and `TESTS_LONG held_back=17` and took `run_msec=51906`, `52792` and `55924` in three
runs one after the other (**TB** section 6.3, `final_runs.txt`): 7.7 s and 6.9 s below the run before the task in runs
1 and 2, but **1.9, 2.8 and 5.9 s above the target of 50 s** (run 3 was slow in its first suites with nothing
changed: the variation of the machine). The target is not met and is recorded as an open gap (KI-066). What is left
is mostly game code that a test task may not change: the step of the simulation and `CleanFinishChecker` in the
recorded races, the game integrator in the random cases, the compiling of the scripts (~3.4 s outside the tests,
~2.4 s in the load test of the hygiene suite) and the frames of a headless run (~1.4 s). **The margin to the rule of
60 s is 4.1 to 8.1 s**; the margin to 50 s is negative. The long run has 889 tests and took `run_msec=92695` (exit 0).
`suite_table.md` of **TB** lists every suite before and after.

On 2026-12-30 task `03-route-graph` (TD-057) added six route suites with 39 tests (section 9.1), about 1.8 s of the
default run together. Before its first change the default run took `run_msec=52095` (119 suites, 872 tests, **RG**
section 1); on its final code `run_msec=55596` with `TESTS_SUMMARY suites=125 tests=911 failed=0`,
`TESTS_HELD files=73 changed=0` and `TESTS_LONG held_back=17` (**RG** section 8.3; 55706, 56112, 55815 and 55916 in
the four default runs before it that held those suites, **RG** sections 5.1, 6.1, 7.1 and 8.1; the runs of its last
session are in **RG** section 9). The long run has 928 tests and took `run_msec=96422` (exit 0). **The margin to the
rule of 60 s is about 4 s**; the target of 50 s stays open (KI-066). The task moved no test to the long run: it made
its own suites cheaper instead (the snapshot suite from about 1.1 s to 0.4 s, by comparing the bytes of the state
where it had computed a hash in every replayed tick, **RG** section 6.2), and every route test runs at both rates
and both speeds in the default run.

On 2026-12-30 task `03-rail-grinding` (TD-058) added seven rail suites with 52 tests (section 9.1), 865 ms of the
default run together in its final run; the hygiene suite, which reads every script, took about 0.5 s more with the
new files (3455 ms against 2966 ms). Before its first change the default run took `run_msec=55897` (125 suites, 911
tests, **RL** section 2.1); on its final tree `run_msec=58373` with `TESTS_SUMMARY suites=132 tests=963 failed=0`,
`TESTS_HELD files=73 changed=0` and `TESTS_LONG held_back=17` (**RL** section 8; 58278 and 58145 in the two default
runs before it, which held 961 of those tests, **RL** section 6). The long run has 980 tests and took
`run_msec=100138` (exit 0, **RL** section 8). **The margin to the rule of 60 s is about 1.6 s**; the target of 50 s
stays open (KI-066). The task moved no test to the long run and every rail test runs at both rates and both speeds
in the default run; about 1.1 s of the 2.5 s that the run gained are explained neither by the new suites nor by the
hygiene suite (the race state is 56 bytes larger per racer; the spread between runs of one tree was not measured).
**The next task that adds suites has to make room first** (rule 5 of section 5: the long run, or cheaper suites),
or the default run passes 60 s.

On 2026-12-31 repair task `03-rail-grinding-fix1-1` (review finding REV-03-rail-grinding-1) added two tests to
`tests/race/test_rail_grinding.gd` (13 tests; section 9.1) and no suite. Its default run on the final code took
`run_msec=58174` with `TESTS_SUMMARY suites=132 tests=965 failed=0`, `TESTS_HELD files=73 changed=0` and
`TESTS_LONG held_back=17` (the run before it, with a line of the new test beyond 100 columns, 58707 and one hygiene
failure); the suite took 386 ms in that run, against 431 ms alone before its second test and 453 ms alone after
it. Two more default runs on the same code and tests, in the last session of the repair, took `run_msec=57949` and
`58820` with the same counts (the suite 354 and 377 ms in them), and the long run has 982 tests and took
`run_msec=100758` (exit 0, `TESTS_LONG held_back=0 included=17`). **The margin to the rule of 60 s is 1.18 to
2.05 s in these three default runs, which spread over 0.87 s on one tree**; the runs of task `03-rail-grinding`
read 58145 to 58373. The target of 50 s stays open (KI-066), and the sentence above about the next task that adds
suites stands. Outputs: `development/autonomy/evidence/03-rail-grinding-fix1-1/COMMANDS.md` (sections 7 and 8).

On 2026-12-31 task `03-slipstream` (TD-059) added the three slipstream suites of `tests/flow` (section 9.1): 18 tests
in the default run and two more in the long run. Before its first change the default run took `run_msec=58278`
(132 suites, 965 tests, **SL** section 1). **On its final tree the default run is green and takes 59.2 to 60.0
seconds: the rule of 60 s (rule 5 of section 5) is met in each of its four whole runs, by 0.05 to 0.75 s.** Every
whole default run printed `TESTS_SUMMARY suites=135 tests=983 failed=0` with `TESTS_HELD files=73 changed=0`.
The runs, in the order of the work:

- `run_msec=60101` and `60149` (`TESTS_LONG held_back=18`, **SL** sections 7.1 and 7.4), and then, after the loop
  of a minute at 60 ticks per second had left for the long run by rule 5 (the guard suite 256 to 268 ms against 393
  to 413 ms), `60561` and `60356` (`TESTS_LONG held_back=19`, **SL** section 9): four runs over 60 s, by 0.10 to
  0.56 s. The three suites took 934 and 956 ms together before that move and 838 and 804 ms after it.
- One whole run with a counting probe, which was taken out again, showed where the time of a default run is
  (**SL** section 12.1): the steps of the races 15.6 s, `copy_state_to` 2.45 s, hashing 2.42 s (19 MB),
  `CleanFinishChecker.observe` 1.87 s, the set-ups 1.42 s, `snapshot` 1.04 s. Two suites of earlier tasks hashed
  the state of every tick of two runs only to compare the two: `tests/flow/guard_repeat_kit.gd` (the suite
  `test_skill_guard_repeat.gd`) and the replay test of `tests/race/test_race_determinism.gd`. Both now compare
  the bytes of the two states (`RaceSimulation.snapshot()`), by the means of task `03-route-graph`: equal bytes
  have equal hashes, so the statement is the same or stronger; no pinned value, no tolerance and no test count
  changed, and each comparison was proved to bite by a mutation that was reverted (**SL** section 12.2).
  `test_skill_guard_repeat.gd` took 1.35 s in the run with the probe and takes 0.89 to 0.93 s;
  `test_race_determinism.gd` took 1.96 to 2.09 s and takes 1.75 to 1.82 s.
- **The final tree: `run_msec=59279`, `59247`, `59940` and `59950`** (`TESTS_LONG held_back=19`, **SL** sections
  12.3 and 12.5; the last three are the last whole default runs of the task, one after the other). The three
  slipstream suites took 827, 815, 834 and 818 ms together. The long run has 1002 tests and took
  `run_msec=102931` (exit 0, `TESTS_LONG held_back=0 included=19`, **SL** section 12.6; `102854` before the two
  comparisons, **SL** section 9).

- **Where the 1.8 to 2.3 s over the run before the task were.** The three suites (0.8 s); the suites of races with
  rivals, whose states are 8.7 % longer (41 bytes per racer) and whose ticks hold the pass of the slipstream (about
  0.5 s over `test_race_progress.gd`, `test_race_simulation.gd` and `test_race_determinism.gd`, **SL** section 7.4);
  the hygiene suite with six more files (about 0.05 s); and the spread between runs of one tree, which was 0.87 s
  before the task, 0.46 s over the first four runs above and 0.70 s over the four runs of the final tree.
- **What was tried for the time** (**SL** sections 7.2, 8, 9, 10 and 12). Rule 5 for the one test of whole-race length of
  the task in the default run, the loop of a minute at 60 ticks per second: 0.14 s. Three other forms of the loop of
  `SimHash`: equal values, not faster. Holding the scripts that the hygiene suite loads: the engine compiles each
  script once per run as it is. The held data files: 2.1 s of first loads, almost all of it the compiling of the
  scripts of the scenes, which the suites would pay otherwise, and 0.09 s for the two fingerprint passes. A reading
  of the step of the race, the FLOW of a tick, the progress tracker and `CleanFinishChecker`: earlier tasks had
  written them for speed, and nothing avoidable of a size that matters was found. Two more probes and a count of
  the set-ups (**SL** section 10): one tick of a recorded race costs 33.9 us, of which the movement is 6.8 us, the
  rest of `RaceSimulation.step` 13.6 us, `CleanFinishChecker.observe` 8.0 us and the script player and the loop of
  `RaceKit.run_race` 5.6 us; one set-up of a race on the greybox course costs 3.8 ms (the proxies are built twice),
  and the 808 set-ups of `tests/race` and `tests/flow` cost 1.03 s in all, so a cheaper set-up alone saves less
  than 0.5 s. A `CanonicalWriter` with a write cursor in place of one resize per value (**SL** section 12.4): over
  330 values it was 4 % and 11 % faster in two runs of a probe, and a snapshot of a race of four took 82 us with it
  against 99 us (of one racer 20.7 against 21.1 us), which is 0.1 to 0.3 s of a default run at most. It was not
  kept: the gain is inside the spread between two runs, and every pinned hash goes through that writer, so it
  belongs to a task that can take its whole runs before and after.
- **What was not done.** No test of another task was moved to the long run or shortened: the long tests that are
  left in the default run are the first proofs of their tasks. The two comparisons of bytes named above are the
  only changes to tests of other tasks. No hash was cached: several tests prove their statement by
  `RaceSimulation.state_hash()`.

**The margin to the rule of 60 s is 0.05 to 0.75 s in the four runs of the final tree** (their mean is 59.6 s, and
two of the four are within 0.06 s of the rule), against a spread of 0.5 to 0.9 s between runs of one tree: **the rule
is met in every recorded run, and a further run of the same tree can still pass 60 s.** Nothing of the 60 is left
for a new suite (KI-066, OPEN, beside the target of 50 s). **The next task makes room before it adds a suite.** A
task of its own for the test time is proposed in the result of this task, by what **SL** sections 10 and 12
measured: the copies of the whole state that tests take to read a few fields (`copy_state_to`, 2.45 s), the
statements of `RaceSimulation.step` outside the movement, `CleanFinishChecker.observe` and the loop of
`RaceKit.run_race` (together 25.4 of the 33.9 us of a tick of a recorded race), one build of the proxies per set-up
(0.3 s), the write cursor of `CanonicalWriter` (0.1 to 0.3 s), and rule 5 for a test of whole-race length whose
statement a pin of the default run already shows.

`tools/dev/run_tests` runs `godot --headless --path . -s res://tests/run_all.gd` and passes its own arguments on;
`tools/dev/run_tests -- --self-test-fail` is therefore the same run as the longer form in the table.
User arguments stand after `--` and are read with `OS.get_cmdline_user_args()` through the class `UserArgs`
(`scripts/app/user_args.gd` since task `01-playable-race-loop`; before it `scripts/boot/user_args.gd`, KI-040).
An unknown, repeated or malformed argument fails the run at once, so a typing error cannot turn a filtered
run into a full one or leave an unattended run waiting.

**The supervisor's check** after every task session is `tools/dev/import`, then `tools/dev/run_tests` without
arguments, with a limit of 30 minutes. It fails the task on a non-zero exit code and on any `SCRIPT ERROR:` or
`Parse Error:` text in the output. Run both commands, in this order, before you finish a task.

Arguments of `tests/run_all.gd`:

| Argument | Effect |
|---|---|
| `--filter=<text>` | Only tests whose name contains `<text>` run. The name of a test is `<suite path>::<test method>`, for example `res://tests/boot/test_user_args.gd::test_no_argument_gives_an_empty_result`, so the text may select a folder, a suite or a single test. A filter that selects nothing fails the run |
| `--self-test-fail` | Adds `tests/harness/fixtures/fixture_failing.gd` to the run. It prints one engine `ERROR:` block on purpose |
| `--self-test-errors` | Adds `fixture_script_error.gd` and `broken/fixture_parse_error.gd`. They print `SCRIPT ERROR:` and `Parse Error:` on purpose, which is why they are never part of the default run |
| `--long` | The long run (since task `02-test-time-budget`): also runs the tests that a suite names in its constant `LONG_TESTS` (rule 5 of section 5), which the default run holds back. May be combined with `--filter`: `tools/dev/run_tests -- --filter=tests/race --long`. On 2026-12-25: 86 suites, 712 tests, about 55 s, `TESTS_LONG held_back=0 included=5` (TT section 4.4) |

## 2. What a run prints

The default run of 2026-12-22, complete (EB `run_tests.log`):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org

TEST_SUITE res://tests/boot/test_boot_scene.gd tests=10 failed=0 skipped=0
TEST_SUITE res://tests/boot/test_user_args.gd tests=11 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_runner.gd tests=23 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_suite_checks.gd tests=8 failed=0 skipped=0
TEST_SUITE res://tests/harness/test_template.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE res://tests/project/test_original_files.gd tests=3 failed=0 skipped=0
TEST_SUITE res://tests/project/test_project_settings.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=461 since_engine_start_msec=635
TESTS_INFO passed=70 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=8 tests=70 failed=0
```

### Output markers

| Line | Meaning |
|---|---|
| `TEST_FAIL <suite path>::<test method> -- <reason>` | The first failure of a test: one line with suite and test name |
| `TEST_FAIL_MORE <suite path>::<test method> -- <reason>` | Each further failure of the same test |
| `TEST_FAIL <suite path>::<load> -- suite failed to load: <reason>` | A suite that could not be loaded. It counts as one failure |
| `TEST_FAIL <run>::<harness> -- <reason>` | A problem of the run itself: an engine error outside any test, or no test selected |
| `TEST_FAIL <run>::<arguments> -- <reason>` | A wrong argument; nothing ran |
| `TEST_SKIP <suite path>::<test method> -- <reason>` | A test that reported itself as not run. Never counted as passed |
| `TEST_SUITE <suite path> tests=<n> failed=<n> skipped=<n>` | One line per suite that ran at least one test |
| `TEST_SUITE_TIME <suite path> msec=<n>` | Since task `02-test-time-budget`: directly after the `TEST_SUITE` line of each suite, its duration in whole milliseconds, from the start of its load to its `TEST_SUITE` line (its tests and the frames after them included) |
| `TESTS_HELD files=<n> changed=<n>` | Since task `03-test-time-budget`: after the last suite and before the `TESTS_SLOWEST` lines, only in a run without `--filter`: how many data files and scenes of `res://resources` and `res://scenes` the run loaded at its start and held to its end, and how many of them a test changed in place. Each changed file also gives a line `TEST_FAIL <run>::<harness> -- the held data file <path> was changed in place during the run` and fails the run (rule 5 of section 5) |
| `TESTS_SLOWEST rank=<n> msec=<n> suite=<suite path>` | Since task `02-test-time-budget`: after the last suite, the ten slowest suites of the run (fewer if fewer ran), the slowest first; suites of equal duration in the order of their paths |
| `TESTS_LONG held_back=<n> included=<n>` | Since task `02-test-time-budget`: after the `TESTS_SLOWEST` lines, only if a selected suite has tests of the long run: how many the run held back (without `--long`) or ran (with it) |
| `TESTS_DURATION run_msec=<n> since_engine_start_msec=<n>` | Time of the suites, and time since the engine started |
| `TESTS_INFO passed=<n> skipped=<n> engine_warnings=<n> filter=<text>` | Warnings that the engine logged are counted, they fail nothing |
| `TESTS_SUMMARY suites=<n> tests=<n> failed=<n>` | **Always the last line.** `failed` = failed tests + suites that failed to load + problems of the run |
| `BOOT_OK ...` / `BOOT_FAILED <reasons>` | Result line of the boot scene (section 7) |

The exit code is 0 only if `failed=0` **and** at least one test ran; otherwise it is 1.

Engine markers that must never appear in the default run: `SCRIPT ERROR:` and `Parse Error:` (the supervisor
fails the task on them) and `ERROR:` (the harness turns every logged engine error into a failure, see section 4).
A tool or scene added later follows the same pattern: one result line that starts with an upper-case marker, and
a non-zero exit code on failure.

**One deliberate exception since task `01-playable-race-loop`, and a follow-up it leaves.** The test
`tests/app/test_scripted_race_runs.gd::test_the_error_log_collects_an_engine_error_once_and_nothing_after_its_removal`
provokes two real engine errors with `push_error` and takes them with `take_engine_errors()`, so the default
run prints two `ERROR:` blocks whose text starts with "probe error" (PR section 9.2 shows them). It is the
only way that shows, inside the default run, that the engine really hands an error to the registered
`EngineErrorLog` and stops after its removal; "the engine logs no error" of a clean finish rests on that.
The meaning of a failure is unchanged: every other `ERROR:` line still fails its test or the run. The cleaner
form by the pattern of section 4 (a quiet test that calls the log directly, and the real engine path shown
by a logged probe command) was not built by that task and is proposed as a follow-up in its result; until
then, **an `ERROR:` block in the default run is expected only with the words "probe error" in its first
line**.

## 3. How to add a suite

1. Create `tests/<area>/test_<name>.gd`. `<area>` is one folder directly below `tests/`: on 2026-12-24
   `architecture`, `benchmark`, `boot`, `core`, `data`, `harness`, `hygiene`, `movement`, `project` and
   `race`, and since task `01-playable-race-loop` also `app`, `camera`, `capture`, `debug`, `environment`,
   `input` and `racers`, and since task `02-flow-meter-boost` also `flow`; later one more folder per code
   folder under test (`docs/ARCHITECTURE.md` section 1.3). Section 9 describes the six areas of the simulation
   layer, section 10 the seven areas of the
   presentation and tools layers. Discovery finds exactly the files `test_*.gd` one
   folder level below `tests/`, in sorted order, and skips an area folder that holds a `.gdignore` file.
   Nothing has to be registered. Helper files and fixtures must not start with `test_`, or must lie deeper.
2. The first line is `extends "res://tests/harness/suite.gd"`: the base class is bound by path, not by
   `class_name` (TD-022).
3. Every method whose name starts with `test_` is one test. It takes no argument, returns nothing and may use
   `await`. Name it after what it proves.
4. Report through the check functions below. A test must make at least one check.
5. Refer to game classes by their `class_name`, and run `tools/dev/import` before the tests when a `class_name`
   script was added, moved or renamed (section 6).
6. Run `tools/dev/run_tests -- --filter=test_<name>` while you work, then `tools/dev/run_tests` without arguments.

The template is a real suite that runs with every test run, `tests/harness/test_template.gd`; copy it. In short:

```gdscript
extends "res://tests/harness/suite.gd"
## What this suite proves.

const SEED: int = 20261222

var _generator: RandomNumberGenerator = null


func set_up() -> void:
	_generator = RandomNumberGenerator.new()
	_generator.seed = SEED


func test_equal_seeds_give_equal_values() -> void:
	var other: RandomNumberGenerator = RandomNumberGenerator.new()
	other.seed = SEED
	check_eq(_generator.randi(), other.randi(), "first value of the two sequences")
```

How a test runs: for **each** test the runner creates a fresh object of the suite, calls `set_up()`, the test and
`tear_down()`, and awaits each of the three. Member variables therefore never carry state from one test to the
next. Tests run in the order of the source file. `tear_down()` also runs after a failed test.

A fixture that is costly to build and that several tests of a suite only read (a run of a script, the
first run of a race) may be made once per suite since task `02-test-time-budget`: a `static var` of the
suite keeps it, and a function fills it on first use (`plain_run` of `tests/movement/test_free_run.gd` and
`test_hazard_run.gd`, `first_run` of `tests/race/test_recorded_scripts.gd`). A test that runs alone, through
a filter, then builds it itself, so no test depends on another one (rule 1 of section 5). Such a fixture
holds the result of a deterministic run, never something that a test changes.

| Function of the suite | Use |
|---|---|
| `check(condition, message)` | The condition is true |
| `check_eq(actual, expected, message)` | Same type and same value. `String` and `StringName` count as one type; `int` and `float` do not: `check_eq(3, 3.0)` fails |
| `check_ne(actual, unexpected, message)` | Not the same value |
| `check_near(actual, expected, tolerance, message)` | Two numbers differ by at most `tolerance` |
| `check_null(value, message)`, `check_not_null(value, message)` | |
| `check_contains(text, fragment, message)` | The text contains the fragment |
| `fail(message)` | A failure without a condition |
| `skip(reason)` | The test cannot run here (for example it needs a window). Return after calling it. It is reported as skipped, never as passed |
| `take_engine_errors()` | Returns the engine errors logged since the test began and forgets them: for a test that provokes an error on purpose and checks its text |
| `await wait_frames(count)` | Waits process frames. Only for what needs the scene tree (rule 3 below) |
| `scene_tree()` | The `SceneTree` of the run, for tests that need nodes |
| `get_timeout_msec()` | Override to change the time limit of the tests of the suite (default 5000) |
| `set_up()`, `tear_down()` | Override; both may use `await` |

Every check function returns whether it passed, so a dependent check can be guarded:
`if check_not_null(scene, "the scene loads"): check(scene.can_instantiate())`. The `message` is optional and is
put in front of the failure text: `lane index: expected <2> (int) but got <1> (int)`.

## 4. What counts as a failure

A **test** fails if

- a check fails;
- it makes no check and is not skipped (a test that checks nothing proves nothing);
- it is not finished within its time limit, or it finished but took longer;
- the engine logged an error, script error or shader error while it ran and the test did not take it with
  `take_engine_errors()`. A harmless-looking `ERROR:` line can no longer hide in a passing run;
- one of its checks arrives after the test is over: a coroutine was called without `await`. This is seen until
  the suite is over; the runner keeps the suite objects until then.

A **suite** fails to load, which counts as one failure, if its file is missing, if the engine logs an error while
loading it (a parse error, a failing dependency), if it is not a GDScript, cannot be instantiated, does not extend
`tests/harness/suite.gd`, or has no method that starts with `test_`.

The **run** fails if anything above failed, if the engine logged an error outside any test, if no test was
selected, or if an argument was wrong.

After a time-out the runner only stops waiting: the engine has no way to cancel a coroutine. `tear_down()` does
not run then, and whatever the abandoned test reports later is ignored.

Each of these paths has a self-test in `tests/harness/test_runner.gd`, which runs quiet nested runs on the
fixtures of `tests/harness/fixtures/`. A nested run has its own report, so a deliberately failing fixture never
fails the real run:

| Behaviour | Self-test (`test_runner.gd`) | Fixture |
|---|---|---|
| Passing tests, exit code 0 | `test_a_passing_suite_gives_exit_code_0` | `fixture_passing.gd` |
| A failed check: one line with suite and test name, exit code 1 | `test_a_failed_check_gives_one_line_with_suite_and_test_name_and_exit_code_1` | `fixture_failing.gd` |
| Awaitable tests, `set_up()` and `tear_down()` | `test_awaitable_tests_set_up_and_tear_down_are_awaited` | `fixture_async.gd` |
| Per-test time limit | `test_a_test_that_outlives_its_limit_times_out`, `test_a_blocking_test_over_its_limit_fails` | `fixture_timeout.gd` (limit 40 ms), `fixture_slow_sync.gd` |
| Filter | `test_the_filter_selects_by_suite_path_and_test_name`, `test_a_filter_that_selects_nothing_fails_the_run` | `fixture_passing.gd`, `fixture_skip.gd` |
| A suite that fails to load is a failure | `test_a_script_that_is_not_a_suite_fails_to_load`, `test_a_missing_suite_file_fails_to_load`, `test_a_suite_without_a_test_method_fails_to_load`, `test_a_suite_that_fails_to_load_fails_a_run_whose_tests_all_pass` | `fixture_not_a_suite.gd`, `fixture_no_tests.gd`, a missing file |
| A test without a check fails | `test_a_test_without_a_check_fails` | `fixture_no_check.gd` |
| A skipped test is neither passed nor failed | `test_a_skipped_test_is_neither_passed_nor_failed` | `fixture_skip.gd` |
| A check after the test is over | `test_a_check_after_the_test_is_over_fails_the_run` | `fixture_late_check.gd` |
| An engine error during a test, and outside any test | `test_an_engine_error_logged_during_a_test_fails_that_test`, `test_an_engine_error_outside_any_test_fails_the_run` | `fixture_engine_error.gd` |
| Discovery | `test_discovery_finds_only_test_files_one_folder_below_the_root`, `test_discovery_of_the_real_tree_finds_this_suite_and_no_fixture` | `fixtures/discovery/` |
| The duration lines (task `02-test-time-budget`): one `TEST_SUITE_TIME` line after each `TEST_SUITE` line, the ten slowest suites between the last suite and `TESTS_DURATION`, and the unchanged formats of `TESTS_DURATION`, `TESTS_INFO` and `TESTS_SUMMARY` | `test_the_last_lines_of_a_run_are_duration_info_and_summary`, `test_each_suite_that_ran_a_test_reports_its_duration_after_its_suite_line`, `test_the_slowest_suites_stand_between_the_suites_and_the_duration_line`, `test_the_list_of_the_slowest_holds_ten_suites_slowest_first_ties_by_path` | `fixture_passing.gd`, `fixture_async.gd`, `fixture_skip.gd`, `fixture_not_a_suite.gd`; a report filled by the test |
| The long run (task `02-test-time-budget`): a test named in `LONG_TESTS` is held back without `--long` and runs with it, `TESTS_LONG` counts both; a name that is no test of the suite fails its load | `test_the_tests_of_the_long_run_are_held_back_unless_the_run_is_long`, `test_a_long_test_that_the_suite_does_not_have_fails_its_load` | `fixture_long.gd`, `fixture_long_unknown.gd` |

The two things a nested quiet run cannot show without printing an error marker are shown by logged commands
instead: the real non-zero exit code of the process (`-- --self-test-fail`), and a real script error and a real
parse error (`-- --self-test-errors`). Both are in EB `COMMANDS.md` section 8.

## 5. Rules

1. **Deterministic and seeded.** A test gives the same result on every run. Every random source is a
   `RandomNumberGenerator` with an explicit `seed` (TD-003); `randi()`, `randf()` and `randomize()` are not used.
   No test depends on wall-clock time, on the frame rate, on the order of files on disk or on another test.
2. **Failures go through the harness.** Never `assert()` and never `push_error()` to report a failure. A failed
   `assert()` prints `SCRIPT ERROR: Assertion failed` and leaves the function at once (EB `COMMANDS.md` section
   3.3), so the rest of the test does not run and the supervisor sees a script error marker. Use `check...` and
   `fail`.
3. **Step logic directly; do not wait on frames.** Call the function under test in a loop (`for tick in 600:`).
   A headless run makes only about 145 main-loop iterations per second, and a frame is not a simulation tick
   (TD-002). `await wait_frames(n)` is only for what truly needs the scene tree, such as a node freed with
   `queue_free()`. The boot test steps the scene with `advance_one_frame()` instead of waiting 120 frames.
4. **Headless.** Tests run with `--headless`: `DisplayServer.get_name()` is `"headless"`, the root window is a
   64x64 dummy and nothing is drawn. A test never claims what only a rendered run can show (layout, look, motion,
   frame time); that is judged on captures and benchmarks (section 8). A test that needs a real window calls
   `skip(reason)`.
5. **Time budgets.** One test has 5 seconds unless its suite overrides `get_timeout_msec()`; set a lower limit
   where you can. The default run stays under **60 seconds** on the reference PC (TD-022 item 6); on 2026-12-22 it
   took less than one. The supervisor's 30 minutes are a backstop, not the budget. A sweep or soak that cannot fit
   runs only behind a user argument that its task adds to `tests/run_all.gd` (list `known` in `_main()`), with a
   self-test and a row in section 1 of this guide, and its output is stored as evidence. No real benchmark
   duration runs inside `tests/run_all.gd`.
   **The long run** (since task `02-test-time-budget`). A test of whole-race length, or a second run in one
   process of what a pinned value already shows, may leave the default run for the long run
   (`tools/dev/run_tests -- --long`, section 1): its suite names it in the constant
   `const LONG_TESTS: PackedStringArray = ["test_..."]`, with a comment that says where the default run
   still shows the statement. A name in `LONG_TESTS` that is no test of the suite, or a constant of another
   type, fails the load of the suite, so a renamed test cannot drop out unseen. A test is never moved to the
   long run to hide a failure, and both tick rates stay in it. Five tests are long on 2026-12-25 (TT
   `SUITE_TIMES.md` section 3): `test_slow_racers_without_input_meet_the_limit_of_the_data_file` and
   `test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits` of
   `tests/race/test_race_simulation.gd`, `test_a_second_run_of_each_clean_script_gives_the_same_hashes` of
   `tests/race/test_recorded_scripts.gd`, `test_a_second_run_of_the_scripted_minute_gives_the_same_hashes`
   of `tests/movement/test_free_run.gd` and `test_a_second_run_on_the_course_gives_the_same_hashes_and_trace`
   of `tests/movement/test_hazard_run.gd`. Later tasks of Phase 02 added more; after task `02-skill-gate-suites`
   twelve tests are long (`TESTS_LONG held_back=12`): the five above,
   `test_long_random_sequences_never_exceed_the_cap` of `tests/flow/test_flow_speed.gd` (task
   `02-flow-meter-boost`), `test_every_tick_of_every_window_of_the_course_clears_its_hazard` of
   `tests/flow/test_perfect_windows.gd` (task `02-perfect-dodge-slide`), and five of task
   `02-skill-gate-suites` (**SG** sections 6 and 14): four moved, whose statement a guard suite of section 9.8
   shows in the default run as each `LONG_TESTS` comment says,
   `test_weaving_and_action_spam_where_no_window_is_reachable_pay_nothing` and
   `test_a_restore_and_a_replay_pay_nothing_twice` of `tests/flow/test_perfect_rules.gd`,
   `test_a_restore_and_a_replay_qualify_and_pay_nothing_twice` of `tests/flow/test_powerstep_chain.gd` and
   `test_jump_context_spam_across_the_launch_gives_one_trick_and_one_landing` of
   `tests/flow/test_trick_landing.gd`, and one new, `test_a_second_run_of_each_recovery_script_gives_the_same_hashes`
   of `tests/flow/test_recovery_with_flow.gd` (the default run plays each recovery script once per rate against
   its pinned hash). Task `02-skilled-vs-safe` added two (`TESTS_LONG held_back=14`):
   `test_a_second_run_of_each_script_gives_the_same_hashes` and `test_the_pilot_presses_the_committed_scripts` of
   `tests/flow/test_skilled_vs_safe.gd` (the default run plays the safe and the skilled script once per rate
   against their pinned finishes and hashes, section 9.9). **Time rule of Phase 02:** every task records `run_msec` of the
   default run before its first change and after its last one, and keeps the default run under 60 seconds
   (section 1, last note).
   Task `03-test-time-budget` moved one more (`TESTS_LONG held_back=17`, **TB** section 7):
   `test_a_second_run_gives_the_same_hashes_and_the_same_end_at_both_rates` of
   `tests/race/test_race_determinism.gd`; the default run checks one run of the race per rate against its pinned
   hashes and its pinned end tick `END_TICKS`.
   Task `03-slipstream` added two (`TESTS_LONG held_back=19`, **SL** sections 8 and 9):
   `test_d2_leaders_who_swap_for_a_minute_earn_twelve_per_separated_encounter_at_60` and `..._at_120` of
   `tests/flow/test_slipstream_guards.gd` (3,600 and 7,200 ticks of a pair, a whole race in length); the default
   run shows one round of the same loop (14 s, every kind of stint once) at 60 ticks per second with
   `test_d2_leaders_who_swap_for_one_round_earn_twelve_per_separated_encounter_at_60`, and the renewal to the tick
   at both rates. The loop at 60 ticks per second left the default run in the last sessions of the task, because
   the default run had passed 60 seconds (section 1, last note).
   **Held data files** (since task `03-test-time-budget`). The default run loads every `.tres`, `.tscn` and `.res`
   file of `res://resources` and `res://scenes` once at its start and holds it to its end, so that a `load()` in a
   test returns the held instance instead of parsing the file again (`tests/harness/data_hold.gd`). A test
   therefore never changes what `load()` returns: it changes a copy (`duplicate()`, or the copy functions of the
   kits). The run takes a fingerprint of every held file at its start and fails for each file that differs at its
   end (`TESTS_HELD`, section 2). A filtered run holds nothing, so the same test passes alone and in the default run.
   **Time rule of Phase 03** (`docs/plans/PHASE_03.md` section 3 convention 5): every task records `run_msec`
   before and after its work, and the default run stays under 60 seconds; long sweeps go behind `-- --long` or into
   a tool whose output is kept as evidence. The target of task `03-test-time-budget`, at most 50 seconds, was not
   met (51.9 to 55.9 s on its final tree, section 1, last note; KI-066 OPEN), so a Phase 03 task that adds suites
   has about 4 to 8 seconds of the 60 and saves time by the means of that note first. Since task `03-route-graph`
   (2026-12-30) the default run takes 55.6 to 56.1 s, so about 4 seconds of the 60 are left (section 1, last note).
   Since task `03-slipstream` (2026-12-31) it takes 59.2 to 60.0 s (59279, 59247, 59940 and 59950 ms in the four
   whole runs of its final tree): the rule is met in each of them, by 0.05 to 0.75 s, **nothing of the 60 is left,
   a further run of the same tree can pass 60 s**, and the next task makes room before it adds a suite (section 1,
   last note; KI-066).
6. **No error markers in the default run.** A fixture that makes the engine print `SCRIPT ERROR:` or
   `Parse Error:` is never loaded by the default run; put it behind an argument like the two fixtures of
   `--self-test-errors`, and keep a file that does not compile in a folder with a `.gdignore` file.
7. **Typed GDScript.** `debug/gdscript/warnings/untyped_declaration=2` makes an untyped declaration a parse
   error everywhere, also in tests and evidence scripts (TD-012). Do not silence it.
8. **A test that cannot run on this machine is reported as skipped or not run, never as passed.**
9. **Clean up.** Free the nodes a test adds to the tree (in `tear_down()`), and write no file outside a folder
   that is meant for it.

Two suites enforce rules for every file:

- `tests/hygiene/test_scripts.gd` loads every `.gd` file under `scripts/`, `scenes/` and `tests/` (folders with a
  `.gdignore` file excepted). It fails on a script that logs an error when loaded, on a line that silences
  `untyped_declaration`, on indentation with spaces, on a line wider than 100 columns (a tab counts as 4), on a
  file name that is not `snake_case`, on a `class_name` that is missing from the class cache, and on a script
  under `scripts/` or `scenes/` that extends `SceneTree` or `MainLoop` (TD-023).
- `tests/project/` keeps the original project intact (gate criterion "Existing project preserved"). It asserts
  the ten original settings, the 37 original lines of `project.godot` in their order, the SHA-256 of `icon.svg`,
  `new_script.gd`, `icon.svg.import`, `new_script.gd.uid` and `.editorconfig`, the additions decided so far, and
  that **every added setting is named in a `TD-nnn` entry of `docs/TECHNICAL_PLAN.md`** (TD-024). A task that adds
  a project setting appends its `TD` entry in the same task, or this suite fails.

## 6. Autoloads and `class_name` in a `-s` run

`tests/run_all.gd` is started with `-s`, so it extends `SceneTree`. What the engine resolves in such a run was
observed in two nested probe projects (EB `COMMANDS.md` section 2; `docs/TECHNICAL_PLAN.md` A-037 and A-038):

| Question | Observed |
|---|---|
| Is an autoload instantiated in a `-s` run? | Yes. Its node is in the root when `_initialize()` of the `-s` script runs |
| Can a script that is loaded at run time use the autoload by name? | Yes |
| Can the `-s` entry script itself use the autoload by name? | **No**: `Compile Error: Identifier not found`, exit status 1, with or without an import |
| Does a `class_name` resolve in a `-s` run? | **Only if the class is in the class cache that `tools/dev/import` writes** (`.godot/global_script_class_cache.cfg`). After an import: yes, in the entry script and in scripts loaded at run time |
| A `class_name` script added after the last import | Unknown to the `-s` run: `Parse Error: Identifier "..." not declared in the current scope`. A `-s` run never rescans the project |
| The same script loaded by its path | Loads only if it does not use its own global name in an expression (a type hint is fine) |
| Does `tools/dev/import` report a script with a parse error? | **No.** Only loading the script does |
| Is `can_instantiate()` false after every failed load? | No: it was true for a script whose dependency had failed to compile. The logged errors are the reliable signal |

What follows for everyday work:

- **Import before tests.** After adding, moving or renaming a `class_name` script, and on a fresh checkout (the
  `.godot/` folder is not in the repository), run `tools/dev/import` first. If the cache is stale, the hygiene
  suite names the class: `class <Name> of <path> is not in the class cache: run tools/dev/import`.
- The harness, `tests/run_all.gd` and every suite's `extends` line are bound **by path**, so the entry point
  starts and reports even with a stale cache. `tests/run_all.gd` loads `UserArgs` by path for the same reason
  (`res://scripts/app/user_args.gd` since task `01-playable-race-loop`).
- Suites use game classes by `class_name` (`UserArgs.new(...)` in `tests/app/test_user_args.gd`).
- The project has no autoload (TD-008) and no test may refer to one. The entry script could not use one anyway.
- A script that nothing loads is still compiled by the hygiene suite, so a parse error cannot stay hidden behind
  the import check.

One more engine fact that the harness is built on (A-039, EB `COMMANDS.md` section 3.2): a waiting coroutine
holds no reference to its `RefCounted` object. When the last reference is dropped, the object is freed, the
coroutine never resumes and the engine logs nothing. Keep a reference to an object as long as you wait for it.

## 7. The boot scene (engineering placeholder)

`scenes/boot/boot.tscn` with `scripts/boot/boot.gd` is the main scene of Phase 00
(`application/run/main_scene`, TD-021). **It is an engineering placeholder**: text on a plain background with the
project name, the words "ENGINEERING PLACEHOLDER", the engine version, the renderer and the display. It is not
production UI, not the splash screen of the specification, and it contains no gameplay. `tests/boot/` pins that.

**Since task `01-playable-race-loop` the boot scene is also the entry that hands over** (TD-036;
`docs/plans/PHASE_01.md` section 4.4). `application/run/main_scene` is unchanged. A target is a scene that
the boot node loads, names `Target` and adds as its own child; the placeholder hides its texts, and no scene
is changed through the scene tree. The registered targets are the table `RUN_TARGETS` of `boot.gd`:
`race` (the application shell `res://scenes/app/game_manager.tscn`, which shows the race screen; section 10),
`benchmark` (`res://scenes/benchmark/benchmark.tscn`; `docs/BENCHMARKING.md` sections 2 and 12) and, since
task `01-input-latency-tick-rate`, `latency` (the latency instrument `res://scenes/benchmark/latency_probe.tscn`;
`docs/BENCHMARKING.md` section 15: `-- --run=latency --tick-rate=<n> --fps-cap=<n> --out=<file>.json`, about
four to five minutes for 300 presses, rendered only).

| Start | Behaviour |
|---|---|
| Without user arguments | **Hands over to the target `race`**: the application shell starts the playable greybox race (section 10.1). Before task `01-playable-race-loop` the scene stayed open as the placeholder |
| `-- --run=<target>` and any further arguments | Hands over to the registered target. Every argument except `--run` goes to the target in the order and with the text in which it was given; **the target judges them** and reports with its own marker and exit code (`SHELL_FAILED`, `BENCH_ERROR`, `LATENCY_ERROR`). The boot scene judges none of them |
| `-- --run=<name>` with a name that is not registered, `--run` without a value, or `--run` given twice | One line that starts with `BOOT_FAILED`, exit code 1: `BOOT_FAILED unknown target: bogus (--run=<target> knows: benchmark, latency, race)`; `BOOT_FAILED argument given twice: --run`. Names are compared as written: `--run=Race` is unknown |
| `-- --smoke-frames=<n>` (n at least 1) | Stays the placeholder: runs n process frames, prints one line that starts with `BOOT_OK`, quits with exit code 0 |
| `-- --smoke-frames=<n> --capture=res://<path>.png` | Also saves the viewport to that file before quitting. Skipped in a headless run (`capture=skipped-headless`). If the window cannot draw or the file cannot be written: `BOOT_FAILED`, exit code 1 |
| Any other, repeated or malformed argument without `--run` | Stays the placeholder and judges the arguments itself: one line that starts with `BOOT_FAILED`, exit code 1 |

A smoke check therefore always passes `--smoke-frames`: a start without arguments has no end by itself.
Logged runs of the hand-over on the editor binary: PR sections 6.1, 6.2 and 8.2 (`--run=race` with the
scripted mode, headless and rendered), 6.5 and 9.5 (the smoke check, an unknown target, a wrong argument,
`--run=benchmark` headless, an argument that the shell refuses) and 9.3 (`--run=benchmark` rendered).
`tests/boot/test_boot_scene.gd` (17 tests since task `01-input-latency-tick-rate`) shows the hand-over
without arguments reaching the race screen, the three targets, the arguments passing through untouched and
every refusal. **In an exported release build** the hand-over to `latency`, `race` and `benchmark` and the
refusal of an unknown target were verified by task `01-input-latency-tick-rate` on 2026-12-24, through
`tools/dev/run_build` and without `override.cfg` (TD-042; its `COMMANDS.md` sections 8 and 9; KI-026
resolved).

The result line of the rendered capture run of 2026-12-22:

```
BOOT_OK frames=120 drawn=119 display=Windows driver=d3d12 method=forward_plus root=1920x1080 canvas=1920x1080 canvas_scale=1.0000 capture=res://development/autonomy/evidence/00-executable-baseline/boot_1080p.png capture_size=1920x1080
```

`root` is the size of the root window in pixels, `canvas` the size of the 2D canvas in canvas units,
`canvas_scale` the factor between them, and `capture_size` the pixel size of the saved image, read from the image
itself. In a headless run the values describe the 64x64 dummy window (`root=64x64 canvas=1920x1920
canvas_scale=0.0333`). Observed window sizes (A-036): without a size argument the window opens at 1920x1080; a
1280x720 window shows the same 1920x1080 canvas at scale 0.6667.

## 8. What tests do not show

Layout, look, motion and frame time need a rendered run: `tools/dev/capture` (it always uses D3D12 and opens a
real window) or `tools/dev/godot` without `--headless`. Both need an unlocked desktop. If a rendered run cannot
open a window, record the output and report a hardware blocker; a headless result is never a substitute. A
capture is evidence only after someone has opened the image and described what it shows.

## 9. Suites of the simulation layer (from Phase 01)

_Added by task `01-sim-core-movement` on 2026-12-23. Decisions: `docs/TECHNICAL_PLAN.md` TD-028 (free
movement), TD-029 (canonical bytes, hash, random streams) and TD-030 (architecture suite). The counts are those
of the run of that day._

_Extended by task `01-collision-recovery` on 2026-12-23 (TD-031 collision and recovery, TD-032 cross-check of
the sweep): the rows `tests/movement` and `tests/data` of section 9.1 with their counts of that day, the
last sentences of rule 6 in section 9.2, the pins of the run on a course in section 9.3 and the suite of the
shapes in section 9.4._

_Extended by task `01-race-simulation` on 2026-12-24 (TD-033 the race, TD-034 its reproducibility and cost):
the row `tests/race` and the counts of `tests/data` in section 9.1, the sentences on that task in rule 6 of
section 9.2, the pins of the race in section 9.3, the suite of the course in section 9.4 and the new section
9.6. The counts of the rows `tests/race` and `tests/data` are those of 2026-12-24._

_Extended by task `03-route-graph` on 2026-12-30 (TD-057, the routes of a course): the list after the table of
section 9.1 (six route suites, their kit and their judge), the re-pin of that task with its table of old and new
values at the end of section 9.3, and the last row of section 9.6 (the progress report)._

_Extended by task `03-rail-grinding` on 2026-12-30 (TD-058, rails and route transitions): the rail suites and their
kit `rail_kit.gd` in the list after the table of section 9.1, the re-pin of that task with its two tables of old and
new values at the end of section 9.3, the data suite of the rails at the end of section 9.4, and the rail windows
tool at the end of section 9.6._

_Extended by task `03-slipstream` on 2026-12-31 (TD-059, the slipstream): the slipstream suites of `tests/flow` and
their kit `draft_kit.gd` at the end of the list after the table of section 9.1, and the re-pin of the races with
rivals with its table of old and new values at the end of section 9.3._

### 9.1 The six areas

Five areas since Phase 01; `tests/flow` since task `02-flow-meter-boost`.

| Area | Suites, tests | What it proves | Helpers in the folder (not suites) |
|---|---|---|---|
| `tests/core` | 8, 67 | The types of `scripts/core`: seconds to ticks, the bits of `InputFrame`, canonical bytes and their reader, the project hash against published vectors, the seeds of the random streams and the golden values of the engine's generator, `RaceEvent`, `MatchRequest`, `SkillActionId` | `script_fields.gd`: lists the variables that a script declares, so that a field added later fails the suite that does not know it yet |
| `tests/movement` | 18, 163 | The free movement of one racer (TD-028): lane change, jump, slide, speed, the rules of a press, `MovementParams`, the validation of `MovementConfig`, `GroundProfile`, the bytes of `MotionState`, and a scripted minute with pinned hashes. Collision and recovery on a course (TD-031, TD-032), in eight suites: proxy and schedule data (`test_collision_proxy.gd`), the queries of `HazardField` (`test_hazard_field.gd`), the hand-computed cases of the sweep (`test_sweep_cases.gd`), hits during a lane change (`test_lane_change_hits.gd`), 10,000 seeded cases per tick rate against an independent reference (`test_no_tunnelling.gd`), the sliding volume (`test_slide_volume.gd`), the three recoveries, the protection, falls and anchors (`test_recovery.gd`), and a scripted run on a course with pinned hashes (`test_hazard_run.gd`) | `movement_fixture.gd`: one racer with its integrator for one tick rate, `ticks(seconds)` for a duration and `moment()` for a short wait; after `set_proxies` it steps on a course and `report` holds what the last step reported; `gap_ground.gd`: a stub ground with one gap, for coyote time; `recording_ground.gd`: a stub ground that keeps every question the integrator asks; `hazard_kit.gd`: builds proxies, loads the shapes of `resources/obstacles/`, and holds the geometry that the collision suites compute on their own (the box of a proxy at a tick, the overlap of resting boxes, and `reference_entry`, which decides by another method than the code under test whether two moving boxes meet) |
| `tests/data` | 6, 47 since task `02-flow-meter-boost` (5, 38 before it; 4, 31 before task `01-follow-camera`) | Every starting value of `SimulationConfig` and `MovementConfig`, in the script and in the data file, against a table that cites its source; the five shapes of `resources/obstacles/` against the table of TD-031, and against the tunables (each shape is the hazard that its tag names); the values of the greybox course `resources/maps/greybox_course.tres` against the pack and the table of TD-033 (`test_course_data.gd`, section 9.4); since task `01-follow-camera` the 14 starting values of `FollowCameraConfig`, in the script and in `resources/camera/follow_camera_config.tres`, against the ranges of MASTER 6 and the table of TD-038 (`test_camera_defaults.gd`, 7 tests; the camera belongs to the presentation layer, its values are data like the others); since task `02-flow-meter-boost` the 18 starting values of `FlowConfig`, in the script and in `resources/flow/flow_config.tres`, against 01 "FLOW economy" and "Boost and Overdrive" (17 pack values) and the table of TD-044 (one plan value), with the fallbacks x3 and x2 of the combo cap, the values that cannot run a race and the durations converted for each rate (`test_flow_defaults.gd`, 9 tests); since task `02-perfect-dodge-slide` 21 values of `FlowConfig` (the three of 01 "Perfect actions": 15 and 15 base FLOW and the window of 0.20 s), and `test_course_data.gd` knows `opportunity_set` among the lists of the layout (the opportunities themselves are checked by `tests/flow/test_skill_opportunities.gd`) | `default_table.gd`: the checks on such a table |
| `tests/race` | 8, 70 | The race (TD-033, TD-034); every test that steps a race does so at 60 and at 120 ticks per second: the greybox course as data, the ids of its proxies, its world mapping through the one centreline function and what `RaceCourse.problems()` refuses (`test_race_course.gd`); a safe option at every hazard at 12 and at 18 m/s (`test_course_safe_options.gd`); checkpoints in order, the finish with its hand-computed fraction, the ranking after every tick and its tie rule, the finish order (`test_race_progress.gd`); set-up, countdown, the copy of the state, inputs, the hard limit, racers that do not block each other, the snapshot and what `restore` refuses (`test_race_simulation.gd`); two runs with equal and pinned hashes and the replay of 30 ticks from a snapshot restored into a new race (`test_race_determinism.gd`); the seven event types with their ticks, ids and order (`test_race_events.gd`); `RaceEventBus` (`test_race_event_bus.gd`); the 14 recorded scripts, the ten clean finishes, the script at 18 m/s, the three recovery scenarios and what `CleanFinishChecker` refuses (`test_recorded_scripts.gd`) | `race_kit.gd`: loads the course, the tunables and the recorded scripts (the course as a copy that a test may change), builds a set-up and a race, reads the state and writes a changed one back through `restore` (`read_state`, `write_state`), steps without input (`step_idle`), plays a recorded script under a `CleanFinishChecker` (`play`), and computes the ranking that a state must have from positions and gates alone (`expected_ranking`); `recording_pilot.gd`: the pilot that pressed the recorded scripts and that drives a racer past every hazard in the safe-option suite. Three tools that are not suites: `record_scripts.gd`, `finish_runs.gd`, `step_cost.gd` (section 9.6). Since task `02-flow-meter-boost` the suites give racers different speeds with `RaceSetup.speed_scales`, which replaced `speed_multipliers` with the same values and meaning (TD-045), the catalogue test knows the fifteen types of `RaceEvents`, and the hashes are pinned for the layout of snapshot version 2 (TD-047; section 9.3). Since task `02-perfect-dodge-slide` the catalogue test knows sixteen types (`perfect_action`), the hashes are pinned for the layout of snapshot version 3 (TD-048), `test_recorded_scripts.gd` also pins the finish tick and fraction of each of the 14 scripts at both rates (`FINISHES`), and `race_kit.load_open_course` gives its course no opportunities (section 9.3). Since task `02-skill-gate-suites` the folder test of `test_recorded_scripts.gd` is `test_the_folder_holds_fifteen_scripts_that_a_race_can_play` (the fifteenth is `recovery_skill`, `race_kit.SKILL_RECOVERY_SCRIPT`, which `tests/flow/test_recovery_with_flow.gd` plays and pins; every other test of the suite plays the 14 as before), `race_kit.gd` keeps one master copy of each data file and returns copies of it, so that a set-up no longer parses the three files again (**SG** section 10), and a fourth tool, `setup_cost_probe.gd` (section 9.6). Since task `02-skilled-vs-safe` the folder test is `test_the_folder_holds_seventeen_scripts_that_a_race_can_play` (the sixteenth and seventeenth are `skill_safe` and `skill_skilled`, `race_kit.SKILL_RUN_SCRIPTS`, which `tests/flow/test_skilled_vs_safe.gd` plays and pins; every other test of the suite plays the 14 as before), `test_a_script_with_a_problem_names_it` knows six faults of the holds of a script, and `test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end` shows at both rates how `InputScriptPlayer` holds a bit (section 9.3) |
| `tests/flow` | 6, 35 (34 in the default run; 1 behind `--long`) since task `02-flow-meter-boost` | The FLOW economy of 01 (TD-044 to TD-047; `docs/FLOW_SYSTEM.md`, whose section each suite names), every case at 60 and at 120 ticks per second, with grants fed through `RaceSimulation.submit_skill_event` or to the economy alone: the combo with its tiers before the increment, its cap as data and its grace to the tick (`test_flow_combo.gd`); reward groups, the caps of 40 and 25, the full meter, the ledger and every refusal reason (`test_flow_caps_ledger.gd`); boost and Overdrive through the BOOST bit, refused presses and no extension (`test_flow_boost.gd`); the strongest multiplier under the cap of 18 m/s, the eased approach and 200 seeded random sequences per rate, 1,000 longer ones behind `--long` (`test_flow_speed.gd`); the crash rules in the three recovery scripts of Phase 01 (`test_flow_crash.gd`); the FLOW bytes, snapshot version 2, the refused version 1, restore and replay without a key paid twice, the order of the events of a tick and the bounded skill log outside every hash (`test_flow_state.gd`). Since task `02-perfect-dodge-slide` (TD-048; `docs/FLOW_SYSTEM.md` section 14): 9 suites, 50 tests (48 in the default run; 2 behind `--long`). `test_flow_state.gd` takes the layout of snapshot version 3 and refuses versions 1 and 2; `test_skill_opportunities.gd` (5 tests): the data file is what the authoring rules derive from the course, the ids are unique and pinned and name a proxy, lanes and a reward group, every hazard is an opportunity or stands in `docs/FLOW_SYSTEM.md` section 14.2 with its reason, the course refuses a set with a problem; `test_perfect_windows.gd` (2 tests, 1 more behind `--long`): the hand-computed windows of a full blocker, the scheduled blocker and an overhead sign at 12 and 18 m/s and both rates by the formula of the kit (first and last tick of the window paid 15 on the clearance tick, one tick before `outside_window`, one tick after a hit), and every window of the greybox course, each direction of a dodge, at 12, 15 and 18 m/s against the formula and the sweep of the integrator (its edges in the default run, every tick in the long run); `test_perfect_rules.gd` (7 tests): every reason in the skill log with one `perfect_action` and one `flow_granted` event per grant, no grant before the clearance tick, one reward per opportunity (repeats, recovery, respawn), restore and replay, weaving and slide spam that pay nothing, the speed rule of TD-048 and an action during a boost. Since task `02-skill-gate-suites` (gate criteria G1 and G3, section 9.8; on 2026-12-25 `tools/dev/run_tests -- --filter=tests/flow` gives 18 suites and 87 tests in the default run, 7 more behind `--long`): the six suites of E1 to E5 and of the recovery with FLOW, `test_skill_guard_weave.gd`, `test_skill_guard_spam.gd`, `test_skill_guard_repeat.gd`, `test_skill_guard_fuzz.gd`, `test_skill_guard_boost.gd` and `test_recovery_with_flow.gd`. Since task `02-skilled-vs-safe` (gate criterion G2, section 9.9): `test_skilled_vs_safe.gd` (5 tests, 2 more behind `--long`) | `flow_kit.gd`: the economy alone for one rate, a race on a course without hazards through its countdown and first racing tick, FLOW put in through a restore, a step with BOOST pressed, hazard, launch and passive grants with their keys, the records of the skill log; it reaches `tests/race/race_kit.gd` for the greybox course and the recorded scripts. Since task `02-perfect-dodge-slide`: `perfect_kit.gd` (a fixture course with a blocker, an overhead sign and the scheduled blocker, a racer placed by restore, the last safe initiation by the formula of the tests, the pairs of lanes of the actions of an opportunity, the sweep of one action by the integrator), `opportunity_author.gd` (the authoring rules of section 14.2 of `docs/FLOW_SYSTEM.md`). Three tools that are not suites: `write_opportunities.gd`, `script_flow.gd`, `windows_tool.gd` (section 9.7). Since task `02-skill-gate-suites`: the guard kits `guard_kit.gd`, `guard_boost_kit.gd`, `guard_repeat_kit.gd`, `guard_fuzz_kit.gd` and `guard_recovery_kit.gd`, the pilot `skill_pilot.gd` and the open fixture course `fixtures/guard_course.gd` (section 9.8); `flow_kit.gd` keeps one master copy of the data file of `FlowConfig` and hands out copies (**SG** section 10); two more tools, `skill_guards.gd` and `record_skill_recovery.gd` (section 9.7). Since task `02-skilled-vs-safe`: the pilot of the safe and the skilled run `skill_run_pilot.gd` and the kit `skill_comparison_kit.gd`, and three tools, `record_skill_runs.gd`, `skill_comparison.gd` and `balance_tables.gd` (section 9.9) |
| `tests/architecture` | 3, 31 since task `02-flow-meter-boost` (29 since task `01-placeholder-racer-rig`; 27 before it; 23 before task `01-playable-race-loop`) | The layer rules R1, R2 and R5 on the project and, since task `01-playable-race-loop`, R9 (nothing outside `scripts/debug` names a debug class; the one path by which the shell loads the debug module), R10 (no autoload) and no scene change through the scene tree (section 9.5); since task `01-placeholder-racer-rig` R6 for `scripts/racers` (no script of the racer visuals writes simulation state; section 9.5); the scanner itself on small fixture trees, and section 4 of `docs/ARCHITECTURE.md` against the scripts; since task `02-flow-meter-boost` `scripts/flow` as a simulation folder (R1, R2, R5) and R12, the order `core`, `movement`, `flow`, `race` of the simulation folders (section 9.5); since task `02-perfect-dodge-slide` the blocks of `SkillOpportunity`, `SkillOpportunitySet`, `SkillState` and `SkillActionValidator` (section 4.23 of `docs/ARCHITECTURE.md`) are in `IMPLEMENTED` | `architecture_scan.gd`, `interface_blocks.gd`; `fixtures/` |

**Since task `03-route-graph`** (2026-12-30; TD-057; `docs/ARCHITECTURE.md` section 4.26; the counts are those of
that day: `tools/dev/run_tests -- --filter=test_route_` gives 6 suites and 39 tests, all in the default run, about
1.8 s of it). A course may hold routes, and the routes have suites of their own. The greybox course stays a course
of one route, so every suite of the table above runs as before.

- `tests/movement/test_route_network.gd` (4 tests, no race): the lane centre of a route with any lane count is the
  arithmetic of the movement; a fork takes its lanes at its point and no others; a merge takes every lane at the
  end of its route; the checks of a lane map name their reason.
- Five suites of `tests/race` on one fixture course. Every test that steps a race does so at 60 and at 120 ticks
  per second and at 12 and at 18 m/s (`Routes.SPEEDS`: the base speed and the speed cap of 01):
  - `test_route_connectors.gd` (10 tests): each lane of a fork's range enters the branch and the others stay; a
    lane change at a fork goes where it leads; a merge puts every lane of a branch on the lane of its map; a drop
    lifts the racer by the height of the step and it lands on the lower route after the ticks of the fall; a racer
    in the air at a drop keeps its flight; a racer that comes down in the tick of a connector takes it; a lane
    change stops at the edges of the racer's route; a queued change that would leave the branch is dropped at its
    fork; a minor hit, a major hit and a fall on a branch recover on that branch; a racer beyond the end of a
    branch has no ground.
  - `test_route_progress.gd` (8 tests): the mapped progress rises along every route and is shared at forks,
    merges and gates; a race of four over every route passes every gate in order on the route of the racer (C2);
    its progress is continuous across every route change (C7: in a route-change tick it grows by no more than the
    progress of that tick's movement); a fall puts the racer back on its route behind its progress; a gate counts
    only for a racer of its stage on its route (C1); a fall on a branch never puts a racer beyond the gate of its
    stage (C4); the finish gate spans the branch that reaches it (C5); two racers that reach a merge in one tick
    from two routes rank by the rules of TD-005 before and after it (C7).
  - `test_route_validation.gd` (11 tests): the fixture course has no problem; one negative fixture for each named
    reason of `RaceCourse.problems()` (a connector into another stage, a gate missing on an active route,
    overlapping connectors, a lane map out of range, an anchor beyond a gate, an elevation step without a
    connector); more defects with their reasons; a branch of a branch; the set-up refuses a tick longer than the
    clearance of the connectors.
  - `test_route_snapshots.gd` (3 tests): a race restored into a new race replays every tick on branches and
    across route changes to equal bytes and hashes; a snapshot has version 6 and holds the mapped progress;
    `restore` refuses the layout of version 5 and a route that the course does not have.
  - `test_route_skills.gd` (3 tests): the skill validator across a route change (KI-073).
  - The rail suites of task `03-rail-grinding` (TD-058; `docs/FLOW_SYSTEM.md` section 20), each at 60 and 120
    ticks per second and at 12 and 18 m/s on the fixture course of `rail_kit.gd`:
    - `test_rail_entry.gd` (9 tests): a snap just inside each entry tolerance and none 1e-9 outside it (along
      the route at both ends of the volume, across it, in height from above and from below, the minimum entry
      speed); a jump from the ground comes down on a rail; a lane change on to a surface rail snaps in its last
      quarter; no snap while rising, sliding, stumbling, below the surface or moving away.
    - `test_rail_grinding.gd` (13 tests): a lane input outside a transfer changes no byte; a transfer starts
      only inside its window and ends on the adjacent rail; the grind hop; one action per press in the order
      hop, landing window, trick window; the exits at the end, by a hop and by a fall with its anchor; a gate
      crossed on a rail or in a hop counts; the line over both rails to the finish; the cap of a rail. Two of
      the 13 are of repair task `03-rail-grinding-fix1-1` (review finding REV-03-rail-grinding-1): a lane press
      that misses the window of the transfer is one record with the id, the key and the group of the transfer,
      also in the tick of the rail end (through the race) and in the tick of a hit on the rail. That second test
      is the one rail test without a race: `RaceSimulation.setup` refuses a course with a solid proxy in the
      clearance of a rail, so it steps `MovementIntegrator` and `GrindJudge` as the race does, against a
      blocker that no course may have.
    - `test_rail_rewards.gd` (10 tests): 10 once per rail, nothing after a fall, 20 for a transfer and for a
      technical connector inside its window and nothing outside it, a hop during a transfer, the combo, the cap
      of a group, a shared group, the full meter, the finish, and a paid id after a respawn and a restore (C3).
    - `test_rail_snapshots.gd` (6 tests): the 56 bytes of `GrindState`, the refusals of `read_from` and of
      `restore`, version 6 refused, a course without rails, and a replay and a restore inside a grind, a
      transfer and a hop that go on alike and pay once.
    - `test_rail_validation.gd` (5 tests): every named problem of a rail, a transfer, a technical connector, the
      course and the set-up (a window of zero ticks; a transfer that ends off a rail).
    - With them `tests/movement/test_rail_field.gd` (5 tests: `RailField` alone at every exact boundary) and
      `tests/data/test_rail_defaults.gd` (6 tests, section 9.4). Together the seven suites take about 0.9 s of
      the default run.
- Helpers in `tests/race` (not suites): `route_kit.gd` (bound as `Routes`) builds the fixture course (a main route
  of five lanes with three branches: a fork and a merge, a fork and a drop of 2.5 m, a fork and a merge beyond the
  finish gate), puts the racers of a state on its routes (`place`; a suite writes the state back with
  `write_state` of `race_kit.gd`, which goes through `restore`), and holds the tables that the checks compute on
  their own: the gates of every route, the stage of a position, the mapped progress, the lane maps and the ranking
  a state must have. **The expected value of a check never comes from `RouteGraph` or `RouteNetwork`**, the
  classes under test: a later suite of a course with branches keeps that rule. `route_tour.gd` runs one race of
  four racers over every route and judges every tick against those tables (an observer of the stage that is
  independent of the tracker, the progress, the connectors, the recoveries, the ranking). The tool
  `route_progress_report.gd` is in section 9.6.
- The route suites pin no hash: they compare runs with each other and with the tables of the kit. Their bite runs
  (rule 6 of section 9.2) are in `development/autonomy/evidence/03-route-graph/COMMANDS.md`, sections 6.4, 7.2 and
  8.2: eleven rules, each failing its test when broken or before its fix. One of them, `RouteNetwork.crossed`
  without the upper bound of the lane range, did not fail any test at first; the missing case (a fork of the
  lanes 1 and 2 of five) was added.
- `rail_kit.gd` (bound as `Rails`; a helper, not a suite) builds the fixture course of the rail suites (01: "two
  rails and one transition in greybox": rails 701 and 702 with the transfer 711, the surface rail 703, the
  technical fork 721 on to a branch, a gap under a rail with its anchor, and one marked launch for the priority
  of `JUMP_CONTEXT`), writes the racer on to the ground, into the air or on to a rail through `restore`
  (`put_on_ground`, `put_in_air`, `put_on_rail`), steps with a press, and reads the events and the records of the
  skill log by id. The expected values of a rail check come from the constants of the kit and the formulas of
  TD-058, never from `RailField` or `GrindJudge`. The rail suites pin no hash. Their bite runs (rule 6 of section
  9.2) are in `development/autonomy/evidence/03-rail-grinding/session7_commands.md` section 2: six rules, each
  failing its test when broken (the s tolerance of the entry, the end of the transfer window, the window of a
  technical connector, the grind hop before the launch windows, no payment for an exit that a fall or the finish
  closes, no payment for a transfer that a hop cut short). **A bite run ends with a search for its mark:** one of
  these mutations was left in the tree at the end of a session, the next session found it by reading the file,
  and no run had been made on it that this guide or a document cites.
- The slipstream suites of task `03-slipstream` (TD-059; `docs/FLOW_SYSTEM.md` section 21) are in `tests/flow`,
  beside the suites of the economy that pays them, each at 60 and 120 ticks per second; the guards are D1 to D6 of
  `docs/plans/PHASE_03.md` section 4.4:
    - `test_slipstream_rules.gd` (7 tests): D1 (nothing in the first 0.5 s, then a point every third of a second
      and exactly 12, on the bounds 2.0 m and 0.8 m to the bit; both sides of every bound, for the judge alone at
      the next double and through a race at 2^-30 m), D4 (combo, grace, position and speed equal to a twin without
      a rival in every tick; a full meter gets nothing), D5 (the six assignments of three roles to the slots give
      each role the same events in the same ticks), and the order of the events of one tick.
    - `test_slipstream_guards.gd` (8 tests, two of them in the long run): D2 (the renewal to the tick: R − 1 ticks
      outside the range open no new encounter, R ticks do; two leaders who swap the lead earn at most 12 per
      separated encounter: one round of the loop, 14 s, at 60 ticks per second in the default run, and the loop of
      60 s at both rates in the long run), D3 (a rival on
      another route at the same track-local place, on another level, behind a solid proxy, and a hazard ahead
      give nothing, each with its control that pays) and 19 cases of the wall test for the judge alone.
    - `test_slipstream_snapshots.gd` (5 tests): the 41 bytes of `DraftState` and the refusals of `read_from`;
      version 8 and 1,053 bytes for a race of two, version 7 and the unchanged 512 bytes for a race of one racer;
      what `restore` refuses; D6 (a restore into the same race, into another race, and a replay inside an encounter
      give the same bytes and events in every tick and pay nothing twice); the finish.
    - Together the three suites take about 0.8 s of the default run (804 and 838 ms in the two runs of **SL**
      section 9; 934 and 956 ms while the loop of a minute ran in it). `draft_kit.gd` (bound as `Draft`; a helper,
      not a suite) builds races of rivals on the open course of `flow_kit.gd`, places the racers through
      `restore` between 256 m and 512 m, where two racers at one speed keep their gap to the bit, and reads the
      draft events of one racer over a run of ticks. **The expected numbers are those of 01, written out in the
      kit** (2 m, 8 m, 0.8 m, 12 FLOW, the ticks of the delay, of a point and of the renewal per rate): a test
      never asks `FlowConfig` or `SlipstreamJudge` what it should expect. The slipstream suites pin no hash. Their
      bite runs (rule 6 of section 9.2) are in **SL** section 6.

### 9.2 Rules for a simulation suite

1. **Step the code directly.** A simulation class is a plain object: build it, call its step in a loop, compare
   state. No node, no scene, no frame, no clock (rule 3 of section 5; layer rules R1 and R2).
2. **Every tick rate, and no tick count in a suite.** A kinematic test loops over `Fixture.RATES` (60 and 120
   ticks per second) and takes every count from the tunables: `fx.ticks(fx.config.lane_change_seconds)`, never
   a literal 10 (`docs/plans/PHASE_01.md` section 3 item 2). A tick that depends on the course, such as the
   tick in which a racer runs over an edge, is found by running, not written down. A wait that has no tunable
   behind it (some ticks before a press, some ticks after the thing under test) is `fx.moment()`:
   `Fixture.MOMENT_SECONDS`, 0.05 s, in ticks of the rate. A test that needs the moment to be shorter than a
   duration says so with a check. What a suite may still write as a number is a place beside a derived tick,
   never a duration: the neighbours of that tick (`buffer_ticks + 1` is the first press that comes too early,
   `air_ticks - 1` the landing tick), a multiple of a derived count as the length of a loop
   (`change_ticks * 3`), and presses in ticks that follow each other.
3. **Tolerances are named constants** with a comment that says whether the number is an acceptance tolerance
   of a task or a numerical one.
4. **A suite that must know every field checks that it does.** The suites of state and message types compare
   their table of fields with `script_fields.gd`, and the data suites compare their rows with the exported
   properties. A new field or tunable without its row fails.
5. **Seeded randomness only**, as everywhere (rule 1 of section 5). A test may make its own
   `RandomNumberGenerator` with an explicit `seed`; simulation code may not (it uses `RandomStreams`).
6. **Show once that a new suite bites.** Change the rule under test by one step (the jump buffer by one tick, a
   boundary byte of the text check), see the suite fail, put the code back, and record both runs in the
   evidence of the task. Task `01-sim-core-movement` did so for the jump buffer, for the text check of
   `CanonicalReader`, for the finite-number check of `MovementConfig.problems()`, for coyote time and for
   opposite lane presses in one tick. Task `01-collision-recovery` did so for the sweep (a test of the end
   positions alone), for the sliding volume (one tick longer), for the protection (one tick shorter), for
   the anchor of a fall (anchors ahead allowed) and for the spent proxy (none), and its recovery suite
   failed on a real defect before each of three fixes (the fall that hung on rounding, the safe placement
   after a head-on crash, the safe placement beside a proxy); its evidence, sections 3.4, 5.2, 5.3, 6.2 and
   6.3. The run without a spent proxy at first failed one case only, a gap: no test needed the rule for a
   solid proxy, and cases with a fast train that returns were added. So a bite run also shows a rule that
   fewer tests reach than its text suggests. Task `01-race-simulation` did so for thirteen rules of the
   race, at least one for each suite of `tests/race`: a gate crossed from beyond it, the crossing fraction,
   the tie rule of the ranking, the order of two event types inside a tick, a repeated event id, a shallow
   copy of the state, the hard limit one tick late, a restore that forgets a field, a checker that lets one
   hit through, anchors that ignore the stage, the validation between a gap and its anchor, a row of the
   course without a free lane, and an input frame of another tick (RS section 7.2). One of them, the stage
   rule of the anchors, fails only on a state that is written through `restore`: no race from the start
   line reaches it, so no recorded script can guard it, and its test must stay. A temporary change is
   marked with the word `MUTATION` in a comment, and a search for that word after the revert must find
   nothing. A change in a data file cannot carry the word: note the original line before the change.

### 9.3 Pinned values, and when one may change

A pinned value is a literal that a suite compares with what the code computes. A pin that fails is a finding:
it is never changed just to make a run pass.

| Pinned | Where | It may change |
|---|---|---|
| The published test vectors of FNV-1a 64 and the first outputs of splitmix64 | `tests/core/test_sim_hash.gd` | Never. If one fails, the implementation is wrong |
| Three hashes of `SimHash.hash_bytes`; the derived seeds and first draws of `RandomStreams` | `tests/core/test_sim_hash.gd`, `tests/core/test_random_streams.gd` | Only with a new `TD` entry that changes the hash or the derivation (TD-029) |
| The golden values of the engine's generator for seed 20261219 | `tests/core/test_random_streams.gd` | Only with a new assumption entry that supersedes A-046: a failure means that the engine's generator changed |
| The bits of `InputFrame`, the values of the enums, the byte layouts of `RaceEvent`, `MatchRequest` and `MotionState` | The suites of `tests/core`; `tests/movement/test_motion_state_bytes.gd` | Values and fields are appended, never renumbered or reordered (TD-029 item 2); the task that appends extends the pin |
| The two hashes of the scripted free run, for each tick rate | `PINNED` in `tests/movement/test_free_run.gd` | When a task changes the movement rules, a tunable of `resources/movement`, the byte layout of `MotionState` or the script of the run **on purpose** |
| The same two hashes over the first 122 bytes of every state, the layout of task `01-sim-core-movement` | `PINNED_FREE_MOVEMENT` in `tests/movement/test_free_run.gd` | When a task changes the rules of the free movement, one of its tunables or the script of the run on purpose. **Not** when fields are appended to `MotionState`: that these values stay is the proof that the free movement did not change |
| The two hashes of the scripted run on a course, for each tick rate | `PINNED` in `tests/movement/test_hazard_run.gd` | When a task changes the rules of movement, collision or recovery, a tunable of `resources/movement`, a shape of `resources/obstacles`, the byte layout of `MotionState`, or the course or the script of the run **on purpose** |
| The hash of the last state, and the hash over the state hashes of every 60th tick, of one race of four racers on the greybox course, for each tick rate | `PINNED` in `tests/race/test_race_determinism.gd` | When a task changes a rule of the movement or of the race, a tunable of `resources/movement`, a shape of `resources/obstacles`, the greybox course, one of the four recorded scripts of that race, or the byte layout of the state **on purpose** |
| The hash at the finish of each of the 14 recorded scripts, for each tick rate | `PINNED` in `tests/race/test_recorded_scripts.gd` | For the same reasons; a script that is recorded again changes its own two values |
| The finish tick and fraction of each of the 14 recorded scripts, for each tick rate (since task `02-perfect-dodge-slide`) | `FINISHES` in `tests/race/test_recorded_scripts.gd` | Only when a task changes a rule of the movement or of the race, a tunable of `resources/movement`, a shape, the greybox course or a script **on purpose**. Never for a FLOW rule: a script presses neither E nor Shift, so FLOW never drives its movement (plan section 3 item 4) |

**Re-pinning the free run.** (1) Every other suite of `tests/movement` passes, so the change does what was
intended. (2) `tools/dev/run_tests -- --filter=tests/movement/test_free_run` fails and prints, for each rate,
`expected <old> (String) but got <new> (String)`. (3) A second run prints the same new values: they must not
differ between two processes. (4) The new values go into `PINNED`, the run is green, and the evidence of the
task records the old values, the new values and the reason. If a tunable changed, the table of
`tests/data/test_movement_defaults.gd` and the `TD` entry of the tunable change in the same task.

**Re-pinning the run on a course** follows the same four steps with
`tools/dev/run_tests -- --filter=tests/movement/test_hazard_run`. The suite also requires that the run still
holds what it pins (minor hits, major hits and falls, a hit or fall of every hazard type, states inside each
recovery): a change after which one of them is missing needs another course or script, not only new values.
A change of a rule that leaves these pins as they are is no defect, but it shows that the pinned run does not
reach the rule: the rule then needs a test of its own (the safe placement after a head-on crash and after a
crash into a proxy beside the racer have theirs in `tests/movement/test_recovery.gd`).

**Re-pinning the race** follows the same four steps with
`tools/dev/run_tests -- --filter=tests/race/test_race_determinism` and
`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts`. A change of the course, of a tunable or
of a rule can also leave a recorded script unfit: its presses then come at the wrong places, the suite
reports hits, and no new pin repairs that. Such a script is recorded again with
`tools/dev/godot --headless -s res://tests/race/record_scripts.gd`. The tool writes the 14 files of
`resources/maps/greybox_scripts/` from its list of plans, plays each of them twice at both tick rates and
exits non-zero if a clean script is not clean or a recovery script does not finish. After it the pins of
both suites are taken anew, the ten-finish command of section 9.6 is run again, and the evidence of the task
records the old values, the new values and the reason. The pilot that presses the scripts
(`tests/race/recording_pilot.gd`) is a test tool: it knows every proxy of the course and reads the state of
its racer directly. It is not the AI of Phase 04 and is never part of a race that a player runs.

**The re-pin of task `02-flow-meter-boost`** (TD-047 item 4). The FLOW state of every racer became part of
`RacerState`, of its canonical bytes and of the state hash, and `SNAPSHOT_VERSION` went from 1 to 2. Every race
pin therefore changed, also where no FLOW value is ever set: the two values per rate of
`tests/race/test_race_determinism.gd`, the 28 finish hashes of `tests/race/test_recorded_scripts.gd`, and
`HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd` (the hash of `clean_01`). They were re-pinned by
the four steps above; the old and new values and the reason are in **FM** section 2.3. No movement rule,
tunable, course or script changed. The free-run and hazard-run pins of `MotionState` held unchanged
(`tests/movement` passed with them, **FM** section 2.2). The finish ticks and fractions of the 14 scripts stayed at
both rates (3794 at 60 ticks per second for the ten clean ones), because no script presses E or Shift.

**The re-pin of task `02-perfect-dodge-slide`** (TD-048). The skill attempts of every racer (`SkillState`)
became part of `RacerState`, of its canonical bytes and of the state hash, and `SNAPSHOT_VERSION` went from 2 to
3; the scripts may also earn FLOW on the skill opportunities of the greybox course by chance. Every race pin
changed: the two values per rate of `tests/race/test_race_determinism.gd`, the 28 finish hashes of
`tests/race/test_recorded_scripts.gd` and `HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd`.
The hashes of `clean_02` and `clean_03`, equal before, now differ, because their attempts differ. They were
re-pinned by the four steps above; the old and new values and the reason are in **PDS** sections 3.6 and 4.4. No
movement rule, tunable of `resources/movement`, shape, course row or script changed, and the free-run and
hazard-run pins of `MotionState` stay. The anchor of plan section 3 item 4 is now a pin of its own: `FINISHES`
of `tests/race/test_recorded_scripts.gd` holds the finish tick and fraction of each of the 14 scripts at both
rates, the values of the Phase 01 gate (3794 and 0.537312303970785 at 60 ticks per second for the ten clean
ones), and the tool `script_flow.gd` (section 9.7) shows that each script finishes with the same tick and
fraction with and without the opportunities. The scripts earn 0 FLOW: the pilot starts every lane change and
slide before the window, so every record of the validator is `outside_window` (**PDS** section 4.5). A
finish that moves is a finding, not a re-pin: no rule of this task may change where a racer without E and
Shift finishes.

**The re-pin of task `02-trick-landing`** (TD-050 item 7). The launch of every racer (`LaunchState`, 48 bytes)
became part of `RacerState`, of its canonical bytes and of the state hash, and `SNAPSHOT_VERSION` went from 4
(task `02-powerstep-chain`, TD-049 item 10) to 5; the greybox course gained its one marked launch (a ramp in lane
0 with its lip at 648 m in `resources/maps/greybox_opportunities.tres`, TD-050 item 5). Every race pin changed: the
two values per rate of `tests/race/test_race_determinism.gd`, the 28 finish hashes of
`tests/race/test_recorded_scripts.gd` and the two values of `HEADLESS_FINAL_HASH` of
`tests/app/test_scripted_race_runs.gd` (the hash of `clean_01` at 60 and at 120 ticks per second). They were
re-pinned by the four steps above (the second process of each suite: **TL** sections 5.3 and 6.2); the old and
new values and the reason are in **TL** section 6.3 and `repin_first_run.txt`, and in the comment beside each
pin. No racer volume of the 14 scripts reaches lane 0 from 613 m to 691 m at either rate (**TL** section 2.3), so
no script passes over the ramp and none was recorded again: `FINISHES` held unchanged, and so did the free-run
and hazard-run pins of `MotionState` (a route without ramps moves as before, to the bit).

**The fifteenth script of task `02-skill-gate-suites`** (plan section 4.3, G3). No pin changed. A new script,
`resources/maps/greybox_scripts/recovery_skill.tres` (seed 20261215, 12 m/s, slot 0), was recorded beside the 14
by `tests/flow/record_skill_recovery.gd` (section 9.7): perfect slides and dodges, one boost, and a fall with FLOW,
a combo and the boost running. Its pins are its own, in `tests/flow/test_recovery_with_flow.gd` (`PINNED` and
`FINISHES`: hash `277fac59d9caaccb`, tick 3932, fraction 0.537312303927584 at 60 ticks per second; hash
`663faa43474a5ca7`, tick 7864, fraction 0.06528869961810749 at 120), taken from the output of the recording tool
(**SG** section 14); they are re-pinned by the four steps above when the course, a tunable or a rule changes on
purpose, after the script is recorded again. The 14 scripts, their `FINISHES` and every race pin are unchanged.

**The sixteenth and seventeenth scripts of task `02-skilled-vs-safe`** (plan section 4.2, G2). No pin of another suite
changed. `skill_safe` and `skill_skilled` (seed 20261216, 12 m/s, slot 0) were recorded beside the others by
`tests/flow/record_skill_runs.gd` (section 9.9). `skill_skilled` is the first script that holds a bit: `RaceInputScript`
gained the hold lists `hold_from_seconds`, `hold_until_seconds` and `hold_bits` (the bits are down from the tick of
the start up to, not including, the tick of the end, and pressed in the first tick, as `RaceInputSampler` gives a key
that goes down), which every earlier script leaves empty; those 15 play to the bit as before (`FINISHES`, `PINNED`
and every race pin held; the bite run of the holds is in **SVS** section 8). The pins of the two scripts are their
own, in `PINS` of `tests/flow/test_skilled_vs_safe.gd` (per rate: finish tick, fraction, hash at the finish and the
digest of every hash sample), taken from `skill_comparison.jsonl` (**SVS** section 4): `skill_safe` 3794 +
0.537312303970785 at 60 ticks per second and 7589 + 0.0652886996249287 at 120, `skill_skilled` 3442 +
0.780780945548513 and 6885 + 0.8440775067232819. They are re-pinned by the four steps above when the course, a
tunable, a rule, the pilot or the byte layout changes on purpose, after the scripts are recorded again; the head of
the suite says how.

**The re-pin of task `03-route-graph`** (TD-057 item 11; 2026-12-30). `RacerState` gained `mapped_progress` (the
progress of the racer in metres of the main route, 8 bytes, written after `stage_progress`), part of its canonical
bytes and of the state hash, and `SNAPSHOT_VERSION` went from 5 to 6. Every race pin therefore changed, also on a
course of one route, where the new value is the position `s` itself: the two values per rate of
`tests/race/test_race_determinism.gd` (4), the 28 finish hashes of `tests/race/test_recorded_scripts.gd`, the two
values of `HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd` (the hashes of `clean_01`), the two hashes
of `recovery_skill` in `tests/flow/test_recovery_with_flow.gd` and the eight hashes of `PINS` in
`tests/flow/test_skilled_vs_safe.gd`: 44 values, each in the table below with its old and its new value.
`tests/flow/test_flow_state.gd` holds the new sizes (a racer without FLOW 387 to 395 bytes, a snapshot of one racer
448 to 456, of four racers 1,633 to 1,665) and refuses the versions 1 to 5. The pins were taken by the four steps
above: the first run printed the new values (`tools/dev/run_tests -- --filter=tests/race/` and
`-- --filter=tests/flow/`), and other processes gave the same ones (the comparison tool of section 9.9 for the
safe and the skilled script, and every default run of the later sessions). **RG** is
`development/autonomy/evidence/03-route-graph/COMMANDS.md` (sections 3 and 4.1); the list is also
`repin_first_run.txt` beside it, and the comment beside each pin names the reason.

**What did not change is the proof that the movement is the old one.** No movement rule, tunable, shape, course row
or script changed. `FINISHES` of the 14 scripts held at both rates (3794 and 0.537312303970785 at 60 ticks per
second for the ten clean ones); the safe and the skilled script still finish at ticks 3794 and 3442 at 60 ticks per
second and 7589 and 6885 at 120, with their fractions; `recovery_skill` still finishes at 3932 and 7864; and the
free-run and hazard-run pins of `MotionState` held, because `MotionState` has no new byte (the route of a racer was
in its bytes since Phase 01). A finish that moves on the greybox course is a finding, not a re-pin (plan section 3
item 4).

| Pin | 60 ticks per second: old, new | 120 ticks per second: old, new |
|---|---|---|
| `test_race_determinism.gd`, the last state | `2c53afe19aa7a652`, `53685d6595170aad` | `73c960e5bffd1a59`, `35b055abd49b656c` |
| `test_race_determinism.gd`, the samples | `313e816bb3c3b5db`, `4fde1421efb2f5a7` | `556adcd369a635bc`, `4f142ddc96082859` |
| `clean_01` (`test_recorded_scripts.gd`, and `HEADLESS_FINAL_HASH`) | `5bf99f830121033b`, `5c7db2970edf610a` | `5cfbcbd39b287b6d`, `7b22b01bfb47f886` |
| `clean_02` | `1d14a8b930b40b5e`, `4d3579c729f4946f` | `2b0a67e44afe24fb`, `68be0528332af4fa` |
| `clean_03` | `16afa0d14374fc52`, `57d4e81ee966fce9` | `35dcb9d5d67f7294`, `0a50fa78b781739d` |
| `clean_04` | `389a67b085e59260`, `6d9ec44b4bad8587` | `595a05b3ca9eb6be`, `29f629738aaea5fa` |
| `clean_05` | `6ff6a463f83d12d7`, `25d2627a834ab3e2` | `03456234d114ef9e`, `1e89f5dee50a68a7` |
| `clean_06` | `15c248c7cb67aeca`, `351cb3d22016b59d` | `0c64d85c8820f598`, `47d2c4c2f5dbaf40` |
| `clean_07` | `0c62edef116b2367`, `43b2573e4577ebab` | `60a2ee556d075399`, `6bef5f83fe593ebe` |
| `clean_08` | `72531e7715607686`, `397b147bca65defc` | `4f03067096ea586e`, `2e0feae56aac183a` |
| `clean_09` | `1dc35ee440c8a2f8`, `5af23d6ee1524f19` | `26ab967caf583f23`, `3fd4e90b97b41c60` |
| `clean_10` | `013ab044684fedc8`, `74bc7419ca637fde` | `419efc4e05b2c5b5`, `5c44fd8346a77c50` |
| `clean_18` | `4e71ac140a868027`, `281a51d9341346e3` | `611b06cbbfd28460`, `7e55ec068c1b5e8d` |
| `recovery_minor` | `23cedce4e5a354cc`, `1d5a885b80804448` | `7cb8402eeb6aaee6`, `6f2e815e1f088cae` |
| `recovery_major` | `5d371487ee8da694`, `2b085fef059d9c86` | `192dadedd34cc362`, `33b3b05faaea12f3` |
| `recovery_fall` | `1eec8dcfdae251ee`, `1f99b6f7d497c4b3` | `12d3cb77b2fed570`, `4b68647f96c12d2c` |
| `recovery_skill` (`test_recovery_with_flow.gd`) | `277fac59d9caaccb`, `61913ac744d19124` | `663faa43474a5ca7`, `6ff830e5f25e40e7` |
| `skill_safe`, the finish (`test_skilled_vs_safe.gd`) | `1eaa28e77639e601`, `66aa3c3adaa491a8` | `4d840a1989cc141a`, `6e0664c7d2033826` |
| `skill_safe`, the samples | `40c822af366732d6`, `1e85945448de2c3d` | `3cc8516ca671f0eb`, `36a2a1771af4700a` |
| `skill_skilled`, the finish | `066966f02f83f9b3`, `5f1e3e07ae79aec6` | `4e1006288edd1ca3`, `1cfb1a9f58b2c360` |
| `skill_skilled`, the samples | `79a1c8f4388fe996`, `43dcdfb631025b64` | `77cb7067bcdd0ca4`, `3a160353e577ca9f` |

The reason is the same for every row: the layout of snapshot version 6 with `mapped_progress` in `RacerState`. The
route suites of this task pin no hash (section 9.1).

**The re-pin of task `03-rail-grinding`** (TD-058 item 13; 2026-12-30). `RacerState` gained `grind` (the
`GrindState` of 01 "Implementation contracts": seven values of 8 bytes, 56 bytes, written after `launch`), part of
its canonical bytes and of the state hash, and `SNAPSHOT_VERSION` went from 6 to 7. Every race pin therefore changed,
also on the greybox course, which has no rail and where the 56 bytes of every racer are those of an idle grind: the
two values per rate of `tests/race/test_race_determinism.gd` (4), the 28 finish hashes of
`tests/race/test_recorded_scripts.gd`, the two values of `HEADLESS_FINAL_HASH` of
`tests/app/test_scripted_race_runs.gd` (the hashes of `clean_01`), the two hashes of `recovery_skill` in
`tests/flow/test_recovery_with_flow.gd` and the eight hashes of `PINS` in `tests/flow/test_skilled_vs_safe.gd`: 44
values, each in the table below with its old and its new value (the old value of a row is the new value of the same
row of the table above). Beside the hashes, these pinned facts of the layout, of the catalogue and of the data
changed:

| Pinned fact | Old | New | Where |
|---|---:|---:|---|
| Bytes of a racer without FLOW | 395 | 451 | `tests/flow/test_flow_state.gd` |
| Bytes of a snapshot of one racer (both rates) | 456 | 512 | `tests/flow/test_flow_state.gd` |
| Bytes of a snapshot of four racers (both rates) | 1,665 | 1,889 | `tests/flow/test_flow_state.gd` |
| `SNAPSHOT_VERSION`; the refused older layouts | 6; versions 1 to 5 | 7; versions 1 to 6 | `tests/flow/test_flow_state.gd` (`test_a_snapshot_of_version_7_round_trips_with_every_flow_field`, `test_snapshots_of_versions_1_to_6_are_refused`), `tests/race/test_route_snapshots.gd` (`..._has_version_7_...`, `test_restore_refuses_the_layouts_of_versions_5_and_6_and_an_unknown_route`) |
| Event types of `RaceEvents.ORDER` | 23 | 26 (`transfer_started`, `grind_ended`, `grind_started` appended) | `tests/race/test_race_events.gd` |
| `MotionState.Mode` values (`MODE_COUNT`) | 4 | 5 (`GRINDING` = 4 appended; the mode is one byte, the layout of `MotionState` is unchanged) | `tests/movement/test_motion_state_bytes.gd` |
| Fields of `StepReport` | | `rail_id`, `transfer_id`, `airborne` added to the list | `tests/movement/test_collision_proxy.gd` |
| Rows of the FLOW data table; pack values | 37; 30 | 39; 32 (`rail_grind_flow` 10, `route_transition_flow` 20) | `tests/data/test_flow_defaults.gd` |

The pins were taken by the four steps above: the first runs printed the new values (the full run, then
`tools/dev/run_tests -- --filter=tests/flow/`, `-- --filter=tests/race/` and the recorded scripts alone), and two
later full runs in another session, each its own process, gave the same ones. **RR** is
`development/autonomy/evidence/03-rail-grinding/repin_first_run.txt` (every line as printed, "expected old but got
new"); the comment beside each pin names the reason.

**What did not change is again the proof that the movement is the old one** (plan section 3 item 4, the regression
anchor). On a course without rails and technical connectors the integrator and the judge take the paths of TD-057 (a
null field and one flag). `FINISHES` of the 14 Phase 01 scripts held at both rates (3794 and 0.537312303970785 at 60
ticks per second for the ten clean ones); the two Phase 02 scripts, safe and skilled, still finish at ticks 3794 and
3442 at 60 ticks per second and 7589 and 6885 at 120, with their fractions; `recovery_skill` still finishes at 3932
and 7864; and the free-run and hazard-run pins of `MotionState` held, because `MotionState` has no new byte. None of
those assertions failed in the first runs (RR, its head).

| Pin | 60 ticks per second: old, new | 120 ticks per second: old, new |
|---|---|---|
| `test_race_determinism.gd`, the last state | `53685d6595170aad`, `25ea6927bd11a702` | `35b055abd49b656c`, `3134b5c6635a4a9e` |
| `test_race_determinism.gd`, the samples | `4fde1421efb2f5a7`, `1b5edbdaf01d9d5c` | `4f142ddc96082859`, `0ba689f426150d4c` |
| `clean_01` (`test_recorded_scripts.gd`, and `HEADLESS_FINAL_HASH`) | `5c7db2970edf610a`, `685b725b88fe0df4` | `7b22b01bfb47f886`, `13bd713002bfccac` |
| `clean_02` | `4d3579c729f4946f`, `227648e83b2501a1` | `68be0528332af4fa`, `519fc802de4923ab` |
| `clean_03` | `57d4e81ee966fce9`, `5b161d21d5c9a284` | `0a50fa78b781739d`, `4e615a14a3bfd085` |
| `clean_04` | `6d9ec44b4bad8587`, `102edbdc317e58aa` | `29f629738aaea5fa`, `6a79239fc8a6098b` |
| `clean_05` | `25d2627a834ab3e2`, `46a9259ef3be7632` | `1e89f5dee50a68a7`, `1ae5e0e009796173` |
| `clean_06` | `351cb3d22016b59d`, `22256d5bf93a9877` | `47d2c4c2f5dbaf40`, `2bebdb1f0946a2a2` |
| `clean_07` | `43b2573e4577ebab`, `4830efe1d86adde8` | `6bef5f83fe593ebe`, `32f0261deee593d7` |
| `clean_08` | `397b147bca65defc`, `6f7daae7d591afbd` | `2e0feae56aac183a`, `16e69425f4a4a09e` |
| `clean_09` | `5af23d6ee1524f19`, `70f92251777209ce` | `3fd4e90b97b41c60`, `1035ed4cd1b7a17b` |
| `clean_10` | `74bc7419ca637fde`, `46d201c3802864bb` | `5c44fd8346a77c50`, `2a918198063dabd9` |
| `clean_18` | `281a51d9341346e3`, `42e1db2f7d47ee66` | `7e55ec068c1b5e8d`, `0ab054046a045597` |
| `recovery_minor` | `1d5a885b80804448`, `6373f4b5f642832a` | `6f2e815e1f088cae`, `5555333a293a3c34` |
| `recovery_major` | `2b085fef059d9c86`, `5d7414194faff6d7` | `33b3b05faaea12f3`, `5c8f7fb5a1212087` |
| `recovery_fall` | `1f99b6f7d497c4b3`, `1d70ed2e73c75409` | `4b68647f96c12d2c`, `79e7f7117bdfbd2c` |
| `recovery_skill` (`test_recovery_with_flow.gd`) | `61913ac744d19124`, `014ad36894ff356d` | `6ff830e5f25e40e7`, `5bec4588e1eccb08` |
| `skill_safe`, the finish (`test_skilled_vs_safe.gd`) | `66aa3c3adaa491a8`, `6ec493c77a7cf664` | `6e0664c7d2033826`, `2ad91571d1e74b22` |
| `skill_safe`, the samples | `1e85945448de2c3d`, `6504e52839fa2b9e` | `36a2a1771af4700a`, `752da5ac39b60a4c` |
| `skill_skilled`, the finish | `5f1e3e07ae79aec6`, `69b15ee88dbce46f` | `1cfb1a9f58b2c360`, `7286383cc3d0f6aa` |
| `skill_skilled`, the samples | `43dcdfb631025b64`, `16f251742cd2cff1` | `3a160353e577ca9f`, `4942f8f65a2cdaf4` |

The reason is the same for every row: the layout of snapshot version 7 with the `GrindState` in `RacerState`. The
rail suites of this task pin no hash (section 9.1). The value of `HEADLESS_FINAL_HASH` at 120 ticks per second is
not a line of RR (the suite stopped at its first failing check, the value at 60); it is the hash of `clean_01` at
that rate, as before.

**The re-pin of task `03-slipstream`** (TD-059 items 7 and 9; 2026-12-31). The bytes of a race with more than one
racer now end with the slipstream of each racer (`DraftState`, 41 bytes, after the ranking), and their version,
`RaceSimulation.SNAPSHOT_VERSION`, went from 7 to 8. **A race of one racer did not change**: it has no rival, writes
no slipstream and keeps version 7 (`SOLO_SNAPSHOT_VERSION`), so its bytes and its hashes are the ones that they
were. Only the pins of races with rivals therefore changed, each for that one reason (the version and the 41 bytes
per racer; the hash also covers every draft point that a racer of such a race earns):

| Pin | Old | New |
|---|---|---|
| `tests/race/test_race_determinism.gd`, the four-racer race, `PINNED[60]["final"]` | `25ea6927bd11a702` | `1f58328b814cf10e` |
| The same race, `PINNED[60]["samples"]` | `1b5edbdaf01d9d5c` | `3a55d4f8ad2af7e4` |
| The same race, `PINNED[120]["final"]` | `3134b5c6635a4a9e` | `6671992cda86baf3` |
| The same race, `PINNED[120]["samples"]` | `0ba689f426150d4c` | `0571c7e7857367d2` |
| `tests/flow/test_flow_state.gd`, bytes of a snapshot of four racers (both rates) | 1,889 | 2,053 |
| `tests/flow/test_flow_state.gd`, the version of its race of two racers (`test_a_snapshot_of_version_8_round_trips_with_every_flow_field`, renamed from `..._version_7_...`) | 7 | 8 |
| `tests/race/test_route_snapshots.gd`, the version of its races of four racers and the layout that its refusal tests write | 7 | 8 |
| `tests/race/test_race_events.gd`, event types of `RaceEvents.ORDER` | 26 | 28 (`draft_started`, `draft_ended` appended) |
| `tests/data/test_flow_defaults.gd`, rows of the FLOW data table; pack values | 39; 32 | 47; 39 (the seven pack values of the slipstream and `draft_level_tolerance_m`) |

The pins were taken by the four steps above. The first run on the new code printed each new value as "expected old
but got new" (**SL** section 2 keeps every line), the filtered runs of a later session, each its own process, gave
the same ones (**SL** section 5), and so did the default runs at the end of the task (**SL** sections 7 and 9). The end
ticks of the four-racer race (`END_TICKS`, 3794 and 7589) did not fail in the first run: a draft changes no speed.
Whether a racer of that race earns a draft point was not counted separately.

Two suites were adapted and not re-pinned. `tests/race/test_rail_snapshots.gd` runs a race of one racer: it now names
`SOLO_SNAPSHOT_VERSION`, still 7, and the label that it expects refused is 6. The two-racer test of
`tests/race/test_route_connectors.gd` (`test_a_minor_hit_a_major_hit_and_a_fall_on_a_branch_recover_on_that_branch`)
lists the events of each slot and found `draft_started` and `draft_ended` among them (a racer that waits in a
recovery 2 to 8 m behind its rival drafts by the rule as written, TD-059 item 2); the test judges hits and
recoveries, so its event loop leaves the two draft types out, and every check of the hits and the recoveries is
unchanged.

**What did not change** (plan section 3 item 4, the regression anchor; guard D6 "a solo race is unchanged"): no pin
of a race of one racer was edited, and each passes as it was. In the first filtered runs on the new code (**SL**
section 2): the 28 finish hashes and `FINISHES` of the 14 Phase 01 scripts (`tests/race/test_recorded_scripts.gd`),
the eight hashes of `PINS` and the finishes of the safe and the skilled script
(`tests/flow/test_skilled_vs_safe.gd`), and the two hashes of `recovery_skill`
(`tests/flow/test_recovery_with_flow.gd`). In the default runs at the end of the task (**SL** sections 7 and 9), with them:
`HEADLESS_FINAL_HASH` of `tests/app/test_scripted_race_runs.gd`, the sizes 451 and 512 of
`tests/flow/test_flow_state.gd`, and the free-run and hazard-run pins of `MotionState`. The suites of
`tests/benchmark` and `tests/capture` passed in the first filtered runs without an edit (**SL** section 2).

### 9.4 The data suites

`tests/data/test_movement_defaults.gd` and `tests/data/test_simulation_defaults.gd` each hold one table. A row
has the keys `property`, `value`, `file`, `clause`, `fragment` and `group`. The suite fails if the script default
or the value in the `.tres` file differs from `value` in type or value, if an exported property has no row, if
the data file does not write a value explicitly, if a property stands in another export group than its row
says, or if `fragment` does not stand word for word in `file` (runs of white space count as one space). A
citation can therefore not go stale unnoticed: a pack value cites the design pack, a plan value cites its `TD`
entry. To add a tunable: add the export, the line in the data file, the row, and the cited text in the same
task.

`tests/data/test_obstacle_data.gd` does the same for the five shapes of `resources/obstacles/`: each file
loads, has no problem, and has the id, the tags, the box and the schedule of its row in the tables of TD-031,
which the suite builds as text and looks for in `docs/TECHNICAL_PLAN.md`. It also checks each shape against
the tunables of the movement: a jump clears the low barricade, a slide passes under the overhead sign and a
standing racer does not, nothing but a lane change avoids the full blocker, and a jump at the base speed
crosses the gap. A change of a shape therefore changes its row of TD-031 in the same task, and the pins of
the run on a course (section 9.3).

`tests/data/test_course_data.gd` holds the table of the greybox course `resources/maps/greybox_course.tres`.
The lanes and the hard limit of the race time cite the design pack (`lane_width_m` 2.2 m against 01, five
lanes against MASTER, 110 s against 04); the id, the lengths, the gates, the start lanes and the countdown are
plan values and cite their row in the table of TD-033. The rows of hazards and the anchors are lists without
a row of their own: the suite writes them out as two lines (the number of rows and of proxies of each kind;
the positions and the lane of the anchors) and looks for both in TD-033. A change of the course therefore
changes TD-033 in the same task, and with it the pins of the race and, if a hazard moves, the recorded
scripts (section 9.3). The structure of the course and the safe option at every hazard are not checked here
but in `tests/race/test_race_course.gd` and `tests/race/test_course_safe_options.gd`.

`tests/data/test_rail_defaults.gd` (task `03-rail-grinding`) holds the table of the plan values of the rails: the
six of `GrindRail` (`entry_s_tolerance_m` 2.0, `entry_lateral_tolerance_m` 0.55, `entry_height_tolerance_m` 0.3,
`min_entry_speed_mps` 9.0, `speed_cap_mps` 18.0, `required_clearance_m` 1.8), `RailTransfer.window_seconds` 0.3,
`RouteConnector.transition_window_seconds` 0.3 and the constant `RaceCourse.RAIL_CLEARANCE_M` 1.0. 01 gives no
number for any of them, so each row cites its row of the table of TD-058 item 12 in `docs/TECHNICAL_PLAN.md`, word
for word. The suite checks that each script default (also of a rail made by `GrindRail.create`) is the cited value,
that every export of the group "Plan values (TD-058), not pack values" of the three classes has a row and no other
export stands in that group, and that each value is what its reason says of the loaded movement data and of
`FlowConfig`: the lateral tolerance a quarter of the lane width, the clearance the standing height, the cap the speed
cap, the entry speed three quarters of the base speed, both windows the trick window of 01, and the take-off ticks
of a rail entry at least that window. Its last test runs a race with the plan values and reads that the judge pays
the pack values 10 and 20, which are rows of `tests/data/test_flow_defaults.gd` (`rail_grind_flow`,
`route_transition_flow`, cited from 01 "Perfect actions"). A change of a plan value therefore changes its row of
TD-058 in the same task.

### 9.5 The architecture suite

- **Layer table.** `LAYERS` in `tests/architecture/test_layer_rules.gd` gives every folder under `scripts/` its
  layer. It must equal the table of `docs/ARCHITECTURE.md` section 1.2 and the folder lists of its section 2.1,
  and every folder that exists under `scripts/` must be in it. A new folder needs all three entries in one task.
- **What the scans find** is listed in `docs/ARCHITECTURE.md` section 3.3 and decided in TD-030. The engine
  classes that simulation code may name are the allow-list `SIMULATION_ENGINE_CLASSES` in
  `tests/architecture/architecture_scan.gd`; a task that needs another one adds it there and records the reason
  in section 3.3 of the architecture.
- **R9, R10 and the scene change** (added by task `01-playable-race-loop`; TD-036). A script of a simulation,
  networking or presentation folder fails if it names a `class_name` of a tools folder or holds a path into
  one (`res://scripts/<tools folder>`, `res://scenes/<tools folder>`, `res://tests`, `uid://`). The one
  exception is the list `R9_ALLOWED_PATHS` of `test_layer_rules.gd`: the path of the debug module in
  `scripts/app/game_manager.gd`. **No script outside `scripts/debug` and no suite under `tests/` may name a
  class of `scripts/debug`**; a suite of the debug module therefore reaches it through `call` and
  `has_method`, as `tests/debug/test_collision_display.gd` does (section 10.4). The suite also fails if
  `project.godot` declares an autoload and if a script under `scripts/` uses a function whose name starts
  with `change_scene_to_`. A task that adds a tools folder, or a second path into one, changes the tables of
  `test_layer_rules.gd` and section 3.3 of the architecture in the same task.
- **R6 for the racer visuals** (added by task `01-placeholder-racer-rig`; TD-039 item 4). The fields of the
  simulation state are read from the top-level `var` lines of the scripts in `STATE_SCRIPTS` of
  `test_layer_rules.gd` (`MotionState`, `RacerState`, `RaceState`). A script of a folder in `R6_FOLDERS`
  (`racers`, and since task `02-flow-audio-cues` `audio`, whose fixture is
  `fixtures/r6_state_writes/scripts/audio/plays_cues.gd`) fails if it assigns to a member of such a name after a dot (also with an index
  behind it: `state.racers[0] = racer`), or calls a method that writes a state (`copy_from`, `read_from`,
  `reset_to_lane`, `set`, `set_indexed`, `set_deferred`); a write without a dot is one to the script's own
  member and is not found. The function is `state_write_findings` of `architecture_scan.gd`, and its fixture is
  `fixtures/r6_state_writes`. The scan reads text: a state handed to another object that writes it is left
  to the review of the diff (`docs/ARCHITECTURE.md` section 3.3). A folder joins `R6_FOLDERS` only if no
  script of it writes a field of the same name on purpose (`scripts/app` fills in `RaceSetup.match_id`).
- **`scripts/flow` and R12** (added by task `02-flow-meter-boost`; TD-044 item 1). `scripts/flow` is a folder of
  layer S, so the scans of R1, R2 and R5 cover it like the other simulation folders, and its nine scripts are
  in `KNOWN_SIMULATION_SCRIPTS` of `test_layer_rules.gd`. R12 orders the simulation folders as
  `SIMULATION_ORDER` (`core`, `movement`, `flow`, `race`). A script of one of them fails if it names a class
  declared in a later folder of that order, or holds a path under one. So `flow` may name `core` and
  `movement`, and `race` may name all three. The function is the R12 scan of `architecture_scan.gd`. Its
  fixture `fixtures/flow_layer` proves R1, R2 (`Node`, `Time`, `randi`) and R12 in the flow folder, R12 in
  `core` and `movement`, and that a networking script may name the flow layer (R5).
- **Fixtures.** Each check is tried on a small tree, `tests/architecture/fixtures/<case>/scripts/<folder>/`,
  and `test_architecture_scan.gd` lists the expected findings with file and line. One `.gdignore` file in
  `fixtures/` keeps the engine and the hygiene suite away from them: a fixture is read as text and never
  compiled, so it may hold what no script of the project may. A new check gets a fixture that it must find and
  stays silent on the tree `clean`.
- **Interfaces.** `test_interface_document.gd` compares each `gdscript` block of `docs/ARCHITECTURE.md`
  section 4 whose class exists with the script of that class: every declaration of the block must be in the
  script, and every public declaration of the script and its constructor must be in the block, as the same
  text (line breaks inside a declaration and comments are not compared). A task that adds a public function
  to such a class copies its signature into the block. A task that implements a class that section 4 only
  proposes replaces the block, marks it "Implemented by task ..." and adds the class to `IMPLEMENTED` in the
  suite.

### 9.6 The race tools

Three scripts in `tests/race` are tools, not suites: each `extends SceneTree`, is started with
`tools/dev/godot --headless -s <script>`, and is not part of the default run. The hygiene suite loads them
like every script, so a tool that no longer compiles fails the default run; what a tool does is shown only
by running it. Their outputs of 2026-12-24 are in RS sections 5.2 to 5.5. A fourth, the probe of the set-up
cost, was added by task `02-skill-gate-suites` (fourth row; its output is in **SG** section 10). A fifth, the
progress report of a course with branches, was added by task `03-route-graph` (last row; its output of 2026-12-30
is `development/autonomy/evidence/03-route-graph/progress_continuity.txt`).

| Tool | Command | Result |
|---|---|---|
| The ten clean finishes, the headless half of gate criterion G1 (`docs/plans/PHASE_01.md` sections 4.1 and 4.4) | `tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/finish_runs.jsonl`; optional `--rate=<ticks per second>` (default: the rate of `resources/movement/simulation_config.tres`) and `--speed=<m/s>` (runs the scripts at another base speed than the recorded one, which shows the answer to races that are not clean) | The ten clean scripts one after another in one process, each race twice. One `FINISH_RUN <json>` line per race, also written to the file, then `FINISH_RUNS_SUMMARY races=10 clean=<n> not_clean=<n> ...`. **Exit code 0 only if all ten are clean**, 1 if one is not, 2 for wrong arguments or a file that cannot be written. `--out` is required, because every task that runs the tool keeps its own log |
| Step and replay cost | `tools/dev/godot --headless -s res://tests/race/step_cost.gd -- --out=<file>`; optional `--runs=<n>` (default 5) | `STEP_COST` lines (microseconds per `RaceSimulation.step`, median of the runs, for one racer, four scripted racers and four racers without input at 60 and at 120 ticks per second), `REPLAY_COST` lines (a `restore` and a `restore` with a replay of `max_replay_ticks` ticks, over about 200 snapshots of a race) and how a race of four without input ends. Exit code 1 if a replay ends in another hash than the first run, 2 for wrong arguments. **The numbers are headless editor-binary numbers, not frame times**: nothing is drawn and no frame is made, and they are never compared with a frame budget |
| Recording the input scripts | `tools/dev/godot --headless -s res://tests/race/record_scripts.gd` | Rewrites the 14 files of `resources/maps/greybox_scripts/` (section 9.3, "Re-pinning the race"). Run it only when the course, a tunable or a rule changes on purpose |
| The set-up cost of a race of the kits (task `02-skill-gate-suites`) | `tools/dev/godot --headless -s res://tests/race/setup_cost_probe.gd` (no arguments) | `SETUP_COST rate=<n> make_setup=<us> problems=<us> hazard_field=<us> make_race=<us> usec_each` per rate (the parts of a set-up on the greybox course through `tests/race/race_kit.gd`, 20 each), `PART <loader> usec_each=<us>` for each loader of the kit, `PART_HELD` for the same while the probe holds the three data files, and `HELD make_setup_and_race`. Always exit code 0; it judges nothing. Headless editor-binary numbers, not frame times. It showed that a `load` of a data file that nothing holds parses it again (about 2.7 ms per set-up), which is why `race_kit.gd`, `flow_kit.gd` and `movement_fixture.gd` keep one master copy of each data file and hand out copies of it (**SG** section 10) |
| The progress report of a course with branches, rows C1, C2, C4, C5 and C7 of `docs/plans/PHASE_03.md` section 4.2 (task `03-route-graph`) | `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/progress_continuity.txt`; no other argument | On the fixture course of `tests/race/route_kit.gd`, judged by the tables of that kit and by `tests/race/route_tour.gd` (section 9.1), never by `RouteGraph`: one `ROUTE_PROGRESS_ROUTE` line per route (the mapped progress sampled every 0.25 m: how many samples do not rise, how many are off the tables, the least and the largest progress per metre, the progress anchors), one `ROUTE_PROGRESS_CONNECTOR` line per connector (the progress and the stage on both of its sides), then for each tick rate and speed (60 and 120 ticks per second, 12 and 18 m/s) a race of four racers over every route with one `ROUTE_PROGRESS_CHANGE` line per route change (where the racer was and is, the progress it gained in that tick against the progress of the tick's movement and against one step), one `ROUTE_PROGRESS_FALL` line per fall, one `ROUTE_PROGRESS_RUN` line (ticks, route changes, falls, the counts of the five kinds of violation, the number of different rankings, the route on which each racer finished) and six `ROUTE_PROGRESS_MERGE` lines (two racers that reach the merge of route 1 in one tick from two routes, three cases, each with either slot on the branch: the ranking before and after against the order of TD-005 by the tables), and `ROUTE_PROGRESS_SUMMARY routes=<n> connectors=<n> runs=<n> changes=<n> falls=<n> merges=<n> failed=<n> verdict=<pass or fail>`. A line that does not hold is repeated behind `ROUTE_PROGRESS_FAIL`; `ROUTE_PROGRESS_FINDING` and `ROUTE_PROGRESS_COURSE_PROBLEM` name a finding of the judge and a problem of the course. Every line is also written to the file (91 lines on 2026-12-30). **Exit code 0 only if every line holds**, 1 if one does not, 2 for wrong arguments or a file that cannot be written (`ROUTE_PROGRESS_ERROR`). `--out` is required. Run it again when a rule of the routes, the tracker or the fixture course changes |

A log line of the ten-finish command holds `script`, `course`, `seed`, `tick_rate`, `base_speed_mps`,
`start_tick`, `finish_tick`, `finish_fraction`, `race_seconds`, `checkpoints`, `hits`, `falls`, `recoveries`,
`stalled_ticks`, `overlap_ticks`, `engine_errors`, `hash_samples`, `final_hash`, `samples_hash`,
`hashes_equal`, `problems` and `clean`. The verdict is the one of `CleanFinishChecker` (`scripts/race`),
the class that the later tasks of Phase 01 are to reuse for the rendered race; a line is clean only if
`problems` is empty. `finish_tick` counts from tick 0, the first tick of the countdown (TD-033).

**The time of the default run.** The race suites take about 22 of its 48 seconds, most of it in the races
over the whole course: `test_recorded_scripts.gd` runs each of the ten clean scripts twice at both rates,
`test_race_determinism.gd` a race of four twice at both rates, and `test_course_safe_options.gd` about 420
short runs. The split between the suites was not measured. If a later task needs the time, save it here
first, in this order, and keep what each test proves: (1) the second run of a clean script needs its state
hashes only, not a second checker; (2) `SHARED_SECONDS` of `test_race_simulation.gd`, the length of the race
of four that is compared with four solo runs; (3) the test
`test_slow_racers_without_input_meet_the_limit_of_the_data_file`, which steps 110 s of race time and costs
about 1.5 s (RS section 5.6), can move behind an argument once the limit is shown elsewhere. Never shorten a
run by pinning fewer rates: both rates stay until the tick rate is decided (TD-002).

**The three savings are made** (task `02-test-time-budget`, 2026-12-25; TT `SUITE_TIMES.md` section 3 has
each test with what it proves, where the proof lives and its old and new time). (1) The default run plays
each clean script and the script at 18 m/s once per rate and checks that run against everything of the
definition of a clean finish but its second run, and against its pinned hash at the finish, whose bytes
hold the finish tick and the fraction; the second run, compared by its state hashes alone
(`repeat_hashes`, no second checker), is the long test
`test_a_second_run_of_each_clean_script_gives_the_same_hashes` (`tools/dev/run_tests -- --long`), and
`test_race_determinism.gd` still runs its race of four twice per rate in the default run. (2)
`SHARED_SECONDS` is 6.0 instead of 9.0: the six seconds still hold the first hit of all four racers at 3.53
s, their recovery and the end of their protection, which the test now also checks (TT section 4.2 holds
the probe of the race); the nine seconds with the second hit of all four at 8.65 s are the long test
`test_four_racers_in_one_place_run_as_they_do_alone_through_two_hits`. (3) The 110 s test is a long test;
the default run shows the limit by `test_a_race_without_input_ends_at_the_hard_limit_ranked_and_not_finished`
(the same end at a short limit) and `test_the_countdown_and_the_limit_follow_the_data_of_the_course` (the
ticks of the limit of the data file), and `tests/data/test_course_data.gd` holds its 110 s. The default run
still checks the finish of each of the 14 recorded scripts at both rates. The suites of `tests/race` with
`tools/dev/run_tests -- --filter=tests/race` took about 19 seconds on the final tree (92 tests with the four
suites of `tests/racers`, which the text also selects; TT section 4.4).

**The rail windows tool** (task `03-rail-grinding`; `tests/race/rail_windows_tool.gd`, a tool and no suite: the
runner does not pick it up). It measures, on the fixture course of `rail_kit.gd` at 60 and 120 ticks per second
and at 12 and 18 m/s, the three windows of the rails in ticks, each number from a race and each bound tried 1e-9 m
to each side: the take-offs of a jump that snaps on to rail 701 (the stretch of take-off positions, the take-off
ticks of a sweep one tick of travel apart, the tick before and after), the press ticks that start the transfer 711
(each completed and paid, the tick before and after `outside_window`), and the take-off ticks before the crossing
of the technical connector 721 that are paid (the ticks before the window `outside_window`, the tick after the
crossing `not_airborne`). A row holds if its bounds and its sweep are as said and the window is at least the 0.30 s
of 01 in ticks. Run:

```
tools/dev/godot --headless -s res://tests/race/rail_windows_tool.gd -- --out=<file.md>
```

It writes the report as Markdown, prints `RAIL_WINDOWS_SUMMARY rows=12 holds=12` and exits 0 if every row holds, 1
if one does not, 2 for a bad argument. Its report on the final tree of the task is
`development/autonomy/evidence/03-rail-grinding/RAIL_WINDOWS.md`.

### 9.7 The FLOW tools (from task `02-perfect-dodge-slide`)

Three scripts in `tests/flow` are tools, not suites, like those of section 9.6: each `extends SceneTree`, is
started with `tools/dev/godot --headless -s <script>`, is not part of the default run, and is loaded by the
hygiene suite. Their outputs of 2026-12-25 are in **PDS** sections 3.4, 4.5 and 5.8. Task `02-skill-gate-suites`
added two more, the guard tool of gate criterion G1 and the recording tool of the recovery script with skill
actions (the last two rows; outputs in **SG** sections 14, 16 and 17).

| Tool | Command | Result |
|---|---|---|
| Writing the skill opportunities of the greybox course | `tools/dev/godot --headless -s res://tests/flow/write_opportunities.gd` | Rewrites `resources/maps/greybox_opportunities.tres` from the authoring rules of `tests/flow/opportunity_author.gd` (`docs/FLOW_SYSTEM.md` section 14.2): one `OPPORTUNITY` or `NOT_AN_OPPORTUNITY` line per proxy, then `OPPORTUNITIES_SUMMARY`. Exit code non-zero if the file cannot be written or does not load back equal to the rules. Run it only when the course or the rules change on purpose; `tests/flow/test_skill_opportunities.gd` compares the file with the rules on every run, and its pinned ids change with it |
| The regression anchor of the 14 scripts (plan section 3 item 4) | `tools/dev/godot --headless -s res://tests/flow/script_flow.gd -- --out=<file>` | Plays each recorded script at 60 and at 120 ticks per second on the greybox course with its opportunities and on a copy without them. One `SCRIPT_FLOW` line per script and rate (both finishes, `same`, the FLOW earned, the records of the validator by reason), then `SCRIPT_FLOW_SUMMARY runs=28 same_finish=<n> flow_earned_total=<n>`; the file also holds one `SCRIPT_FLOW_RECORD` line per record. Exit code 0 only if every finish is the same in both runs, 1 if not, 2 for wrong arguments or a file that cannot be written |
| The perfect windows of the greybox course (01 "Acceptance tests" bullet 1) | `tools/dev/godot --headless -s res://tests/flow/windows_tool.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/WINDOWS.md` | Writes a Markdown table per rate with one row per opportunity, direction of a dodge (`PerfectKit.lane_pairs`) and speed of 12, 15 and 18 m/s: the last safe initiation of `SkillActionValidator.last_safe_offset` and of the formula of `tests/flow/perfect_kit.gd`, the window in racing ticks and in race time, and the outcome of the action run by the movement integrator one tick before the window, on every tick of it and one tick after it. Prints `WINDOWS_RATE` per rate, `WINDOWS_FAIL` per row that does not hold and `WINDOWS_SUMMARY rows=<n> holds=<n>`. Exit code 0 only if every row holds, 1 if not, 2 for wrong arguments or a file that cannot be written |
| The skill guards, gate criterion G1 (`docs/plans/PHASE_02.md` sections 4.1 and 7; `docs/FLOW_SYSTEM.md` section 17) | `tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/skill_guards.jsonl`; optional `--inject=paid_weave` (the only value) | Runs every scenario of E1 to E5 with the kits of section 9.8, on the open fixture course and on the greybox course, at 12 and at 18 m/s, at 60 and at 120 ticks per second, longer and with more seeds than the default run (seed 20261226; the suites use 20261225): E1 the empty weave with and without E for 10 s; E2 each of JUMP, JUMP_CONTEXT, SLIDE, BOOST and E in every tick and at seeded intervals for 10 s, and four patterns of jump spam across the marked launch; E3 the repeat after each recovery kind and the replay after a restore; E4 2,000 random sequences of 5 s on clear track per tick rate (one aggregated line per course, rate and speed, 500 sequences each, with the first and the last seed and `seed_step`, the sums of the runs and up to 10 failing runs in `failures`) and 96 random runs over the whole of both courses (6 per course, rate, speed and cashout variant, from the start until the finish or 90 s), each with its `bound` (40 for every distinct reward group whose approach trigger or ramp start it reached, plus 60 for every dodge opportunity reached under `FLOW_ONLY`); E5 the six pairs of `guard_boost_kit.gd` for 5 s; and, for G3, the four recovery scripts twice per rate. One JSON line per scenario run (keys sorted): `scenario`, `course`, `rate`, `speed`, `seeds`, `flow_granted`, `combo`, `charge`, `grants`, `bound`, `verdict` and the facts of the run (`meter`, `chain`, `ledger`, `attempts`, `perfect`, `qualified`, `combo_steps`, `lane_changes`, `presses`, `harms`, `placements`, `tricks`, `landings`, `records` and the kept records of the skill log by `outcome/reason` in `reasons`, and `facts` per scenario); a G3 line holds the finish, the harm with the racer before and after it, `hashes_equal` and `problems`. Then one summary line `{"summary":"skill_guards","lines","passed","failed","by_scenario","e4_clear_sequences_per_rate","e4_course_runs","inject","seed","msec","verdict"}`, also printed as `SKILL_GUARDS_SUMMARY <json>`; each failing line is printed as `SKILL_GUARDS_FAIL <json>`. **Exit code 0 only if every line passes**, 1 if one fails, 2 for wrong arguments (no `--out`, an unknown argument or another `--inject` value; `SKILL_GUARDS_ERROR <problem>; usage: ...`) or a file that cannot be written. `--inject=paid_weave` adds the line `e1_weave_paid_injected`: the E1 weave on the open fixture course at 60 ticks per second and 12 m/s with a grant of 15 FLOW submitted through `RaceSimulation.submit_skill_event` in its middle tick, as a source that paid an empty weave would; that line fails and the tool exits 1 (the proof that the tool can fail). About 90 s on the reference PC; on 2026-12-25 304 lines, all passed (**SG** section 16) |
| Recording the recovery script with skill actions (plan section 4.3) | `tools/dev/godot --headless -s res://tests/flow/record_skill_recovery.gd` (no arguments) | Records `resources/maps/greybox_scripts/recovery_skill.tres` with the skill pilot `tests/flow/skill_pilot.gd` at 120 ticks per second (seed 20261215, 12 m/s, slot 0; the plan of `tests/flow/guard_recovery_kit.gd`: perfect slides and dodges on 42, 82, 103 and 123, BOOST once, the fall into the gap 142 with FLOW, a combo and the boost running, the respawn at 290 m and a perfect slide under 172), then plays the file twice at each rate of the suites. Prints `SKILL_PILOT press_ticks=[...]`, `RECORDED recovery_skill entries=<n> saved=<error> problems=[...]`, one `SKILL_SCRIPT <json>` line per rate (finish, hash, the harm with what the crash took, the perfect actions paid, `problems`) and `SKILL_SCRIPT_SUMMARY rates=2 failed=<n>`. Exit code 0 only if the file was saved and both rates give a validated finish with equal hashes, 1 if not. Run it only when the course, a tunable or a rule changes on purpose: the pins of the script are in `tests/flow/test_recovery_with_flow.gd` (section 9.3) |

### 9.8 The skill guard suites, E1 to E5 and G3 (from task `02-skill-gate-suites`)

Gate criteria G1 and G3 of Phase 02 (`docs/plans/PHASE_02.md` sections 4.1, 4.3 and 7). The definitions are the
plan's and a builder may not change them; `docs/FLOW_SYSTEM.md` section 17 states each guard as built and where it
is proven. The suites of the default run and the guard tool of section 9.7 share their runs through kits, so both
apply the same definition to the same kind of run: the default run holds a short or small seeded sample (seed
20261225), the tool the full set (seed 20261226), whose log `skill_guards.jsonl` is the evidence of G1 (**SG**
section 16). Every suite runs at 60 and at 120 ticks per second and, where the definition names them, on the open
fixture course and on the clear stretches of the greybox course at 12 and at 18 m/s.

| Suite (default-run tests) | Guard | What the default run holds | The tool |
|---|---|---|---|
| `test_skill_guard_weave.gd` (3) | E1 | `test_the_clear_track_of_both_courses_has_no_reachable_opportunity` (the clear stretches against every proxy, approach trigger and ramp of the data); `test_an_empty_weave_without_e_gives_no_flow_combo_charge_or_grant` and `..._with_e_held_...`: 10 s of the weave of `Guard.weave_press` (rounds of eight back-to-back changes over every pair of neighbouring lanes from the middle lane, every second round with the queued shift), at least three lane changes per round | `e1_weave`, `e1_weave_e_held` (10 s) |
| `test_skill_guard_spam.gd` (2) | E2 | Each of JUMP, JUMP_CONTEXT, SLIDE, BOOST and E in every tick and at seeded intervals for 2 s (`SPAM_SECONDS`), FLOW 0 and the record of every press (none for a jump or a slide, `refused/not_enough_flow` per BOOST, `powerstep_cashout/empty_chain` per release of E); the four patterns of jump spam across the marked launch: at most one trick and one landing, JUMP never pays, JUMP_CONTEXT from the take-off pays both once | `e2_<action>_every_tick`, `e2_<action>_seeded` (10 s), `e2_launch_<pattern>` |
| `test_skill_guard_repeat.gd` (1) | E3 | Per course, rate and speed: each source paid once (perfect dodge with its Powerstep, perfect slide, trick and perfect landing), each first pass restored to its start, after its press and after its grant and replayed (equal bytes of the state in every tick, so equal hashes; one payment), then a minor hit, a major hit and a fall and the same presses again: `duplicate` for every outcome, no grant | `e3_replay_after_restore`, `e3_repeat_after_recovery` |
| `test_skill_guard_fuzz.gd` (2) | E4 | 4 random sequences of 5 s on clear track per rate; 4 random runs of 10 s over the hazards per rate under both cashout variants, each at or below its bound and with a bound above 0 | `e4_clear_random` (2,000 per rate), `e4_course_random`, `e4_course_random_flow_only` (whole course) |
| `test_skill_guard_boost.gd` (1) | E5 | The six pairs of `guard_boost_kit.gd` (BOOST at 0 and at 39 FLOW, an empty chain plain and after an empty weave with E held, a second cashout in the mini-turbo and in the lockout, and in the lockout of `FLOW_ONLY`) for 1 s each: equal speed in every tick with the control run, no change of the meter, no boost or cashout, every refusal with its reason | `e5_*` (5 s each) |
| `test_recovery_with_flow.gd` (3; 1 more behind `--long`) | G3 | A minor hit, a major hit and a fall with 81 FLOW, a combo of 4, a chain of two and a boost with a mini-turbo or an Overdrive: the events of the tick in catalogue order, 41 lost and 40 kept, combo 0, boost or Overdrive ended with its cooldown, chain, charge and mini-turbo gone, one crash record, protection until the end of the recovery with no second hit or deduction; a fall after a paid launch respawns before the ramp with every checkpoint, the launch again pays nothing and the racer finishes; `recovery_skill` reaches a validated finish at its pinned hash, tick and fraction. Long: the second run of each of the four recovery scripts gives the same hashes | `g3_recovery_script` (four scripts, twice per rate) |

Helpers in `tests/flow` (not suites): `guard_kit.gd` (the courses, the placed races made once per course, rate and
speed and put back by a restore, the clear stretches, the inputs of E1 and E2, the runs on clear track and across
the launch, the counts of the FLOW events of every tick, the verdicts `judge_zero` and `judge_launch`, the injected
grant of the tool), `guard_boost_kit.gd` (E5 pairs), `guard_repeat_kit.gd` (E3), `guard_fuzz_kit.gd` (E4, the bound
of the opportunities reached), `guard_recovery_kit.gd` (G3: plan, facts and the definition of a validated recovery
finish), `skill_pilot.gd` (the pilot of the recovery script with skill actions) and `fixtures/guard_course.gd` (the
open fixture course: 300 m of open track, then a blocker, a sign and the scheduled blocker with their
opportunities, a marked launch and a gap whose anchor lies before the ramp). The Phase 01 recovery suites
(`tests/movement/test_recovery.gd`, the recovery tests of `tests/race/test_recorded_scripts.gd`) and
`tests/flow/test_flow_crash.gd` are unchanged.

**What these suites and the tool do not show.** Random input meets a perfect window rarely: in the log of
2026-12-25, 7 of the 96 whole-course runs were paid one perfect action (15 FLOW) and the others nothing, so the
bound of E4 is checked far from its value; the paid side of every source is shown by the suites of tasks
`02-perfect-dodge-slide`, `02-powerstep-chain` and `02-trick-landing` and by E3. A placement by restore is a test
device: it keeps FLOW, the paid keys and the attempts, but no racer of a real race moves that way. The human feel
of the windows is not judged here (plan section 9, EXT1).

### 9.9 The skill comparison, gate criterion G2 (from task `02-skilled-vs-safe`)

Gate criterion G2 of Phase 02 (`docs/plans/PHASE_02.md` sections 4.2 and 7): a skilled run beats a safe run. The
definition is the plan's and a builder may not change it; `docs/FLOW_SYSTEM.md` section 18 states the scripts, the
pilot and the tool as built, `docs/BALANCE_NOTES.md` the numbers of 06 experiments 1 to 3 with their findings. Three
scripts in `tests/flow` are tools like those of section 9.7 (`extends SceneTree`, started with
`tools/dev/godot --headless -s <script>`, not part of the default run, loaded by the hygiene suite); the suite
`test_skilled_vs_safe.gd` holds the verdict in the default run. Their outputs of 2026-12-26 are in **SVS** sections
4, 6 and 7.

| Tool or suite | Command | Result |
|---|---|---|
| Recording the safe and the skilled script | `tools/dev/godot --headless -s res://tests/flow/record_skill_runs.gd` (no arguments) | Records `resources/maps/greybox_scripts/skill_safe.tres` and `skill_skilled.tres` with the pilot `tests/flow/skill_run_pilot.gd`, one closed-loop race each at 120 ticks per second (seed 20261216, 12 m/s, slot 0, the defaults of `FlowConfig`, no cards; the presses and holds as race time in seconds), then plays each file twice at each rate of the suites. Prints the planned route of the skilled pilot (one `SKILL_ROUTE` line per step), `RECORDED <script> entries=<n> holds=<n> saved=<error> problems=[...]`, one `SKILL_RUN <json>` line per script and rate and `SKILL_RUN_SUMMARY scripts=2 rates=2 failed=<n>`. Exit code 0 only if both files were saved without a problem, every run is clean by `CleanFinishChecker`, every repeat gives the same hashes, and the safe script presses neither E nor BOOST, holds nothing and starts no action inside a perfect window; 1 if not. Run it only when the course, a tunable, the pilot or a rule changes on purpose: the pins of the scripts are in the suite (section 9.3) |
| The comparison of G2 and of 06 experiments 1 to 3 | `tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=<file>`, for example `--out=res://development/autonomy/evidence/<task-id>/skill_comparison.jsonl`; optional `--experiment=1\|2\|3` (the configurations of that experiment, `EXPERIMENTS` of the tool), or configuration arguments: `--scenario=chain\|single\|no_e\|hold\|safe_e` (what the skilled pilot does with E, or the safe pilot with E and empty weaves), `--variant=mini_turbo_and_flow\|flow_only`, `--combo-cap=<n>`, `--grace=<seconds>`, `--group-cap=<FLOW>`, `--boost-threshold=<FLOW>` (the threshold and the spend of a boost) and `--boost-at=boost\|overdrive` | Without a configuration argument: the committed scripts on the baseline tunables at 60 and at 120 ticks per second, each twice (`tests/flow/skill_comparison_kit.gd`). With one: a copy of the tunables (or what the pilot does with E or BOOST) for every race of the configuration, and the candidate pressed again by the pilot with it; the safe script stays the committed one. One JSON line per run (keys sorted, `"line":"run"`: `script`, `rate`, `run`, `finish_tick`, `finish_fraction`, `finish_value`, `race_seconds`, `final_hash`, `hash_digest`, `hash_list`, `hits`, `falls`, `flow_granted`, `flow_spent`, `boosts`, `overdrives`, `mini_turbos`, `cashouts`, `cashout_tiers`, `qualified`, `skids`, `perfect`, `multiplier_share`, `longest_multiplier_seconds`, `boost_share`, `effective_speed_mps`, `action_starts`, `window_starts`, `problems`, `clean` and more), one line per configuration (`"line":"configuration"`: `g2_pass`, `g2_problems`, per rate in `rates` the improvement in percent with `in_band` against the band of 06, 5 to 12 %, the kept facts of both scripts, `expectation` and `met`), then the summary `{"summary":"skill_comparison","experiment","configurations","passed","failed","lines","arguments","msec","verdict","exit_code"}`, also printed as `SKILL_COMPARISON_SUMMARY <json>`; each configuration line is printed as `SKILL_COMPARISON <json>`. **Exit code 0 only if every configuration meets its expectation**: plan section 4.2 for a skilled candidate (its finish, tick plus fraction, strictly earlier than the safe one at both rates, no effective speed above 18 m/s, both runs clean, equal hashes on the repeat), and for `safe_e` the rule of 06 experiment 2 (no FLOW, no qualified transition, no cashout, no earlier finish than the safe run, clean, equal hashes); 1 if one does not; 2 for wrong arguments (`SKILL_COMPARISON_ERROR <problem>; usage: ...`: no `--out`, an unknown argument or value, `--experiment` with a configuration argument, tunables that cannot run a race) or a file that cannot be written. On the reference PC about 2 s for the baseline, 33 s for experiment 2 and 75 s for experiment 3. "In the band" is never a pass of the band by itself: a value outside it is a balance finding (`docs/BALANCE_NOTES.md`) |
| The tables of `docs/BALANCE_NOTES.md` | `tools/dev/godot --headless -s res://tests/flow/balance_tables.gd -- --doc=<file> --in=<log>` (`--in` once per log of the comparison tool; the command of the task is in `docs/BALANCE_NOTES.md` section 2) | Replaces the text between the lines `<!-- BALANCE_TABLES_BEGIN (tests/flow/balance_tables.gd) -->` and `<!-- BALANCE_TABLES_END -->` of the document with one table per log: under its title a sentence on the safe run, then per configuration and rate the expectation met, clean, the finish, the race time, the improvement in percent and the band, the multiplier share, the longest multiplier interval, the boost share, FLOW granted and spent, boosts, Overdrives, mini-turbos, cashouts and the largest effective speed; nothing else of the document changes. Prints the tables and `BALANCE_TABLES doc=<file> logs=<n>`. Exit code 0, or 2 for wrong arguments, a log that cannot be read, a line that is not JSON or a document without both markers. The tables are never edited by hand |
| `test_skilled_vs_safe.gd` (5 tests; 2 more behind `--long`) | `tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe` (with `--long` for the long tests) | The verdict of plan section 4.2 in the default run: each script once per rate, clean without an engine error, no effective speed above 18 m/s, its finish tick, fraction, hash at the finish and digest of every hash sample equal to `PINS` (the values of the comparison tool's two runs, so the run repeats them), and the skilled finish before the safe one at both rates. The safe script, checked against the opportunity data by the formula of `tests/flow/perfect_kit.gd`, starts no action inside a perfect window, holds nothing, presses neither E, BOOST, a card nor `JUMP_CONTEXT` and earns nothing; the skilled script uses every kind of skill (11 perfect dodges, 10 perfect slides, the trick and the landing, qualified transitions, mini-turbos, a chain of two cashed out, a boost) without a card; `SkillComparisonKit.judge` refuses each breach of section 4.2 alone; the arguments of the tool parse, and every configuration of the three experiments can run a race. Long: the second run of each script at each rate under the whole verdict of `judge`, and the pilot pressing the committed scripts again to the bit. About 1.1 s in the default run, 10 s with `--long` |

Helpers in `tests/flow` (not suites): `skill_run_pilot.gd` (the pilots `SAFE`, `SKILLED` and, for 06 experiment 2
alone, `SAFE_E`; every press by a rule stated in its head, no random number, the route of the skilled pilot by one
dynamic programme over the rows of the course) and `skill_comparison_kit.gd` (`record`: one race of the pilot into a
recorded script; `play`: a script at a rate under `CleanFinishChecker`, with the measures; `judge`: plan section 4.2
on the runs of both scripts at both rates, each twice). The measures: a source of speed (a boost, an Overdrive, a
mini-turbo) applies from the tick of its start event to the tick of its end event, both included, and a tick with a
source is a tick with a multiplier above 1; the shares are over the racing ticks up to the finish; the effective
speed is the larger of the forward speed after a tick and the way of the tick per tick time; an action start inside
a perfect window is found by the formula of `perfect_kit.gd`, not by the validator.

**What the tools and the suite do not show.** The pilot is not a player: "safe" and "skilled" are two rule sets on
one course, one seed and one racer without cards or AI racers, and the human feel of 06 experiment 1 and of the
Powerstep is not judged (KI-007; plan section 9, EXT1). The experiments measure one pilot policy (BOOST when it
becomes legal, one route, presses in the middle of the windows); `docs/BALANCE_NOTES.md` section 5 lists what is not
measured.

## 10. The playable race and the suites of the presentation layer (from task `01-playable-race-loop`)

_Added by task `01-playable-race-loop` on 2026-12-24. Decisions: `docs/TECHNICAL_PLAN.md` TD-035 (input
map), TD-036 (boot hand-over, application shell, scripted mode, debug module) and TD-037 (sampler, input
contexts, driver). The counts are those of the run of that day (PR section 9.2). Everything here was run on
the editor binary; nothing of it is verified in an exported build._

### 10.1 Commands

| Purpose | Command | Result |
|---|---|---|
| The playable greybox race | `tools/dev/godot` (no user argument), or `tools/dev/godot -- --run=race` | A window with the race screen: a countdown of three seconds, one stand-in racer on the greybox course, "FINISH" with the race time and a RESTART button after the finish gate. Prints `SHELL_READY screen=race mode=local debug_tools=<loaded\|none> tick_rate=60 course=greybox_01`. **It has no end by itself**: a person closes the window. **A worker has not run it**, because a worker cannot end a process that does not end by itself; what is verified is the same screen in the scripted mode (next row) and with injected key events in `tests/app/test_race_screen.gd` (section 10.5) |
| Ten rendered finishes, the rendered half of gate criterion G1 (section 10.2) | `tools/dev/capture res://scenes/boot/boot.tscn --resolution 1920x1080 -- --run=race --script-runs=10 --out=res://development/autonomy/evidence/<task-id>/rendered_finish_runs.jsonl` | About eleven minutes. Ten `RACE_RUN <json>` lines, then `RACE_RUNS_SUMMARY races=10 clean=10 not_clean=0 ... node_growth=0 ...`; exit code 0 only if every race was clean and the node count did not grow (PR section 8.2) |
| One scripted race, as a quick check of the chain boot scene, shell, race screen | The same command with `--script-runs=1`, rendered, or `tools/dev/godot --headless -- --run=race --script-runs=1 --out=<file>.jsonl` | About 65 seconds, because a race lasts 63 seconds of real time in either case. A headless run draws nothing (`frames_drawn` 0, `viewport` 64x64): it shows the logic and is never rendered evidence (PR sections 6.1 and 6.2) |
| Captures of the greybox race (section 10.3) | `tools/dev/capture res://scenes/capture/race_capture.tscn --resolution <1920x1080\|1280x720> -- --out-dir=res://development/autonomy/evidence/<task-id>/captures` | A few seconds. Twelve `RACE_CAPTURE_SHOT` lines, then `RACE_CAPTURE_RESULT shots=12 saved=12 failed_checks=0 size=<w>x<h> ...`; exit code 0 only if every state check held and every image was saved (PR section 7.3) |
| The rendered log against the headless log | An evidence tool of the pattern `development/autonomy/evidence/01-playable-race-loop/compare_finish_logs.gd`, started with `tools/dev/godot --headless -s <script>` | One `COMPARE_LINE` per race and `COMPARE_RESULT lines=10 equal_lines=10 problems=0 ...`; exit code 0 only if every key of the headless line has the same value in the rendered line (PR section 9.4). The two paths are constants of the tool: a later task copies it into its own evidence folder |
| The suites of this section | `tools/dev/run_tests -- --filter=tests/app` (and `tests/input`, `tests/camera`, `tests/racers`, `tests/environment`, `tests/debug`, `tests/capture`, `tests/boot`) | Section 10.4; each filter takes three to four seconds |

The keys of the playable race are the defaults of 01 "Inputs" as TD-035 lists them: A and D or the left and
right arrows change the lane, W or the up arrow jumps, Space is the contextual jump, S or the down arrow
slides; the controller defaults are in the same table and are tested as injected events only (KI-007). In a
debug build F3 shows and hides the collision display of the debug module. After the finish the screen is in
the menu context and the RESTART button has the focus: Space or Enter starts the next race.

Arguments of the application shell (`scripts/app/game_manager.gd`; they follow `--run=race`):

| Argument | Effect |
|---|---|
| none | The playable race (`mode=local`) |
| `--script-runs=<n>`, n from 1 to 10 | The scripted mode: the recorded clean scripts `clean_01` to `clean_<n>` of `resources/maps/greybox_scripts/`, one race after another in one process. Needs `--out` |
| `--out=<path>.jsonl` | The log of the scripted mode, one JSON line per race. A path that ends with `.jsonl` and has no `..`; missing folders are created. Needs `--script-runs` |

A wrong, unknown, repeated or stray argument, one of the two without the other, or data that does not load:
`SHELL_FAILED <reasons>`, exit code 1, and no file is written.

### 10.2 Ten rendered finishes

`docs/plans/PHASE_01.md` section 4.1 defines a clean finish and asks for ten of them twice: headless, by
task `01-race-simulation` (section 9.6), and in the race screen, by task `01-playable-race-loop`. The command
of section 10.1 is the second half. What it does:

- The boot scene hands over to the shell, the shell shows the real race screen, and `ScriptedRaceRuns`
  (`scripts/app/scripted_race_runs.gd`) plays one recorded script per race **by tick**: the script gives the
  `InputFrame` of every tick, and the `SimulationDriver` decides from the frame time of the engine how many
  ticks a frame steps. Each race has the set-up of the headless tool (match 1, race 1, the seed, the slot
  and the recorded base speed of the script), so its line can be compared with the headless line of the same
  script.
- Each race is judged by `CleanFinishChecker`, the class of the headless tool. The second run that the plan
  asks for is a replay of the same set-up and inputs without the screen, stepped directly after the race;
  `hashes_equal` compares the state hashes of the two.
- A log line holds the 22 keys of the headless log (section 9.6) and fourteen more: `race_index`, `frames`
  (frames in which the driver advanced the race), `ticks`, `max_ticks_in_frame`, `max_ticks_frame_end_tick`
  (the ticks stepped when the first frame with that many ticks was over), `dropped_ticks` (whole ticks that
  a long frame did not step, TD-037 item 9), `frames_drawn`, `nodes_at_start`, `nodes_at_end`, `viewport`,
  `time_scale`, `display`, `driver` and `wall_seconds`. Since task `02-flow-audio-cues` two more (sixteen):
  `audio_driver` (the audio driver of the engine, `AudioServer.get_driver_name()`)
  and `audio_cues` (the feedback cues that the `AudioManager` of the race screen began in the race; TD-056).
- A race is **not clean** if the checker has a problem, if the engine logged an error during the race (each
  is printed as `RACE_RUNS_ENGINE_ERROR <script>: <text>`), if the time scale is not 1, if a rendered run
  drew no frame (a locked desktop or a minimised window), or if its hashes equal those of an earlier race of
  the run. A race that cannot be started ends the runs with `RACE_RUNS_FAILED <reason>` and exit code 1.

Rules for the run:

1. **Real time, never a changed time scale.** Ten races take about eleven minutes (ten times 63 seconds of
   race and countdown, the replays and the start). Give the command 15 minutes or run it in the background.
2. **Nothing beside it.** No other engine command runs while it runs: a second process can cause long
   frames, and the log then shows more ticks in one frame or dropped ticks. Dropped ticks delay a race and do
   not change its states, so the hashes would still be equal; the log is still not the one to keep.
3. **An unlocked desktop.** The command opens a window. A rendered race in which no frame was drawn is not
   clean ("no frame was drawn"); this path is written for a locked desktop and has not been seen on one.
   Report a hardware blocker then, and never replace the run with a headless one (section 8).
4. **Read the whole output**, all ten lines and the summary, and compare each line with the headless log of
   the same tick rate (the tool of section 10.1). The run of 2026-12-24: ten clean races, `finish_tick` 3794
   and `finish_fraction` 0.537312303970785 in every line, every hash pair equal to the headless one, 111
   nodes at the start and the end of every race, 10431 to 10438 frames per race, at most 2 ticks in one
   frame (in the first race only; the first such frame ended at tick 2 of its countdown) and no dropped
   tick (PR sections 8.2 and 9.4). The log keeps the first frame with the largest count of a race, not how
   many such frames there were. The run of task `01-follow-camera` on the same day, with the follow camera
   in the screen: ten clean races with the same `finish_tick`, `finish_fraction` and hashes, line for line
   equal to the headless log and to the rendered log before it in every key that describes the race; 124
   nodes at the start and the end of every race (13 more: the colliders of the gates), 10427 to 10436
   frames per race, at most 3 ticks in one frame (in the first race only; that frame ended at tick 9 of its
   countdown; KI-043) and no dropped tick (FC sections 13.2 and 13.3). That run was started as a background
   command, so its `RACE_RUNS_SUMMARY` line went to a file that the worker could not read: the exit code,
   the ten lines of the log and the comparison were read instead. The run of task `01-placeholder-racer-rig`
   on the same day, with the rigged placeholder racer in the screen: ten clean races with the same
   `finish_tick`, `finish_fraction` and hashes, line for line equal to the headless log and to the rendered
   log of `01-follow-camera` in every key that describes the race; 131 nodes at the start and the end of
   every race (7 more: the nodes of the model), 10427 to 10438 frames per race, at most 2 ticks in one frame
   (in the first race only; that frame ended at tick 2 of its countdown) and no dropped tick (RIG sections
   5.2 and 5.3, with the whole console output). A run that a session does not see to its end is no evidence:
   the first try of that task was stopped with its session after five races and was run again. The run of
   task `02-flow-audio-cues` on 2026-12-26, with the `AudioManager` in the race screen: ten clean races with
   `finish_tick` 3794 and `finish_fraction` 0.537312303970785, every hash pair equal to the headless log of the
   same tree (`COMPARE_RESULT lines=10 equal_lines=10 problems=0`), 253 nodes at the start and the end of every
   race, 10428 to 10438 frames per race, at most 3 ticks in one frame (in the first race only; that frame ended
   at tick 3 of its countdown) and no dropped tick; `audio_driver` `WASAPI` and `audio_cues` 0 in every line (the
   clean scripts earn no cue) (FAC sections 4.1 to 4.3).
5. **The log is no frame-time measurement** and no latency measurement: those are the benchmark
   (`docs/BENCHMARKING.md`) and task `01-input-latency-tick-rate`.
6. After a change of the course, of a tunable, of a rule or of a recorded script the headless command of
   section 9.6 and this command are both run again, and both logs are kept by the task that made the change.

### 10.3 Captures of the greybox race

The capture fixture `scenes/capture/race_capture.tscn` (`scripts/capture/race_capture.gd`; TD-014) builds the
real shell with the real race screen, plays one recorded script in it and saves the viewport at **fixed
ticks**. A first pass over a race of the same set-up and script finds, for each of twelve shots, the first
tick whose state a fixed rule accepts (for example "airborne and no longer rising" for the jump, "a gap at
most 12 m ahead" for the gap); the same script gives the same ticks in every run. The fixture then advances
the driver of the screen itself, one tick per call and without a frame time of the engine, to each of those
ticks, checks that the state it draws is the named one, waits two frames and saves the image.

| Argument | Effect |
|---|---|
| `--out-dir=res://<folder>` | Required. Folder of the PNG files, inside the project, without `..`; it is created if it is missing |
| `--script=<name>` | A recorded script of `resources/maps/greybox_scripts/`; default `clean_01` |

- The twelve shots: `g01` countdown, `g02` running, `g03` jump, `g04` slide, `g05` lane change, `g06` to
  `g10` the five kinds of hazard (low barricade, overhead sign, full blocker, gap, the blocker on a schedule),
  `g11` finish, `g12` the jump again with the collision display of the debug module on. A file is named
  `<id>_greybox-race_<state>_<width>x<height>.png`; a second run into the same folder overwrites it.
- One `RACE_CAPTURE_SHOT id=... state=... tick=... check=<ok|failed> file=...` line per shot, then
  `RACE_CAPTURE_RESULT shots=<n> saved=<n> failed_checks=<n> size=<w>x<h> ... camera=... out_dir=...`. Wrong
  arguments: `RACE_CAPTURE_FAILED <reasons>`, exit code 1. A shot whose state the race of the script never
  shows, a state check that fails and an image that is not saved each make the exit code 1.
- **Every image carries a label** at its lower edge that says that it shows temporary greybox stand-ins
  (`TEMPORARY GREYBOX: stand-in racer, course blocks and camera | not production art | <id> <state> tick <n>
  | <script>`). Such captures are valid for mechanics gates only (13 section 3; `docs/VISUAL_REFERENCE_MAP.md`
  section 4.7). Since task `01-placeholder-racer-rig` the label reads `TEMPORARY ASSET: placeholder racer
  and greybox course blocks | not production art | ...`, because the screen draws the temporary rigged
  racer (section 12).
- A headless run of the fixture checks the states and saves no image (`file=skipped-headless`); the suite
  `tests/capture` uses that. It is never a capture.
- Run the command once per size that the task asks for. Record every file by `docs/VISUAL_REFERENCE_MAP.md`
  section 4.6 in `CAPTURES.md` of the evidence folder, and **open every file and describe what it shows**
  (section 8). The pattern is `development/autonomy/evidence/01-playable-race-loop/CAPTURES.md`.
- `g12` needs the debug module, which only a debug build loads: the editor binary is one.

### 10.4 The areas

| Area | Suites, tests | What it proves | Helpers in the folder (not suites) |
|---|---|---|---|
| `tests/app` | 5, 46 (45 before task `01-follow-camera`) | `UserArgs` (`test_user_args.gd`, 14 tests, moved from `tests/boot`). `SimulationDriver` with synthetic frame times and no wall clock: frames of half a tick step one tick every second frame, a frame of one second steps `max_ticks_per_frame` ticks and drops the rest, the fraction stays from 0 to 1, previous and current state are the last two ticks, the provider is asked once per tick (`test_simulation_driver.gd`). The shell: the typed context, the race screen, the debug module only where the injected check says debug build, the default of that check, refused arguments (`test_game_manager.gd`). The real race screen with injected key events: a press is in the `InputFrame` of the first tick stepped after it and the lane change, jump, contextual jump or slide starts in that tick (L2); the menu context produces no action; standings and options never set a bit; racer and camera are drawn between the last two ticks; the countdown text (since task `01-hud-shell` the HUD of the screen instead: it is shown from the first tick of its race with the rank, race label, time and speed of that race, and after the race the end panel shows FINISH with the finish time, at which the time of the HUD stops; the texts themselves are tested in `tests/ui`, section 13.2); a restart from the button without a new node; and since task `01-follow-camera` the follow camera on the screen: it has the tunables of the context, follows a lane change smoothly on the interval that the owner of the driver hands to `refresh_view`, stands still in a frame without time, takes the reduced-motion flag of the context, and starts a new race with a cut (`test_race_screen.gd`, 11 tests). The scripted mode on the real shell, headless: one race, clean, with the finish tick and hash of the headless run; the set-up; what cannot start; `EngineErrorLog` (`test_scripted_race_runs.gd`). Since task `02-flow-hud-feedback`: KI-056 by synthetic frame sequences (1/60, 1/120, 1/165 s and the seeded irregular one, at 60 and at 120 ticks per second): a lane change is drawn in the frame that steps its first tick, or one frame later only when that tick is the last one the frame steps and the frame ends at a fraction below 1e-4, and a frame at fraction 0 draws the previous tick (`test_ki_056_a_lane_change_is_drawn_in_the_frame_of_its_first_tick_or_the_next`, line `KI_056_LANE_FRAMES`; TD-055); the races of the shell take the FLOW data file (`test_race_screen.gd`, KI-064), the race screen hands confirmed hits, FLOW and reduced flags to the camera, the effects and the HUD, and a `course_override` is the course of the context and of the race (`test_game_manager.gd`). Since task `02-flow-audio-cues`: the race screen holds its `AudioManager` with the voices of the cue data, and the Overdrive and each hit of its racer begin their cue once (`test_race_screen.gd`); a line of the scripted mode has the keys `audio_driver` (the driver of the process) and `audio_cues` (0 for a clean script, which earns no FLOW and is hit by nothing; `test_scripted_race_runs.gd`) | none; the scripted suite writes into `tests/app/work.tmp` and removes the folder |
| `tests/audio` | 1, 7 since task `02-flow-audio-cues` (new) | The feedback cues: section 16 | the tool `cue_report.gd` (section 16) |
| `tests/input` | 2, 20 | `RaceInputSampler` with injected events (L1): a press shorter than one tick reaches exactly one `InputFrame`; two presses of one action inside one frame reach two consecutive ticks; a held key and a key echo double nothing; axis noise inside the dead zone presses nothing, and noise around it never repeats a lane press; dead zone and repeat are settings; every default binding of TD-035 sets the bit of its action and no other; standings and options leave as signals (`test_race_input_sampler.gd`). The two input contexts: in the menu Space presses the focused control and starts no jump, in the race it is a jump and presses no control (`test_input_contexts.gd`) | `input_kit.gd`: builds key, button and axis events, injects them, taps a key, and releases every binding of a list of actions |
| `tests/camera` | 3, 26 since task `01-follow-camera` (before it 1, 4: the suite of the temporary chase camera, which that task handed to the supervisor for deletion with the camera; while the file exists the folder has 4 suites and 30 tests) | The follow camera of MASTER 6 and the stable-view criteria V1 to V7 of `docs/plans/PHASE_01.md` section 4.3: section 11.2 | `camera_kit.gd`; the tool `stable_view_report.gd` (section 11.2) |
| `tests/racers` | 4, 23 since task `01-placeholder-racer-rig` (1, 5 before it) | The stand-in racer: its box is the racer volume that the collision uses, a sliding racer is as low as its sliding volume, it is drawn between the states of the last two ticks, and a racer that was put back appears at its new place (`test_racer_stand_in.gd`). Since task `01-placeholder-racer-rig`: the imported placeholder racer, the clip selector and the racer visual (section 12.2) | none |
| `tests/environment` | 1, 8 (7 before task `01-follow-camera`) | **Proxy against mesh**: for each of the 70 proxies of the greybox course, at 60 and at 120 ticks per second, the bounds of the visual mesh equal the box of the proxy within `TOLERANCE_M` (0.002 m; the meshes hold 32-bit numbers), the blocker on a schedule at several ticks of its schedule and between two ticks; each kind of hazard has its own shape and colour; the ground, lane lines, edges, checkpoint gates and finish gate are built from the course data and lie where the course has them; a second build replaces the first. Since task `01-follow-camera`: the posts and beams of the gates have colliders for the camera on physics layer 2 (one static body, a box per post and beam, each equal to its mesh) and the hazards have none | none |
| `tests/debug` | 1, 5 | The debug module, loaded by the real shell with the check injected: a hidden collision display for the course of the context; every line box is the box of its proxy; the moving box and the racer volume follow the race; F3 shows and hides it; **the race has the same state hashes with the display and without it** | none; the suite names no class of `scripts/debug` (rule R9) |
| `tests/capture` | 4, 9 since task `01-hud-shell` (3, 6 before it; 2, 4 before task `01-placeholder-racer-rig`; 1, 2 before task `01-follow-camera`) | The capture fixture of the greybox race, embedded and headless: its plan holds the twelve states at the ticks that `CAPTURES.md` names, it drives the real screen to each and every state check holds; wrong arguments end it with exit code 1 (`test_race_capture.gd`). The capture fixture of the follow camera in the same way (`test_camera_capture.gd`, section 11.3), that of the placeholder racer (`test_racer_capture.gd`, section 12.3) and that of the HUD (`test_hud_capture.gd`, section 13.3) | none |
| `tests/ui` | 3, 19 since task `01-hud-shell` (new) | The theme, the text catalogue, the view models and the HUD scene: section 13.2 | none |
| `tests/boot` | 2, 16 | Section 7. `test_boot_scene.gd` has 15 tests; `test_user_args.gd` is the stub of the old path with one test, handed to the supervisor for deletion (1 suite and 15 tests after it) | none |

### 10.5 Rules for a presentation suite

1. **Real nodes, no waiting on frames.** A suite builds the real scene (`game_manager.tscn`, or a node of
   the class under test), adds it to the tree and frees it in `tear_down()`. It switches
   `SimulationDriver.auto_advance` off and calls `advance(seconds)` with frame times of its own, then
   `RaceScreen.refresh_view()` and, for the scripted mode, `ScriptedRaceRuns.step_frame()`: the order of one
   rendered frame. No test reads a clock, and no test changes `Engine.time_scale`.
2. **A shell under test is embedded.** Set `user_args`, `embedded = true` and, where the debug module
   matters, `debug_build_check` before the node enters the tree. An embedded shell prints nothing, never
   quits the engine and reports through `run_finished`.
3. **Input is injected the way a device sends it**, with the helper `tests/input/input_kit.gd`:
   `Input.parse_input_event(event)`, then `Input.flush_buffered_events()`. A headless run hands no event to
   the scene before the flush (PR section 2.1). Three facts that cost a session each:
   - a key event that is to reach a focused control as `ui_accept` needs
     `event.device = InputEvent.DEVICE_ID_KEYBOARD`; with device 0 it reaches the control and presses
     nothing (PR section 7.1);
   - **every injection needs an event object of its own**: the engine warns when one object is parsed twice
     in a frame, and the harness counts the warning;
   - a test lets go of what it pressed (`release_actions`), or the next test starts with a key down.
4. **Tick counts come from the tunables**, as in section 9.2: a press "shorter than one tick" is a press and
   a release before the next `advance`, never a number of milliseconds.
5. **A suite of the debug module names no debug class.** It loads the shell with the check injected and uses
   the module through `call` and `has_method`; rule R9 of `tests/architecture` fails the suite otherwise
   (section 9.5).
6. **What a headless run cannot give back is not asked of it.** The rendering server of a headless run
   returned no multimesh transform (PR section 6.4), so `CourseVisuals` keeps the boxes of its batches and
   the suite reads them from the script (`batch_boxes`). Frames drawn, images, the look and the frame time
   belong to the rendered commands of section 10.1.
7. **A suite that writes a file** writes into a folder whose name ends with `.tmp` inside its own area and
   removes it in `tear_down()`.

### 10.6 Output markers of the race

| Line | Printed by | Meaning |
|---|---|---|
| `SHELL_READY screen=race mode=<local\|scripted> debug_tools=<loaded\|none> tick_rate=<n> course=<id>` | The shell | The race screen is shown. `debug_tools=loaded` only in a debug build |
| `SHELL_FAILED <reasons>` | The shell | Wrong arguments, or data that does not load. Exit code 1 |
| `RACE_RUN <json>` | The scripted mode | One race, judged; the same text is one line of the `--out` file |
| `RACE_RUNS_ENGINE_ERROR <script>: <text>` | The scripted mode | An engine error that was logged during that race; the race is not clean |
| `RACE_RUNS_SUMMARY races=<n> clean=<n> not_clean=<n> tick_rate=<n> nodes_first=<n> nodes_most=<n> node_growth=<n> max_ticks_in_frame=<n> dropped_ticks=<n> time_scale=<x> display=<name> out=<path>` | The scripted mode | **Always its last line.** Exit code 0 only with `not_clean=0` and `node_growth=0` |
| `RACE_RUNS_FAILED <reason>` | The scripted mode | A race could not be started. Exit code 1 |
| `RACE_CAPTURE_SHOT ...`, `RACE_CAPTURE_RESULT ...`, `RACE_CAPTURE_FAILED <reasons>` | The capture fixture | Section 10.3 |
| `BOOT_FAILED unknown target: ...` | The boot scene | Section 7 |

### 10.7 What these suites and commands do not show

- A physical controller (KI-007), and whether controller A activates a focused control in the menu (KI-044).
- The hand-over, the race and the debug-module rule in an exported build: the suites test the debug-module
  rule with the check injected only. Task `01-input-latency-tick-rate` ran them in its exported release
  build as commands, not as suites: one clean race with `SHELL_READY ... debug_tools=none` (no debug module)
  and the finish tick and hashes of the headless log (its `COMMANDS.md` section 9; TD-042).
- The delay from a device event to the drawn frame (L3 of the plan) and how the response feels to a person.
  The latency instrument of section 14 measures L3 from the injected event on; the device, operating
  system and display part and the feel stay unverified (KI-007).
- A race that a person plays: no worker has pressed a key in a window.
- The warning count of `EngineErrorLog` has no test; its error collection has one.

## 11. The follow camera: stable-view suites, report tool and captures (from task `01-follow-camera`)

_Added by task `01-follow-camera` on 2026-12-24. Decision: `docs/TECHNICAL_PLAN.md` TD-038. The criteria V1
to V7 are those of `docs/plans/PHASE_01.md` section 4.3; a builder may not change them. The counts are those
of the runs of that day (FC sections 8, 10 and 13). Everything here was run on the editor binary; nothing of
it is verified in an exported build._

### 11.1 Commands

| Purpose | Command | Result |
|---|---|---|
| The suites of the camera | `tools/dev/run_tests -- --filter=tests/camera` | 3 suites, 26 tests, about four seconds of which 2.7 s are the fixed cost of a filtered run (FC sections 6.4 and 8.4) |
| Every measured value behind V2 to V5, V7 and reduced motion, as a file | `tools/dev/godot --headless -s res://tests/camera/stable_view_report.gd -- --out=res://development/autonomy/evidence/<task-id>/stable_view_report.txt` | About one second. Prints four `STABLE_VIEW time ...` lines, `STABLE_VIEW lines=<n> file=<path>` and `STABLE_VIEW_REPORT_DONE`; the file holds one line per speed, frame sequence and window (170 lines on 2026-12-24; FC section 6.5). It is evidence, not a suite: the suites assert the same values against the limits |
| Captures of the follow camera (section 11.3) | `tools/dev/capture res://scenes/capture/camera_capture.tscn --resolution <1920x1080\|1280x720> -- --out-dir=res://development/autonomy/evidence/<task-id>/captures --cmp-dir=res://development/autonomy/evidence/<task-id>/comparisons --commit=<text> --log=res://development/autonomy/evidence/<task-id>/camera_capture_<width>x<height>.log` | A few seconds. Two `CAMERA_CAPTURE_SHEET` lines, one `CAMERA_CAPTURE_COMPARISON` line and `CAMERA_CAPTURE_RESULT shots=10 sheets=2 comparisons=1 frames=34 saved=13 of=13 failed_checks=0 size=<w>x<h> ...`; exit code 0 only if every check held and every file was saved (FC section 10.7) |
| The ten rendered finishes after a change of the camera or of the race screen | The command of section 10.1, then a copy of the comparison tool in the evidence folder of the task | Section 10.2. The camera writes no state, so finish tick, fraction and hashes must be the ones of the headless log (FC section 13) |

### 11.2 The suites of `tests/camera`, and where each criterion is asserted

| Suite, tests | What it proves |
|---|---|
| `test_follow_camera_model.gd`, 11 | **V1**: distance, height, field of view and pitch lie inside the ranges of MASTER 6, in the data file and in the script defaults. The rest pose behind a racer through the centreline function (position, pitch, no roll); the cut rules of `advance` and `follow_states`; a frame that crosses a tick boundary equals two frames; a frame without time; reduced motion. **V7 from every pose**: all 70 proxies of the greybox course and the surface from 10 m to 80 m ahead lie inside the picture from the corner poses that the two springs can reach (camera at either outer lane share, lift at the jump maximum and at the slide drop), with the hazard 2 m and 27 m ahead. `DampedSpring` against its closed form; two half frames equal one frame. `ViewProjection` against `Camera3D.unproject_position` of a real `FollowCamera` in a `SubViewport` of 1920x1080 |
| `test_stable_view.gd`, 9 | **V2 to V5, V7 and reduced motion** on recorded state sequences of the greybox course, at 12 and at 18 m/s, each replayed through the model with the frame intervals 1/60, 1/120 and 1/165 s and one seeded irregular sequence. V2: the band of the racer on the ground and the margin in the air. V3: camera rise in a jump, overshoot and rest after landing, the slide, overshoot and rest after a lane change and after the sweep across all five lanes. V4: the path of each sequence against the path at 1/120 s at equal times. V5: no cut and no step at a minor hit and at the major hit of the greybox course, one cut at a fall and at a safe placement, the racer inside the picture in every frame of every recovery. V7: surface and hazards inside the picture in every frame. The limits are constants at the head of the suite, and the comment above them says how the suite reads each term that the plan leaves open ("projected position", "settles", "no discontinuity") |
| `test_camera_avoidance.gd`, 6 | **V6**: a real `FollowCamera` in the tree with three static boxes on physics layer 2 (a wall flush with the track edge, a wall in the lane beside the racer, an overhead structure with its underside at 3.4 m). The racer runs from 0 to 150 m at 12 and at 18 m/s with the four frame sequences; in every frame the camera keeps at least 0.2 m from every box and a Jolt `intersect_shape` with a sphere of 0.2 m at the camera finds nothing. A control run with `avoidance_enabled = false` is inside the boxes, so the fixture can fail. `FollowCameraAvoidance.resolve` directly; the near plane inside the free sphere; a camera outside the tree; on the real race screen the gate beam has a collider and the camera share stays 1 under the first gate |
| `test_boost_view.gd`, 5 (task `02-flow-hud-feedback`, TD-052) | The camera feedback of Phase 02 on the model. The FLOW states are real (an open race of `tests/flow/flow_kit.gd` that presses BOOST at 40 FLOW and again at 100, an Overdrive) and their widening is laid over the windows `moves` and `minor` of `camera_kit.gd`, whose minor hit shakes the camera. The schedule is a real boost and an Overdrive of their data lengths. **V4**: with the widening and the shake, the frames of 1/60 s, 1/165 s and the seeded irregular sequence stay within 0.05 m, 0.5° of angle and 0.5° of field of view of the frames of 1/120 s. In every frame of all four sequences the widening lies between 0 and `overdrive_fov_degrees`, the field of view at or below 65° (MASTER 6), and reaches at least 0.9 of its data value; the shake stays at or below `shake_amplitude_m`, only inside `shake_seconds` after the confirmed hit, and never without a hit. Reduced effects and reduced motion take the shake away (the camera then stands as without the hit), reduced motion also the widening. **V2, V5 and V7 hold while a boost or an Overdrive runs, at 12 and at 18 m/s**, in the frames of 1/60 s and of the irregular sequence (the other two lie within the V4 tolerance of these, and `test_stable_view.gd` keeps all four without the feedback) |

The helper `tests/camera/camera_kit.gd` (not a suite) records the state sequences and measures them:

- `recording(speed)` plays a fixed plan on the greybox course (a sweep across all five lanes, a jump, a lane
  change, a slide, a minor hit) and then lets the recording pilot of `tests/race` run into the gap (a fall)
  and into the blocker on a schedule (a major hit). `states[i]` is the motion after `i` steps; `marks` and
  `windows` name the events.
- `placement_recording(speed)` is a second course with one standing major blocker: the major hit of the
  greybox course never moves the racer sideways (KI-050), so the cut at a safe placement is measured there.
- `replay(speed, window, sequence, reduced_motion)` steps a `FollowCameraModel` through a window with one
  frame sequence, as the driver would draw it (one tick late, with the fraction), and keeps every frame.
- `view_facts`, `motion_facts`, `path_facts` and `step_facts` compute the values of V2 and V7, V3, V4 and V5
  from a replay. Each is cached, and a test makes **one check per replay** with the worst value in its text:
  a check per frame costs seconds in message formatting.

Rules for a suite of the camera, beyond section 10.5:

1. **The model is stepped directly.** No test waits for a rendered frame or reads a clock; a frame interval
   is a number that the test chooses. The node is used only where the criterion needs the scene (V6, and
   the comparison of `ViewProjection` with the engine).
2. **Jolt sees a new static body only after physics frames have passed.** A suite that builds colliders
   awaits `scene_tree().physics_frame` twice before its first query (`PHYSICS_FRAMES` of
   `test_camera_avoidance.gd`; with that wait the suite passed in its first run).
3. **A value of the camera has four places**: the script default, `resources/camera/follow_camera_config.tres`,
   the table of `tests/data/test_camera_defaults.gd` and the table of TD-038 item 8. A change of one of the
   four pack values that leaves a range of MASTER 6 needs a new entry in the technical plan with captures
   (`docs/plans/PHASE_01.md` section 4.3).
4. **The aspect ratio of the measurements is 16:9** (`Kit.ASPECT`). The field of view is the vertical one, so
   a narrower window shows less to the sides (KI-047).

### 11.3 Captures of the follow camera

The capture fixture `scenes/capture/camera_capture.tscn` (`scripts/capture/camera_capture.gd`; TD-014,
TD-038) builds the real shell with the real race screen and plays four recorded scripts in it (`clean_01`,
`recovery_minor`, `recovery_major`, `recovery_fall`, and `clean_01` once more with the reduced-motion flag of
the context). It works as the fixture of section 10.3 does: a first pass finds the tick of every shot by a
fixed rule, then the fixture advances the driver of the screen one tick per call, hands the tick interval to
`RaceScreen.refresh_view`, so that the camera lives through the same time as the race, checks the state that
is drawn, measures where the racer and the horizon lie in the picture (`ViewProjection` on the real camera
node), waits two frames and saves the image.

| Argument | Effect |
|---|---|
| `--out-dir=res://<folder>` | Required. Folder of the single captures and the contact sheets, inside the project, without `..`; created if missing |
| `--cmp-dir=res://<folder>` | Required. Folder of the comparison, by the same rules |
| `--commit=<text>` | The commit that the label of the comparison names (`docs/VISUAL_REFERENCE_MAP.md` section 4.5); default `unknown`. A worker passes the HEAD of its session, with `+uncommitted` while its files are not committed |
| `--log=res://<file>` | A text file that receives every line of the run. The 34 `CAMERA_CAPTURE_SHOT` lines then go to the file only. A path outside the project or with `..` is refused and never opened |

- **What it saves, per size:** ten single captures (`k01` running, `k02` jump apex, `k03` slide, `k04`
  middle of a lane change, `k05` minor recovery, `k12` the first tick of the major hit, `k06` the middle of
  the major recovery, `k07` the last frame before a fall puts the racer back, `k08` the respawn, `k09` the
  jump apex with reduced motion), two contact sheets of twelve frames (`k10` a jump, every 6 ticks; `k11` a
  lane change, every 4 ticks) and one comparison. Files: `<id>_follow-camera_<state>_<width>x<height>.png`,
  the sheets with `_sheet`, the comparison `cmp_k01_17-live-race_<width>x<height>.png`. A second run into
  the same folders overwrites them.
- **The comparison** puts `k01` beside `Fourward_Development_Pack_V5_3/references/approved_pitch/17_live_race.png`
  with the labels of `docs/VISUAL_REFERENCE_MAP.md` section 4.5, and below them the same two pictures with
  the horizon line and a box around the athlete. It compares **framing only** (where the racer stands, where
  the horizon lies, how much of the way ahead is seen) and says so in its header; the in-engine content is
  greybox. The marks of the reference are read by eye (constants `REFERENCE_ATHLETE` and
  `REFERENCE_HORIZON_Y`); the marks of the capture are computed. The fixture only reads the reference file.
- **Lines:** `CAMERA_CAPTURE_SHOT id=... state=... frame=... script=... tick=... cut=... camera_lateral=...
  lift=... share=... racer_x=... racer_y=... feet_y=... horizon_y=... check=<ok|failed> file=...` per frame,
  `CAMERA_CAPTURE_SHEET` per contact sheet, `CAMERA_CAPTURE_COMPARISON`, and `CAMERA_CAPTURE_RESULT ...` as
  the last line. Wrong arguments: `CAMERA_CAPTURE_FAILED <reasons>`, exit code 1. A shot whose state the
  race never shows, a state check that fails, a wrong number of cut frames on the way to a shot (one before
  `k08`, none before any other) and a file that is not saved each make the exit code 1.
- **Every image carries a label** that says that it shows temporary greybox stand-ins (`TEMPORARY GREYBOX:
  stand-in racer and course blocks | not production art | ...`). Such captures are valid for mechanics gates
  only (13 section 3; `docs/VISUAL_REFERENCE_MAP.md` section 4.7). Nothing of them is final art. Since task
  `01-placeholder-racer-rig` the label begins `TEMPORARY ASSET: placeholder racer and greybox course blocks`
  (section 12).
- A headless run checks the states and saves no image (`file=skipped-headless`); its window is 64x64, so its
  x shares are those of a square picture. The suite `tests/capture/test_camera_capture.gd` uses that: the
  plan holds the states that the task asks for at the ticks that `CAPTURES.md` names, every state check
  holds, and wrong arguments end the fixture with exit code 1. It is never a capture.
- Run the command once per size, then **open every file and describe what it shows** in `CAPTURES.md` of
  the evidence folder, by `docs/VISUAL_REFERENCE_MAP.md` section 4.6 with the camera values. The pattern is
  `development/autonomy/evidence/01-follow-camera/CAPTURES.md`. Opening the files of that task found two
  things that no test shows (KI-051, KI-052), two layout defects of the comparison and one label that was
  cut off at the right edge.
- The rendered command needs an unlocked desktop (section 10.2 rule 3).

### 11.4 What these suites and commands do not show

- How the camera feels to a person, at any frame rate: no worker has watched it move.
- The camera on a curve or a branch (Phase 03), with a boost field of view or shake (Phase 02), and as a
  presentation camera (Phase 09).
- V2 and V7 at another aspect ratio than 16:9 (KI-047).
- The avoidance on scenery of the real map: on the greybox course no collider ever reaches the line between
  racer and camera, so the avoidance acts in the fixtures of its suite only. Its pull-in is a step (KI-048).
- A safe placement after a major hit on the greybox course itself (KI-050), and whether something stands
  between the camera and the racer: V5 asks that the racer is inside the viewport, not that it is visible
  (KI-051, KI-052).
- The camera in an exported build.

## 12. The placeholder racer: generator, import, clip choice and captures (from task `01-placeholder-racer-rig`)

_Added by task `01-placeholder-racer-rig` on 2026-12-24. Decisions: `docs/TECHNICAL_PLAN.md` TD-039 and
A-050. The outputs are in `development/autonomy/evidence/01-placeholder-racer-rig/COMMANDS.md`, called **RIG**
here. Everything was run with Blender 5.3.0 and the editor binary; nothing of it is verified in an exported
build. The model is temporary (08 section 7; MASTER 1A): it is not the art of Phase 07._

### 12.1 Commands

| Purpose | Command | Result |
|---|---|---|
| Build the asset again from its script | `tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py` | Overwrites `assets/characters/placeholder_racer.glb` and `asset_sources/characters/placeholder_racer/placeholder_racer_report.json`. Prints `RACER_GEN` lines (the counts, every clip, the SHA-256 of the file) and `RACER_GEN_OK`; exit code 0. Two runs gave the same SHA-256 (RIG 3.1, 3.2). The wrapper adds `--background --factory-startup` |
| Import after a change of the asset or of its `.import` file | `tools/dev/import` | Exit code 0 without an error line. An edited `.import` file triggers a re-import of the `.glb` (RIG 3.5); afterwards `git status` must list only the expected files |
| The suites of the racer | `tools/dev/run_tests -- --filter=racers/` | 4 suites, 23 tests, about 3.5 seconds (RIG 3.6). One `ERROR:` block of the fallback test is intended and consumed (section 12.2) |
| Captures of the placeholder racer (section 12.3) | `tools/dev/capture res://scenes/capture/racer_capture.tscn --resolution <1920x1080\|1280x720> -- --out-dir=res://development/autonomy/evidence/<task-id>/captures --log=res://development/autonomy/evidence/<task-id>/racer_capture_<width>x<height>.log` | A few seconds. `RACER_CAPTURE_MODEL ...`, 14 `RACER_CAPTURE_SHOT` lines and `RACER_CAPTURE_RESULT shots=14 saved=14 failed_checks=0 size=<w>x<h> ...`; exit code 0 only if every check held and every file was saved (RIG 4.4) |
| The ten rendered finishes after a change of the racer or of the race screen | The command of section 10.1, then a copy of the comparison tool in the evidence folder of the task | Section 10.2. The racer visual writes no state, so finish tick, fraction and hashes must be those of the headless log |

### 12.2 The suites

| Suite, tests | What it proves |
|---|---|
| `tests/racers/test_placeholder_racer_asset.gd`, 4 | The resource that the editor import made of the `.glb`: the file is under 25 MB and its size and SHA-256 equal the report of the generator (so the file in the tree is the generator's output); one `Skeleton3D` with the 15 bones in order and their parents; one skinned `MeshInstance3D` bound to that skeleton, a skin of 15 binds, bone indices and weights on every surface, the surface and triangle counts of the report, the materials `accent`, `dark`, `skin`, `boot`, and a rest pose on the ground, 1.8 m high and at most 0.6 m wide; one `AnimationPlayer` with the nine clips by name, each longer than zero and as long as the report says, looped exactly where the import settings loop it, and every track driving a bone of that skeleton |
| `tests/racers/test_racer_clip_selector.gd`, 8 | `RacerClipSelector` on hand-made states, one rule after another (idle and run with the distance, jump and fall in the air, land for its length and `reset`, slide before a minor hit, crash then recover and the wait after a fall, a missing clip), and on the states of real races stepped with the recorded scripts: `clean_01` (lane changes, jumps, a slide) and the scripts of a minor hit, a major hit and a fall with its respawn. The clip of every tick is checked against the rules, every time lies inside its clip, `recover` ends with the recovery, and the order of the clips of each recovery is asserted (`stumble`; `crash` then `recover`; `fall` then `recover`; `run` before and after) |
| `tests/racers/test_racer_visual.gd`, 6 | `RacerVisual`: the model is drawn and the box hidden, at the drawn state; the skeleton holds the chosen clip sampled at its time; four variants share one mesh, one skin and one animation library (resource identities) and differ in the albedo colour of the accent material alone; a second `configure` keeps one model; with a model path that does not exist the box stays and the reason is logged (the one intended `ERROR:` block, taken by `take_engine_errors`); drawing leaves the canonical bytes of both states unchanged |
| `tests/capture/test_racer_capture.gd`, 2 | The capture fixture of section 12.3, embedded and headless: every shot is posed and checked, the race shot is reached at tick 240, and wrong arguments end the fixture with exit code 1 |
| `tests/racers/test_racer_effects.gd`, 3 (task `02-flow-hud-feedback`, TD-053) | `RacerEffectsModel` and `RacerEffects` with the data `assets/effects/racer_effects.tres`: over 60 s of drawn time (3,600 frames) of a race of the skilled script on the greybox course, with the meter filled through the test entry point at race second 30 and an Overdrive started, each effect (sparks, pips, trail, accent band) stays at or below its cap in every frame, and the line `RACER_EFFECTS_CAPS` records the most of each against its cap; the colour and shape of sparks and pips follow the chain charge of `PowerstepState` (tiers 1 to 3, blue, purple, gold) and the trail its source (an Overdrive before a boost before a mini-turbo; a skid by its tier); with reduced effects, also in long and irregular frames, there is no trail and no accent, the sparks stay at or below the reduced cap and the three pips stay |
| `tests/app/test_race_screen.gd` (in `test_the_racer_and_the_camera_are_drawn_between_the_last_two_ticks`) | The race screen draws the rigged racer: `get_racer()` and `get_racer_visual()` give one object, its model is shown, its variant is the slot of the racer and the clip of the running racer is `run` |
| `tests/architecture`: `test_layer_rules.gd` and `test_architecture_scan.gd`, one test each | R6 for `scripts/racers`: no assignment to a field of the simulation state and no call of a state-writing method (`docs/ARCHITECTURE.md` section 3.3); the scan is proven on the fixture tree `tests/architecture/fixtures/r6_state_writes` |

Rules, beyond section 10.5:

1. **The pose is set, never played.** A test that checks a pose sets it through `RacerVisual.pose` or the
   player in manual mode and compares the skeleton with the clip sampled at the time; no test waits for an
   animation to advance.
2. **A clip that does not loop finishes when it is sought to its end.** The player then reports no current
   animation, while the skeleton keeps the end pose (RIG 4.3). A check therefore reads the skeleton, not
   `current_animation`.
3. **The counts have two places**: the report of the generator and the imported resource. A change of the
   generator changes the report in the same run, and the asset suite compares the two; a count is never
   typed into a test by hand.

### 12.3 Captures of the placeholder racer

The capture fixture `scenes/capture/racer_capture.tscn` (`scripts/capture/racer_capture.gd`; TD-014, TD-039)
shows the model through the real component `RacerVisual`. The first thirteen shots stand in a studio of the
fixture (a ground plane, two lights, a plain background, cameras with fixed values); the pose is a clip at a
fixed share of its length, chosen at a key of the generator. The last shot replaces the studio by the real
shell and race screen, plays the recorded script `clean_01` tick by tick to the first tick at which the
racer runs on the ground at speed after the countdown (tick 240 at 60 ticks per second) and draws it with
the follow camera; there the clip is the one that the selector chooses from the state.

| Argument | Effect |
|---|---|
| `--out-dir=res://<folder>` | Required. Folder of the PNG files, inside the project, without `..`; created if missing |
| `--log=res://<file>` | A text file that receives every line of the run |

- **What it saves, per size:** `r01` front, `r02` side and `r03` rear (orthographic, `idle` at its start),
  `r04` to `r12` one key pose of each clip (`idle`, `run`, `jump`, `fall`, `land`, `slide`, `stumble`,
  `crash`, `recover`, three-quarter view), `r13` the four colour variants side by side and `r14` the rear
  view in the race. Files: `<id>_placeholder-racer_<state>_<width>x<height>.png`; a second run into the
  same folder overwrites them.
- **Every image carries a label** (`TEMPORARY ASSET: placeholder racer of task 01-placeholder-racer-rig |
  not production art, not an athlete of Phase 07 | ...`). Such captures are valid for mechanics gates only
  (13 section 3; `docs/VISUAL_REFERENCE_MAP.md` section 4.7). The model is not compared with the pitch.
- **Checks:** every shot checks that the skeleton holds the clip sampled at its time (rotations by a dot
  product of at least 0.99999, the position of the hips within 0.1 mm), that the model is shown and that
  the variants share their resources; the race shot also checks the state that it draws. A failed check or
  a file that is not saved makes the exit code 1.
- A headless run poses and checks every shot and saves no image; `tests/capture/test_racer_capture.gd`
  uses that. It is never a capture.
- Run the command once per size, then **open every file and describe what it shows** in `CAPTURES.md` of
  the evidence folder, by `docs/VISUAL_REFERENCE_MAP.md` section 4.6. The pattern is
  `development/autonomy/evidence/01-placeholder-racer-rig/CAPTURES.md`.
- The rendered command needs an unlocked desktop (section 10.2 rule 3).

### 12.4 What these suites and commands do not show

- How the clips look in motion to a person: the captures are still poses, and the poses do not blend, so a
  change of clip is a cut of the pose (TD-039, consequences).
- The cost of the skinned figure in a frame: the benchmark tasks of Phase 01 measure it.
- The import of textures, LODs and extracted materials (KI-055): the placeholder has none.
- The four variants in one race: the race of Phase 01 has one racer; the variants exist in `r13` and in
  `tests/racers/test_racer_visual.gd`.
- The racer in an exported build.

## 13. The HUD shell: theme, view models, layout and captures (from task `01-hud-shell`)

_Added by task `01-hud-shell` on 2026-12-24. Decision: `docs/TECHNICAL_PLAN.md` TD-040. The outputs are in
`development/autonomy/evidence/01-hud-shell/COMMANDS.md`, called **HUD** here, and the record of the captures
in `CAPTURES.md` of the same folder. The HUD is the shell of capture C05 (08 sections 5 and 7): the engine
font stands in for the licensed type (KI-008), there are no portraits (Phase 07), FLOW shows its empty state
(Phase 02) and the module slot is hidden (Phase 06). It is not final HUD art (Phase 09)._

### 13.1 Commands

| Purpose | Command | Result |
|---|---|---|
| The suites of the HUD | `tools/dev/run_tests -- --filter=tests/ui` | 3 suites, 19 tests, about 3.5 seconds of which about 2.7 s are the fixed cost of a filtered run (HUD 2.3, 3.3) |
| The capture fixture, headless | `tools/dev/run_tests -- --filter=tests/capture/test_hud_capture` | 1 suite, 3 tests, about 3.6 seconds (HUD 3.2) |
| Captures of the HUD (section 13.3) | `tools/dev/capture res://scenes/capture/hud_capture.tscn --resolution <1920x1080\|1280x720\|2560x1080> -- --out-dir=res://development/autonomy/evidence/<task-id>/captures --cmp-dir=res://development/autonomy/evidence/<task-id>/comparisons --commit=<short commit> --log=res://development/autonomy/evidence/<task-id>/hud_capture_<width>x<height>.log` | Nine `HUD_CAPTURE_SHOT` lines, at a 16:9 size three `HUD_CAPTURE_COMPARISON` lines (none at an ultrawide size), and `HUD_CAPTURE_RESULT shots=9 comparisons=3 saved=12 of=12 failed_checks=0 size=<w>x<h> canvas=<w>x<h> ...`; exit code 0 only if every check held and every file was saved (HUD 3.3) |
| The ten rendered finishes with the HUD visible | The command of section 10.1, then a copy of the comparison tool in the evidence folder of the task | Section 10.2. The HUD only reads the state, so finish tick, fraction and hashes must be those of the headless log (HUD 3.4) |

### 13.2 The suites

| Suite, tests | What it proves |
|---|---|
| `tests/ui/test_ui_theme.gd`, 5 | The one Theme `resources/ui/fourward_theme.tres`: the nine colours of 08 section 3 by name (ink, panel, white, secondary, pink, cyan, purple, yellow, red) with their hex values, the 32 px margin and the spacing 8 / 16 / 24 at 1080p; the type scale (a bold italic display font and a plain font from the engine font, the sizes of each Label variation); the slanted dark panels with thin accent edges, each slant kept inside its rect; the texts come from the catalogue `resources/ui/ui_text_en.tres` through the TranslationServer; **no script of `scripts/ui` and no scene of `scenes/ui` holds a colour literal** (a pattern scan; athlete colours come as data from the roster) |
| `tests/ui/test_hud_view_model.gd`, 7 | `HudFormat` and the view models on hand-made `RaceState` copies: the rank text 1ST, 2ND, 3RD, 4TH with ` / <count>` for one to four racers; each group signals only when one of its values changed; the time `mm:ss.mmm` from ticks at 60 and at 120 ticks per second; 12 m/s gives 43 and 18 m/s gives 65; the progress is the stage progress of the real course; the countdown 3, 2, 1, GO follows the countdown ticks and clears after GO; the race label reads RACE and the end comes from confirmed events (its eighth test, the FLOW model without a source, was replaced by `test_flow_view_model.gd` in task `02-flow-hud-feedback`) |
| `tests/ui/test_flow_view_model.gd`, 3 (task `02-flow-hud-feedback`, TD-054) | `FlowViewModel` headless on copies of the states of real races at 60 and at 120 ticks per second: the value, the lit segments (10, with the READY mark after the fourth), READY at 40 and not at 39, OVERDRIVE READY at 100, the combo count and tier (the multiplier of 01), a running boost and Overdrive follow the scripted sequences, and the panel never shows a value that the state does not hold; the empty state lasts until the first grant of the local racer of this race (a grant of another racer or another race does not end it) |
| `tests/ui/test_flow_hud.gd`, 3 (task `02-flow-hud-feedback`) | **Over 600 frames with grants, boosts and an Overdrive the instance ids of every HUD node stay the same, and a text or value is assigned only in a frame in which its source changed** (`FLOW_HUD_ASSIGNMENTS`); the widest content of the FLOW panel (meter 100, combo 199) fits its width (`FLOW_HUD_WIDEST`). Each callout (PERFECT DODGE, PERFECT SLIDE, TRICK, CLEAN LANDING, GOLD STEP) appears only for its confirmed event, never for a refused grant, shows the FLOW paid in its tick, is gone after `HudConfig.callout_seconds`, and lies outside the centre region x 0.25 to 0.75, y 0.20 to 0.80 and inside the margin at 1920x1080, 1280x720 and 2560x1080; each kind has its own shape and label as well as its colour. In the first 1,500 ticks of a race of the skilled script (one racer, with one grant submitted twice through the test entry point, so that a refusal occurs), callouts come exactly in the ticks of confirmed events and never in the tick of a refusal alone |
| `tests/ui/test_hud_feedback.gd`, 5 (task `02-flow-hud-feedback`, TD-052 and TD-053) | `OffscreenIndicators` on a sweep of rival places: a placement is shown exactly when the rival is outside the view. The markers show the rivals outside in their athlete colours with their names, inside the margin, clear of the corner panels and apart from each other (three rivals behind the camera at nearly one place), at three window sizes, with no assignment when nothing changed. The speed lines run with a boost, stay at their cap and outside the centre at three sizes; the Overdrive flash is brief and only for the start of an Overdrive of the local racer; reduced effects and reduced motion each take the lines and the flash away; the tunables of `HudConfig` are data and checked by `problems()` |
| `tests/ui/test_race_hud.gd`, 6 | The HUD scene on its own at the canvas sizes of 1920x1080, 1280x720 and 2560x1080 by the stretch rule: rank top left, race and time top right, FLOW bottom left, speed bottom right, each 32 px from its edges; the rank panel 15 to 20 % of a 16:9 width; no overlap and nothing in the centre region x 0.25 to 0.75, y 0.20 to 0.80 except the countdown; a 24-character name and four names fit. Rows in the order of `RaceState.ranking` with the local row lit, for one to four racers. A rank swap reorders the rows on its tick and slides them in at most 250 ms (at once with reduced motion). No text says LAP, the module slot is hidden, the FLOW panel shows its empty state before the first grant (since task `02-flow-hud-feedback` it is bound to the FLOW state, `test_flow_view_model.gd` and `test_flow_hud.gd`). The components take colours, fonts and panels from the theme. **Over 600 frames of a real four-racer race the instance ids of every HUD node stay the same, and a text or value is assigned only in a frame in which its source changed** (assignment counts) |
| `tests/capture/test_hud_capture.gd`, 3 | The capture fixture of section 13.3, embedded and headless with two shots (`--shots=`): each shot is reached at its tick and its checks hold; the live-race picture is found on pitch page 2; wrong arguments end the fixture with exit code 1 |
| `tests/app/test_race_screen.gd` (`test_the_screen_shows_the_hud_of_its_race_from_its_first_tick`) | The race screen shows the HUD from the first tick of its race, bound to the state of the driver |

Rules, beyond section 10.5:

1. **The HUD is tested on its own scene** with hand-made states, or with a `RaceSimulation` stepped by the
   recorded scripts, wherever it can be. Of the HUD tests, only the one of `tests/app/test_race_screen.gd`
   and the capture suite build the full shell (which loads the racer `.glb`), to keep the default run under
   60 s.
2. **No colour literal in the HUD.** A colour comes from the theme by name or, for an athlete, from the
   roster resource as data. The scan of `test_ui_theme.gd` reads every `.gd` and `.tscn` file of
   `scripts/ui` and `scenes/ui` and fails on a colour constructor (`Color(`, `Color8(`), a named colour
   (`Color.RED`), a conversion (`Color.html`, `Color.hex`, `Color.from_...`) or a quoted hex colour text;
   it proves on five samples that it finds each form.
3. **A value is set only when its source changed.** Every component counts its assignments; a new
   component counts too, and the 600-frame test covers it.

### 13.3 Captures of the HUD

The capture fixture `scenes/capture/hud_capture.tscn` (`scripts/capture/hud_capture.gd`; TD-014, TD-040)
starts the real shell, runs five races on the greybox course with the recorded scripts of their slots (no
AI) and stops each at the tick that a rule finds in a first pass of the same race: countdown value, race
time, first change of the local place, middle of the local major recovery, end of the race. The races
(`PASSES`): one racer; two racers; four racers with ECHO as the local racer (as
`docs/VISUAL_REFERENCE_MAP.md` section 4.2 asks for the comparison); the same with a 24-character name; four
racers with a major recovery of the local racer.

| Argument | Effect |
|---|---|
| `--out-dir=res://<folder>` | Required. Folder of the captures, inside the project, without `..`; created if missing |
| `--cmp-dir=res://<folder>` | Required. Folder of the comparison sheets, the same rules |
| `--commit=<text>` | The commit drawn in the labels (default `unknown`) |
| `--log=res://<file>` | A text file that receives every line of the run |
| `--shots=<state>,<state>` | Only these shots (the test uses it); an unknown state is refused |

- **What it saves, per size:** `c04_race-hud_<state>_<w>x<h>.png` for `countdown-3` and `go`, and
  `c05_race-hud_<state>_<w>x<h>.png` for `one-racer`, `two-racers`, `four-racers-before-swap`,
  `four-racers-after-swap`, `long-name`, `recovery-major` and `finish`; at an ultrawide size the names start
  with `uw_` (`docs/VISUAL_REFERENCE_MAP.md` section 4.3). At a 16:9 size the shot `four-racers-after-swap`
  is also placed beside `17_live_race.png`, `page-02.png` and `page-06.png` (only the live-race picture of a
  page, found by its border) in `cmp_c05_<reference>_<w>x<h>.png`, with the labels of section 4.5 and the
  known differences with their owning phases.
- **Every image carries a label** (`IN-ENGINE | TEMPORARY ASSETS: ... | not production art` and the task,
  capture id, state, commit, size, seed, tick and scripts). Such captures are valid for the shell only.
- **Checks of every shot:** the tick and its rule; rank text, row order, row places, the lit local row and
  the row names against the HUD roster; race label, time (the local finish time once finished), progress,
  speed and countdown against the state; the end panel only when the race ended; the module slot hidden and
  FLOW empty; each panel in its corner with the 32 px margin, no overlap and nothing in the centre region
  except the countdown. The record also holds the panel rects and the smallest text size on the window. A
  failed check or a file that is not saved makes the exit code 1.
- A headless run checks the shots and saves no image; `tests/capture/test_hud_capture.gd` uses that. It is
  never a capture.
- Run the command once per size, then **open every file and describe what it shows** in `CAPTURES.md` of
  the evidence folder, by `docs/VISUAL_REFERENCE_MAP.md` section 4.6. The pattern is
  `development/autonomy/evidence/01-hud-shell/CAPTURES.md`.
- The rendered command needs an unlocked desktop (section 10.2 rule 3).

**Captures of the FLOW feedback (task `02-flow-hud-feedback`).** The fixture `scenes/capture/flow_capture.tscn`
(`scripts/capture/flow_capture.gd`, which extends the HUD fixture and takes the same arguments) plays five races
(`FLOW_PASSES`: the skilled script on the greybox course; the same twice with 3 x 40 FLOW handed to the economy at
race second 30, with reduced effects off and on; the chain course of the Powerstep tests through
`GameManager.course_override`, with reduced effects off and on) and saves the 15 shots of `FLOW_SHOTS` (C05, C06,
C07: the FLOW panel empty, below 40, READY, a running boost, each callout, the tiers 1 and 2, the Gold Step,
OVERDRIVE READY, a running Overdrive, reduced effects on and off) and the six sheets of `FLOW_COMPARISONS`; its lines
start with `FLOW_CAPTURE_SHOT`, `FLOW_CAPTURE_COMPARISON`, `FLOW_CAPTURE_RESULT` and `FLOW_CAPTURE_FAILED`. Rendered:
`tools/dev/capture res://scenes/capture/flow_capture.tscn --resolution 1920x1080 -- --out-dir=res://<folder>
--cmp-dir=res://<folder> --commit=<text> --log=res://<file>` (and `1280x720`). `tests/capture/test_flow_capture.gd`
checks the shots and the arguments in the default run; its whole headless run of the fixture (about 5 s) is a test
of the long run (`tools/dev/run_tests -- --long`, section 5).

### 13.4 What these suites and commands do not show

- Whether the HUD reads well to a person at speed, and its final look: the captures are judged by a
  reviewer, and the final HUD art is Phase 09.
- FLOW values, the module icon and cooldown, callouts, captions, opponent markers and the standings on Tab:
  they have no source before their phases.
- The licensed display type (KI-008) and text in other languages: only the English catalogue exists.
- Rivals drawn in the world: the race screen draws the shown racer only; the rivals are ranked from their
  recorded scripts.
- The HUD in an exported build, and its cost in a frame (the HUD changes no rendering budget measured so
  far; Phase 09 pairs the final comparison with a frame-time report).

## 14. The latency instrument and the state read-out (from task `01-input-latency-tick-rate`)

_Added by task `01-input-latency-tick-rate` on 2026-12-24. Decisions: `docs/TECHNICAL_PLAN.md` TD-041 (the
tick rate) and TD-042 (an exported build is started through the boot hand-over). The instrument and its
arguments are `docs/BENCHMARKING.md` section 15. The outputs are in
`development/autonomy/evidence/01-input-latency-tick-rate/COMMANDS.md`, called **LT** here, and the results
in `latency/INDEX.md` of the same folder._

### 14.1 Commands

| Purpose | Command | Result |
|---|---|---|
| The suites of the benchmark folder, with the three of the instrument | `tools/dev/run_tests -- --filter=tests/benchmark` | 9 suites, 87 tests, about 5 seconds (LT 7) |
| The boot targets | `tools/dev/run_tests -- --filter=tests/boot` | 1 suite, 17 tests (LT 3) |
| A latency run on the editor binary | `tools/dev/godot --resolution 1920x1080 -- --run=latency --tick-rate=<60\|120> --fps-cap=<120\|60\|0> --max-seconds=560 --label=<label> --out=res://<folder>/<file>.json` | One `LATENCY_RESULT valid=<true\|false> build=editor ...` line, exit code 0 when the result is written; three to five minutes for 300 presses (LT 4 to 6) |
| A latency run on an exported build | `tools/dev/run_build builds/<name>/<name>.exe --resolution 1920x1080 -- --run=latency <the same arguments> --out=results/<file>.json` | The same line with `build=export_release`; the file lies in `builds/<name>/results/` and is copied byte for byte (LT 8) |
| The cost mode | Either command with `--mode=cost --cost-frames=<n>` | One `LATENCY_RESULT ... mode=cost ...` line (LT 8.5) |

Rendered runs only, on an unlocked desktop (section 10.2 rule 3); a headless run is never a measurement. No
other process of the task runs during a rendered run, and nothing is started in the window meanwhile: a
loss of the window focus makes the result invalid.

### 14.2 The suites

| Suite, tests | What it proves |
|---|---|
| `tests/benchmark/test_latency_args.gd`, 5 | Every argument of `LatencyArgs` (`docs/BENCHMARKING.md` section 15.2): the defaults, the values read, the limits, and each refused, repeated, unknown or malformed form with its reason |
| `tests/benchmark/test_latency_stats.gd`, 7 | `LatencyStats`: nearest-rank statistics in milliseconds (`docs/BENCHMARKING.md` section 3.2), the five stages of a sample, completeness, the L2 reason of a sample and the L3 verdict at 33.3 ms |
| `tests/benchmark/test_latency_probe.gd`, 3 | `LatencyProbe.action_started` for each action, the nearest rank of `LatencyCost.summarize`, and the result line |
| `tests/boot/test_boot_scene.gd` (two of its 17 tests) | The target `latency`: the rate of the argument reaches the race, the data file keeps its rate, no debug module is loaded and the frame cap is put back; a refused argument comes back as `LATENCY_ERROR` with exit code 1 |
| `tests/debug/test_state_readout.gd`, 1 | The read-out of the debug module, reached through the real shell with the debug-build check injected and through `call` only (rule R9): it starts hidden; it lists every duration tunable of 01 in seconds and in the effective ticks of the active rate, also at the other rate; it shows the frame statistics; three refreshes leave the state hash and the tick count unchanged; a shell that is not a debug build has no module and so no read-out |
| `tests/data/test_simulation_defaults.gd` | The rate of the data file and of the script default is 60, and the row cites TD-041 item 1 |

### 14.3 What these suites and commands do not show

- **Device, operating system and display latency, and how the response feels to a person** (KI-007). The
  end point of a measured sample is the end of drawing on the CPU side, not the picture on the screen.
- That `Input.parse_input_event` may be called from a second thread is a logged experiment of the pinned
  engine (LT section 2), not a suite; the instrument relies on it and the result files show it held in
  every run (no press lost, doubled or stray).
- The measured numbers themselves: every value comes from a rendered run, none from a suite.
- The read-out in an exported build: a release build loads no debug module (TD-014), as the hand-over check
  of the race in the exported build shows (LT 9).

## 15. The per-race record and the Phase 01 budget file (from task `01-performance-baseline`)

_Added by task `01-performance-baseline` on 2026-12-25. The record and the file are `docs/BENCHMARKING.md`
sections 16.11 and 16.12; the budgets are `docs/PERFORMANCE_BUDGETS.md` section 8 and the measurements
`docs/PERFORMANCE_REPORT.md` entry 2. The outputs are in **PB** (section 1 above)._

| Suite, tests | What it proves |
|---|---|
| `tests/benchmark/test_bench_races.gd`, 3 | `BenchRecorder.races_record` on frames and snapshots fed with the suite's own times, every expected number written out by hand: frames and snapshots belong to the race noted before them, the start window is the first 1.0 s of a race, a race that began before the measured interval is not complete, and a run without a race has no record |
| `tests/benchmark/test_bench_budget_phase01.gd`, 4 | The form of `resources/benchmark/budget_phase01_stress_corridor.json`: it loads and is marked provisional; it limits the rows of the Phase 00 file in their order with upper limits only, and the Phase 00 file keeps its 17 limits; the frame-time limit is one half of 8.33 ms and every other limit is a whole count; a result is checked against every limit |

Both run in the default run and with `tools/dev/run_tests -- --filter=tests/benchmark` (12 suites, 106 tests,
about 6 seconds; PB section 7.1).

What these suites do not show: the values of the budget file, which come from logged runs and which the
task's evidence script `check_runs.gd` compares with the result files (`BUDGET_FILE_CHECK`, PB section 7.2),
and any measured number, which comes from rendered runs of an exported build only.

## 16. The feedback cues: suite and report tool (from task `02-flow-audio-cues`)

_Added by task `02-flow-audio-cues` on 2026-12-26. Decision: `docs/TECHNICAL_PLAN.md` TD-056; the module is
`docs/ARCHITECTURE.md` section 5, row "Audio". The outputs are in **FAC**._

| Tool or suite | Command | Result |
|---|---|---|
| `tests/audio/test_audio_cues.gd` (7 tests) | `tools/dev/run_tests -- --filter=tests/audio` | Headless, on an `AudioManager` in the tree with the data of `resources/audio/feedback_cues.tres` and a `RaceEventBus`: the data has no problem and holds every listed cue; every stream is 16-bit mono without a loop at the rate of the data, with the length of its notes and a peak below full scale (at most `AudioCue.PEAK_MAX`, 0.9); a second generation of three streams gives the same bytes and another noise seed other bytes; a cap of 0 or a flat combo pitch is refused. Every listed confirmed event of the local racer plays its cue exactly once (perfect dodge, perfect slide, trick, clean landing, Powerstep, Hyperstep, Gold Step, cashout, combo tier 1, boost, Overdrive, a minor and a major hit), READY and OVERDRIVE READY come once each from state copies whose FLOW crosses 40 and 100, and nothing plays for other types, another racer, another race, a prediction or the state of another race. A real refused grant (the same reward key twice through `RaceSimulation.submit_skill_event`) and repeated or older event ids play nothing. The combo ratios rise strictly, the streams of tiers 1 to 5 cross zero strictly more often, a climbing combo plays each tier once in order, and after a crash or the end of the grace it begins at tier 1. Every stream has its own bytes, and Powerstep, Hyperstep and Gold Step have one, two and four notes. Under 100 skill events in one tick the playing voices never exceed the cap; a hit plays in a pool full of skill cues at its own volume, no voice is ducked, a skill cue is dropped rather than take the voice of a hit, and every voice is free once its cue played out. The skilled script of G2 at 60 ticks per second with the manager on the bus of its events and the state copy of every tick gives the finish tick, the hash at the finish and the digest of the hash samples of `PINS` in `tests/flow/test_skilled_vs_safe.gd` (the race without audio), and its 11 dodges, 10 slides, trick and landing play their cues once each. About 0.5 s in the default run (FAC) |
| `tests/data/test_audio_cue_defaults.gd` (2 tests) | `tools/dev/run_tests -- --filter=tests/data/test_audio_cue_defaults` | The data file holds the plan values of TD-056 item 6 (`sample_rate` 44100, `voice_cap` 8, `bus` `Master`, the five combo ratios, each 0, 2, 4, 5 or 7 semitones above tier 1 within 1e-12), writes each of them explicitly and cites a fragment that stands in the technical plan (the helper `default_table.gd` of section 9.4); every listed cue is in the data in the order of `AudioCueSet.REQUIRED_CUES`, names its event, and has the priority of TD-056 (`hit` HAZARD, `ready` and `overdrive_ready` ALERT, every other cue SKILL) |
| The report of the cues | `tools/dev/godot --headless -s res://tests/audio/cue_report.gd` (no arguments; it writes no file) | Makes the bank twice in its process and prints one Markdown row per stream: key, event, priority, seconds, samples, sample rate, peak as a share and in dBFS, the level with the volume of the player, the SHA-256 of the first build and whether the second build is equal; then `CUE_SET streams=<n> digest=<SHA-256 over the row hashes> build_usec_1=<n> build_usec_2=<n>` and `CUE_RESULT problems=<n>`. Exit code 0 only if the data has no problem, both builds are equal and every peak lies below full scale. Run it in two processes: equal digests are the two generations of `CUES.md` |

What the suite and the tool do not show: what a person hears, whether the levels are balanced against each other and
against the later music, and whether a cue is pleasant or clear in a race (KI-007). Headless runs use the dummy audio
driver: a player that "plays" there mixes nothing. The rendered scripted race of section 10.2 runs with the real
driver of the PC and logs its name (`audio_driver`), but its clean scripts begin no cue.

## 17. Track validation: the reachability checker, the guards and the guard tool (from task `03-traversal-validation`)

_Added by task `03-traversal-validation` on 2026-12-31. Decision: `docs/TECHNICAL_PLAN.md` TD-061; the rules and
how an author reads a refusal: `docs/TRACK_SEGMENT_GUIDE.md` section 10. **TV** is
`development/autonomy/evidence/03-traversal-validation/`._

| Tool or suite | Command | Result |
|---|---|---|
| The five suites of `tests/track_generation` (`test_traversal_reachability.gd`, `test_traversal_rules.gd`, `test_traversal_windows.gd`, `test_traversal_fixtures.gd`, `test_checkpoint_guards.gd`) | `tools/dev/run_tests -- --filter=track_generation` | Rules I1 to I7 and C1 to C7 of `docs/plans/PHASE_03.md` sections 4.2 and 4.3 on the Phase 03 course and each template alone at 60 and 120 ticks per second and 12 and 18 m/s (guide section 12 lists what each proves). They share one checker run and one rules run per configuration, made side by side once per process (`tests/track_generation/traversal_kit.gd`, `checked()` and `ruled()`): the first of the suites in a run pays for them (about 1.3 s) |
| The guard tool | `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://<file>.jsonl [--inject=gate_skip_connector,impossible_row] [--sequences=<n>] [--alone=<n>]` | One JSON line per check and configuration, then `TRAVERSAL_GUARDS_SUMMARY` with the verdict; each failing line is also printed as `TRAVERSAL_GUARDS_FAIL`. `--sequences` (default and gate 2,000) whole races per rate on the course, half at each speed, `--alone` (default 64) per configuration of each template alone. Exit 0 only if every line passes, 1 otherwise (fewer than 2,000 course sequences per rate fail by themselves), 2 for a wrong argument. About ten minutes on the 12 threads of the development machine, nearly all of it the C6 fuzz: it is not part of the default run. The gate run is `TV/traversal_guards.jsonl`, the run with both injections `TV/traversal_guards_injected.jsonl` |
| The time of each test of a suite (measuring tool, evidence only) | `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/<suite>.gd ...` | Runs the suites with the runner of the harness, quietly, and prints `CASE_TIME msec=<n> failures=<n> <test>` per test, slowest first, and `CASE_TIMES_SUMMARY run_msec=<n> failed=<n>` |

**Stepping races side by side** (`Kit.run_side_by_side(job, count)` of `tests/race/race_kit.gd`, KI-077 item 7).
It runs `job(index)` for `count` indices on the worker threads of the engine (`WorkerThreadPool.add_group_task`
with its default share of the threads, about 3 of 12 here: a group of high priority was slower, TV `COMMANDS.md`
section 8.3) and waits for all. Rules for a kit that uses it: every job owns its objects (its own
`RaceSimulation`, checker or fixture; nothing shared but read-only data that every job only reads); everything that
loads a file, every set-up and every check runs on the calling thread, before or after the jobs (a check inside a
job would report from a thread, and a first `load` there would race the master copies of the kits); a job only
steps and stores what it saw in its own entry of a list. Its gain depends on the machine (about a factor of 2
here), so a suite that uses it still has to fit on one thread.

What the suites and the tool do not show is KI-078: two base speeds and three sub-tick phases, the reachable set
by bounds (its argument tested on open ground), the C6 fuzz random and not exhaustive, and no person who played a
course that the checker accepts.
