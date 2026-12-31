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

## 5. Session 5 (2026-12-31): the after-probe, a regression found by the whole run, hygiene (NOT finished)

Outputs are copied from the tool results. The whole run does not pass yet (section 5.4).

### 5.1 `tools/dev/import` -> exit 0; `tools/dev/run_tests -- --filter=track_generation` -> exit 0
```
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_route_clearance.gd tests=5 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=9 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TESTS_DURATION run_msec=9474 since_engine_start_msec=9674
TESTS_INFO passed=41 skipped=0 engine_warnings=0 filter=track_generation
TESTS_SUMMARY suites=6 tests=41 failed=0
```
(The last of three runs of this filter in session 5, after every edit of section 5.3 and 5.4.)

### 5.2 The after-probe (`tools/dev/godot --headless -s res://development/autonomy/evidence/03-segment-templates-fix1-1/after_probe.gd`, exit 0)
Script `after_probe.gd`, whole output `after_probe_output.txt` (106 lines), both beside this file. It measures
by brute force through `RaceCourse.centerline_transform` / `to_world` (samples every 0.25 m along and 0.275 m
across each route; a racer stepped in `RaceSimulation`) and asks `RouteClearance` for no place. Its last line:
```
AFTER_SUMMARY phase03_and_alone_places_inside_a_room=0 phase03_ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=0 negative_fixtures_named=2 of 2 points_not_resolved=0
```
- Shared ground of the course, every sample one surface (largest difference 0.0 m), none inside the room of
  3.6 m: routes 0 and 1 at 190.00 to 214.75 m and 429.25 to 454.00 m of route 0 (0.00 to 23.75 m and 237.75 to
  261.69 m of route 1); routes 0 and 2 at 544.00 to 555.50 m and 608.50 to 620.00 m of route 0 (0.00 to 13.75 m
  and 50.25 to 64.00 m of route 2); routes 1 and 2 share none.
- `AFTER_PROXIES course=metro_phase03 proxies=48 on_ground_of_another_route=0 ids=[] inside_the_room_of_that_route=0 ids=[]`.
- 44 runs (11 at each of 60 and 120 ticks/s and 12 and 18 m/s): the reviewer's ramp run (lane 1 to 3 behind
  the fork), the climb before the merge in every lane, the jumps over proxy 92 and proxy 122 (feet 1.5 m, head
  3.3 m, no surface of another route above), the branch from fork to merge, both ends of the shortcut, the
  shortcut: `ticks_with_another_surface_nearer_than_the_room=0`,
  `ticks_with_a_surface_of_another_route_inside_the_body=0`, `hits=0 falls=0` in each.
- The eight templates alone: `places_inside_a_room=0` each.
- Negative fixture 1, the layout of the review made by hand: 17983 samples inside the room (54.25 to 145.75 m
  of the main route, least 0.067 m), proxy 14 inside the room of the branch, and 34 / 23 / 67 / 45 ticks with
  the ramp inside the body of a main-route racer in lane 3 (60/12, 60/18, 120/12, 120/18), `hits=0`.
- Negative fixture 2, U06 with its climb at 14 to 26 m: the assembler says `course: surface clearance: route 1
  from 14.1 m to 24.1 m lies on ground of route 0 with as little as 0.02 m between the two surfaces: they must
  be one surface or at least 3.6 m apart`; the brute force finds 14.25 to 23.75 m of route 1 (least 0.067 m)
  and 202.00 to 214.75 m of route 0 (least 0.016 m).

### 5.3 A regression of this repair, found by the first whole run of the repair, and its fix
`tools/dev/run_tests` (exit 1) and `tools/dev/run_tests -- --filter=test_race_screen` (exit 1):
```
TEST_FAIL res://tests/app/test_race_screen.gd::test_the_screen_hands_the_feedback_of_phase_02_to_the_camera_and_the_hud -- the rival beside the racer is in the view: expected <0> (int) but got <1> (int)
TESTS_SUMMARY suites=1 tests=13 failed=1
```
Cause: `CourseRoute.plan_at` (new in session 2) gave the origin for every position below 0 m, where HEAD
mapped `s` to `-s` behind the start line; the follow camera stands behind its racer and so stood on the start
line at the start of a race. Fix: `scripts/race/course_route.gd`, `plan_at` runs on backwards in the first
heading below 0 m. Checks added: `tests/race/test_race_course.gd` (-6.5 m on the greybox course; a line with
knots behind its start and beyond its last knot), `tests/track_generation/test_phase03_course.gd` (3 m behind
its fork the branch is the main route). After the fix:
```
TEST_SUITE res://tests/app/test_race_screen.gd tests=13 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=13 failed=0
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=13 failed=0
```
`tools/dev/run_tests -- --filter=tests/race/` -> `TESTS_SUMMARY suites=18 tests=148 failed=0`.

### 5.4 The whole run after that fix: NOT passing (`tools/dev/run_tests`, exit 1)
```
TESTS_DURATION run_msec=60461 since_engine_start_msec=60681
TESTS_INFO passed=1022 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=140 tests=1024 failed=2
```
- Failure A, hygiene: nine lines over 100 columns in files of sessions 3 and 4. Wrapped;
  `tools/dev/run_tests -- --filter=hygiene` -> `TEST_SUITE res://tests/hygiene/test_scripts.gd tests=7
  failed=0`, `TESTS_SUMMARY suites=1 tests=7 failed=0`.
- Failure B: its name stood in the part of the output that the tool cut; not found before the session ended.
  It is in none of tests/app, tests/architecture, tests/audio, tests/race, tests/racers,
  tests/track_generation and tests/ui (each seen with failed=0).
- `run_msec=60461` is over the rule of 60000 ms. Not repaired in session 5 (the handover names the next fix).
No whole run was made after the hygiene fix.

## 6. Session 6 (2026-12-31): the run time, the second failure of the whole run, a test of the branch shapes

Outputs are copied from the tool results of session 6 as its handover recorded them.

### 6.1 The run time: a fast path of the world mapping (`scripts/race/race_course.gd`)
Cause of the 60461 ms of section 5.4: since session 2 `RaceCourse.centerline_transform` went through `plan_at`
for every course, which builds two packed arrays per call, and the camera, the racer visuals and the stand-ins
call it every frame on the greybox course (a course without knots). Fix: for route 0 of a course without knots
`centerline_transform` returns `Transform3D(Basis.IDENTITY, Vector3(0.0, height, -s))` directly, the value
that HEAD returned; `plan_at` is unchanged. `tests/race/test_race_course.gd` compares the fast path with
`plan_at` at five places.
`tools/dev/run_tests -- --filter=test_race_course` -> exit 0:
```
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=13 failed=0
```
The whole `tools/dev/run_tests` after it -> exit 1 (one failure left, section 6.2), under 60000 ms:
```
TESTS_DURATION run_msec=58752
TESTS_SUMMARY suites=140 tests=1024 failed=1
```
(The suites of `tests/track_generation` in that run: 190 + 231 + 49 + 20 + 742 ms.)

### 6.2 Failure B of section 5.4, found and fixed
`tests/data/test_course_data.gd::test_every_exported_value_has_a_row_or_is_a_list_of_the_layout`: "greybox_course.tres
writes centerline_s", "... centerline_heading_deg", and the list of the exported properties of `RaceCourse`
(the two knot lists are new exported properties of session 2). Fix: `resources/maps/greybox_course.tres` writes
both lists, empty (the greybox course is straight), and `LAYOUT_PROPERTIES` of the suite names both.
`tools/dev/run_tests -- --filter=test_course_data` -> exit 0:
```
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=9 failed=0
```
Also run with failed=0 while looking for it: `--filter=tests/project/` (10 tests), `--filter=tests/harness/`
(43 tests).

### 6.3 A test of the shape of a branch track (`tests/track_generation/test_segment_registry.gd`)
`_branch_shape_problems` of `TrackSegmentDefinition` (session 2) had no test. New:
`test_a_branch_track_whose_shape_does_not_fit_its_lanes_names_it` (U06 with `lane_shift` 0: "... ends 6.600 m
from there"; R04 with a branch of 44 m: "... ends 1.153 m from there"; a branch that turns away, one that starts
askew, knots backwards, a knot without a heading).
`tools/dev/run_tests -- --filter=test_segment_registry` -> exit 0:
```
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=10 failed=0 skipped=0
TESTS_SUMMARY suites=1 tests=10 failed=0
```

### 6.4 Documents of session 6
`docs/TRACK_SEGMENT_GUIDE.md` rewritten for the repair (sections 1 to 6, the new section 6.5, 8, 9 with the new
rule 19, 11 and 12). No whole run was made in session 6 after sections 6.2 and 6.3.

## 7. Session 7 (2026-12-31): the documents, the last hygiene line, the final runs

Outputs are copied from the tool results of session 7.

### 7.1 `tools/dev/import` -> exit 0
The three steps `first_scan_filesystem`, `update_scripts_classes` (it lists `CourseRoute`, `RaceCourse`,
`RouteClearance`) and `loading_editor_layout` end with `[ DONE ]`; no error line.

### 7.2 Whole `tools/dev/run_tests` before the last fix -> exit 1 (one hygiene line)
The first whole run after sections 6.2 and 6.3:
```
TEST_FAIL res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- res://tests/track_generation/test_segment_registry.gd:368 has 104 columns (limit 100, a tab counts as 4)
TEST_FAIL_MORE res://tests/hygiene/test_scripts.gd::test_scripts_are_indented_with_tabs_and_stay_inside_100_columns -- findings (the first 30 are listed): expected <0> (int) but got <1> (int)
TESTS_DURATION run_msec=59448 since_engine_start_msec=59665
TESTS_INFO passed=1024 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=140 tests=1025 failed=1
```
The line belonged to the test of section 6.3; it was wrapped (no check changed).

### 7.3 Whole `tools/dev/run_tests` on the final code and tests -> exit 0
Made after the fix of 7.2 and after the edits of `docs/ARCHITECTURE.md` (section 4.29) and
`docs/TECHNICAL_PLAN.md` (TD-060, TD-057 item 12), the two documents of this repair that a test reads.
```
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4057
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=212
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=228
TEST_SUITE_TIME res://tests/track_generation/test_route_clearance.gd msec=55
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=24
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=736
TESTS_HELD files=84 changed=0
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=58911 since_engine_start_msec=59128
TESTS_INFO passed=1025 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=140 tests=1025 failed=0
```
`run_msec=58911`: 1.09 s under the rule of 60 s. The five suites of `tests/track_generation` take 1255 ms of
it. The tree under review had 139 suites and 1018 tests in 58961 ms (REVIEW.md section 2): the repair added one
suite and seven tests.

### 7.4 `tools/dev/run_tests -- --long` on the final code and tests -> exit 0
```
TESTS_HELD files=84 changed=0
TESTS_LONG held_back=0 included=19
TESTS_DURATION run_msec=102092 since_engine_start_msec=102314
TESTS_INFO passed=1044 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=140 tests=1044 failed=0
```

### 7.5 The after-probe again, on the final code -> exit 0
`tools/dev/godot --headless -s res://development/autonomy/evidence/03-segment-templates-fix1-1/after_probe.gd`,
run after the fixes of sections 5.3, 6.1 and 6.2 (the output of section 5.2 was made before them). Its lines
agree with `after_probe_output.txt` in everything that was compared: the first lines and the last line,
```
AFTER_COURSE id=metro_phase03 fingerprint=619fb0472b439a79 routes=3 lengths_m=[700.0, 261.6945, 64.0] fork_s=190.0 merge_s=454.0 shortcut_fork_s=544.0 shortcut_merge_s=620.0 headroom_m=3.6 standing_m=1.8 apex_m=1.5 body_width_m=0.6 deck_m=3.2
AFTER_CHECK RouteClearance.problems of the course: []
AFTER_GROUND course=metro_phase03 route=0 on_ground_of_route=1 samples=114841 shared=2530 where_on_route_0=190.00 to 214.75 m, 429.25 to 454.00 m one_surface=2530 largest_difference_m=0.0 a_room_apart=0 least_m=none inside_the_room=0 where=none least_m=none
AFTER_GROUND course=metro_phase03 route=0 on_ground_of_route=2 samples=114841 shared=1076 where_on_route_0=544.00 to 555.50 m, 608.50 to 620.00 m one_surface=1076 largest_difference_m=0.0 a_room_apart=0 least_m=none inside_the_room=0 where=none least_m=none
AFTER_PROXIES course=metro_phase03 proxies=48 on_ground_of_another_route=0 ids=[] inside_the_room_of_that_route=0 ids=[]
AFTER_FIXTURE review_layout RouteClearance.problems=["surface clearance: route 1 from 5.0 m to 95.0 m lies on ground of route 0 with as little as 0.27 m between the two surfaces: they must be one surface or at least 3.6 m apart", "proxy clearance: proxy 14 of route 0 stands on ground of route 1, at 9.5 m of it, inside its room: from its surface to 3.6 m above it"]
AFTER_FIXTURE review_layout samples_inside_the_room=17983 proxies_inside_a_room=1 ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=698
AFTER_FIXTURE early_climb the assembler: course=true valid=false problems=["course: surface clearance: route 1 from 14.1 m to 24.1 m lies on ground of route 0 with as little as 0.02 m between the two surfaces: they must be one surface or at least 3.6 m apart"]
AFTER_SUMMARY phase03_and_alone_places_inside_a_room=0 phase03_ticks_with_a_surface_inside_the_body_or_nearer_than_the_room=0 negative_fixtures_named=2 of 2 points_not_resolved=0
```
and 44 lines of stepped runs with `ticks_with_a_surface_of_another_route_inside_the_body=0` in both (counted with
a search in each). The whole output of this second run was not copied line by line; `after_probe_output.txt`
stays the record of the first.

### 7.6 The data files from the table, on the final code -> exit 0
`tools/dev/godot --headless -s res://tests/track_generation/write_segments.gd`: the 18 lines of section 3.2
again, value for value (`SEGMENTS_COURSE ... fingerprint=619fb0472b439a79`, the eight `SEGMENTS_PLACED`, the
eight `SEGMENTS_ALONE` with the fingerprints of section 3.2), ending with
```
SEGMENTS_SUMMARY segments=8 failures=0 registry=res://resources/maps/segments/registry.tres layout=res://resources/maps/phase03_course.tres
```

### 7.7 Documents of session 7
`docs/ARCHITECTURE.md` section 4.29 (ten classes; the row "Room between routes"; the row "Result"; the paragraph
"Presentation data"), `docs/TECHNICAL_PLAN.md` (TD-060: a second head note, amendments in the items 1, 2, 3, 6, 7,
8, 9 and 12, the new item 13, Status, Links; TD-057 item 12), `docs/KNOWN_ISSUES.md` (head note; KI-066, KI-074,
KI-077 with the new item (8); the row of section J), `docs/DEVELOPMENT_STATUS.md` (the row of the repair).

### 7.8 The three defects of the review, and where each is closed
| Finding | Fix | Check |
|---|---|---|
| REV-03-segment-templates-1 (major) | The layout (sections 3.2 and 7.6), the world mapping with shapes, `RouteClearance` asked by the assembler; guide sections 4, 6.5, 8 and rule 19 of section 9; TD-060 item 13; KI-077 item (8) | `tests/track_generation/test_route_clearance.gd` (negative fixtures), `test_course_assembly.gd`, `test_phase03_course.gd`; the probe of sections 5.2 and 7.5; before-measure in section 3.1 |
| REV-03-segment-templates-2 (minor) | `SegmentRegistry.entry_problems`, listed by `assemble` and `assemble_alone` (section 1) | `test_a_registry_with_a_problem_of_its_own_yields_no_course` |
| REV-03-segment-templates-3 (minor) | `tests/race/setup_cost.gd` and `tests/race/setup_cost.gd.uid` are named in `delete_files` of the task result: a worker has no delete command, so both are still on disk when the session ends | A search for `setup_cost` over `tests/`, `scripts/`, `scenes/`, `tools/` and `resources/` finds two lines: the header of the file itself (`tests/race/setup_cost.gd:5`) and the header of `tests/race/setup_cost_probe.gd`, a tracked file of an earlier task that names itself and not this one. `tests/race/case_times.gd`, the other timing tool of the task, is kept: the review does not name it, and its header documents it as the tool for the time of each test of a suite |

### 7.9 After the last document edit: `tools/dev/import` -> exit 0, whole `tools/dev/run_tests` -> exit 0
Made after section 7.6 (the data files written again) and after the last edit of every document of section 7.7.
No file of `scripts/`, `tests/`, `resources/` or `docs/` was changed after this run; this file and the handover
were (they are read by no test).
`tools/dev/import`: `first_scan_filesystem` and `loading_editor_layout` end with `[ DONE ]`, no error line, no
class registered anew.
`tools/dev/run_tests`:
```
TEST_SUITE res://tests/architecture/test_architecture_scan.gd tests=15 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_interface_document.gd tests=6 failed=0 skipped=0
TEST_SUITE res://tests/architecture/test_layer_rules.gd tests=12 failed=0 skipped=0
TEST_SUITE res://tests/data/test_course_data.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/hygiene/test_scripts.gd msec=4082
TEST_SUITE res://tests/race/test_race_course.gd tests=13 failed=0 skipped=0
TEST_SUITE res://tests/track_generation/test_course_assembly.gd tests=9 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_course_assembly.gd msec=225
TEST_SUITE res://tests/track_generation/test_phase03_course.gd tests=12 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_phase03_course.gd msec=217
TEST_SUITE res://tests/track_generation/test_route_clearance.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_route_clearance.gd msec=56
TEST_SUITE res://tests/track_generation/test_segment_registry.gd tests=10 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_registry.gd msec=18
TEST_SUITE res://tests/track_generation/test_segment_safe_options.gd tests=5 failed=0 skipped=0
TEST_SUITE_TIME res://tests/track_generation/test_segment_safe_options.gd msec=718
TESTS_HELD files=84 changed=0
TESTS_LONG held_back=19 included=0
TESTS_DURATION run_msec=59000 since_engine_start_msec=59224
TESTS_INFO passed=1025 skipped=0 engine_warnings=0 filter=<none>
TESTS_SUMMARY suites=140 tests=1025 failed=0
```
The two green default runs on the final code read `58911` (section 7.3) and `59000` ms: 1.00 to 1.09 s under
the rule of 60 s. The room is as small as KI-066 says: the runs of this repair on one machine spread over
0.7 s (58752 to 59448), so a slower run of the same tree can come close to 60 s.

### 7.10 The probe of the review was NOT run again, and why
`development/autonomy/evidence/REV-03-segment-templates/overlap_probe.gd` writes its output over
`overlap_probe_output.txt` beside itself (its `OUT_PATH`), in the evidence folder of the review: outside the write
scope of this repair, and a run would replace the record of the review. It is therefore not run here, and its
"before" output stands as the reviewer wrote it. Its measures, and where `after_probe.gd` of this folder takes
each of them in the world (sections 5.2 and 7.5):

| Measure of the review (before) | The same question after the repair |
|---|---|
| `PROBE_PLAN max_dx_m=0.0 max_dz_m=0.0`: the lanes of the branch lie exactly on the main lanes that the fork took | `AFTER_GROUND`: the routes share ground only at 190.00 to 214.75 m and 429.25 to 454.00 m (and at both ends of the shortcut), one surface everywhere there |
| `PROBE_GAP`: the branch surface less than 1.8 m and less than 3.3 m above the main surface, by positions along the routes | The same comparison along the routes is no measure any more: the deck is still 3.2 m above the level of the main route, and it lies beside it. `AFTER_GROUND ... inside_the_room=0` asks the question on shared ground |
| `PROBE_PROXY id=74`, `PROBE_OPPORTUNITY id=3024` | `AFTER_PROXIES ... on_ground_of_another_route=0 ... inside_the_room_of_that_route=0` |
| `PROBE_RAMP`, `PROBE_CLIMB`, `PROBE_JUMP`: 38 to 112, 37 to 112 and 9 to 19 ticks | The same runs among the 44 of section 3 of the probe: 0 ticks each, `hits=0 falls=0` |
| (the layout of the review itself) | Made by hand as fixture 1 of the probe: named, with 17983 samples inside the room |

A reviewer who runs the probe of the review again on this tree reads its `PROBE_GAP` and its three runs through
`_gap`, which compares positions along the two routes and not places in the world; `PROBE_PLAN max_dx_m` is the
figure of that probe that shows the change.

## 2. Open at the end of session 1 (superseded by the sections 3 to 7)
- Defect 1 (`branch-deck-intersects-main-lanes`): not started in code. The layout and the check are decided and
  written down in `development/autonomy/handovers/03-segment-templates-fix1-1.md`.
- Defect 3 (`unused-timing-probe-left-in-tests`): `tests/race/setup_cost.gd` and its `.uid` are still on disk; a
  worker has no delete command, so both are handed back in `delete_files`.
