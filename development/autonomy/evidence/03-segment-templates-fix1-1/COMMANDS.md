# 03-segment-templates-fix1-1: commands and outcomes

Repair of the review `REV-03-segment-templates` (cycle 1). Every command was run from the repository root.
Outputs are copied from the tool results; nothing here is estimated.

## 1. Session 1 (2026-12-31): defect 2, `assembler-ignores-registry-problems`

Changed before these runs: `scripts/track_generation/segment_registry.gd` (new `entry_problems()`; `problems()`
gives the same reasons in the same order as before), `scripts/track_generation/track_assembler.gd` (`assemble`
and `assemble_alone` list the registry findings with the prefix "registry: " and hand out no course),
`tests/track_generation/test_course_assembly.gd` (new test
`test_a_registry_with_a_problem_of_its_own_yields_no_course`), `docs/ARCHITECTURE.md` (the block of
`SegmentRegistry` in section 4.29 names `entry_problems`).

### 1.1 `tools/dev/run_tests -- --filter=track_generation` -> exit 0
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=1 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=426
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=292
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=61
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=783
TESTS_DURATION run_msec=9281 since_engine_start_msec=9492
TESTS_INFO passed=36 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=5 tests=36 failed=0
```
test_course_assembly.gd has 9 tests (8 before): the new one is the negative test of defect 2. It checks the
exact reasons "registry: duplicate id: the segment 'U05' stands twice in the registry" (course and one template
alone), "registry: entry 8 of the registry is empty" and "registry: unknown neighbour: the segment 'F02' allows
'X99', which the registry does not hold", and that a problem of a template is named once.

### 1.2 `tools/dev/run_tests -- --filter=architecture` -> exit 0
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=9148 since_engine_start_msec=9348
TESTS_INFO passed=33 skipped=0 engine_warnings=0 filter=architecture
TESTS_SUMMARY suites=3 tests=33 failed=0
```

### 1.3 `tools/dev/run_tests -- --filter=hygiene` -> exit 0
```
TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7 failed=0 skipped=0
TESTS_DURATION run_msec=9691 since_engine_start_msec=9943
TESTS_INFO passed=7 skipped=0 engine_warnings=0 filter=hygiene
TESTS_SUMMARY suites=1 tests=7 failed=0
```

### 1.4 Not run in session 1
`tools/dev/import` and the whole `tools/dev/run_tests` were not run after these edits (no new script file, so no
new `.uid`). The last whole run known is the reviewer's on the tree before this repair: `suites=139 tests=1018
failed=0`, `run_msec=58961` (REVIEW.md section 2).

## 3. Session 3 (2026-12-31): defect 1, `branch-deck-intersects-main-lanes` (in work, not finished)

Session 2 left no note; its code was found on disk (world mapping with knots in `scripts/race`, shapes of branch
tracks in `scripts/track_generation`, a first `route_clearance.gd`). Session 3 wired the assembler, rewrote the
check and wrote the new layout. Outputs below are copied from the tool results.

### 3.1 Before: the new check on the OLD data files (`tools/dev/run_tests -- --filter=test_course_assembly`, exit 1)
Run after the assembler asked `RouteClearance.problems` and before the table was changed. The check names the
places of the review (the reviewer measured 204.25 to 435.75 m on the main route, which is 4.25 to 235.75 m on
route 1; the check samples every 2 m):
```
problems of the assembly: expected <[]> but got <["course: surface clearance: route 1 from 6.0 m to 234.0 m lies on ground of route 0 with as little as 0.32 m between the two surfaces: they must be one surface...>
U06 alone is assembled: ["course: surface clearance: route 1 from 6.0 m to 42.0 m lies on ground of route 0 with as little as 0.32 m between the two surfaces: they must be one surface or at least 3.6 m apart", "course: proxy clearance: proxy 24 of route 0 stands on ground of route 1, at 17.5 m of it, inside its room: from its surface to 3.6 m above it"]
R02 alone is assembled: ["course: surface clearance: route 1 from 4.0 m to 142.0 m lies on ground of route 0 with as little as 0.53 m between the two surfaces: ...", "course: proxy clearance: proxy 100010 of route 1 stands on ground of route 0, at 117.8 m of it, ...", "course: proxy clearance: proxy 100022 of route 1 stands on ground of route 0, at 139.8 m of it, ..."]
R03 alone is assembled: ["course: surface clearance: route 1 from 4.0 m to 142.0 m ... as little as 0.53 m ...", "course: proxy clearance: proxy 100012 of route 1 ... at 103.8 m of it ...", "course: proxy clearance: proxy 100020 of route 1 ... at 141.8 m of it ..."]
R04 alone is assembled: ["course: surface clearance: route 1 from 4.0 m to 64.0 m lies on ground of route 0 with as little as 0.32 m between the two surfaces: ..."]
F01 alone is assembled: ["course: surface clearance: route 1 from 2.6 m to 61.4 m lies on ground of route 0 with as little as 0.15 m between the two surfaces: ..."]
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=4 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=606
```

### 3.2 The data files written from the new table (`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd`, exit 0)
The tool assembles the course and each template alone and fails on any problem, the clearance findings among
them: `failures=0`. Fingerprint of the course: old pin `093c39b7f605f596`, new `619fb0472b439a79` (reason: the
layout of defect 1, and the knots of the centrelines now stand in the course).
```
SEGMENTS_COURSE id=metro_phase03 length_m=700.0 finish_s=680.0 checkpoints=[138.0, 365.0, 580.0] routes=3 proxies=48 connectors=4 rails=3 transfers=1 anchors=20 opportunities=33 launches=1 fingerprint=619fb0472b439a79
SEGMENTS_PLACED position=0 id=S01 routes=[0] start_s=[0.0] first_stage=0 origin=(0.0, 0.0, 0.0)
SEGMENTS_PLACED position=1 id=U05 routes=[0] start_s=[60.0] first_stage=0 origin=(0.0, 0.0, -60.0)
SEGMENTS_PLACED position=2 id=U06 routes=[0, 1] start_s=[150.0, 0.0] first_stage=1 origin=(12.3837, 0.0, -148.2607)
SEGMENTS_PLACED position=3 id=R02 routes=[0, 1] start_s=[230.0, 38.8472722477123] first_stage=1 origin=(5.783701, 0.0, -227.108)
SEGMENTS_PLACED position=4 id=R03 routes=[0, 1] start_s=[320.0, 128.847272247712] first_stage=1 origin=(5.783701, 0.0, -317.108)
SEGMENTS_PLACED position=5 id=R04 routes=[0, 1] start_s=[410.0, 218.847272247712] first_stage=2 origin=(5.783701, 0.0, -407.108)
SEGMENTS_PLACED position=6 id=F01 routes=[0, 2] start_s=[510.0, 0.0] first_stage=2 origin=(12.3837, 0.0, -505.9553)
SEGMENTS_PLACED position=7 id=F02 routes=[0] start_s=[630.0] first_stage=3 origin=(12.3837, 0.0, -613.9553)
SEGMENTS_ALONE id=S01 course=alone_s01 finish_s=105.0 routes=1 proxies=3 fingerprint=33b5a02b7b54d853
SEGMENTS_ALONE id=U05 course=alone_u05 finish_s=215.0 routes=1 proxies=6 fingerprint=4627684d231cd64b
SEGMENTS_ALONE id=U06 course=alone_u06 finish_s=205.0 routes=2 proxies=4 fingerprint=3c35a95747bec443
SEGMENTS_ALONE id=R02 course=alone_r02 finish_s=215.0 routes=2 proxies=11 fingerprint=57ff857d9ef6692d
SEGMENTS_ALONE id=R03 course=alone_r03 finish_s=215.0 routes=2 proxies=7 fingerprint=4da73f13c64cf92c
SEGMENTS_ALONE id=R04 course=alone_r04 finish_s=225.0 routes=2 proxies=1 fingerprint=184b1dcd42db972f
SEGMENTS_ALONE id=F01 course=alone_f01 finish_s=245.0 routes=2 proxies=11 fingerprint=05488571086e601b
SEGMENTS_ALONE id=F02 course=alone_f02 finish_s=130.0 routes=1 proxies=5 fingerprint=19f9fcbd10ba7630
SEGMENTS_SUMMARY segments=8 failures=0 registry=res://resources/maps/segments/registry.tres layout=res://resources/maps/phase03_course.tres
```

### 3.3 State at the end of session 3 (`tools/dev/run_tests -- --filter=track_generation`, exit 1: NOT finished)
```
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=607
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=7 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=324
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=62
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=767
TESTS_DURATION run_msec=9524 since_engine_start_msec=9725
TESTS_SUMMARY suites=5 tests=36 failed=7
```
The seven failures are the pins of the old layout in `test_phase03_course.gd` (fork 200, merge 440, branch
length 240, gate 165, "M" at 455.5, the shortcut that climbs, and `CourseAssembly.centerline_s`, which is gone);
that suite is not re-pinned yet. The safe-option suite passes on the new data (48 proxy runs and 3 drop runs per
speed and rate, counted by the suite). `test_course_assembly.gd` took 379 ms before the check was wired and 607
ms now: the check is too slow for the room under 60 s and is not optimised yet.
Not run in session 3: the architecture and hygiene filters, the whole `tools/dev/run_tests`.

## 4. Session 4 (2026-12-31): the check made fast, the suites re-pinned, the new suite, the architecture

Outputs are copied from the tool results. Not finished: the after-probe, the documents and the whole run.

### 4.1 Cost of the clearance check (`tools/dev/godot --headless -s res://development/autonomy/evidence/03-segment-templates-fix1-1/check_cost.gd`, exit 0)
Before (the check of session 3):
```
CHECK_COST what=assemble the course usec_each=16156.1
CHECK_COST what=RouteClearance.problems of the course usec_each=10526.0
CHECK_COST what=RaceCourse.problems of the course usec_each=2898.8
CHECK_COST what=RaceCourse.build_proxies of the course usec_each=515.6
CHECK_COST what=plan_at(0, 650 m) usec_each=17.8
CHECK_COST what=plan_at(1, 100 m) usec_each=9.6
CHECK_COST what=assemble the eight templates alone usec_each_set=31206
CHECK_COST what=RouteClearance.problems of the eight usec_each_set=18097
```
After (knot table per route, pairs of chunks listed once, pairs whose heights keep rule 1 skipped, proxies
looked up on partner chunks only; every station sampled instead of every second one):
```
CHECK_COST what=assemble the course usec_each=8706.2
CHECK_COST what=RouteClearance.problems of the course usec_each=2557.0
CHECK_COST what=RaceCourse.problems of the course usec_each=2582.7
CHECK_COST what=RaceCourse.build_proxies of the course usec_each=578.2
CHECK_COST what=plan_at(0, 650 m) usec_each=14.5
CHECK_COST what=plan_at(1, 100 m) usec_each=11.3
CHECK_COST phases of the course usec_each: closure=134 measure=814 pair_up=244 surface=714 proxy=1080 pairs=33
CHECK_COST what=assemble the eight templates alone usec_each_set=18220
CHECK_COST what=RouteClearance.problems of the eight usec_each_set=5793
```
A trial with chunks of 16 stations was slower (4053.4 us for the course) and was reverted.

### 4.2 The suites, each run alone after its last edit (exit 0 each)
`tools/dev/run_tests -- --filter=test_course_assembly`:
```
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=488
TESTS_SUMMARY suites=1 tests=9 failed=0
```
(607 ms with the check of session 3, 379 to 426 ms before any check.)
`tools/dev/run_tests -- --filter=test_phase03_course` (re-pinned to the new layout):
```
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=348
TESTS_SUMMARY suites=1 tests=12 failed=0
```
`tools/dev/run_tests -- --filter=test_route_clearance` (the new suite, with the negative fixtures):
```
TEST_SUITE res://tests/track_generation/test_route_clearance.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_route_clearance.gd msec=138
TESTS_SUMMARY suites=1 tests=5 failed=0
```
The last run of the whole filter `track_generation` in session 4 (before the re-pin of test_phase03_course.gd
was finished; exit 1 for a parse error of that suite, fixed afterwards): test_course_assembly 9 failed=0 (481
ms), test_segment_registry 9 failed=0 (57 ms), test_segment_safe_options 5 failed=0 (754 ms).

### 4.3 `tools/dev/run_tests -- --filter=architecture` -> exit 0
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TESTS_DURATION run_msec=9332 since_engine_start_msec=9539
TESTS_INFO passed=33 skipped=0 engine_warnings=0 filter=architecture
TESTS_SUMMARY suites=3 tests=33 failed=0
```
Before the blocks of docs/ARCHITECTURE.md were updated the same filter failed with 2 tests (every new public
declaration named, and "RouteClearance has a block in section 4").

### 4.4 Not run in session 4
`tools/dev/import` after the new suite file, the filters `track_generation` (all suites together) and
`hygiene`, and the whole `tools/dev/run_tests` (`run_msec` is not measured yet).

## 2. Open at the end of session 1
- Defect 1 (`branch-deck-intersects-main-lanes`): not started in code. The layout and the check are decided and
  written down in `development/autonomy/handovers/03-segment-templates-fix1-1.md`.
- Defect 3 (`unused-timing-probe-left-in-tests`): `tests/race/setup_cost.gd` and its `.uid` are still on disk; a
  worker has no delete command, so both are handed back in `delete_files`.
