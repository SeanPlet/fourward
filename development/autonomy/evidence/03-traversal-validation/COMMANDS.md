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
