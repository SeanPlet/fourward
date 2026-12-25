# 02-powerstep-chain-fix1-1: commands and outputs

Repair of REV-02-powerstep-chain (cycle 1): ISSUE-1 (a Powerstep qualified although E was released before the
transition completed) and ISSUE-2 (the 28 recorded-script pin values missing from the evidence of
02-powerstep-chain). Every command ran from the repository root, each as its own call. Working tree over HEAD
f08ff9a on `dev/fourward-autonomy` (the uncommitted work of task 02-powerstep-chain).

## 1. Before the repair

### 1.1 `tools/dev/import`

Exit 0. Output (abridged to its lines; colour codes removed):

```
Godot Engine v4.8.stable.steam.6b1d9928d - https://godotengine.org
[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
...
[ DONE ] first_scan_filesystem
[   0% ] loading_editor_layout | Started Loading editor (5 steps)
...
[ DONE ] loading_editor_layout
```

No `SCRIPT ERROR:` and no `Parse Error:` line.

### 1.2 `tools/dev/run_tests` (the run_msec before the repair)

Exit 0. The summary lines:

```
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=561
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=400
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=6838
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58728 since_engine_start_msec=58915
TESTS_INFO passed=780 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=780 failed=0
```

The only `ERROR:` blocks are the three deliberate probes (`probe error of the error log test`, `probe error after
the log was removed`, `RacerVisual: the model scene res://scenes/characters/no_such_racer.tscn does not exist`).
No `SCRIPT ERROR:` and no `Parse Error:` line.

## 2. The repair of ISSUE-1 (`powerstep-qualifies-without-modifier-held-at-completion`)

Rule (TD-049 item 3 as amended, `docs/FLOW_SYSTEM.md` 15.3): E must stay down from the tick in which the skid is
judged up to the tick in which the transition qualifies (the clearance tick after the completed lane change). A
release that the economy judges in a later tick (E up, released and pressed again inside one tick, or a tap) ends
the Powerstep of every open attempt of the racer in that tick: record `released`, no grant, no charge; the
attempt's Powerstep flag is cleared and its dodge is resolved and paid as a dodge without E. Code:
`FlowEconomy.released()` (set by `_release`, cleared by `begin`), `SkillActionValidator._release_attempts`
(called first in `after_movement`, before the attempts of the tick are added), `REASON_RELEASED`. The layout and the
values of the canonical bytes are unchanged (the flag stays 0 or 1), so `SNAPSHOT_VERSION` stays 4 and no pin moves.

### 2.1 `tools/dev/import` after the code change

Exit 0; `update_scripts_classes` registered `FlowEconomy`, `SkillActionValidator`, `SkillState`; both steps
`[ DONE ]`; no `SCRIPT ERROR:` or `Parse Error:` line.

### 2.2 `tools/dev/run_tests` (first full run after the change)

Exit 1: `TESTS_SUMMARY suites=98 tests=781 failed=1`, `TESTS_DURATION run_msec=58781`. The output was cut by the tool
before the failure line; the two runs below located it.

### 2.3 `tools/dev/run_tests -- --filter=test_powerstep`

```
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=697
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=578
TESTS_DURATION run_msec=5802 since_engine_start_msec=5998
TESTS_INFO passed=13 skipped=0 engine_warnings=0 filter=test_powerstep
TESTS_SUMMARY suites=2 tests=13 failed=0
```

### 2.4 `tools/dev/run_tests -- --filter=hygiene` (the failure of 2.2), fixed, run again

```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/flow/test_powerstep_rules.gd:252 has 101 columns (limit 100, a tab counts as 4)
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=1 skipped=0
```

The line was wrapped; the second run: `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0`,
`TESTS_SUMMARY suites=1 tests=7 failed=0`.

### 2.5 The new test catches the defect

With the call `_release_attempts(...)` in `SkillActionValidator.after_movement` disabled for one run (`if
_economy.released() and false:`), `tools/dev/run_tests -- --filter=test_a_transition_qualifies_only_while_e_stays_down`
exit 1, e.g.:

```
TEST_FAIL ...::test_a_transition_qualifies_only_while_e_stays_down_up_to_its_qualification -- the Powerstep records, a tap of E in the tick of the lane change at 60 ticks per second: expected <["released"]> (PackedStringArray) but got <["shared"]> (PackedStringArray)
TEST_FAIL_MORE ... -- the paid keys: the dodge and a qualified Powerstep, a tap of E in the tick of the lane change at 60 ticks per second: expected <1> (int) but got <2> (int)
TEST_FAIL_MORE ... -- a later tap cashes out only a charged chain, a tap of E in the tick of the lane change at 60 ticks per second: expected <0> (int) but got <1> (int)
TEST_FAIL_MORE ... -- the Powerstep records, a tap of E in the tick of a dodge outside the perfect window at 120 ticks per second: expected <["released"]> (PackedStringArray) but got <["granted"]> (PackedStringArray)
TEST_FAIL_MORE ... -- the FLOW paid, a tap of E in the tick of a dodge outside the perfect window at 120 ticks per second: expected <0> (int) but got <10> (int)
```

(the same for every release case at both rates). With the call restored, the same command:

```
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=1 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=162
TESTS_SUMMARY suites=1 tests=1 failed=0
```

### 2.6 The reviewer's probe again

`tools/dev/godot --headless -s res://development/autonomy/evidence/REV-02-powerstep-chain/probe_release_timing.gd`:
exit 0; the whole output is in `probe_release_timing_after_fix.log` of this folder. Case A (E held through) is
unchanged (`granted`, chain 1, a later tap cashes out tier 1); cases B (tap at the start), C (released after the
lane change, before the clearance) and D (released in the qualifying tick) are now `released` with chain 0,
charge 0, meter 0 and no cashout from a later tap, at 60 and 120 (before: `granted`, +10 FLOW, chain 1, charge 1).

## 3. Session 2: ISSUE-2 and the final runs

### 3.1 The repair of ISSUE-2 (`repin-evidence-omits-28-script-pin-values`)

`git show HEAD:tests/race/test_recorded_scripts.gd` (exit 0) printed `PINNED` as committed at HEAD f08ff9a: the
28 old values. The new values are `PINNED` of the working tree, unchanged by this repair (the full runs of 2.2 and
3.3 pass every pinned check). Edits, documentation only:

- `development/autonomy/evidence/02-powerstep-chain/COMMANDS.md`: new section 4.7 after 4.6, with the 28 rows
  (script, rate, old, new), the reason (`PowerstepState` in every `FlowComponent`, the Powerstep byte of every
  attempt, `SNAPSHOT_VERSION` 4, TD-049; the scripts never hold E, `FINISHES` unchanged) and a note that this
  repair added it; the last row of the 4.6 table now points at 4.7 instead of "the values of HEAD".
- `tests/race/test_recorded_scripts.gd`: the comment above `PINNED` now names "section 4.7 of its COMMANDS.md"
  (comment only, 96 columns).

All 28 values differ between HEAD and now; the old and new values of clean_01 agree with the `scripted race runs`
rows of 4.6 (`0f51264bfd356718` to `4e4a315fb6b0fe1f` at 60, `2e31baba63749bca` to `1eeab2c978ad15c5` at 120).

### 3.2 `tools/dev/import` (final tree)

Exit 0. `first_scan_filesystem`, `update_scripts_classes` (`SkillActionValidator`, edited and restored by the
mutation check of 2.5 after the last import of session 1) and `loading_editor_layout` each end in `[ DONE ]`. No
`SCRIPT ERROR:` and no `Parse Error:` line.

### 3.3 `tools/dev/run_tests` (final tree; the `run_msec` after the repair)

Exit 0. The suites of this repair and the last lines:

```
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=563
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=497
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=2317
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_race_determinism.gd msec=3536
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=6811
...
TESTS_SLOWEST rank=1 msec=6811 suite=res://tests/race/test_recorded_scripts.gd
TESTS_SLOWEST rank=2 msec=5704 suite=res://tests/movement/test_no_tunnelling.gd
TESTS_SLOWEST rank=3 msec=4298 suite=res://tests/movement/test_recovery.gd
TESTS_SLOWEST rank=4 msec=3536 suite=res://tests/race/test_race_determinism.gd
TESTS_SLOWEST rank=5 msec=2868 suite=res://tests/race/test_race_simulation.gd
TESTS_SLOWEST rank=6 msec=2414 suite=res://tests/race/test_race_progress.gd
TESTS_SLOWEST rank=7 msec=2355 suite=res://tests/movement/test_hazard_run.gd
TESTS_SLOWEST rank=8 msec=2317 suite=res://tests/hygiene/test_scripts.gd
TESTS_SLOWEST rank=9 msec=1984 suite=res://tests/movement/test_hazard_field.gd
TESTS_SLOWEST rank=10 msec=1696 suite=res://tests/race/test_course_safe_options.gd
TESTS_LONG held_back=7 included=0
TESTS_DURATION run_msec=58946 since_engine_start_msec=59138
TESTS_INFO passed=781 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=98 tests=781 failed=0
```

(`...` stands for the other suites, each `failed=0`; the whole output is `run_tests_final.log` of this folder.) The
only `ERROR:` blocks are the three deliberate probes of
section 1.2. No `SCRIPT ERROR:` and no `Parse Error:` line. Every race pin passes (`test_race_determinism`,
`test_recorded_scripts`, `tests/app/test_scripted_race_runs.gd` 4 tests `failed=0`), and so do the `MotionState`
pins (`test_free_run.gd` 5, `test_hazard_run.gd` 7, `failed=0`).

**`run_msec`: 58728 before the repair (1.2), 58781 after the code change (2.2, one hygiene failure since fixed) and
58946 on the final tree (this run): 1.05 s below 60 s.** One test more than before (781 against 780).

### 3.4 `tools/dev/run_tests -- --long --filter=tests/flow/` (final tree)

Exit 0:

```
TEST_SUITE res://tests/flow/test_flow_speed.gd tests=6 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_flow_speed.gd msec=23781
TEST_SUITE res://tests/flow/test_perfect_windows.gd tests=3 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_perfect_windows.gd msec=4375
TEST_SUITE res://tests/flow/test_powerstep_chain.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_chain.gd msec=713
TEST_SUITE res://tests/flow/test_powerstep_rules.gd tests=4 failed=0 skipped=0
TEST_SUITE_TIME res://tests/flow/test_powerstep_rules.gd msec=559
TESTS_LONG held_back=0 included=2
TESTS_DURATION run_msec=36536 since_engine_start_msec=36728
TESTS_INFO passed=64 skipped=0 engine_warnings=0 filter=tests/flow/
TESTS_SUMMARY suites=11 tests=64 failed=0
```

### 3.5 `tools/dev/run_tests -- --long --filter=tests/race/` (final tree)

Exit 0:

```
TEST_SUITE res://tests/race/test_race_determinism.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/race/test_race_simulation.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/race/test_recorded_scripts.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/race/test_recorded_scripts.gd msec=11165
TESTS_LONG held_back=0 included=3
TESTS_DURATION run_msec=30702 since_engine_start_msec=30896
TESTS_INFO passed=72 skipped=0 engine_warnings=0 filter=tests/race/
TESTS_SUMMARY suites=8 tests=72 failed=0
```

No file under `scripts/movement` changed, so `tests/movement` was not run with `--long`.
