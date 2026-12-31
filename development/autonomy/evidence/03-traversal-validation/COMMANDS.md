# Commands and outputs: 03-traversal-validation

## 1. Session 1 (2026-12-31)

### 1.1 `tools/dev/import` (after scripts/track_generation/traversal_checker.gd was written)
Exit 0. The class `TraversalChecker` was registered (`update_scripts_classes | TraversalChecker`); no error line.

### 1.2 `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd`
Exit 1 (the tool exits 1 when the checker names a problem). First version of the checker (Case A free states,
Case B airborne states, PHASES = 3, MAX_LEAD_SECONDS = 1.2). Output (rows, start classes, integrator steps,
problems, time):

```
TRAVERSAL_COST course=course rate=60 speed=12.0 rows=26 classes=112 steps=25179 problems=0 msec=273.8
TRAVERSAL_COST course=course rate=60 speed=18.0 rows=26 classes=112 steps=26363 problems=1 msec=245.9
TRAVERSAL_PROBLEM course 60 18.0: I1: route 2 row 1 at 28.50 m has no safe continuation with baseline movement from lane 1 free at 27.10 m
TRAVERSAL_COST course=course rate=120 speed=12.0 rows=26 classes=112 steps=49780 problems=0 msec=549.5
TRAVERSAL_COST course=course rate=120 speed=18.0 rows=26 classes=112 steps=65015 problems=1 msec=523.2
TRAVERSAL_PROBLEM course 120 18.0: I1: route 2 row 1 at 28.50 m has no safe continuation with baseline movement from lane 1 free at 26.65 m
TRAVERSAL_COST course=S01 rate=60 speed=12.0 rows=2 classes=9 steps=1356 problems=0 msec=12.1
TRAVERSAL_COST course=S01 rate=60 speed=18.0 rows=2 classes=9 steps=719 problems=0 msec=8.1
TRAVERSAL_COST course=S01 rate=120 speed=12.0 rows=2 classes=9 steps=2704 problems=0 msec=41.6
TRAVERSAL_COST course=S01 rate=120 speed=18.0 rows=2 classes=9 steps=1429 problems=0 msec=20.3
TRAVERSAL_COST course=U05 rate=60 speed=12.0 rows=3 classes=14 steps=4269 problems=0 msec=36.4
TRAVERSAL_COST course=U05 rate=60 speed=18.0 rows=3 classes=14 steps=2669 problems=0 msec=23.0
TRAVERSAL_COST course=U05 rate=120 speed=12.0 rows=3 classes=14 steps=8586 problems=0 msec=93.2
TRAVERSAL_COST course=U05 rate=120 speed=18.0 rows=3 classes=14 steps=5380 problems=0 msec=46.9
TRAVERSAL_COST course=U06 rate=60 speed=12.0 rows=2 classes=9 steps=3406 problems=0 msec=33.1
TRAVERSAL_COST course=U06 rate=60 speed=18.0 rows=2 classes=9 steps=2650 problems=0 msec=30.7
TRAVERSAL_COST course=U06 rate=120 speed=12.0 rows=2 classes=9 steps=6754 problems=0 msec=76.3
TRAVERSAL_COST course=U06 rate=120 speed=18.0 rows=2 classes=9 steps=5262 problems=0 msec=57.8
TRAVERSAL_COST course=R02 rate=60 speed=12.0 rows=5 classes=20 steps=6311 problems=0 msec=72.7
TRAVERSAL_COST course=R02 rate=60 speed=18.0 rows=5 classes=20 steps=4114 problems=0 msec=40.9
TRAVERSAL_COST course=R02 rate=120 speed=12.0 rows=5 classes=20 steps=12539 problems=0 msec=135.0
TRAVERSAL_COST course=R02 rate=120 speed=18.0 rows=5 classes=20 steps=8211 problems=0 msec=81.6
TRAVERSAL_COST course=R03 rate=60 speed=12.0 rows=4 classes=15 steps=7049 problems=0 msec=77.1
TRAVERSAL_COST course=R03 rate=60 speed=18.0 rows=4 classes=15 steps=5565 problems=0 msec=67.3
TRAVERSAL_COST course=R03 rate=120 speed=12.0 rows=4 classes=15 steps=13985 problems=0 msec=154.2
TRAVERSAL_COST course=R03 rate=120 speed=18.0 rows=4 classes=15 steps=11038 problems=0 msec=121.6
TRAVERSAL_COST course=R04 rate=60 speed=12.0 rows=1 classes=4 steps=3314 problems=0 msec=32.7
TRAVERSAL_COST course=R04 rate=60 speed=18.0 rows=1 classes=4 steps=2242 problems=0 msec=24.4
TRAVERSAL_COST course=R04 rate=120 speed=12.0 rows=1 classes=4 steps=6616 problems=0 msec=75.2
TRAVERSAL_COST course=R04 rate=120 speed=18.0 rows=1 classes=4 steps=4474 problems=0 msec=49.5
TRAVERSAL_COST course=F01 rate=60 speed=12.0 rows=7 classes=25 steps=6226 problems=0 msec=73.7
TRAVERSAL_COST course=F01 rate=60 speed=18.0 rows=7 classes=25 steps=10675 problems=1 msec=77.8
TRAVERSAL_PROBLEM F01 60 18.0: I1: route 1 row 1 at 28.50 m has no safe continuation with baseline movement from lane 1 free at 27.10 m
TRAVERSAL_COST course=F01 rate=120 speed=12.0 rows=7 classes=25 steps=12360 problems=0 msec=125.4
TRAVERSAL_COST course=F01 rate=120 speed=18.0 rows=7 classes=25 steps=33881 problems=1 msec=211.4
TRAVERSAL_PROBLEM F01 120 18.0: I1: route 1 row 1 at 28.50 m has no safe continuation with baseline movement from lane 1 free at 26.65 m
TRAVERSAL_COST course=F02 rate=60 speed=12.0 rows=2 classes=9 steps=3031 problems=0 msec=27.0
TRAVERSAL_COST course=F02 rate=60 speed=18.0 rows=2 classes=9 steps=1944 problems=0 msec=18.3
TRAVERSAL_COST course=F02 rate=120 speed=12.0 rows=2 classes=9 steps=6084 problems=0 msec=55.9
TRAVERSAL_COST course=F02 rate=120 speed=18.0 rows=2 classes=9 steps=3904 problems=0 msec=35.2
TRAVERSAL_COST_SUMMARY problems=4 msec=3628.7
```

Reading: the one finding is the shortcut of F01 (route 2 of the course, route 1 alone) at 18 m/s, both rates:
the rows 20 m `B.` and 29 m `.B` are 9 m apart. A racer that passes the first in lane 1 and is still bound by a
lane change towards lane 0 and the queued shift back to lane 1 (the lateral bound, two lane changes after the
line of the first row) is free in lane 1 only 0.8 m (60 Hz) or 1.25 m (120 Hz) before the earliest contact with
the second row, and one lane change at 18 m/s needs 2.88 m. To be fixed in the template (task defect, with a
test). The time of the 36 runs (3.6 s) is far above the room of the default run: to be cut.

### 1.3 Filtered runs on the tree at the end of session 1
- `tools/dev/run_tests -- --filter=architecture` -> exit 0, `TESTS_SUMMARY suites=3 tests=33 failed=0`
  (scan 15, interface document 6, layer rules 12; `run_msec=9455`).
- `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`
  (`run_msec=9930`).
- No whole default run was made in session 1 (the new files hold no test; the last whole run of the previous
  task read `suites=140 tests=1025 failed=0`, `run_msec` 58752 to 59448).

## 2. Session 2 (2026-12-31)

### 2.1 `tools/dev/import` (start of session 2)
Exit 0, no error line.

### 2.2 Defect F01 fixed: the second blocker of the shortcut from 29 m to 31 m
Edit: tests/track_generation/segment_table.gd `_f01()` shortcut rows `[20.0, 31.0, 42.0]` (was 29.0).
`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0:
```
SEGMENTS_COURSE id=metro_phase03 length_m=700.0 finish_s=680.0 checkpoints=[138.0, 365.0, 580.0] routes=3 proxies=48 connectors=4 rails=3 transfers=1 anchors=20 opportunities=33 launches=1 fingerprint=30639968b1b5ace7
SEGMENTS_ALONE id=F01 course=alone_f01 finish_s=245.0 routes=2 proxies=11 fingerprint=6e3560d63d343195
SEGMENTS_SUMMARY segments=8 failures=0 registry=res://resources/maps/segments/registry.tres layout=res://resources/maps/phase03_course.tres
```
Course fingerprint re-pinned in tests/track_generation/test_course_assembly.gd: old `619fb0472b439a79`, new
`30639968b1b5ace7` (reason: this fix).

### 2.3 `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd` (after the fix)
Exit 0. Every one of the 36 runs `problems=0` (F01 at 18 m/s: `rows=7 classes=25 steps=10699 problems=0`
at 60, `steps=33935 problems=0` at 120); `TRAVERSAL_COST_SUMMARY problems=0 msec=3990.0`.

### 2.4 `tools/dev/run_tests` (whole default run after the fix, before any new suite)
Exit 0: `TESTS_SUMMARY suites=140 tests=1025 failed=0`, `TESTS_DURATION run_msec=59296`. Slowest:
test_no_tunnelling 4335, hygiene/test_scripts 4143, test_recorded_scripts 3300, test_race_simulation 2210,
test_recovery 2193, test_race_progress 2146 ms.

### 2.5 New probe and checker v2
- After writing scripts/track_generation/traversal_probe.gd: `tools/dev/import` exit 0 (class
  `TraversalProbe` registered); `tools/dev/run_tests -- --filter=architecture` exit 0,
  `TESTS_SUMMARY suites=3 tests=33 failed=0` (`run_msec=9318`).
- After rewriting scripts/track_generation/traversal_checker.gd on the probe: `tools/dev/import` exit 0
  (class `TraversalChecker` registered, no error line). Not yet run (session 3: the cost tool first).

## 3. Session 3 (2026-12-31)

### 3.1 `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd` (checker v2 as left by session 2)
Exit 1. No runtime error. Every run of the course and of S01, U05, U06, R04, F01, F02 `problems=0`; R02 and R03
alone at every rate and speed named one problem each, e.g.
`TRAVERSAL_PROBLEM R02 60 12.0: I1: route 1 row 0 at 78.95 m is reached from no line and not from the start grid`.
Reading: alone, the branch of R02 and R03 forks from the generated lead-in, which holds no row, so only the start
grid lies behind the first row of the branch; v2 knew the grid only for rows of route 0. Not a defect of the
templates: a gap of the checker. `TRAVERSAL_COST_SUMMARY problems=8 msec=7534.1` (course 488.6, 428.5, 1395.2,
1239.3 ms; F01 248.5, 208.4, 799.9, 757.7 ms).

### 3.2 Whole default run at the start of session 3 (`tools/dev/run_tests`, before any session-3 edit)
Exit 1: `TESTS_SUMMARY suites=140 tests=1025 failed=1`, `TESTS_DURATION run_msec=59103`. The failure:
`res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns --
res://scripts/track_generation/traversal_checker.gd:152 has 102 columns` and `traversal_probe.gd:10 has 101
columns` (fixed in the rewrite below). Slowest: hygiene/test_scripts 4249, movement/test_no_tunnelling 4199,
race/test_recorded_scripts 3149, movement/test_recovery 2321, race/test_race_simulation 2219,
race/test_race_progress 2090, race/test_race_determinism 1764 ms; track_generation/test_segment_safe_options 774.
Filtered runs of the hygiene suite: `--filter=test_scripts.gd::test_scripts_are_indented` suite 237 ms;
`--filter=test_scripts.gd::test_every_script_loads` suite 4428 ms (the loads parse every script again).

### 3.3 Checker v3 (grid line, cheaper proofs) and the cost tool
Changes: the line of the start grid (where its racers have the base speed; a row closer to the grid gets the
racers of the grid at rest), lanes that no proxy of the row reaches tried first, late starts of plans from free
starts (the whole lead only if no late plan clears the row), one phase for a plan without a press in such a lane,
an anchor racer that runs free before the free starts begin is covered by them, no pass through a proxy or over a
gap under a protection. The cost tool now also runs the 36 checkers side by side.
`tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd` -> exit 0:
```
TRAVERSAL_COST course=course rate=60 speed=12.0 rows=26 classes=213 steps=15520 paths=213 problems=0 msec=275.9
TRAVERSAL_COST course=course rate=60 speed=18.0 rows=26 classes=215 steps=10825 paths=215 problems=0 msec=193.6
TRAVERSAL_COST course=course rate=120 speed=12.0 rows=26 classes=297 steps=45078 paths=297 problems=0 msec=731.2
TRAVERSAL_COST course=course rate=120 speed=18.0 rows=26 classes=299 steps=28692 paths=299 problems=0 msec=475.9
TRAVERSAL_COST course=R02 rate=60 speed=12.0 rows=5 classes=27 steps=2008 paths=27 problems=0 msec=33.0
TRAVERSAL_COST course=R03 rate=60 speed=12.0 rows=4 classes=23 steps=2201 paths=23 problems=0 msec=35.3
TRAVERSAL_COST course=F01 rate=120 speed=12.0 rows=7 classes=193 steps=33722 paths=193 problems=0 msec=459.7
TRAVERSAL_COST_SUMMARY problems=0 msec=3440.5
TRAVERSAL_COST_SIDE_BY_SIDE runs=36 problems=0 msec=1642.9 processors=12
```
(7 of the 36 `TRAVERSAL_COST` lines shown; every one of the 36 reads `problems=0`.)

### 3.4 A run-wide hold of the scripts, tried and reverted
Tried: tests/harness/data_hold.gd also holding every script of res://scripts, res://scenes and res://tests
(tests/run_all.gd). Whole default runs: `run_msec=58839` (one failure: a line of 102 columns in the new test)
and `run_msec=59284` (`TESTS_HELD files=481 changed=0`, the hygiene suite 343 ms instead of 4249 ms), against
59103 before: the parse moved to the start of the run and saved nothing beyond noise. Reverted (the three
harness files are as before).

### 3.5 Checker v3 with two more cuts, `tools/dev/godot --headless -s res://tests/track_generation/traversal_cost.gd`
Cuts: a vertical start state that two sets hold alike is one start (key: the vertical fields only); beyond
phase 0 a proof stops once the racer has acted and stands in the centre of a lane that no proxy of the row
reaches with nothing left to press. Exit 0; all 36 runs `problems=0`:
```
TRAVERSAL_COST course=course rate=60 speed=12.0 rows=26 classes=181 steps=9684 paths=181 problems=0 msec=184.7
TRAVERSAL_COST course=course rate=60 speed=18.0 rows=26 classes=183 steps=7668 paths=183 problems=0 msec=148.9
TRAVERSAL_COST course=course rate=120 speed=12.0 rows=26 classes=229 steps=23634 paths=229 problems=0 msec=443.2
TRAVERSAL_COST course=course rate=120 speed=18.0 rows=26 classes=231 steps=17647 paths=231 problems=0 msec=318.8
TRAVERSAL_COST course=F01 rate=120 speed=12.0 rows=7 classes=125 steps=13810 paths=125 problems=0 msec=189.3
TRAVERSAL_COST_SUMMARY problems=0 msec=2250.8
TRAVERSAL_COST_SIDE_BY_SIDE runs=36 problems=0 msec=825.2 processors=12
```
(The other 31 lines: S01 11 classes, U05 17, U06 13, R02 26 or 27, R03 23 or 26, R04 8, F01 77 or 125, F02 12;
all `problems=0`.)

### 3.6 Checks at the end of session 3 (after tests/track_generation/traversal_kit.gd was written, not yet used)
- `tools/dev/import` -> exit 0 (`TraversalChecker`, `TraversalProbe` registered; no error line).
- `tools/dev/run_tests -- --filter=test_scripts.gd` -> exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.
- `tools/dev/run_tests -- --filter=architecture` -> exit 0, `TESTS_SUMMARY suites=3 tests=33 failed=0`.
- Last whole default run on a tree with the same suites (the script hold of 3.4 reverted since; no suite of
  this task exists yet): `run_msec=59284`, its one failure the long line of the reverted test. Not rerun after
  the revert (the supervisor's run is authoritative).

## 4. Session 4 (2026-12-31)

### 4.1 Checks at the start of session 4 (tree as left by session 3)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=140 tests=1025 failed=0`,
  `TESTS_DURATION run_msec=58986`. Slowest: hygiene/test_scripts 4377, movement/test_no_tunnelling 4192,
  race/test_recorded_scripts 3272, movement/test_recovery 2175, race/test_race_simulation 2163,
  race/test_race_progress 2103, race/test_race_determinism 1775; track_generation/test_segment_safe_options 734.

### 4.2 First suite: tests/track_generation/test_traversal_reachability.gd
`tools/dev/run_tests -- --filter=test_traversal_reachability` (first version) -> exit 1, 4 of 5 tests passed:
the replay of every safe path of the course (4 configurations, 824 paths) in `RaceSimulation` passed (no hit,
no fall, end motion byte-equal), and so did I1 of the 36 configurations and the I2 bounds. The one failure was
an expectation of the test, not of the checker: start kinds GRID and SLIDING occur in none of the 36 checks
(kinds over all 36: `{ 1: 904, 6: 180, 4: 20, 2: 560, 5: 12 }` = FREE, ANCHOR, GRIND, AIRBORNE, EVENT): no
row of the data lies before the line of the start grid and no overhead row follows a row closer than the slide
bound. The test now states that; the fixtures exercise those two kinds. Suite 2455 ms (checks with the checkers
built on the main thread 1625 ms; built inside the side-by-side jobs 1407 ms).

### 4.3 test_no_tunnelling side by side (time of the default run)
The random cases of a rate are now drawn in their order on a worker thread per rate (each rate has its own
generator; the start of each case is drawn into the motion of the case before, as always, and kept as a copy)
and stepped in 12 parts per rate side by side, each part with its own two fixtures; the counts of the parts are
added. The formula test runs its two rates side by side. Proof that every case is decided as before:
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-test-time-budget/tunnel_tally_probe.gd`
before the change:
```
TUNNEL_TALLY rate=60 msec=1473 { "hits": 3055, "misses": 6945, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 165, "at_start": 1002, "lane_changes": 5993, "jumps": 4041, "slides": 2073, "lane_change_hits": 1764, "jump_hits": 1255, "slide_hits": 592, "at_cap": 3287, "thin": 3297, "fastest": 2444, "all_limits": 1013, "all_limit_hits": 389, "scheduled": 7761, "major_hits": 631, "later_tick_hits": 1398, "asked": 9826 }
TUNNEL_TALLY rate=120 msec=2108 { "hits": 3225, "misses": 6775, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 26, "at_start": 1065, "lane_changes": 5996, "jumps": 4007, "slides": 2070, "lane_change_hits": 1912, "jump_hits": 1304, "slide_hits": 591, "at_cap": 3289, "thin": 3240, "fastest": 2407, "all_limits": 1012, "all_limit_hits": 408, "scheduled": 7730, "major_hits": 642, "later_tick_hits": 1855, "asked": 14695 }
```
after (8 parts: 861 / 1161 ms; 12 parts, the version kept, every count equal to the line above):
```
TUNNEL_TALLY rate=60 msec=823 { "hits": 3055, "misses": 6945, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 165, "at_start": 1002, "lane_changes": 5993, "jumps": 4041, "slides": 2073, "lane_change_hits": 1764, "jump_hits": 1255, "slide_hits": 592, "at_cap": 3287, "thin": 3297, "fastest": 2444, "all_limits": 1013, "all_limit_hits": 389, "scheduled": 7761, "major_hits": 631, "later_tick_hits": 1398, "asked": 9826 }
TUNNEL_TALLY rate=120 msec=1114 { "hits": 3225, "misses": 6775, "missed": 0, "false_hits": 0, "wrong_moment": 0, "wrong_report": 0, "diverged": 0, "swept_only": 26, "at_start": 1065, "lane_changes": 5996, "jumps": 4007, "slides": 2070, "lane_change_hits": 1912, "jump_hits": 1304, "slide_hits": 591, "at_cap": 3289, "thin": 3240, "fastest": 2407, "all_limits": 1012, "all_limit_hits": 408, "scheduled": 7730, "major_hits": 642, "later_tick_hits": 1855, "asked": 14695 }
```
`tools/dev/run_tests -- --filter=test_no_tunnelling` -> exit 0, `tests=5 failed=0`, suite 2274 ms (4192 ms in
the whole run of 4.1).

### 4.4 `TraversalRules` and tests/track_generation/test_traversal_rules.gd
- `tools/dev/import` -> exit 0 (`TraversalRules` registered, no error line).
- `tools/dev/run_tests -- --filter=test_traversal_` (first run) -> exit 1: reachability 5/5 pass (2198 ms);
  rules 2 of 4 pass (I4 previews of the course and every template alone; every lane of every launch takes off
  without a press and lands without a hit, trick window inside the flight). The rules named one problem in 8
  configurations: `I5: the entry of rail 5802 at 160.85 m is out of the reach of a baseline jump at 12.0 m/s
  from a free racer in lane 1` (course, both rates and speeds; `rail 2802 at 73.15 m` for R03 alone). Reading:
  a gap of the rule, not of the template. A snap needs a racer that is not rising (`RailField.entry`), so the
  jump starts about a jump length before the entry volume; the rule had only allowed triggers after the free
  start that the row at 24 m of the deck (`..L`, lane 2 only) sets for every lane, too late for lane 1. Fixed:
  the racer starts free in the lane of the rail one jump and 1 m before the entry volume (later only if the
  reachable set is free only later there) and meets whatever stands in its own lane; the first trigger tried is
  the falling crossing of the rail height. Rerun: `tools/dev/run_tests -- --filter=test_traversal_rules` ->
  exit 0, `tests=4 failed=0` (1335 ms, most of it the 36 checker runs that it shares with the reachability
  suite in a whole run).

### 4.5 Pilot runs of test_segment_safe_options retired (guide rule 18)
Kept: the rule-10 test (free lane, room between rows). The proxy runs of the pilot are replaced by I1 of the
checker (every row, every state of the reachable set, both rates and speeds, replayed in `RaceSimulation` for
the course); the run over every lane of the drop deck by the launch test of test_traversal_rules.gd.

### 4.6 Whole default run after 4.2 to 4.5
`tools/dev/run_tests` -> exit 1: `TESTS_SUMMARY suites=142 tests=1030 failed=1`,
`TESTS_DURATION run_msec=58098` (58986 before the session's work). The failure:
`hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns` --
traversal_rules.gd:252 and test_traversal_reachability.gd:108 have 101 columns (both fixed after the run).
Suite times: test_traversal_reachability 1959 ms, test_traversal_rules 115 ms, test_no_tunnelling 2155 ms,
test_segment_safe_options 2 ms (was 734).

### 4.7 After the two line fixes (session 4)
- `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `TESTS_SUMMARY suites=1 tests=7 failed=0`.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=142 tests=1030 failed=0`,
  `TESTS_DURATION run_msec=58561` (`TESTS_INFO passed=1030 skipped=0 engine_warnings=0`). Slowest: hygiene
  4319, recorded_scripts 3256, recovery 2299, no_tunnelling 2241, race_simulation 2220, race_progress 2102,
  test_traversal_reachability 2076, race_determinism 1755 ms; test_traversal_rules 103 ms.

## 5. Session 5 (2026-12-31)

### 5.1 Checks at the start of session 5 (tree as left by session 4)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=142 tests=1030 failed=0`,
  `TESTS_DURATION run_msec=58695` (`TESTS_INFO passed=1030 skipped=0 engine_warnings=0`). Slowest:
  hygiene/test_scripts 4362, race/test_recorded_scripts 3169, movement/test_recovery 2310,
  movement/test_no_tunnelling 2219, race/test_race_simulation 2133, race/test_race_progress 2104,
  track_generation/test_traversal_reachability 1971, race/test_race_determinism 1784 ms.

### 5.2 Negative fixtures: tests/track_generation/test_traversal_fixtures.gd
Six tests on copies of the courses (`duplicate_deep(Resource.DEEP_DUPLICATE_ALL)`), each with one value
changed, at 60 and 120 ticks/s and 12 and 18 m/s (checker and rules side by side):
- I1: S01 row 1 made `BBBBB` -> the checker names `I1: route 0 row 1 at ... is unsolvable with baseline
  movement`.
- I2: S01 row 0 `BB.BB` and a row `BBB.B` 3.2 m behind it -> `I2: route 0 row 1 at ... lies ... m after
  route 0 row 0, less than the ... m in which a lane change and the one queued behind it end`; the row
  behind them is proven.
- Start kinds that no row of the data needs: a row `.L...` at 5 m, before the line of the start grid ->
  problems none, 4 paths of kind GRID (one per start lane), all four configurations; a second `.O.O.` row
  with 9.0 m of room behind the first (more than the jump bound of 8.4 m, less than the slide bound of
  9.6 m) at 12 m/s, both rates -> problems none, paths of kind SLIDING. (With 8.0 m of room at both
  speeds the fixture also made hundreds of airborne starts and cost about 0.95 s; now about 0.57 s
  filtered, cold.)
- I3: the transfer window of R03 0.005 s -> `TraversalRules`: `I3: the window of transfer %d is zero ticks
  wide`. I5: the rail of R02 at 2.5 m -> `I5: the entry of rail %d at %.2f m is out of the reach of a
  baseline jump`; the second rail of R03 ending 0.5 m after the transfer window -> `I5: transfer %d needs
  a lane change faster than`.
- I6: an anchor of F02 alone 5 m beyond its finish gate -> the course: `anchor %d must lie between the start
  and the finish gate`; the rules: `I6: the anchor at ... m of route 0 lies beyond the gate of stage ...`.
- I4: a preview marker 2 m before the fork of the course and of U06 alone -> `the preview is too short`.
  Neighbour: R02 with an elevated piece of two lanes after U06 -> `lane count mismatch on the route
  'elevated'`.
- C2: the merge of the shortcut moved 10 m before the gate of the last checkpoint -> `RouteGraph` and the
  course: `connector %d leads into another stage`.
`tools/dev/run_tests -- --filter=test_traversal_fixtures` -> exit 0, `tests=6 failed=0` (first version
1661 ms filtered; `--filter=track_generation`, warm: 1613 ms; after the cut of the slide fixture the
grid/slide test alone 573 ms filtered).

### 5.3 test_race_determinism: the runs of both rates side by side (time of the default run)
`run_of` makes the runs of 60 and 120 ticks/s at its first call side by side (`Kit.run_side_by_side`): each
race is set up on the main thread (`prepare_race`) and stepped in a job (`step_race`, which loads no file
and calls no check); `run_race` = both in turn, as before, for the long test. Every pin is unchanged:
`tools/dev/run_tests -- --filter=test_race_determinism` -> exit 0, `tests=5 failed=0` (the pinned final
and sample hashes and end ticks 3794 / 7589 hold), suite 1479 ms filtered (1784 ms in the whole run of 5.1).

### 5.4 Whole default runs after 5.2 and 5.3
- First: `tools/dev/run_tests` -> exit 1, `TESTS_SUMMARY suites=143 tests=1036 failed=1`,
  `TESTS_DURATION run_msec=59317`. The failure: `hygiene/test_scripts.gd::test_scripts_are_indented_with_
  tabs_and_stay_inside_100_columns -- res://tests/track_generation/test_traversal_fixtures.gd:72 has 101
  columns` (a test name; shortened). Suite times: test_traversal_fixtures 1110 ms, test_race_determinism
  1416 ms (1784 before 5.3).
- The slide fixture then limited to 60 ticks/s at 12 m/s (about 0.4 s of checking at 120 ticks/s; every
  I7 and C2 fixture still runs at both rates and speeds), `tools/dev/import` exit 0, and
  `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=143 tests=1036 failed=0`,
  `TESTS_DURATION run_msec=59232` (`TESTS_INFO passed=1036 skipped=0 engine_warnings=0`). Suite times:
  test_traversal_fixtures 850, test_race_determinism 1366, test_traversal_reachability 2047,
  test_traversal_rules 106 ms. Slowest: hygiene 4407, recorded_scripts 3231, recovery 2344,
  race_simulation 2222, no_tunnelling 2215, race_progress 2084 ms. Room left: about 0.77 s.

## 6. Session 6 (2026-12-31)

### 6.1 Start
- `tools/dev/import` -> exit 0, no error line.

### 6.2 test_recovery: two tests side by side (time of the default run)
The head-on test (360 cases) and the ten-quiet-seconds test (26 runs) now build every case (fixture,
proxies from the shape files) on the main thread, run the crashes / `watch` side by side
(`WorkerThreadPool`, one fixture per job, no file and no check in a job) and make every check after,
unchanged. `tools/dev/run_tests -- --filter=movement/test_recovery` -> exit 0, `tests=14 failed=0`,
suite 2368 ms before, 1941 ms after; `--filter=test_recovery.gd::test_a_racer_that_crashed_head_on`
807 ms before, 510 ms after (exit 0 both).

### 6.3 Checkpoint guards C1 to C7: tests/track_generation/test_checkpoint_guards.gd
New: tests/track_generation/gate_judge.gd (judge of C1-C5, C7 and the C6 observer, from course data
only), tests/track_generation/gate_windows.gd (placed windows), the rules cache moved into
traversal_kit.gd (`ruled()`, shared with test_traversal_rules.gd), `rail_entries(rules)`.
- First run `tools/dev/run_tests -- --filter=test_checkpoint_guards` -> exit 1, 4 of 5 pass (no judge
  violation in any of the 36 configurations; every gate and connector crossed); the hop placement
  pressed JUMP, but the grind hop is JUMP_CONTEXT (a defect of the placement, fixed).
- Phase times (temporary print, removed): `GUARD_TIME rules_msec=1253 setup_msec=63
  windows_msec=1286 ticks=11683 placements=720`; after the cuts (random sample 4 per configuration of
  0.5 s, lead 1.15 m, run-out 0.4 m): `rules_msec=1326 setup_msec=70 windows_msec=670 ticks=5457
  placements=576`. One run with the cuts failed `merges reached by two racers in one tick: 1 of 2` on
  the course (the pair landed in two windows: the sort is not stable); fixed with placement groups
  (`batches_of`). Then exit 0, `tests=5 failed=0` (suite 2471 ms filtered, with the 36 checker and rules
  runs that the whole run shares).

### 6.4 Whole default run after 6.2 and 6.3
`tools/dev/run_tests` -> exit 1: `TESTS_SUMMARY suites=144 tests=1041 failed=1`,
`TESTS_DURATION run_msec=59374`. The failure: hygiene, `gate_windows.gd:235 has 104 columns` and
`test_checkpoint_guards.gd:102 has 101 columns` (both fixed; `--filter=test_scripts.gd::
test_scripts_are_indented` -> exit 0, 1/1). Suite times: test_checkpoint_guards 1969 (it now makes the
shared checker and rules runs), test_traversal_reachability 818 (was 2047), test_traversal_rules 69,
test_recovery 1832 ms. Room: only about 0.6 s; more time must be freed before the I3 windows test.

## 7. Session 7 (2026-12-31)

### 7.1 Start (tree as left by session 6, after its two line fixes)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=144 tests=1041 failed=0`,
  `TESTS_DURATION run_msec=58979` (`TESTS_INFO passed=1041 skipped=0 engine_warnings=0`,
  `TESTS_LONG held_back=19 included=0`). Slowest: hygiene/test_scripts 4593, race/test_recorded_scripts
  3075, race/test_race_progress 2124, movement/test_no_tunnelling 2124, race/test_race_simulation 2118,
  track_generation/test_checkpoint_guards 1895, movement/test_recovery 1762, race/test_race_determinism
  1375 ms; test_traversal_fixtures 820, test_traversal_reachability 832, test_traversal_rules 77 ms.

### 7.2 The guard tool tests/track_generation/traversal_guards.gd (with tests/track_generation/gate_fuzz.gd)
`tools/dev/import` -> exit 0. Two sizing runs with small fuzz counts (the file
`traversal_guards_sizing.jsonl` holds the second; both exit 1 by design, since fewer than 2,000 course
sequences per rate add a failing `c6_count` line):
- `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_sizing.jsonl --sequences=40 --alone=4`
  -> exit 1, 200 lines, 195 pass. Failing: the two `c6_count` lines, and `c6_fuzz` of F01 alone at
  120/12, 120/18 and 60/12: `route 1 is taken by no sequence` (4 random sequences each; the shortcut
  was taken at 60/18). Every reachability, replay (1676 paths, 824 of the course), rules, preview,
  course-data and window line (1584 placements) passes; no judge violation in any fuzz race.
  `msec_by_part` reachability 1309, replay 1595, rules/previews/data 54, windows 2030, fuzz 15139.
- The same with `--sequences=40 --alone=8` (after the fuzz was made to set up its races in waves of 24
  jobs) -> exit 1, 200 lines, 197 pass: `c6_count` twice and F01 alone at 120/18 (8 sequences, all
  on route 0); `msec` 25621, fuzz 20561. The 4 sequences added per configuration took the shortcut in
  3 of the 4 configurations that had missed it: chance, not a defect; the default per template is
  now 64 sequences per configuration.
- The full gate run, default counts (it finished just after the session-7 report was returned):
  `tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards.jsonl`
  -> exit 0, no `TRAVERSAL_GUARDS_FAIL` line:
```
TRAVERSAL_GUARDS_SUMMARY {"by_check":{"c1_c7_windows":36,"c2_c5_course_data":9,"c6_fuzz":36,"i1_i2_reachability":36,"i1_replay":36,"i3_i5_i6_rules":36,"i4_preview":9},"c6_course_sequences_per_rate":{"120":2000,"60":2000},"c6_routes_taken":{"120 route 0":2000,"120 route 1":1260,"120 route 2":756,"60 route 0":2000,"60 route 1":1260,"60 route 2":759},"c6_sequences_per_rate":{"120":3024,"60":3024},"configurations":36,"failed":0,"failed_checks":{},"inject":[],"lines":198,"msec":596952,"msec_by_part":{"fuzz":592137,"reachability":1205,"replay":1565,"rules_previews_data":56,"windows":1989},"passed":198,"processors":12,"replayed_paths":{"all":1676,"course":824},"seed":20270103,"summary":"traversal_guards","verdict":"pass","window_placements":1584}
```
  198 lines, all pass; 2,000 C6 sequences per rate on the course (3,024 per rate with the templates
  alone), every route of the course taken at both rates; 1676 safe paths replayed (824 of the course);
  about 10 minutes (fuzz 592 s on 12 processors).

### 7.3 I3 perfect windows and the layer scan (filtered, session 7)
- New suite tests/track_generation/test_traversal_windows.gd: `tools/dev/run_tests --
  --filter=test_traversal_windows` -> exit 0, `TESTS_SUMMARY suites=1 tests=2 failed=0`, suite 1805 ms
  (including the 36 shared checker runs that a whole run makes once; measured while the tool ran in the
  background). Every window of every configuration opens at or after `TraversalChecker.free_from`.
- tests/architecture/test_layer_rules.gd `KNOWN_SIMULATION_SCRIPTS` + traversal_probe.gd,
  traversal_checker.gd, traversal_rules.gd: `tools/dev/run_tests -- --filter=architecture` -> exit 0,
  `TESTS_SUMMARY suites=3 tests=33 failed=0`.
- No whole default run after these additions yet (last whole run: 7.1, 58979 ms, before the windows suite).

## 8. Session 8 (2026-12-31)

### 8.1 Start
- `tools/dev/import` -> exit 0, no error line (the `.uid` of test_traversal_windows.gd was made).
- `tools/dev/run_tests` -> exit 1: `TESTS_SUMMARY suites=145 tests=1043 failed=1`,
  `TESTS_DURATION run_msec=60450` (over the 60 s rule). `tools/dev/run_tests -- --filter=hygiene` named
  the failure: `test_traversal_windows.gd:68 has 101 columns` (a message text; shortened).

### 8.2 Time of each test (measuring tool, evidence only)
New tool `development/autonomy/evidence/03-traversal-validation/case_times.gd` runs suites with the real
runner, quietly, and prints `CASE_TIME msec=<n>` per test. The slowest tests that still stepped their two
rates one after the other:
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/race/test_race_simulation.gd res://tests/race/test_race_progress.gd res://tests/movement/test_hazard_run.gd`
-> exit 0: test_race_progress scripted ranking 1148, test_race_simulation overlap 737, test_hazard_run
recovery bytes 639, test_race_progress staggered ranking 588, set-up change 397, hard limit 356 ms.
The traversal suites (same tool): test_checkpoint_guards first test 2005 ms (the shared 36 checker and
rules runs and the placed windows), the replay 793 ms, fixtures 361 / 339 / 120 ms, windows 306 ms.

### 8.3 Experiments that did not pay, reverted
- `Kit.run_side_by_side` (tests/race/race_kit.gd) with a group of high priority
  (`add_group_task(job, count, -1, true)`, all 12 threads instead of the low-priority share 0.3 x 12 = 3):
  checker test 1322 -> 1753 ms, replay 970 -> 1204 ms (slower: the jobs contend). With 6 tasks:
  1406 / 818 ms. Reverted: the default group (3 threads) is the fastest on this machine.
- The replay of the course in 2 or 4 races per configuration (8 or 16 jobs, also with a course copy
  per race): 791, 953, 970 ms against 793 ms. Reverted (kept: a new check that the number replayed
  equals the number of safe paths of the course).
- Threaded loading of the scripts that the hygiene suite loads
  (`development/autonomy/evidence/03-traversal-validation/load_probe.gd`, fresh process each):
  `-- sequential` -> `LOAD_PROBE mode=sequential scripts=408 missing=0 msec=10468`; `-- threaded` ->
  `LOAD_PROBE mode=threaded scripts=408 missing=0 msec=10469`. The compile is serialized: no change made.

### 8.4 Cuts kept: the rates of five tests side by side (every check kept, made after the jobs)
- tests/race/test_race_progress.gd: the scripted ranking test and the staggered ranking test set up
  their race per rate on the main thread, step it in a job (`_run_scripted_course_race`,
  `_run_staggered_race`, no check inside) and check after; the in-loop finish-tick check is kept by
  recording the finish tick of the state of each FINISHED tick next to that tick. 1148 -> 834 ms and
  588 -> 447 ms (case_times, all pass).
- tests/race/test_race_simulation.gd: the overlap test (`check_shared_races`: the race of four and the
  four races alone of both rates, 10 jobs, each keeping its racers' bytes after every tick, compared
  after) 737 -> 420 ms; the set-up change test (4 jobs keeping events and snapshot per tick)
  389 -> 220 ms; the hard-limit test (a job per rate) 340 -> 263 ms. `case_times` on the suite -> exit 0,
  13 tests, every one passed. Long run of the overlap test:
  `tools/dev/run_tests -- --long --filter=test_race_simulation.gd::test_four_racers` -> exit 0,
  `TESTS_SUMMARY suites=1 tests=2 failed=0`, `TESTS_LONG held_back=0 included=1`.

### 8.5 Whole default run after 8.1 to 8.4
`tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1043 failed=0`,
`TESTS_DURATION run_msec=59324` (`TESTS_INFO passed=1043 skipped=0 engine_warnings=0`,
`TESTS_LONG held_back=19 included=0`). Suite times: race_progress 1693 (2150 in 8.1), race_simulation
1613 (2218), checkpoint_guards 2022, fixtures 835, reachability 849, rules 80, windows 381 ms. Slowest:
hygiene 4727, recorded_scripts 3244, no_tunnelling 2274, checkpoint_guards 2022, recovery 1892 ms.

### 8.6 Interface document (after docs/ARCHITECTURE.md section 4.30 and the `IMPLEMENTED` entries)
`tools/dev/run_tests -- --filter=architecture` -> exit 0, `TESTS_SUMMARY suites=3 tests=33 failed=0`
(interface document 6/6: the blocks of `TraversalProbe`, `TraversalChecker` and `TraversalRules` equal their
scripts). Measured while the injected tool run of 8.7 ran in the background (times not comparable).

### 8.7 Injected tool run: started, not finished in session 8
`tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_injected.jsonl --inject=gate_skip_connector,impossible_row`
was started in the background; when session 8 ended its file held no summary line yet. No result is
claimed; it is to be run again (session 9).

## 9. Session 9 (2026-12-31)

### 9.1 Start
- `tools/dev/import` -> exit 0, no error line.

### 9.2 Injected tool run (rerun from the start; it overwrote the file)
`tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_injected.jsonl --inject=gate_skip_connector,impossible_row`
-> exit 1 (as required). The file has 203 check lines and the summary (204 lines). Output, the five fail lines
shortened to their named reasons:
```
TRAVERSAL_GUARDS_FAIL {"check":"c2_c5_course_data","course":"course+gate_skip_connector","problem_count":6,"problems":["course: the mapped progress of route 2 must rise along it: its gates and ends must lie in the order of their progress","course: connector 3 leads into another stage: stage 3 at the end of route 2, stage 2 where it joins route 0","route graph: the mapped progress of route 2 must rise along it: ...","route graph: connector 3 leads into another stage: stage 3 at the end of route 2, stage 2 where it joins route 0","gate judge: connector 3 joins stage 3 to stage 2","race: the race refuses the course"], ...}
TRAVERSAL_GUARDS_FAIL {"check":"i1_i2_reachability","course":"S01+impossible_row","rate":60,"speed":12.0,"problems":["I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","6 safe paths for 7 start classes"], ...}
(the same line for S01+impossible_row at 60/18, 120/12 and 120/18)
TRAVERSAL_GUARDS_SUMMARY {"by_check":{"c1_c7_windows":36,"c2_c5_course_data":10,"c6_fuzz":36,"i1_i2_reachability":40,"i1_replay":36,"i3_i5_i6_rules":36,"i4_preview":9},"c6_course_sequences_per_rate":{"120":2000,"60":2000},"c6_routes_taken":{"120 route 0":2000,"120 route 1":1260,"120 route 2":756,"60 route 0":2000,"60 route 1":1260,"60 route 2":759},"c6_sequences_per_rate":{"120":3024,"60":3024},"configurations":36,"failed":5,"failed_checks":{"c2_c5_course_data":1,"i1_i2_reachability":4},"inject":["gate_skip_connector","impossible_row"],"lines":203,"msec":606833,"msec_by_part":{"fuzz":601875,"reachability":1271,"replay":1553,"rules_previews_data":53,"windows":2038},"passed":198,"processors":12,"replayed_paths":{"all":1676,"course":824},"seed":20270103,"summary":"traversal_guards","verdict":"fail","window_placements":1584}
```
Every line of the gate run (7.2) passes again (198); only the five added lines fail, each naming its defect.

### 9.3 I3 for the route transitions: the question of session 7 settled by a test
Reading: `MovementIntegrator` takes `was_airborne` at (D), after the jump of (C) of the same tick, and
`GrindJudge.after_movement` sets `jump_tick` before `_judge_crossing`, so a take-off in the tick of the crossing
is inside the window (`docs/FLOW_SYSTEM.md` 20.6). New test
`tests/track_generation/test_traversal_windows.gd::test_every_route_transition_pays_inside_its_window_and_nothing_outside_it`
(course and U06 alone, 4 configurations each, every lane of the fork: a take-off one tick before the window ->
`outside_window`, its first tick and its last (the crossing tick) -> `granted` with 20 FLOW, a crossing on the
ground -> `not_airborne`; each lands on the branch without a hit). `tools/dev/run_tests --
--filter=test_traversal_windows` -> exit 0, `tests=3 failed=0` (measured while 9.2 ran; time not comparable).

### 9.4 The argument of the reachable set, tested
New test `tests/track_generation/test_traversal_reachability.gd::test_the_pace_of_a_baseline_racer_depends_on_neither_its_lane_nor_its_mode`
(eight baseline plans at the four configurations: position and speed equal to a free racer of the middle lane
in every tick, exact).

### 9.5 Validation metadata version 2
`tests/track_generation/segment_table.gd` `VALIDATION_VERSION` 1 -> 2 (the rules of this task).
`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd` -> exit 0,
`SEGMENTS_SUMMARY segments=8 failures=0`, course `fingerprint=30639968b1b5ace7` and every template alone with
its fingerprint unchanged (F01 `6e3560d63d343195`); the eight `.tres` files read `validation_version = 2`.

### 9.6 Runs after 9.3 to 9.5
- `tools/dev/run_tests -- --filter=track_generation` -> exit 0, `TESTS_SUMMARY suites=11 tests=62 failed=0`.
- `tools/dev/import` -> exit 0. `tools/dev/run_tests` -> exit 1: `TESTS_SUMMARY suites=145 tests=1045
  failed=1`, `TESTS_DURATION run_msec=59584`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19`.
  The failure: hygiene, `test_traversal_reachability.gd:133` and `:137` have 102 columns (fixed: the lines
  split, the checks the same). `tools/dev/run_tests -- --filter=hygiene` -> exit 0, `tests=7 failed=0`.
  Suite times in the whole run: checkpoint_guards 1962, fixtures 805, reachability 824, rules 73, windows
  551 ms.
- No whole run after the fix yet (next session).

## 10. Session 10 (2027-01-01)

### 10.1 Start (tree as left by session 9, after its line fix)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1045 failed=0`,
  `TESTS_DURATION run_msec=60145` (OVER the 60 s rule; `TESTS_INFO passed=1045 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`). Every suite a
  little slower than in 9.6 (hygiene 4747, checkpoint_guards 2062, fixtures 869, reachability 865, windows
  560 ms): 0.4 s of room was not enough.

### 10.2 Time of each test (measuring tool of 8.2)
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/movement/test_hazard_field.gd res://tests/movement/test_hazard_run.gd res://tests/track_generation/test_traversal_windows.gd res://tests/track_generation/test_checkpoint_guards.gd res://tests/flow/test_flow_speed.gd res://tests/flow/test_trick_landing.gd res://tests/movement/test_free_run.gd res://tests/race/test_route_progress.gd`
-> exit 0, `CASE_TIMES_SUMMARY run_msec=10523 failed=0`. Slowest tests that still ran their rates one after
the other: test_hazard_field queries 1096, test_route_progress race over every route 972 (four tours),
test_hazard_run recovery bytes 609 and another script 340 ms. The route-transition test of
test_traversal_windows takes 173 ms: the cut planned in session 9 (one lane per fork) would gain little and
was not made (every fork lane stays checked).

### 10.3 Cuts kept: runs side by side, prepared on the main thread (every check kept, made after the jobs)
- tests/movement/test_hazard_field.gd `test_the_queries_give_the_answers_of_a_search_through_all_proxies`:
  fixture, generator, proxies, both fields and the search lists of each rate made on the main thread (the
  same draws), the 1500 queries per rate in a job (`_ask_queries`, `side_by_side`), the tallies checked
  after. 1096 -> 621 ms.
- tests/race/route_tour.gd: `run()` = `prepare()` (set-up, reads the tunables) + `step_to_end()` (the
  steps and the judge, no file, no check); tests/race/test_route_progress.gd `tour_of` prepares the four
  tours at its first use and steps them side by side (`Kit.run_side_by_side`). Race test 972 -> 509 ms.
- tests/movement/test_hazard_run.gd: `run_once` = `prepare_run` + `step_run` (the same steps); the 8 runs
  from the bytes inside each recovery and the 4 runs with a changed script or course step side by side,
  each on a fixture and a course of its own (the changed course is now built per rate, so its check
  "proxies of the course that were moved" is made per rate). 609 -> 318 ms and 340 -> 200 ms.
- `tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/case_times.gd -- res://tests/movement/test_hazard_field.gd res://tests/race/test_route_progress.gd`
  -> exit 0, `CASE_TIMES_SUMMARY run_msec=2058 failed=0`; the same for res://tests/movement/test_hazard_run.gd
  -> exit 0, `failed=0` (pinned hashes of both rates unchanged).
- `tools/dev/run_tests -- --long --filter=test_hazard_run` -> exit 0, `TESTS_SUMMARY suites=1 tests=8
  failed=0`, `TESTS_LONG held_back=0 included=1` (the long second run uses `run_once`).
- The tool that also uses the tour: `tools/dev/godot --headless -s res://tests/race/route_progress_report.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/route_progress_report_session10.txt`
  -> exit 0, `ROUTE_PROGRESS_SUMMARY routes=4 connectors=6 runs=4 changes=44 falls=8 merges=24 failed=0
  verdict=pass`.

### 10.4 Whole default run after 10.3
`tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1045 failed=0`,
`TESTS_DURATION run_msec=58209` (`TESTS_INFO passed=1045 skipped=0 engine_warnings=0`,
`TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`). Suite times: hazard_field 741
(1433 in 10.1), hazard_run 859 (1353), route_progress 641 (1084); checkpoint_guards 1909, fixtures 839,
reachability 877, rules 85, windows 559 ms. Slowest: hygiene 4731, recorded_scripts 3102, no_tunnelling
2187, checkpoint_guards 1909, recovery 1808 ms.

### 10.5 Final checks (after docs/TECHNICAL_PLAN.md TD-061 item 10, the last file that a test reads)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1045 failed=0`,
  `TESTS_DURATION run_msec=57865` (`TESTS_INFO passed=1045 skipped=0 engine_warnings=0`,
  `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`): 2.1 s under the rule of 60 s.
  Suite times: checkpoint_guards 1913, fixtures 837, reachability 827, rules 77, windows 561, hazard_field
  747, hazard_run 900, route_progress 635 ms. The edits after this run are in docs/KNOWN_ISSUES.md and
  docs/DEVELOPMENT_STATUS.md, which no test reads (no `res://docs/` path of a test names them).

## 11. Session 11 (2027-01-01)

### 11.1 Start: the final checks (tree as left by session 10; no file of the project changed before them)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1045 failed=0`,
  `TESTS_DURATION run_msec=58435 since_engine_start_msec=58655` (`TESTS_INFO passed=1045 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`): 1.6 s under
  the rule of 60 s. Suite times: checkpoint_guards 2090, fixtures 850, reachability 844, rules 77, windows
  562, hazard_field 722, hazard_run 890, route_progress 661 ms. Slowest: hygiene 4705, recorded_scripts
  3293, no_tunnelling 2254, checkpoint_guards 2090, recovery 1833 ms.

### 11.2 The gate run of the tool again, on the final tree (into a new file; 7.2 stays as it was)
Why: the course and template data files (`resources/maps/phase03_course.tres`, `registry.tres`, the eight
segment `.tres`) and `tests/track_generation/segment_table.gd` were last written in 9.5 (validation metadata
version 2, fingerprints unchanged), after the runs of 7.2 and 9.2. Apart from these, no script of `scripts/`
and no file that the tool loads changed after 9.2 (files listed by modification time; the session-10 edits
are in tests/movement/test_hazard_field.gd, tests/movement/test_hazard_run.gd, tests/race/route_tour.gd and
tests/race/test_route_progress.gd, which the tool and its kits do not load).
`tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_session11.jsonl`
(in the background) -> exit 0, no `TRAVERSAL_GUARDS_FAIL` line; the whole console output:
```
TRAVERSAL_GUARDS_SUMMARY {"by_check":{"c1_c7_windows":36,"c2_c5_course_data":9,"c6_fuzz":36,"i1_i2_reachability":36,"i1_replay":36,"i3_i5_i6_rules":36,"i4_preview":9},"c6_course_sequences_per_rate":{"120":2000,"60":2000},"c6_routes_taken":{"120 route 0":2000,"120 route 1":1260,"120 route 2":756,"60 route 0":2000,"60 route 1":1260,"60 route 2":759},"c6_sequences_per_rate":{"120":3024,"60":3024},"configurations":36,"failed":0,"failed_checks":{},"inject":[],"lines":198,"msec":644970,"msec_by_part":{"fuzz":639854,"reachability":1299,"replay":1600,"rules_previews_data":58,"windows":2159},"passed":198,"processors":12,"replayed_paths":{"all":1676,"course":824},"seed":20270103,"summary":"traversal_guards","verdict":"pass","window_placements":1584}
```
Every count equals 7.2 (198 lines, all pass; 2,000 course sequences per rate, the same routes taken, 1676
paths replayed, 824 of the course, 1584 window placements); only the times differ (645 s here, 597 s in 7.2).
The wait for the summary line used a new read-only evidence helper:
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-traversal-validation/wait_for_summary.gd -- res://development/autonomy/evidence/03-traversal-validation/traversal_guards_session11.jsonl 540`
-> exit 0, `WAIT_FOR_SUMMARY_FOUND waited_msec=520139` and the same summary line.

### 11.3 The injected run of the tool again, on the final tree (into a new file; 9.2 stays as it was)
`tools/dev/godot --headless -s res://tests/track_generation/traversal_guards.gd -- --out=res://development/autonomy/evidence/03-traversal-validation/traversal_guards_injected_session11.jsonl --inject=gate_skip_connector,impossible_row`
(in the background) -> exit 1 (as required). The whole console output:
```
TRAVERSAL_GUARDS_FAIL {"anchors":20,"check":"c2_c5_course_data","connectors":4,"course":"course+gate_skip_connector","problem_count":6,"problems":["course: the mapped progress of route 2 must rise along it: its gates and ends must lie in the order of their progress","course: connector 3 leads into another stage: stage 3 at the end of route 2, stage 2 where it joins route 0","route graph: the mapped progress of route 2 must rise along it: its gates and ends must lie in the order of their progress","route graph: connector 3 leads into another stage: stage 3 at the end of route 2, stage 2 where it joins route 0","gate judge: connector 3 joins stage 3 to stage 2","race: the race refuses the course"],"rate":0,"routes":3,"speed":0.0,"stages":4,"verdict":"fail: course: the mapped progress of route 2 must rise along it: its gates and ends must lie in the order of their progress"}
TRAVERSAL_GUARDS_FAIL {"check":"i1_i2_reachability","classes":7,"course":"S01+impossible_row","lateral_bound_ticks":20,"paths":6,"problem_count":2,"problems":["I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","6 safe paths for 7 start classes"],"rate":60,"rows":2,"slide_bound_ticks":48,"speed":12.0,"start_kinds":{"ANCHOR":1,"FREE":5},"steps":813,"verdict":"fail: I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","vertical_bound_ticks":42}
TRAVERSAL_GUARDS_FAIL {"check":"i1_i2_reachability","classes":7,"course":"S01+impossible_row","lateral_bound_ticks":20,"paths":6,"problem_count":2,"problems":["I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","6 safe paths for 7 start classes"],"rate":60,"rows":2,"slide_bound_ticks":48,"speed":18.0,"start_kinds":{"ANCHOR":1,"FREE":5},"steps":794,"verdict":"fail: I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","vertical_bound_ticks":42}
TRAVERSAL_GUARDS_FAIL {"check":"i1_i2_reachability","classes":7,"course":"S01+impossible_row","lateral_bound_ticks":38,"paths":6,"problem_count":2,"problems":["I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","6 safe paths for 7 start classes"],"rate":120,"rows":2,"slide_bound_ticks":96,"speed":12.0,"start_kinds":{"ANCHOR":1,"FREE":5},"steps":1569,"verdict":"fail: I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","vertical_bound_ticks":84}
TRAVERSAL_GUARDS_FAIL {"check":"i1_i2_reachability","classes":7,"course":"S01+impossible_row","lateral_bound_ticks":38,"paths":6,"problem_count":2,"problems":["I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","6 safe paths for 7 start classes"],"rate":120,"rows":2,"slide_bound_ticks":96,"speed":18.0,"start_kinds":{"ANCHOR":1,"FREE":5},"steps":1537,"verdict":"fail: I1: route 0 row 1 at 45.50 m is unsolvable with baseline movement: no lane change, jump or slide clears it from a free racer in any lane","vertical_bound_ticks":84}
TRAVERSAL_GUARDS_SUMMARY {"by_check":{"c1_c7_windows":36,"c2_c5_course_data":10,"c6_fuzz":36,"i1_i2_reachability":40,"i1_replay":36,"i3_i5_i6_rules":36,"i4_preview":9},"c6_course_sequences_per_rate":{"120":2000,"60":2000},"c6_routes_taken":{"120 route 0":2000,"120 route 1":1260,"120 route 2":756,"60 route 0":2000,"60 route 1":1260,"60 route 2":759},"c6_sequences_per_rate":{"120":3024,"60":3024},"configurations":36,"failed":5,"failed_checks":{"c2_c5_course_data":1,"i1_i2_reachability":4},"inject":["gate_skip_connector","impossible_row"],"lines":203,"msec":617786,"msec_by_part":{"fuzz":612802,"reachability":1239,"replay":1576,"rules_previews_data":55,"windows":2072},"passed":198,"processors":12,"replayed_paths":{"all":1676,"course":824},"seed":20270103,"summary":"traversal_guards","verdict":"fail","window_placements":1584}
```
The same five fail lines and counts as 9.2: the gate-skipping connector is named ("connector 3 leads into
another stage", the judge's "connector 3 joins stage 3 to stage 2", "the race refuses the course") and the
impossible row is named ("I1: route 0 row 1 at 45.50 m is unsolvable") at all four configurations; the other
198 lines pass. (A first wait with the helper of 11.2 ended at its 540 s limit, exit 1
`WAIT_FOR_SUMMARY_TIMEOUT`, before the run ended after 618 s.)

### 11.4 Final checks on the tree as it is left (with the helper and the two new jsonl files of 11.2/11.3)
- `tools/dev/import` -> exit 0, no error line.
- `tools/dev/run_tests` -> exit 0: `TESTS_SUMMARY suites=145 tests=1045 failed=0`,
  `TESTS_DURATION run_msec=58834 since_engine_start_msec=59055` (`TESTS_INFO passed=1045 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`): 1.2 s under
  the rule of 60 s. Suite times: checkpoint_guards 2045, fixtures 861, reachability 862, rules 71, windows
  563 ms. Slowest: hygiene 4771, recorded_scripts 3245, no_tunnelling 2234, checkpoint_guards 2045,
  recovery 1903 ms. run_msec of the last four whole default runs: 58209, 57865, 58435, 58834 ms (10.4,
  10.5, 11.1, 11.4); before this task's suites: 58986 (4.1).
- Only this file and the handover changed after this run (no test reads either).
