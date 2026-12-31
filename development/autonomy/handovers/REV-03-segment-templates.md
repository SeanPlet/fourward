# Handover: REV-03-segment-templates (independent review of 03-segment-templates)

Reviewer session 4, 2026-12-31 (claude-fable-5-2, effort max). **CYCLE 2**: re-review after the repair
`03-segment-templates-fix1-1`. Reviewed snapshot `858b6172ebb79c60cf896f3b2eef8a754b2572fb`, HEAD `dda06cf` on
`dev/fourward-autonomy`. Read-only review: no project file was changed. This file is written on the
supervisor's instruction (66 % context checkpoint of session 4); everything else of the reviewer is in
`development/autonomy/evidence/REV-03-segment-templates/` (running record: `REVIEW_CYCLE2.md`).

Cycle 1 (snapshot `de24a3e`, verdict NEEDS_FIX, three issues) is history: `REVIEW.md` in the evidence folder
and `development/autonomy/reviews/REV-03-segment-templates-1.json`.

## STATE (this section is the truth)

### Verified in session 4 (all on snapshot `858b617`)
- **Tree.** `git diff --stat 58290f4 858b617`: ledger files and `REVIEW_CYCLE2.md` only. `git diff --stat
  858b617`: among tracked files only `RUN_LOG.jsonl` and `tasks.json` differ. `git ls-tree -r -l 858b617` against
  `wc -c` of 33 files on disk (guide, layout, eight templates, registry, shape, ten scripts, suites, helpers,
  `setup_cost.gd`, `case_times.gd`): every size equal.
- **`tools/dev/import`** -> exit 0, both blocks `[ DONE ]`, no error line.
- **`tools/dev/run_tests` (run 1)** -> exit 0, `TESTS_SUMMARY suites=140 tests=1025 failed=0`,
  `TESTS_DURATION run_msec=59638`, `TESTS_INFO passed=1025 skipped=0 engine_warnings=0`,
  `TESTS_HELD files=84 changed=0`, `TESTS_LONG held_back=19 included=0`; test_course_assembly 9,
  test_phase03_course 12, test_route_clearance 5, test_segment_registry 10, test_segment_safe_options 5,
  test_architecture_scan 15, test_interface_document 6, test_layer_rules 12: each `failed=0`.
- **Independent probe** `clearance_probe.gd` (evidence folder; brute force through
  `RaceCourse.centerline_transform`, no `RouteClearance`), `tools/dev/godot --headless -s
  res://development/autonomy/evidence/REV-03-segment-templates/clearance_probe.gd` -> exit 0, output
  `clearance_probe_output.txt`: on the assembled course (0.25 m along, 0.1 m across, all six route pairs)
  `neither_samples=0`; ground shared as one surface only at 190.00 to 214.25 m and 429.75 to 454.00 m of route 0
  (routes 0/1) and 544.00 to 555.50 m and 608.50 to 620.00 m (routes 0/2); no route over another; no proxy
  footprint on ground of another route; four connectors close (0.00000 m, 0.0000 degrees); no route near
  itself; 16 stepped runs (RAMP, CLIMB, FORK, MERGE; 60 / 120 ticks/s; 12 / 18 m/s) with 0 ticks of a surface
  of another route inside the body or nearer than the room, hits=0 falls=0; the eight templates alone `bad=0`;
  `CLEAR_SUMMARY places_and_ticks_that_break_the_room=0`. Cycle 1 measured 37 to 112 such ticks.
- **Issue 1 of cycle 1 (major, `branch-deck-intersects-main-lanes`): FIXED.** World mapping with knots
  (`git diff HEAD -- scripts/race/course_route.gd scripts/race/race_course.gd` read whole: arc integration and
  branch frame right; fast path for a straight route 0 equals HEAD), `RouteClearance` (read whole) asked by the
  assembler, rule 19 in guide section 9, negative fixtures in `test_route_clearance.gd` (read lines 60 to 125)
  and `test_course_assembly.gd`, guide sections 4, 6.5, 8, 12, TD-060 item 13, KI-077 item (8).
- **Issue 2 (minor, `assembler-ignores-registry-problems`): FIXED.** `track_assembler.gd:79-113` and
  `:307-311`, `segment_registry.gd:67-73`; test
  `test_a_registry_with_a_problem_of_its_own_yields_no_course` (`test_course_assembly.gd:436-475`).
- **Issue 3 (minor, `unused-timing-probe-left-in-tests`): STILL OPEN.** `tests/race/setup_cost.gd` and its
  `.uid` are on disk and in the snapshot. The builder has no delete command; the supervisor applies
  `delete_files` to TRACKED files only (`tools/fourward_autonomy/fwa/supervisor.py:941-946`) and both are
  untracked. The file is a working, self-describing timing tool (42 lines), a near-duplicate of the tracked
  `tests/race/setup_cost_probe.gd`; no acceptance criterion names it. Once committed it is tracked, and any
  later task with `tests/race/**` in scope can list it in `delete_files`.
- **Suites after the repair** (`git diff -U0/-U1 de24a3e 858b617` of test_phase03_course, test_course_assembly,
  test_segment_registry, test_race_course, test_course_data, architecture read whole): re-pins to the new
  layout and additions only, nothing weakened; `test_segment_safe_options.gd` and `segment_kit.gd` unchanged.
  Fingerprint pin `619fb0472b439a79`.
- **Pack 03 and plan 4.5 / 4.6 read again:** an elevated branch beside the main route and a shortcut beside the
  safe route are inside the approved direction (plan 4.6 says "beside the safe route" for F01).
- Observation, no issue: the detour of F01 turns 3.009 degrees per metre (radius about 19 m, peak heading
  57.2 degrees); unchanged since cycle 1; presentation data for task `03-route-visuals-camera` to judge.

### Running when this was written
- **`tools/dev/run_tests` (run 2, clean measurement, background id `bubhcvzoi`)**, output file
  `C:\Users\Sean\AppData\Local\Temp\claude\0c7686f3118fcda3\43ed4ffe-8fc2-4604-9f5b-6499cfc3355e\tasks\bubhcvzoi.output`
  (read its last 12 lines). It also runs the hygiene suite over the new probe file.

## EXACT NEXT ACTION
1. Read the tail of the run-2 output (or, in a fresh session, run `tools/dev/run_tests` once): need exit 0,
   `suites=140 tests=1025 failed=0`; record `run_msec` (run 1: 59638; builder: 58911 and 59000; rule: under
   60000, KI-066 OPEN for the thin room).
2. Append the result to `REVIEW_CYCLE2.md` (checkpoint C4) and return the structured verdict:
   task_id `REV-03-segment-templates`, reviewed_task_id `03-segment-templates`, reviewed_sha
   `858b6172ebb79c60cf896f3b2eef8a754b2572fb`, images_inspected none (non-visual task).
   **Intended verdict: PASS** (AC1 to AC5 PASS and the reviewer criterion X1 PASS), with ONE minor issue carried:
   `unused-timing-probe-left-in-tests` (issue 3 above; a PASS may carry minor issues, `fwa/review.py:67-72`).
   Evidence entries that look like paths must exist on disk (`fwa/review.py:19-23, 60-65`).
   If run 2 fails a test or the probe file breaks hygiene: fix the probe file (reviewer's own) or report the
   failing test as the issue; do not return PASS on a failing run.

## Criteria of the intended verdict
| Id | Status | Proof |
|---|---|---|
| AC1 | PASS | `tests/track_generation/test_segment_registry.gd`, 10 tests, failed=0; the eight files, the registry |
| AC2 | PASS | `tests/track_generation/test_course_assembly.gd`, 9 tests: no problem, equal bytes, fingerprint `619fb0472b439a79`, ids, named neighbour refusals, registry refusals |
| AC3 | PASS | `tests/track_generation/test_segment_safe_options.gd` (unchanged since cycle 1), 5 tests on the new data |
| AC4 | PASS | `tests/track_generation/test_phase03_course.gd`, 12 tests; 700 m, finish 680 m, 56.7 s; probe line `CLEAR_COURSE` (3 routes, 48 proxies, 4 connectors) |
| AC5 | PASS | architecture suites 15 + 6 + 12; guide sections 2, 4, 7, 9; import exit 0; whole run failed=0, 59638 ms |
| X1 | PASS | `clearance_probe_output.txt`: 0 places and 0 ticks; rule 19 with its check and negative fixtures |
