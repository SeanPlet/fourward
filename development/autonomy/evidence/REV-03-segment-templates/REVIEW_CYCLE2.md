# REV-03-segment-templates, cycle 2: re-review after repair `03-segment-templates-fix1-1`

Reviewer sessions 3 and 4, 2026-12-31 (claude-fable-5-2, effort max). Reviewed snapshot of session 4:
`858b6172ebb79c60cf896f3b2eef8a754b2572fb` (session 3 saw `58290f4`; the two differ in ledger files and this
file only, see C2). HEAD `dda06cf27fd4` on `dev/fourward-autonomy`. Read-only review: no project file changed.

**VERDICT OF CYCLE 2: PASS** (returned at the end of session 4), with one minor issue carried. Cycle 1
(`REVIEW.md`, snapshot `de24a3e`, NEEDS_FIX with three issues) is history.

## 1. Verdict

| Id | Status | Proof |
|---|---|---|
| AC1 | PASS | `tests/track_generation/test_segment_registry.gd`, 10 tests, failed=0 in both runs; since cycle 1 the suite only gained one test (branch shapes) |
| AC2 | PASS | `tests/track_generation/test_course_assembly.gd`, 9 tests: no problem of the assembly or of `RaceCourse.problems()`, equal bytes on a repeat, fingerprint pin `619fb0472b439a79`, ids from position and local id, neighbour mismatches refused by name, a registry with a problem of its own yields no course |
| AC3 | PASS | `tests/track_generation/test_segment_safe_options.gd` and `segment_kit.gd` (both unchanged since cycle 1), 5 tests on the new data |
| AC4 | PASS | `tests/track_generation/test_phase03_course.gd`, 12 tests (re-pinned, nothing weakened); 700 m, finish gate 680 m, 56.7 s at 12 m/s; probe line `CLEAR_COURSE` (3 routes, 48 proxies, 4 connectors) |
| AC5 | PASS | architecture suites 15 + 6 + 12; guide sections 2, 4, 7, 9; import exit 0; whole run exit 0 failed=0 twice, 59638 and 58774 ms |
| X1 (reviewer, from 03 and 09) | PASS | `clearance_probe_output.txt`: 0 places and 0 ticks where a surface or a hazard of another route lies inside a route's room; rule 19 of the guide with `RouteClearance` and negative fixtures |

Issues of cycle 1:
1. `branch-deck-intersects-main-lanes` (major): **fixed** (C3 below).
2. `assembler-ignores-registry-problems` (minor): **fixed**. `scripts/track_generation/track_assembler.gd`
   lines 79 to 113 and 307 to 311 list `SegmentRegistry.entry_problems()` as "registry: ..." and refuse;
   `test_a_registry_with_a_problem_of_its_own_yields_no_course` (test_course_assembly.gd lines 436 to 475): an
   id twice, an empty entry, an unknown neighbour, for `assemble` and `assemble_alone`.
3. `unused-timing-probe-left-in-tests` (minor): **still open, carried with the PASS.**
   `tests/race/setup_cost.gd` and `.uid` are on disk and in the snapshot. The builder has no delete command and
   listed both in `delete_files`; `tools/fourward_autonomy/fwa/supervisor.py` lines 941 to 946 apply
   `delete_files` to TRACKED files only, and both are untracked. The file is a working, self-describing timing
   tool of 42 lines, a near-duplicate of the tracked `tests/race/setup_cost_probe.gd`; no acceptance criterion
   and no test names it; `docs/DEVELOPMENT_STATUS.md` says truthfully that it is handed over for deletion.
   Once the lineage is committed both files are tracked, and any later task with `tests/race/**` in its scope
   can remove them through `delete_files` (or the supervisor removes them).

Observations for later tasks (no issue of this task):
- **Aprons.** Behind each fork and before each merge the two routes are one level surface (up to 24.25 m).
  A racer there cannot leave the lanes of its own route although level ground of the other route lies beside
  them. This follows from the route model of plan section 4.5 (route 0 keeps its five lanes behind a fork),
  not from the authored data; task `03-route-visuals-camera` has to mark the edges (03: "route arrows",
  "distinct track edge geometry").
- **The detour of F01** turns 3.009 degrees per metre (radius about 19 m, peak heading 57.2 degrees; 54
  degrees per second at 18 m/s). Unchanged since cycle 1, presentation data; the camera task judges it.
- **Run time.** The room under 60 s was 362 ms in run 1 (while the reviewer read files) and 1226 ms in run 2;
  KI-066 stays OPEN for it.

## 2. Checkpoint log (newest last)

### C1 (session 3): state verified
- `git diff --stat de24a3e 58290f4`: 48 files, +5282 -454: the repair.
- `tests/race/setup_cost.gd` and its `.uid` still in the snapshot and on disk.
- Read: this folder, both handovers, pack 01, 03, 05, 09, 13, `docs/plans/PHASE_03.md`.

### C2 (session 4): new snapshot verified, import
- `git rev-parse HEAD` -> `dda06cf27fd42197ac5a6c8ca242fcd601067637`.
- `git diff --stat 58290f4 858b617`: 4 files only (`development/autonomy/HANDOVER.md`, `RUN_LOG.jsonl`,
  `tasks.json`, this file).
- `git diff --stat 858b617`: among tracked files only `RUN_LOG.jsonl` and `tasks.json` differ.
- `git ls-tree -r -l 858b617 -- <paths>` against `wc -c` of 33 files on disk: every size equal (again at the
  end of the session, after every command: equal; `git diff --stat 858b617 -- <14 tracked reviewed paths>`
  empty).
- `tools/dev/import` -> exit 0, both progress blocks `[ DONE ]`, no error line.

### C3 (session 4): whole run 1 and the independent probe
- `tools/dev/run_tests` (run 1) -> exit 0, `TESTS_SUMMARY suites=140 tests=1025 failed=0`,
  `TESTS_DURATION run_msec=59638 since_engine_start_msec=59861`, `TESTS_INFO passed=1025 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`.
  test_course_assembly 9 (222 ms), test_phase03_course 12 (229), test_route_clearance 5 (42),
  test_segment_registry 10 (19), test_segment_safe_options 5 (736), test_architecture_scan 15,
  test_interface_document 6, test_layer_rules 12: each `failed=0`.
- Read whole: `git diff HEAD -- scripts/race/course_route.gd scripts/race/race_course.gd` (the arc integration
  of `CourseRoute.plan_at` and the frame of a branch in `RaceCourse._plan_at` are right; the fast path of
  `centerline_transform` for a straight route 0 returns the value of HEAD; a branch of a course without knots
  is mapped as at HEAD), `scripts/track_generation/route_clearance.gd`, `segment_registry.gd`,
  `course_assembly.gd`, `track_assembler.gd` lines 1 to 175, `tests/track_generation/segment_table.gd`,
  `segment_kit.gd`, `test_route_clearance.gd` lines 60 to 129.
- NEW reviewer probe `clearance_probe.gd` (brute force through `RaceCourse.centerline_transform`, no
  `RouteClearance`), `tools/dev/godot --headless -s
  res://development/autonomy/evidence/REV-03-segment-templates/clearance_probe.gd` -> exit 0, output in
  `clearance_probe_output.txt`. On the assembled course (every 0.25 m along, every 0.1 m across, all six pairs
  of routes): `neither_samples=0`; one surface at 190.00 to 214.25 m and 429.75 to 454.00 m of route 0 (0 to
  23.50 m and 238.25 to 261.69 m of route 1) and at 544.00 to 555.50 m and 608.50 to 620.00 m of route 0 (0 to
  13.75 m and 50.25 to 64.00 m of route 2); `apart_by_the_room_at=none` (no route over another); no proxy
  footprint on ground of another route; all four connectors close (0.00000 m, 0.0000 degrees); no route near
  itself; centreline steps exact (error <= 0.00005 m). 16 stepped runs (RAMP, CLIMB, FORK, MERGE at 60 / 120
  ticks/s and 12 / 18 m/s): 0 ticks with a surface of another route inside the body or nearer than the room,
  hits=0 falls=0 (cycle 1: 37 to 112 ticks). The eight templates alone: `bad=0` each.
  `CLEAR_SUMMARY places_and_ticks_that_break_the_room=0`.

### C4 (session 4): the suites, the documents, run 2
- `git diff -U1 de24a3e 858b617 -- tests/track_generation/test_phase03_course.gd` and `git diff -U0 de24a3e
  858b617 -- test_course_assembly.gd test_segment_registry.gd tests/race/test_race_course.gd
  tests/data/test_course_data.gd tests/architecture` read whole: re-pins to the new layout (fork 190 m, merge
  454 m, marker 158 m, route 1 = 14 + 90 + 90 + 18 m + two swings, gate of route 1 at 173.85 m, major blocker
  469.5 to 470.5 m) and additions (beside-not-above, connectors coincide, the mapping behind the start line, a
  copy without knots is the same course to the simulation); no assertion removed without a stronger one.
- `git diff -U0 de24a3e 858b617 -- <four data files>`: F01 main centreline unchanged, its shortcut level; R02
  deck `lane_offset` 5.
- Guide sections 4, 6.5, 7, 8, 9 (rule 19), 10, 11, 12 read; TD-060 item 13 read; KI-077 item (8) present.
  The shared-ground figures of the guide (to 214.75 m, from 429.25 m) differ from the probe's (214.25, 429.75)
  by the edge inset of the two probes only; both end before the climbs (U06 branch climbs from 26 m, 216 m of
  the main route; R04 main climb ends at 426 m).
- Pack 03 and plan 4.5 / 4.6 read again: an elevated branch beside the main route and a shortcut "beside the
  safe route" are inside the approved direction.
- `tools/dev/run_tests` (run 2, nothing else running) -> exit 0, `TESTS_SUMMARY suites=140 tests=1025
  failed=0`, `TESTS_DURATION run_msec=58774 since_engine_start_msec=58998`, `TESTS_INFO passed=1025 skipped=0
  engine_warnings=0`, `TESTS_HELD files=84 changed=0`; hygiene 7 tests failed=0 with the new probe file in the
  tree; the five track_generation suites and the three architecture suites `failed=0`.
- `git status --short` at the end: the same entries as at the start of the session.
- NOT run: `tests/track_generation/write_segments.gd` (it writes the data files), the long run.
