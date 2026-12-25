# Commands and outputs of task 02-skilled-vs-safe

All commands from the repository root, through the wrappers of `tools/dev`. Outputs are copied from the
real runs (long outputs shortened to their result lines; nothing is invented).

## 1. Baseline before any change (session 1, HEAD aba8860)

`tools/dev/import` - exit 0; the scan and the editor layout finished (`[ DONE ] first_scan_filesystem`,
`[ DONE ] loading_editor_layout`), no `SCRIPT ERROR:` or `Parse Error:` line.

`tools/dev/run_tests` - exit 0:

```
TESTS_SLOWEST rank=1 msec=6361 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5160 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=59145 since_engine_start_msec=59339
TESTS_SUMMARY suites=107 tests=817 failed=0
```

**run_msec before the task: 59145** (0.86 s below the 60 s limit of plan section 3 item 5).

## 2. Recorded scripts can hold E (session 1)

Change: `scripts/race/race_input_script.gd` gains the hold lists `hold_from_seconds`, `hold_until_seconds`,
`hold_bits`, `hold_count()` and their problems; `scripts/race/input_script_player.gd` gains `held_at()` and
writes the held bits into `InputFrame.held` (bits down from the tick of the start up to, not including, the
tick of the end; pressed in the first tick, as `RaceInputSampler` gives a key that goes down; a hold inside one
tick is a press shorter than one tick). A script without holds plays exactly as before (the press loop is
unchanged; the 15 scripts of the folder have no holds). Blocks of `docs/ARCHITECTURE.md` (RaceInputScript,
InputScriptPlayer) updated. Tests in `tests/race/test_recorded_scripts.gd`: six hold faults in
`test_a_script_with_a_problem_names_it`, and the new
`test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end` (both rates; a Phase 01
script holds nothing in any tick).

`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` - exit 0:

```
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TESTS_LONG held_back=1 included=0
TESTS_SUMMARY suites=1 tests=10 failed=0
```

`tools/dev/run_tests -- --filter=tests/architecture` - exit 0:

```
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TESTS_SUMMARY suites=3 tests=31 failed=0
```

`tools/dev/import` - exit 0 (`update_scripts_classes | InputScriptPlayer`, `RaceInputScript`; no
`SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0 (the two `ERROR:` probe lines of `tests/app/test_scripted_race_runs.gd` and the
one of `tests/racers/test_racer_visual.gd` are deliberate probes of those suites, as in the baseline):

```
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=59214 since_engine_start_msec=59404
TESTS_INFO passed=818 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=107 tests=818 failed=0
```

Not done yet for this change: the one-step bite run of TESTING_GUIDE 9.2 item 6 (for example the end of a
hold made inclusive in the player, marked `MUTATION`, the new test seen failing, then reverted).

## 3. Session 2: state check and the pilot (no recording yet)

`tools/dev/import` - exit 0 at the start of session 2 (`[ DONE ] first_scan_filesystem`,
`[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0 (tree of session 1, before any new file of session 2 was loaded):

```
TESTS_SLOWEST rank=1 msec=6276 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5148 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3348 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=4 msec=2948 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=5 msec=2580 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2444 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=7 msec=2185 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=8 msec=2095 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=9 msec=1896 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1464 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=12 included=0
TESTS_DURATION run_msec=58662 since_engine_start_msec=58860
TESTS_SUMMARY suites=107 tests=818 failed=0
```

New helper `tests/flow/skill_run_pilot.gd` (the safe and the skilled pilot; not run yet). Then:

`tools/dev/import` - exit 0 (same two `[ DONE ]` lines; no error line).

`tools/dev/run_tests -- --filter=tests/hygiene` - exit 0 (the hygiene suite loads every script, the pilot
included):

```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=6880 since_engine_start_msec=7069
TESTS_SUMMARY suites=1 tests=7 failed=0
```

## 4. Session 3: recording, comparison tool, default-run test (results shortened)

New: `tests/flow/skill_comparison_kit.gd`, `tests/flow/record_skill_runs.gd`, `tests/flow/skill_comparison.gd`,
`tests/flow/test_skilled_vs_safe.gd`; pilot kinds `SAFE_E`, use `HOLD`, `boost_at_flow`; `Kit.SKILL_RUN_SCRIPTS`;
`test_recorded_scripts.gd` lists 17 scripts.

`tools/dev/godot --headless -s res://tests/flow/record_skill_runs.gd` - exit 0, run twice (the second after the
pilot gained `SAFE_E`/`HOLD`/`boost_at_flow`), both identical:

```
RECORDED skill_safe entries=20 holds=0 saved=OK problems=[]
RECORDED skill_skilled entries=59 holds=10 saved=OK problems=[]
SKILL_RUN_SUMMARY scripts=2 rates=2 failed=0
```

Safe runs: 3794/0.537312303970785 (60), 7589/0.0652886996249287 (120), FLOW 0, `window_starts` [] at both rates.
Skilled route (`SKILL_ROUTE` ids): 21 30 42 61 70 82 101 111 (chain) 123 150 161 172 202 191 210 231 242 261 270 282
291 1001 (launch) 310; every one paid (23 perfect actions).

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl`
- exit 0 (second run, with full-precision JSON; the first run gave the same values at 15 digits):

```
SKILL_COMPARISON_SUMMARY {"arguments":["--out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":0,"failed":0,"lines":9,"msec":2182,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

| Rate | Safe finish | Safe s | Skilled finish | Skilled s | Improvement |
|---|---|---|---|---|---|
| 60 | 3794 / 0.537312303970785 | 60.242288538399514 | 3442 / 0.780780945548513 | 54.37967968242581 | 9.731716703021288 % |
| 120 | 7589 / 0.0652886996249287 | 60.24221073916354 | 6885 / 0.8440775067232819 | 54.38203397922269 | 9.727692075103645 % |

Skilled (both rates): FLOW granted 775, spent 760, 19 boosts, 0 Overdrives, 10 mini-turbos (tiers 1 x9, 2 x1), 11
qualified, multiplier share 0.6022 (60) / 0.6019 (120), boost share 0.5198, longest multiplier interval 2.267 s /
2.258 s, largest effective speed 14.400000000000546 m/s; both runs clean, repeats equal.

`tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe --long` - exit 0 (`tests=7 failed=0`, suite 9443
msec; the first try failed one pin, the 120 fraction rounded by 15-digit JSON, and the pilot comparison, since
`.tres` text round-trips the seconds with fewer digits: fixed by full-precision JSON and a 1 ns time tolerance).

`tools/dev/import` - exit 0. `tools/dev/run_tests` - exit 1: one hygiene failure (two lines over 100 columns, fixed
since) and **run_msec=60554** (suites=108 tests=823 failed=1; test_skilled_vs_safe 1269 msec in the default run):
**over the 60 s limit; savings are still owed.** `tools/dev/run_tests -- --filter=tests/hygiene` - exit 0 after the
fix (7 tests).

Profile (`profile_race_tick.gd` of this folder), clean_01, mean msec per race of 5: 60 Hz steps 111.2, steps +
`copy_racer_to` 123.2, steps + `CleanFinishChecker` 148.6, `Kit.play` 148.2; 120 Hz 217.5 / 240.6 / 286.7 / 286.9.
The checker costs about a quarter of a checked race.

## 5. Session 4: the default run back under 60 s (no proof changed, no pin changed)

`tools/dev/import` - exit 0 (`[ DONE ] first_scan_filesystem`, `[ DONE ] update_scripts_classes`,
`[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0, the tree of session 3, **before** the savings:

```
TESTS_SLOWEST rank=1 msec=6275 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5171 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3238 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=14 included=0
TESTS_DURATION run_msec=60358 since_engine_start_msec=60583
TESTS_INFO passed=823 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=108 tests=823 failed=0
```

Measurements (one-off tools of this folder, not suites):

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_race_tick.gd`
- exit 0 (mean msec per race of 3, clean_01; before the savings):

```
PROFILE rate=60 mode=steps msec_per_race=115.7
PROFILE rate=60 mode=steps_copy msec_per_race=121.2
PROFILE rate=60 mode=steps_hash msec_per_race=120.3
PROFILE rate=60 mode=steps_overlap msec_per_race=129.1
PROFILE rate=60 mode=steps_checker msec_per_race=145.6
PROFILE rate=60 mode=kit_play msec_per_race=147.8
PROFILE rate=60 snapshot_bytes=583 state_hash_usec=147.9 snapshot_usec=73.6 hash_bytes_usec=89.5
PROFILE rate=120 mode=steps msec_per_race=216.1
PROFILE rate=120 mode=steps_copy msec_per_race=233.9
PROFILE rate=120 mode=steps_hash msec_per_race=240.4
PROFILE rate=120 mode=steps_overlap msec_per_race=262.2
PROFILE rate=120 mode=steps_checker msec_per_race=292.7
PROFILE rate=120 mode=kit_play msec_per_race=286.9
PROFILE rate=120 snapshot_bytes=583 state_hash_usec=142.1 snapshot_usec=73.0 hash_bytes_usec=79.3
```

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_step_layers.gd`
- exit 0 (before the savings): a race tick costs about 26 us, the movement alone about 9 us, the progress
tracker with the ranking about 4 us, the race and FLOW layers about 9 us, the script player about 2 us:

```
PROFILE rate=60 ticks=3795 mode=race_step msec_per_race=97.8 usec_per_tick=25.76
PROFILE rate=60 ticks=3795 mode=movement msec_per_race=46.2 usec_per_tick=12.18
PROFILE rate=60 ticks=3795 mode=movement_progress msec_per_race=62.2 usec_per_tick=16.40
PROFILE rate=60 ticks=3795 mode=player msec_per_race=11.7 usec_per_tick=3.07
PROFILE rate=60 ticks=3795 mode=loop msec_per_race=3.9 usec_per_tick=1.03
PROFILE rate=120 ticks=7590 mode=race_step msec_per_race=199.0 usec_per_tick=26.22
PROFILE rate=120 ticks=7590 mode=movement msec_per_race=83.3 usec_per_tick=10.97
PROFILE rate=120 ticks=7590 mode=movement_progress msec_per_race=112.9 usec_per_tick=14.87
PROFILE rate=120 ticks=7590 mode=player msec_per_race=23.9 usec_per_tick=3.15
PROFILE rate=120 ticks=7590 mode=loop msec_per_race=4.1 usec_per_tick=0.54
```

Savings, each the same arithmetic and the same results as before (no rule, no proof and no pin changed):

1. `scripts/race/race_progress_tracker.gd` `advance`: `crossing_fraction` and `stage_progress` written out.
2. `scripts/race/race_simulation.gd` `step`: `_decide_queued` and `_refuse_queued` only with a queued grant (both
   returned at once without one), `_add_flow_events` only with a FLOW change (it returned at once without one),
   and the ranking of a race of one racer kept as it is (set-up and every restore make it the slot of that racer,
   and `RaceProgressTracker.rank` of one racer gives exactly that).
3. `scripts/race/clean_finish_checker.gd` `observe`: the merged reaches of the solid proxies are built once; the
   overlap query is asked only where the racer volume meets one of them (elsewhere it answers `NONE`: every box of
   a proxy lies inside its reach at every tick, so an overlap needs reach start < front and reach end > rear).
4. `scripts/race/input_script_player.gd` `write_frame`: the new frame of `frame_at` written out (two calls less).
5. `scripts/core/canonical_writer.gd`: each `write_*` grows the bytes itself (no call of `_grow` per value).
6. `tests/flow/skill_comparison_kit.gd` `play`: the counters of each tick in locals, the window formula only on an
   action start (the same test as `_note_start` makes first).

`tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/profile_race_tick.gd`
- exit 0, after savings 1 to 3: steps 103.7 (60) / 191.4 (120) msec per race, `kit_play` 133.2 / 259.3.

`tools/dev/run_tests` - exit 0 after savings 1 to 3 (`run_msec=58259`, tests=823 failed=0), and after all six:

```
TESTS_SLOWEST rank=1 msec=5430 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=4935 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=2953 suite=res://tests/race/test_race_determinism.gd
TESTS_LONG held_back=14 included=0
TESTS_DURATION run_msec=56070 since_engine_start_msec=56265
TESTS_INFO passed=823 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=108 tests=823 failed=0
```

Every pinned hash, finish tick and fraction of the default run is checked by that run (tests/race/
test_recorded_scripts.gd, test_race_determinism.gd, tests/flow/test_skilled_vs_safe.gd and the others) and none
changed. **run_msec: 60358 before, 56070 after.** test_skilled_vs_safe 1263 -> 1047 msec.

## 6. Session 4: 06 experiments 1 to 3 (logs in `experiments/`)

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --experiment=1 --out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e1.jsonl`
- exit 0 (the values of section 4: 9.7317 % at 60, 9.7277 % at 120, the same hashes):

```
SKILL_COMPARISON_SUMMARY {"arguments":["--experiment=1","--out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e1.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":1,"failed":0,"lines":9,"msec":1896,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --experiment=2 --out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e2.jsonl`
- exit 0:

```
SKILL_COMPARISON_SUMMARY {"arguments":["--experiment=2","--out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e2.jsonl"],"configurations":["no_e","single","chain","hold","safe_e","single_flow_only","chain_flow_only"],"exit_code":0,"experiment":2,"failed":0,"lines":63,"msec":39841,"passed":7,"summary":"skill_comparison","verdict":"pass"}
```

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --experiment=3 --out=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e3.jsonl`
- **exit 1**: 12 of 14 configurations met; `group_cap_60` and `group_cap_75` did not: the pilot's candidate
is not clean (`g2_problems` "group_cap_60 at 60: not clean: [\"hits: 4\" ...", 1 hit at 120; the same for
`group_cap_75`). Cause not analysed yet (the pilot under more FLOW and more boost; unverified).

`tools/dev/godot --headless -s res://tests/flow/balance_tables.gd -- --doc=res://docs/BALANCE_NOTES.md --in=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e1.jsonl --in=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e2.jsonl --in=res://development/autonomy/evidence/02-skilled-vs-safe/experiments/e3.jsonl`
- exit 0, `BALANCE_TABLES doc=res://docs/BALANCE_NOTES.md logs=3` (tables written between the markers; the
titles then printed counts as `0.0`, fixed in the tool since; to be run again).

`tools/dev/run_tests -- --filter=tests/hygiene` - exit 1 (`res://tests/flow/balance_tables.gd:5 has 125 columns`),
then exit 0 after the comment was wrapped (`TESTS_SUMMARY suites=1 tests=7 failed=0`).

## 7. Session 5: why `group_cap_60` and `group_cap_75` were not clean, the pilot fix, the experiments again

Recorded from the outputs of session 5 (written into this file in session 6 from the handover, which kept the
result lines of each run; the diagnosis was run again in session 6, item 2).

1. `tools/dev/import` - exit 0 (`[ DONE ] first_scan_filesystem`, `[ DONE ] update_scripts_classes`,
   `[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line). `tools/dev/run_tests` - exit 0:
   `TESTS_SUMMARY suites=108 tests=823 failed=0`, `TESTS_DURATION run_msec=56149`, slowest suite
   `test_recorded_scripts.gd` 5459 msec.
2. Diagnosis, the evidence tool `diagnose_group_cap.gd` of this folder (records each candidate as the comparison tool
   does, plays it at both rates, prints every `HIT`/`FELL` with the racer and the proxy):
   `tools/dev/godot --headless -s res://development/autonomy/evidence/02-skilled-vs-safe/diagnose_group_cap.gd -- --cap=60 --from=32.3 --to=33.0`.
   **Before the fix:** the candidate of cap 60 (and 75) at 120 ticks per second hit proxy 191 (overhead sign, lane 1)
   at t = 32.4667 s, the racer at s = 420.284 changing lanes 2 -> 1 on the ground; at 60 ticks per second it hit 210,
   290, 301 and 321. With a late slide only: at 120 the skill log has `perfect_slide granted opportunity=191
   start=3889 last_safe=3896`, at 60 `perfect_slide reason=outside_window last_safe=-1` (the slide came early: at 60
   the racer stood 0.12 m further on and did not need it), then at 60 the BOOST at 32.9 s was
   `refused reason=not_enough_flow meter=30` while at 120 it was `activated reason=boost meter=5`, and the run at 60
   met 221, 272, 291, 301 and 321. Both verdicts of the validator were right; the pilot was wrong. The first two
   versions of the fix changed the baseline candidate (cap 40: the dodge at 32.3333 s pressed 17, or 60 entries) and
   were dropped; the final version keeps the baseline (cap 40: 59 entries, the presses as committed) and gives no hit
   at cap 60 or 75 at either rate.
   **Session 6, the same tool without arguments on the final tree** (caps 40, 60 and 75; it prints every hit) - exit
   0, no `DIAG_HIT` line at any cap or rate:

   ```
   DIAG cap=40 route=[21, 30, 42, 61, 70, 82, 101, 111, 123, 150, 161, 172, 202, 191, 210, 231, 242, 261, 270, 282, 291, 1001, 310] entries=59 holds=10
   DIAG_BOOSTS cap=40 rate=60 boost_started@8.633 ... boost_started@53.117      (19 boosts)
   DIAG_BOOSTS cap=40 rate=120 boost_started@8.625 ... boost_started@53.117     (19 boosts)
   DIAG cap=60 route=[...the same 23 ids...] entries=58 holds=10
   DIAG_BOOSTS cap=60 rate=60 ... overdrive_started@27.317 ... overdrive_started@53.867   (14 boosts, 2 Overdrives)
   DIAG_BOOSTS cap=60 rate=120 ... overdrive_started@27.308 ... overdrive_started@53.867  (14 boosts, 2 Overdrives)
   DIAG cap=75 route=[...the same 23 ids...] entries=57 holds=10
   DIAG_BOOSTS cap=75 rate=60 ... overdrive_started@27.317 ... overdrive_started@51.817   (13 boosts, 2 Overdrives)
   DIAG_BOOSTS cap=75 rate=120 ... overdrive_started@27.308 ... overdrive_started@51.817  (13 boosts, 2 Overdrives)
   ```

3. The final pilot rules in `tests/flow/skill_run_pilot.gd`: `_early_slide` (the slide in the lane of a late dodge,
   pressed in the tick in which E goes down for it) with the late slide as fallback, both only where `_slide_needed`
   finds that a lane change at that dodge would still meet the sign or pass it by less than 0.05 s (head comment of
   the pilot; `docs/FLOW_SYSTEM.md` section 18.1). The committed scripts did not change.
   `tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe --long` - exit 0: `tests=7 failed=0`, suite
   10229 msec, `TESTS_LONG held_back=0 included=2` (the long test presses both committed scripts again to the bit).
4. The experiments again on the final pilot, the commands of section 6, each exit 0:
   `--experiment=1` 1 of 1 met (msec 1907); `--experiment=2` 7 of 7 met (msec 32611, every value as in session 4);
   `--experiment=3` 14 of 14 met (msec 75016; `group_cap_60` 8.548 %, `group_cap_75` 8.379 %, now clean). These logs
   replace those of section 6 in `experiments/`.
5. `tests/flow/balance_tables.gd` gained `safe_of` (the sentence on the safe run under each title). The command of
   section 6 - exit 0, `BALANCE_TABLES doc=res://docs/BALANCE_NOTES.md logs=3`.
6. `tools/dev/run_tests -- --filter=tests/hygiene` - exit 0 (`tests=7 failed=0`).
7. Documents: `docs/BALANCE_NOTES.md` sections 3 to 5; `docs/TECHNICAL_PLAN.md` TD-051 (the default cashout variant
   `MINI_TURBO_AND_FLOW` confirmed with the A/B table; the note at TD-049 item 1); `docs/FLOW_SYSTEM.md` (header
   note, state, the row of the variant, section 13, 15.6 and the new section 18). No tunable changed.

## 8. Session 6: the bite run of the holds (docs/TESTING_GUIDE.md section 9.2 item 6)

`tools/dev/import` - exit 0 at the start of session 6 (`[ DONE ] first_scan_filesystem`,
`[ DONE ] update_scripts_classes`, `[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line).

One-step change in `scripts/race/input_script_player.gd` `_init`: the end of a hold made inclusive,
`for tick: int in range(first, end + 1):  # MUTATION: inclusive end of a hold (bite run)` instead of
`range(first, end)`.

`tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` - **exit 1**:

```
TEST_FAIL res://tests/race/test_recorded_scripts.gd::test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end -- up in the tick of the end, at 60 ticks per second
TEST_FAIL_MORE ...::test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end -- a hold inside one tick is a press shorter than one tick, at 60 ticks per second
TEST_FAIL_MORE ...::test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end -- up in the tick of the end, at 120 ticks per second
TEST_FAIL_MORE ...::test_a_script_player_holds_bits_from_the_start_of_a_hold_to_the_tick_before_its_end -- a hold inside one tick is a press shorter than one tick, at 120 ticks per second
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=1 skipped=0
TESTS_SUMMARY suites=1 tests=10 failed=1
```

`tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe` - **exit 1** (the pins of the G2 test also catch it:
E held one tick longer per hold changes the skilled run):

```
TEST_FAIL res://tests/flow/test_skilled_vs_safe.gd::test_the_skilled_run_finishes_before_the_safe_run_at_both_rates -- the finish tick of skill_skilled at 60 ticks per second: expected <3442> (int) but got <3443> (int)
TEST_FAIL_MORE ... the finish fraction of skill_skilled at 60 ticks per second: expected <0.78078094554851> (float) but got <0.80158170526324> (float)
TEST_FAIL_MORE ... the hash at the finish of skill_skilled at 60 ticks per second: expected <066966f02f83f9b3> (String) but got <1a42b11cbbb52a90> (String)
TEST_FAIL_MORE ... the hash samples of skill_skilled at 60 ticks per second: expected <79a1c8f4388fe996> (String) but got <6c95e5a2b5e5f231> (String)
TEST_FAIL_MORE ... the finish tick of skill_skilled at 120 ticks per second: expected <6885> (int) but got <6888> (int)
TEST_FAIL_MORE ... the finish fraction of skill_skilled at 120 ticks per second: expected <0.84407750672328> (float) but got <0.10157921740869> (float)
TEST_FAIL_MORE ... the hash at the finish of skill_skilled at 120 ticks per second: expected <4e1006288edd1ca3> (String) but got <350e1b5f591c4859> (String)
TEST_FAIL_MORE ... the hash samples of skill_skilled at 120 ticks per second: expected <77cb7067bcdd0ca4> (String) but got <13b5ee21d963b944> (String)
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=5 failed=1 skipped=0
TESTS_SUMMARY suites=1 tests=5 failed=1
```

Reverted to `range(first, end)`. A search for `MUTATION` in `scripts/` and `tests/` finds nothing;
`git diff --stat scripts/race/input_script_player.gd` gives `35 +++++++++++++++++++++++++++++------` as before the
change. Then `tools/dev/run_tests -- --filter=tests/race/test_recorded_scripts` - exit 0 (`tests=10 failed=0`,
`TESTS_LONG held_back=1`), and `tools/dev/run_tests -- --filter=tests/flow/test_skilled_vs_safe` - exit 0
(`tests=5 failed=0`, suite 1057 msec, `TESTS_LONG held_back=2`).

Documents of session 6 (no code changed after the revert, only comments): `docs/TESTING_GUIDE.md` (header note,
rule 5 of section 5, rows `tests/race` and `tests/flow` of 9.1, the note on the scripts 16 and 17 in 9.3, the new
section 9.9 with both tools, the table tool and the suite, and the last note of section 1); the references to
section 9.9 in the heads of `tests/flow/skill_comparison.gd`, `balance_tables.gd` and `test_skilled_vs_safe.gd` and
in `docs/FLOW_SYSTEM.md` 18.2 (they named 9.8, the guard suites); `docs/BALANCE_NOTES.md` section 5 (what the logs
do not split: FLOW by source, timing offsets, opportunities taken); `docs/DEVELOPMENT_STATUS.md` (the task-log row);
`docs/KNOWN_ISSUES.md` (KI-007, KI-066, the row of section H).

## 9. Session 6: final runs on the final tree

`tools/dev/godot --headless -s res://tests/flow/skill_comparison.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl`
- **exit 0**, the values of section 4 to the last digit (`skill_comparison.jsonl` rewritten by this run):

```
SKILL_COMPARISON {"candidate":"skill_skilled","candidate_entries":59,"candidate_holds":10,"configuration":"baseline","expectation":"g2","experiment":0,"g2_pass":true,"g2_problems":[],"line":"configuration","met":true,"problems":[],"rates":{"120":{"band":[5.0,12.0],"improvement_percent":9.727692075103645,"in_band":true,"safe_finish_fraction":0.0652886996249287,"safe_finish_tick":7589,"safe_seconds":60.24221073916354,"saved_seconds":5.860176759940849,"skilled_finish_fraction":0.8440775067232819,"skilled_finish_tick":6885,"skilled_seconds":54.38203397922269},"60":{"band":[5.0,12.0],"improvement_percent":9.731716703021288,"in_band":true,"safe_finish_fraction":0.537312303970785,"safe_finish_tick":3794,"safe_seconds":60.242288538399514,"saved_seconds":5.862608855973704,"skilled_finish_fraction":0.780780945548513,"skilled_finish_tick":3442,"skilled_seconds":54.37967968242581}}, ... "same_as_committed":true, ...}
SKILL_COMPARISON_SUMMARY {"arguments":["--out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_comparison.jsonl"],"configurations":["baseline"],"exit_code":0,"experiment":0,"failed":0,"lines":9,"msec":1945,"passed":1,"summary":"skill_comparison","verdict":"pass"}
```

Kept facts of that line: safe at both rates clean, FLOW 0, hits 0, effective speed 12.000000000002728 m/s, hashes
`1eaa28e77639e601`/`40c822af366732d6` (60) and `4d840a1989cc141a`/`3cc8516ca671f0eb` (120); skilled clean, hits 0,
FLOW granted 775 and spent 760, 19 boosts, 0 Overdrives, 10 mini-turbos (tiers `[1,1,1,2,1,1,1,1,1,1]`), 11 qualified,
perfect dodge 11, slide 10, trick 1, landing 1, combo max 22, multiplier share 0.6022065583818572 (60) /
0.6019000919399325 (120), longest multiplier interval 2.2666666666666666 s / 2.2583333333333333 s, boost share
0.5197670855041373, effective speed 14.400000000000546 m/s, hashes `066966f02f83f9b3`/`79a1c8f4388fe996` (60) and
`4e1006288edd1ca3`/`77cb7067bcdd0ca4` (120), equal to `PINS` of `tests/flow/test_skilled_vs_safe.gd`.

`git diff --stat docs/plans/PHASE_02.md` - no output (the plan, section 4.2 included, is unchanged);
`git status --short docs/plans/` - no output.

`tools/dev/run_tests -- --long` - exit 0 (the time rule of TESTING_GUIDE section 1: this task changed code of
`scripts/race` and `scripts/core` and added two recorded scripts):

```
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=10097
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=11 failed=0 skipped=0
TESTS_SLOWEST rank=1 msec=20556 suite=res://tests/flow/test_flow_speed.gd
TESTS_SLOWEST rank=2 msec=10097 suite=res://tests/flow/test_skilled_vs_safe.gd
TESTS_SLOWEST rank=3 msec=8612 suite=res://tests/race/test_recorded_scripts.gd
TESTS_LONG held_back=0 included=14
TESTS_DURATION run_msec=98160 since_engine_start_msec=98354
TESTS_INFO passed=837 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=108 tests=837 failed=0
```

The guard tool of task `02-skill-gate-suites` (G1 and G3), run again because the savings of section 5 touched
`RaceSimulation.step` and `CleanFinishChecker` (no tunable changed, so it is not owed by acceptance item 6):
`tools/dev/godot --headless -s res://tests/flow/skill_guards.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/skill_guards.jsonl`
- **exit 0**, 304 lines, all `pass` (the same scenarios and counts as the log of that task, **SG** section 16):

```
SKILL_GUARDS_SUMMARY {"by_scenario":{"e1_weave":8,"e1_weave_e_held":8,"e2_boost_every_tick":8,"e2_boost_seeded":8,"e2_e_every_tick":8,"e2_e_seeded":8,"e2_jump_context_every_tick":8,"e2_jump_context_seeded":8,"e2_jump_every_tick":8,"e2_jump_seeded":8,"e2_launch_jump_context_every_tick":8,"e2_launch_jump_context_every_tick_from_take_off":8,"e2_launch_jump_context_seeded":8,"e2_launch_jump_every_tick":8,"e2_slide_every_tick":8,"e2_slide_seeded":8,"e3_repeat_after_recovery":8,"e3_replay_after_restore":8,"e4_clear_random":8,"e4_course_random":48,"e4_course_random_flow_only":48,"e5_boost_at_0":8,"e5_boost_at_39":8,"e5_empty_chain":8,"e5_empty_chain_after_weave":8,"e5_second_cashout":8,"e5_second_cashout_flow_only":8,"g3_recovery_script":8},"e4_clear_sequences_per_rate":{"120":2000,"60":2000},"e4_course_runs":96,"failed":0,"inject":"","lines":304,"msec":80223,"passed":304,"seed":20261226,"summary":"skill_guards","verdict":"pass"}
```

The ten-finish command of TESTING_GUIDE section 9.6 (the checker was changed by saving 3 of section 5):
`tools/dev/godot --headless -s res://tests/race/finish_runs.gd -- --out=res://development/autonomy/evidence/02-skilled-vs-safe/finish_runs.jsonl`
- exit 0, `FINISH_RUNS_SUMMARY races=10 clean=10 not_clean=0 tick_rate=60`; every line `finish_tick` 3794,
`finish_fraction` 0.537312303970785, `hashes_equal` true, `problems` []; `clean_01` `final_hash` `5bf99f830121033b`,
the value of `HEADLESS_FINAL_HASH` at 60 ticks per second in `tests/app/test_scripted_race_runs.gd`.

`tools/dev/import` - exit 0 (`[ DONE ] first_scan_filesystem`, `[ DONE ] update_scripts_classes`
(`InputScriptPlayer`), `[ DONE ] loading_editor_layout`; no `SCRIPT ERROR:` or `Parse Error:` line).

`tools/dev/run_tests` - exit 0, the default run on the final tree (no `SCRIPT ERROR:` or `Parse Error:` line; the
three `ERROR:` blocks are the deliberate probes of `tests/app/test_scripted_race_runs.gd` and
`tests/racers/test_racer_visual.gd`, as in the baseline):

```
TEST_SUITE res://tests/flow/test_skilled_vs_safe.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_skilled_vs_safe.gd msec=1071
TESTS_SLOWEST rank=1 msec=5471 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5011 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=3021 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=2935 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2640 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=6 msec=2072 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2044 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=8 msec=1876 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=9 msec=1657 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=10 msec=1572 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=14 included=0
TESTS_DURATION run_msec=56377 since_engine_start_msec=56564
TESTS_INFO passed=823 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=108 tests=823 failed=0
```

**run_msec: 59145 before the task (section 1), 60358 on the way (section 5, before the savings), 56377 on the final
tree** (3.6 s below the 60 s limit). 107 suites and 817 tests before, 108 and 823 after (one new suite with 5 tests in
the default run and 2 long; one new test in `tests/race/test_recorded_scripts.gd`); long tests 12 before, 14 after.
